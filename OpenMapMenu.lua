-- A private layout bridge with runtime contract checks. Public toggles stay registered so
-- OpenMap owns their checkboxes, saved favorite ids, clicks and appearance.
local _, ns = ...
local Menu = {}
ns.Menu = Menu
local OWN_ID = "ext.OpenMapExploration.hideMarkers"
local SHADE_ID = "ext.OpenMapExploration.shadeAreas"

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

local function opacityRow(state, spec)
    local adapter = state.adapter
    local get, set = adapter[spec.get], adapter[spec.set]
    if type(get) ~= "function" or type(set) ~= "function" then return end
    local row = CreateFrame("Frame", nil, state.checks)
    row:Hide()
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -2)
    icon:SetTexture(spec.icon)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local border = row:CreateTexture(nil, "OVERLAY")
    local frameAtlas = "UI-HUD-ActionBar-IconFrame"
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(frameAtlas) then
        border:SetAtlas(frameAtlas)
        border:SetAllPoints(icon)
    else
        border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        local inset = 16 * 14 / 36
        border:SetPoint("TOPLEFT", icon, "TOPLEFT", -inset, inset)
        border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", inset, -inset)
    end
    local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("TOPLEFT", row, "TOPLEFT", 26, -2)
    label:SetText(spec.label)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(true)
    local value = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    value:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -2)
    value:SetWidth(44)
    value:SetJustifyH("RIGHT")
    local filling = false
    local function snap(alpha) return math.floor(math.max(0, math.min(1, alpha)) * 100 + 0.5) / 100 end
    local function shown(alpha) return ("%d%%"):format(math.floor(snap(alpha) * 100 + 0.5)) end
    local function changed(alpha)
        if filling then return end
        alpha = snap(alpha)
        value:SetText(shown(alpha))
        if alpha ~= get() then set(alpha) end
    end
    -- Use the same client widget as OpenMap's own SliderRow, including steppers
    -- and its percentage label beside the track. Older clients use its fallback.
    local mixin = _G.MinimalSliderWithSteppersMixin
    local ok, minimal = pcall(CreateFrame, "Frame", nil, row, "MinimalSliderWithSteppersTemplate")
    local slider
    if ok and minimal and minimal.Init and mixin and mixin.Label and mixin.Event then
        slider = minimal.Slider
        if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
        minimal:SetHeight(28)
        minimal:Init(get(), 0, 1, 100, { [mixin.Label.Right] = shown })
        minimal:RegisterCallback(mixin.Event.OnValueChanged, function(_, alpha) changed(alpha) end, row)
        value:Hide()
        row.minimal = minimal
    else
        if ok and minimal then minimal:Hide() end
        slider = CreateFrame("Slider", nil, row, "BackdropTemplate")
        slider:SetOrientation("HORIZONTAL")
        slider:SetHeight(16)
        slider:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background", edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8, insets = { left = 3, right = 3, top = 6, bottom = 6 },
        })
        slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        slider:SetMinMaxValues(0, 1)
        slider:SetValueStep(0.01)
        if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
        slider:SetScript("OnValueChanged", function(_, alpha) changed(alpha) end)
    end
    function row:Fill()
        filling = true
        local alpha = get()
        local control = row.minimal or slider
        control:SetValue(alpha)
        value:SetText(shown(alpha))
        local on = not adapter.failed and spec.enabled(adapter) and adapter.mod.db and adapter.mod.db.explore
        if on and type(adapter.mod.Options) == "function" then
            local ok, options = pcall(adapter.mod.Options, adapter.mod)
            local option = ok and type(options) == "table" and options[spec.option]
            if type(option) == "table" then
                local disabled = option.disabled
                if type(disabled) == "function" then
                    local valid, result = pcall(disabled)
                    if valid then on = not result end
                elseif disabled ~= nil then
                    on = not disabled
                end
            end
        end
        control:SetEnabled(on and true or false)
        row:SetAlpha(row.minimal and 1 or (on and 1 or 0.5))
        filling = false
    end
    row.slider, row.label, row.value, row.icon, row.border = slider, label, value, icon, border
    state[spec.row], adapter[spec.slider] = row, row
    state.sliderRows[#state.sliderRows + 1] = row
    adapter[spec.refresh] = function() if not state.disabled then row:Fill() end end
    row:Fill()
end

local function plan(state)
    local checks = state.checks
    if type(checks.heads) ~= "table" or type(checks.boxes) ~= "table" then return end
    local elements, target, own, shade = {}, nil, nil, nil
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
            if box.row.id == SHADE_ID then assert(not shade, "Duplicate shading setting") shade = item end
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
    assert(not shade or shade.section.head.object:GetText() == label, "OpenMap shading section changed")
    local movedSections = {}
    for _, row in ipairs({ own, shade }) do
        local original = row.section
        for i, item in ipairs(original.rows) do
            if item == row then table.remove(original.rows, i) break end
        end
        if original ~= target.section then movedSections[original] = true end
    end
    for i, item in ipairs(target.section.rows) do
        if item == target then
            if shade then table.insert(target.section.rows, i + 1, shade) end
            table.insert(target.section.rows, i + (shade and 2 or 1), own)
            break
        end
    end
    local moves, removed, tallest, sliders = {}, {}, 0, {}
    for _, currentColumn in ipairs(columns) do
        local y, count = 0, 0
        for _, currentSection in ipairs(currentColumn.sections) do
            if not movedSections[currentSection] or #currentSection.rows > 0 then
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
                    local sliderRow = row == own and state.opacityRow or row == shade and state.shadeOpacityRow
                    if sliderRow then
                        local width = target.star.x - target.x + 16
                        assert(number(width) and width >= 80, "OpenMap menu column width changed")
                        sliderRow.label:SetWidth(math.max(32, width - 32 - (sliderRow.minimal and 0 or 44)))
                        local labelHeight = math.max(12, math.ceil(sliderRow.label:GetStringHeight()))
                        local extra = math.max(0, labelHeight - 16)
                        local placement = { row = sliderRow, x = currentColumn.x, y = y - 4,
                            width = width, height = 46 + extra, extra = extra }
                        sliders[#sliders + 1] = placement
                        y = y - placement.height - 4
                    end
                end
            else
                removed[#removed + 1] = currentSection.head
            end
        end
        tallest = math.max(tallest, -y)
    end
    local height = math.max(1, tallest)
    local bodyHeight = height + (state.menu.sliders:IsShown() and state.menu.sliders:GetHeight() + 10 or 0)
    local viewport = state.scroll:GetHeight()
    assert(number(bodyHeight) and number(viewport) and viewport > 0, "OpenMap menu viewport changed")
    return { moves = moves, removed = removed, sliders = sliders,
        height = height, bodyHeight = math.max(bodyHeight, viewport), overflow = math.max(0, bodyHeight - viewport) }
end

local function apply(state, layout)
    if not layout then
        state.overflow = nil
        for _, row in ipairs(state.sliderRows) do row:Hide() end
        return
    end
    local checks, scroll, body, bar = state.checks, state.scroll, state.body, state.bar
    local old = { checks = checks:GetHeight(), body = body:GetHeight(), shown = bar:IsShown(),
        value = bar:GetValue(), scroll = scroll:GetVerticalScroll() }
    old.minimum, old.maximum = bar:GetMinMaxValues()
    local removed = layout.removed
    local ruleShown = {}
    for _, heading in ipairs(removed) do ruleShown[heading] = heading.object.rule:IsShown() end
    local ok, err = pcall(function()
        for _, move in ipairs(layout.moves) do relocate(move.item, checks, move.x, move.y) end
        for _, heading in ipairs(removed) do heading.object:Hide() heading.object.rule:Hide() end
        for _, row in ipairs(state.sliderRows) do row:Hide() end
        for _, placement in ipairs(layout.sliders) do
            local row = placement.row
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", checks, "TOPLEFT", placement.x, placement.y)
            row:SetSize(placement.width, placement.height)
            local control = row.minimal or row.slider
            control:ClearAllPoints()
            control:SetPoint("TOPLEFT", row, "TOPLEFT", row.minimal and 0 or 6,
                -(row.minimal and 18 or 24) - placement.extra)
            control:SetPoint("TOPRIGHT", row, "TOPRIGHT", row.minimal and -40 or -6,
                -(row.minimal and 18 or 24) - placement.extra)
            row:Fill()
            row:Show()
        end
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
        for _, heading in ipairs(removed) do
            pcall(heading.object.Show, heading.object)
            pcall(heading.object.rule.SetShown, heading.object.rule, ruleShown[heading])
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
    if not adapter.installed or adapter.failed or type(adapter.mod) ~= "table"
        or type(hooksecurefunc) ~= "function" or type(adapter.mod.SetupPanel) ~= "function" then
        return false, "Native menu layout bridge is unavailable"
    end
    local state = { adapter = adapter, sliderRows = {} }
    local function fail(reason)
        state.disabled = true
        for _, row in ipairs(state.sliderRows) do row:Hide() end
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
            opacityRow(state, {
                label = "Area border opacity", icon = "Interface\\Icons\\Ability_Hunter_Pathfinding",
                get = "getOpacity", set = "setOpacity", row = "opacityRow", slider = "opacitySlider",
                refresh = "refreshOpacitySlider", option = "openMapExplorationOutlineOpacity",
                enabled = function(a) return a.getEnabled() end,
            })
            opacityRow(state, {
                label = "Area shading opacity", icon = "Interface\\Icons\\Spell_Shadow_Twilight",
                get = "getShadeOpacity", set = "setShadeOpacity", row = "shadeOpacityRow", slider = "shadeOpacitySlider",
                refresh = "refreshShadeOpacitySlider", option = "openMapExplorationShadeOpacity",
                enabled = function(a) return not a.shadingFailed and a.getShading() end,
            })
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
