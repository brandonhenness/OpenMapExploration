-- OpenMap v0.8.18 / Forever only. See docs/openmap-integration.md before extending
-- this compatibility contract. No OpenMap data or rendering code is copied here.
local _, ns = ...
local Adapter = {}
ns.Adapter = Adapter

local function finite(n)
    return type(n) == "number" and not (issecretvalue and issecretvalue(n))
        and n == n and n ~= math.huge and n ~= -math.huge
end

-- Even/odd across all loops preserves islands AND holes. Points on an edge count
-- as inside. Work in the same stitched coordinates OpenMap passes to AddPath.
function Adapter.Contains(paths, x, y)
    local inside = false
    for _, path in ipairs(paths) do
        local j = #path - 1
        for i = 1, #path - 1, 2 do
            local ax, ay, bx, by = path[j], path[j + 1], path[i], path[i + 1]
            local cross = (x - ax) * (by - ay) - (y - ay) * (bx - ax)
            if math.abs(cross) < 1e-14 and x >= math.min(ax, bx) and x <= math.max(ax, bx)
                and y >= math.min(ay, by) and y <= math.max(ay, by) then return true end
            if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then
                inside = not inside
            end
            j = i
        end
    end
    return inside
end

local function validPath(path)
    if type(path) ~= "table" or #path < 8 or #path % 2 ~= 0 then return false end
    for i = 1, #path do if not finite(path[i]) then return false end end
    return path[1] == path[#path - 1] and path[2] == path[#path]
end

local function regionOrder(a, b)
    if a.mapID ~= b.mapID then return a.mapID < b.mapID end
    if a.pin.area ~= b.pin.area then return a.pin.area < b.pin.area end
    return a.left < b.left
end

function Adapter.New(api, upstream)
    local self = { api = api, upstream = upstream, sets = {}, visible = {}, failed = false }
    return setmetatable(self, { __index = Adapter })
end

function Adapter:ClearTooltip()
    if self.hover and GameTooltip:IsOwned(self.tooltipOwner) then GameTooltip:Hide() end
    self.hover = nil
    if self.tooltipOwner then self.tooltipOwner:Hide() end
end

function Adapter:Restore(record)
    if record.suppressed then
        record.pin:SetAlpha(record.alpha)
        record.pin:EnableMouse(record.mouse)
        record.suppressed = false
    end
end

function Adapter:Fail(reason)
    self.failed, self.reason = true, reason
    self:ClearTooltip()
    for _, state in pairs(self.sets) do
        for _, record in ipairs(state.records) do self:Restore(record) end
    end
    self.sets, self.visible = {}, {}
    if self.tracker then self.tracker:Hide() end
    -- Installed wrappers now just forward to their originals; never retry a broken
    -- contract during this session, or leave only some exploration pins suppressed.
end

function Adapter:Guard(method, ...)
    if self.failed then return end
    local ok, err = pcall(method, self, ...)
    if not ok then self:Fail(tostring(err)) end
end

function Adapter:Drop(set)
    local state = self.sets[set]
    if not state then return end
    if self.hover and self.hover.set == set then self:ClearTooltip() end
    for _, record in ipairs(state.records) do self:Restore(record) end
    for i = #self.visible, 1, -1 do
        if self.visible[i].set == set then table.remove(self.visible, i) end
    end
    if #self.visible == 0 then self.tracker:Hide() end
    state.records, state.pending = {}, {}
end

function Adapter:TrackPath(set, path)
    local state = self.sets[set]
    if not state then return end
    if not validPath(path) then error("Exploration path contract changed") end
    state.pending[#state.pending + 1] = path
end

function Adapter:TrackPin(set, pin)
    local state = self.sets[set]
    if not state then return end
    -- A few native entries (indoor locations) have no boundary at all. Retain
    -- their original marker rather than removing their only interaction.
    local record = { pin = pin, set = set, mapID = state.mapID, paths = state.pending,
        left = math.huge, right = -math.huge, top = math.huge, bottom = -math.huge }
    for _, path in ipairs(record.paths) do
        for i = 1, #path, 2 do
            record.left, record.right = math.min(record.left, path[i]), math.max(record.right, path[i])
            record.top, record.bottom = math.min(record.top, path[i + 1]), math.max(record.bottom, path[i + 1])
        end
    end
    state.pending = {}
    state.records[#state.records + 1] = record
end

function Adapter:Active()
    return not self.failed and self.getEnabled() and self.mod.db and self.mod.db.explore
        and self.api.Showing() == "stitched" and not self.mod.instanceWorldHidden
end

function Adapter:Sync()
    local active = self:Active()
    local visible = self.visible
    for i = #visible, 1, -1 do visible[i] = nil end
    -- Validate the complete batch before touching ANY native pin. Metadata and
    -- scripts are assigned by BuildZone only after S.AddPin has returned.
    for set, state in pairs(self.sets) do
        if #state.pending ~= 0 or #state.records ~= #set.pins then error("Exploration set contract changed") end
        for i, record in ipairs(state.records) do
            local pin = record.pin
            if set.pins[i] ~= pin or pin.mapID ~= state.mapID or type(pin.area) ~= "number"
                or type(pin.GetScript) ~= "function" or type(pin:GetScript("OnEnter")) ~= "function"
                or type(pin:GetScript("OnLeave")) ~= "function" or type(pin.GetAlpha) ~= "function"
                or type(pin.SetAlpha) ~= "function" or type(pin.IsMouseEnabled) ~= "function"
                or type(pin.EnableMouse) ~= "function" then error("Exploration marker contract changed") end
        end
    end
    for set, state in pairs(self.sets) do
        local shown = active and set.on and set.frame:IsVisible()
        for _, record in ipairs(state.records) do
            if active and #record.paths > 0 then
                if not record.suppressed then
                    record.alpha, record.mouse = record.pin:GetAlpha(), record.pin:IsMouseEnabled()
                    record.suppressed = true
                    record.pin:SetAlpha(0)
                    record.pin:EnableMouse(false)
                end
                if shown then visible[#visible + 1] = record end
            else
                self:Restore(record)
            end
        end
    end
    table.sort(visible, regionOrder)
    if self.hover then
        local kept = false
        for _, record in ipairs(visible) do if record == self.hover then kept = true break end end
        if not kept then self:ClearTooltip() end
    end
    if active and #visible > 0 then self.tracker:Show() else self.tracker:Hide() end
end

function Adapter:CanvasHasFocus(map)
    if map.IsCanvasMouseFocus and map:IsCanvasMouseFocus() then return true end
    -- OpenMap owns the mouse surface during combat. Allow only that exact frame,
    -- not arbitrary descendants (which include other addons' interactive pins).
    local canvas = self.mod.OwnCanvas()
    if canvas and GetMouseFoci then
        local focus = GetMouseFoci()
        return focus and focus[1] == canvas:GetParent()
    end
    return false
end

function Adapter:Hover()
    if not self:Active() then self:Sync() return end
    local map = WorldMapFrame
    if not map or not self:CanvasHasFocus(map) or IsMouseButtonDown()
        or self.mod:IsPainting() or self.mod:IsSketching() or self.mod.PinMode() then
        self:ClearTooltip() return
    end
    local own = self.hover and GameTooltip:IsOwned(self.tooltipOwner)
    if GameTooltip:IsShown() and not own then self:ClearTooltip() return end
    local x, y = self.api.CursorPosition()
    if not finite(x) or not finite(y) then self:ClearTooltip() return end
    local hit
    -- Lists are sorted by map/area rather than pairs() order, so shared borders
    -- and overlapping areas select deterministically and do not oscillate.
    for _, record in ipairs(self.visible) do
        if record.set.on and record.set.frame:IsVisible() and x >= record.left and x <= record.right
            and y >= record.top and y <= record.bottom and Adapter.Contains(record.paths, x, y) then
            hit = record break
        end
    end
    if hit then
        local cx, cy = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        if not finite(cx) or not finite(cy) or not finite(scale) or scale <= 0 then self:ClearTooltip() return end
        self.tooltipOwner:ClearAllPoints()
        self.tooltipOwner:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", cx / scale, cy / scale)
    end
    if hit == self.hover and own and GameTooltip:IsShown() then return end
    self:ClearTooltip()
    if hit then
        self.hover = hit
        -- SpotEnter's verified contract uses only area/mapID. A tiny inert owner
        -- lets its original formatting work even when the native dot's cell is
        -- culled beyond the viewport. It captures no mouse or map interaction.
        local owner = self.tooltipOwner
        owner.area, owner.mapID = hit.pin.area, hit.pin.mapID
        owner:Show()
        hit.pin:GetScript("OnEnter")(owner)
    end
end

function Adapter:Install(getEnabled)
    if self.installed then return not self.failed, self.reason end
    local api, upstream = self.api, self.upstream
    if type(api) ~= "table" or api.major ~= 1 or api.version ~= 7 or type(upstream) ~= "table"
        or upstream.Client ~= "Forever" or upstream.version ~= "v0.8.18" or type(upstream.L) ~= "table"
        or type(upstream.GetModule) ~= "function" then return false, "Requires Forever OpenMap v0.8.18 (API 7)" end
    for _, key in ipairs({ "CursorPosition", "Showing", "RegisterCallback", "RegisterMenuToggle", "RefreshMenuToggles" }) do
        if type(api[key]) ~= "function" then return false, "Missing public API: " .. key end
    end
    local S, mod = upstream.MapStitch, upstream:GetModule("worldmap")
    if type(S) ~= "table" or type(mod) ~= "table" or type(upstream.MapExplore) ~= "table"
        or type(upstream.MapExplore.achievements) ~= "table" or type(S.viewHooks) ~= "table" then
        return false, "Missing exploration integration"
    end
    for _, key in ipairs({ "PinSet", "GetPinSet", "AddPath", "AddPin", "ClearPinSet" }) do
        if type(S[key]) ~= "function" then return false, "Missing stitch contract: " .. key end
    end
    for _, key in ipairs({ "RefreshExplore", "Options", "IsPainting", "IsSketching", "PinMode", "OwnCanvas" }) do
        if type(mod[key]) ~= "function" then return false, "Missing worldmap contract: " .. key end
    end
    if not GameTooltip or type(GameTooltip.IsOwned) ~= "function" or type(IsMouseButtonDown) ~= "function"
        or type(GetCursorPosition) ~= "function" or not UIParent then
        return false, "Missing cursor/tooltip contract"
    end
    local keys = {}
    for _, achievement in pairs(upstream.MapExplore.achievements) do
        if type(achievement) ~= "table" or type(achievement[1]) ~= "number" then return false, "Invalid exploration maps" end
        local key = "explore" .. achievement[1]
        local set = S.GetPinSet(key)
        -- Late loading after native geometry was built cannot recover captured paths.
        if set and (#set.pins > 0 or #set.lines > 0) then return false, "Load at login to capture native outlines" end
        keys[key] = achievement[1]
    end
    self.mod, self.S, self.getEnabled, self.installed = mod, S, getEnabled, true
    for key, mapID in pairs(keys) do
        local set = S.GetPinSet(key)
        if set then self.sets[set] = { mapID = mapID, records = {}, pending = {} } end
    end
    self.tooltipOwner = CreateFrame("Frame", nil, UIParent)
    self.tooltipOwner:SetSize(1, 1)
    self.tooltipOwner:EnableMouse(false)
    self.tooltipOwner:Hide()
    self.tracker = CreateFrame("Frame")
    self.tracker:Hide()
    local elapsed = 0
    self.tracker:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed < 0.03 then return end
        elapsed = 0
        self:Guard(self.Hover)
    end)
    local pinSet, addPath, addPin, clear = S.PinSet, S.AddPath, S.AddPin, S.ClearPinSet
    S.PinSet = function(key, ...)
        local set = pinSet(key, ...)
        if not self.failed and keys[key] and not self.sets[set] then
            self.sets[set] = { mapID = keys[key], records = {}, pending = {} }
        end
        return set
    end
    S.AddPath = function(set, path, ...)
        local result = addPath(set, path, ...)
        self:Guard(self.TrackPath, set, path)
        return result
    end
    S.AddPin = function(set, ...)
        local pin = addPin(set, ...)
        self:Guard(self.TrackPin, set, pin)
        return pin
    end
    S.ClearPinSet = function(set, ...)
        self:Guard(self.Drop, set)
        return clear(set, ...)
    end
    local refresh = mod.RefreshExplore
    mod.RefreshExplore = function(...)
        local result = refresh(...)
        self:Guard(self.Sync)
        return result
    end
    S.viewHooks[#S.viewHooks + 1] = function() self:Guard(self.Sync) end
    api.RegisterCallback(self, "OpenMap_Showing", function() self:Guard(self.Sync) end)
    return true
end
