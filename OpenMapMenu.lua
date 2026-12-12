-- A private, v0.8.18-only layout bridge. The public toggle stays registered so
-- OpenMap owns its checkbox, saved favorite id, clicks and appearance.
local _, ns = ...
local Menu = {}
ns.Menu = Menu
local OWN_ID = "ext.OpenMapExploration.hideMarkers"

local function number(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function point(object, parent)
    local anchor, relative, relativeAnchor, x, y = object:GetPoint(1)
    assert(anchor == "TOPLEFT" and relative == parent and relativeAnchor == "TOPLEFT"
        and number(x) and number(y), "OpenMap menu anchors changed")
    return { object = object, x = x, y = y }
end

local function relocate(item, parent, x, y)
    item.object:ClearAllPoints()
    item.object:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
end

local function plan(state)
    local checks = state.checks
    if type(checks.heads) ~= "table" or type(checks.boxes) ~= "table" then return end
    local elements, target, own = {}, nil, nil
    for _, head in ipairs(checks.heads) do
        if head:IsShown() then
            local item = point(head, checks)
            item.heading, item.column = true, item.x - 2
            assert(head.rule and head.GetText, "OpenMap menu heading changed")
            elements[#elements + 1] = item
        end
    end
    for _, box in ipairs(checks.boxes) do
        if box:IsShown() then
            local item = point(box, checks)
            assert(type(box.row) == "table" and box.hit and box.star, "OpenMap menu row changed")
            item.column, item.height, item.star = item.x, box.hit:GetHeight(), point(box.star, checks)
            assert(number(item.height) and item.height > 0, "OpenMap menu row height changed")
            elements[#elements + 1] = item
            if box.row.id == "explore" then assert(not target, "Duplicate native exploration setting") target = item end
            if box.row.id == OWN_ID then assert(not own, "Duplicate companion setting") own = item end
        end
    end
    if not target or not own then return end -- another tab, or the native exploration option is absent
    table.sort(elements, function(a, b)
        if math.abs(a.column - b.column) > 0.001 then return a.column < b.column end
        return a.y > b.y
    end)
    local columns, column, section = {}, nil, nil
    for _, item in ipairs(elements) do
        if not column or math.abs(column.x - item.column) > 0.001 then
            column, section = { x = item.column, sections = {} }, nil
            columns[#columns + 1] = column
        end
        if item.heading then
            section = { head = item, rows = {} }
            column.sections[#column.sections + 1] = section
        else
            assert(section, "OpenMap menu row has no heading")
            section.rows[#section.rows + 1] = item
            item.section = section
        end
    end
    local label = state.adapter.upstream.L["Unexplored areas"]
    assert(target.section.head.object:GetText() == label and own.section.head.object:GetText() == label,
        "OpenMap exploration section changed")
    if target.section == own.section then return end
    local originalSection = own.section
    for i, item in ipairs(originalSection.rows) do
        if item == own then table.remove(originalSection.rows, i) break end
    end
    for i, item in ipairs(target.section.rows) do
        if item == target then table.insert(target.section.rows, i + 1, own) break end
    end
    local moves, tallest = {}, 0
    for _, currentColumn in ipairs(columns) do
        local y, count = 0, 0
        for _, currentSection in ipairs(currentColumn.sections) do
            if currentSection ~= originalSection or #currentSection.rows > 0 then
                -- The native panel's heading and inter-section spacing. Row
                -- heights come from its rendered hit regions, including wrapping.
                if count > 0 then y = y - 10 end
                moves[#moves + 1] = { item = currentSection.head, x = currentColumn.x + 2, y = y }
                y, count = y - 22, count + 1
                for _, row in ipairs(currentSection.rows) do
                    moves[#moves + 1] = { item = row, x = currentColumn.x, y = y - 1 }
                    moves[#moves + 1] = { item = row.star, x = currentColumn.x + row.star.x - row.x,
                        y = y - 1 + row.star.y - row.y }
                    y = y - row.height
                end
            end
        end
        tallest = math.max(tallest, -y)
    end
    local height = math.max(1, tallest)
    local bodyHeight = height + (state.menu.sliders:IsShown() and state.menu.sliders:GetHeight() + 10 or 0)
    local viewport = state.scroll:GetHeight()
    assert(number(bodyHeight) and number(viewport) and viewport > 0, "OpenMap menu viewport changed")
    return { moves = moves, removed = #originalSection.rows == 0 and originalSection.head or nil,
        height = height, bodyHeight = math.max(bodyHeight, viewport), overflow = math.max(0, bodyHeight - viewport) }
end

local function apply(state, layout)
    if not layout then state.overflow = nil return end
    local checks, scroll, body, bar = state.checks, state.scroll, state.body, state.bar
    local old = { checks = checks:GetHeight(), body = body:GetHeight(), shown = bar:IsShown(),
        value = bar:GetValue(), scroll = scroll:GetVerticalScroll() }
    old.minimum, old.maximum = bar:GetMinMaxValues()
    local removed = layout.removed
    local ruleShown = removed and removed.object.rule:IsShown()
    local ok, err = pcall(function()
        for _, move in ipairs(layout.moves) do relocate(move.item, checks, move.x, move.y) end
        if removed then removed.object:Hide() removed.object.rule:Hide() end
        checks:SetHeight(layout.height)
        body:SetHeight(layout.bodyHeight)
        bar:SetMinMaxValues(0, math.max(1, layout.overflow))
        bar:SetShown(layout.overflow > 1)
        local value = math.min(layout.overflow, math.max(0, old.scroll))
        bar:SetValue(value)
        scroll:SetVerticalScroll(value)
    end)
    if not ok then
        -- Frame methods normally cannot fail here; retain a rollback for an
        -- incompatible UI replacement instead of leaving a partially moved menu.
        for _, move in ipairs(layout.moves) do
            pcall(relocate, move.item, checks, move.item.x, move.item.y)
        end
        if removed then
            pcall(removed.object.Show, removed.object)
            pcall(removed.object.rule.SetShown, removed.object.rule, ruleShown)
        end
        pcall(checks.SetHeight, checks, old.checks)
        pcall(body.SetHeight, body, old.body)
        pcall(bar.SetMinMaxValues, bar, old.minimum, old.maximum)
        pcall(bar.SetShown, bar, old.shown)
        pcall(bar.SetValue, bar, old.value)
        pcall(scroll.SetVerticalScroll, scroll, old.scroll)
        error(err, 0)
    end
    state.overflow = layout.overflow
end

function Menu.Install(adapter)
    if adapter.menuInstalled then return true end
    if not adapter.installed or adapter.failed or adapter.upstream.version ~= "v0.8.18"
        or type(hooksecurefunc) ~= "function" or type(adapter.mod.SetupPanel) ~= "function" then
        return false, "Native menu layout bridge is unavailable"
    end
    local state = { adapter = adapter }
    local function fail(reason)
        state.disabled = true
        adapter.menuReason = tostring(reason)
        if type(adapter.mod.RefreshPanel) == "function" then pcall(adapter.mod.RefreshPanel, adapter.mod) end
    end
    local function completed()
        if state.busy or state.disabled or not state.checks then return end
        state.busy = true
        local ok, err = pcall(function()
            if state.pending then
                state.pending = false
                apply(state, plan(state))
            end
            -- Fill may call SetVerticalScroll again with its old overflow after
            -- its scrollbar callback. Keep that final position within new bounds.
            if state.overflow then
                local now = state.scroll:GetVerticalScroll()
                local bounded = math.min(state.overflow, math.max(0, now))
                if bounded ~= now then state.scroll:SetVerticalScroll(bounded) state.bar:SetValue(bounded) end
            end
        end)
        state.busy = false
        if not ok then fail(err) end
    end
    local function attach()
        if state.checks or state.disabled then return end
        local menu = _G.OpenMapMenu
        if not menu then return end
        local ok, err = pcall(function()
            assert(menu.sliders and menu.sliders.GetPoint, "OpenMap menu sliders changed")
            local anchor, checks, relative, x, y = menu.sliders:GetPoint(1)
            assert(anchor == "TOPLEFT" and relative == "BOTTOMLEFT" and x == 0 and y == -10
                and checks and checks.GetParent, "OpenMap checklist anchor changed")
            local body = checks:GetParent()
            local scroll = body and body:GetParent()
            assert(scroll and scroll.GetScrollChild and scroll:GetScrollChild() == body
                and scroll:GetParent() == menu, "OpenMap menu scroll hierarchy changed")
            local bar
            for _, child in ipairs({ menu:GetChildren() }) do
                if child.GetObjectType and child:GetObjectType() == "Slider" then
                    local p, owner, rp, dx, dy = child:GetPoint(1)
                    if p == "TOPLEFT" and owner == scroll and rp == "TOPRIGHT" and dx == 4 and dy == -2 then
                        assert(not bar, "Ambiguous OpenMap menu scrollbar") bar = child
                    end
                end
            end
            assert(bar, "OpenMap menu scrollbar changed")
            state.menu, state.checks, state.body, state.scroll, state.bar = menu, checks, body, scroll, bar
            hooksecurefunc(checks, "SetHeight", function() if not state.busy then state.pending = true end end)
            hooksecurefunc(scroll, "SetVerticalScroll", completed)
            state.pending = true
            completed()
        end)
        if not ok then fail(err) end
    end
    hooksecurefunc(adapter.mod, "SetupPanel", attach)
    adapter.menuInstalled = true
    attach()
    return true
end
