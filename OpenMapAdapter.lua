-- OpenMap v0.8.18+ / Forever only. See docs/openmap-integration.md before extending
-- this compatibility contract. No OpenMap data or rendering code is copied here.
local _, ns = ...
local Adapter = {}
ns.Adapter = Adapter
local QUIET_COLOR = { 0.65, 0.65, 0.65 }
local HOVER_ALPHA = 0.9
Adapter.DEFAULT_OPACITY = 0.4
Adapter.DEFAULT_SHADE_OPACITY = 0.16

local function finite(n)
    return type(n) == "number" and not (issecretvalue and issecretvalue(n))
        and n == n and n ~= math.huge and n ~= -math.huge
end

function Adapter.SupportsVersion(version)
    if type(version) ~= "string" then return false end
    local major, minor, patch = version:match("^v?(%d+)%.(%d+)%.(%d+)$")
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)
    if not finite(major) or not finite(minor) or not finite(patch) then return false end
    return major > 0 or minor > 8 or (minor == 8 and patch >= 18)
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
    if self.hover and self.hover.suppressed and not self.failed then self:StyleOutline(self.hover, false) end
    if self.hover then self:StyleShade(self.hover, false) end
    if self.hover and GameTooltip:IsOwned(self.tooltipOwner) then GameTooltip:Hide() end
    self.hover = nil
    if self.tooltipOwner then self.tooltipOwner:Hide() end
end

function Adapter:FailShading(reason)
    self.shadingFailed, self.shadingReason = true, tostring(reason)
    if self.shading then pcall(self.shading.Clear, self.shading) end
    self.shading = nil
end

function Adapter:StyleShade(record, highlight)
    if self.shadingFailed then return end
    local shown = self.getShading and self.getShading() and self:LayerActive()
        and record.set.on and record.set.frame:IsVisible() and #record.paths > 0
    if not self.shading and shown then
        if not ns.Shade or type(ns.Shade.New) ~= "function" then
            self:FailShading("Exploration shading module is unavailable") return
        end
        local ok, renderer = pcall(ns.Shade.New, self.S)
        if not ok then self:FailShading(renderer) return end
        self.shading = renderer
    end
    if self.shading then
        local method = shown and self.shading.Show or self.shading.Hide
        local ok, reason = pcall(method, self.shading, record, highlight, self.getShadeOpacity())
        if not ok then self:FailShading(reason) end
    end
end

function Adapter:StyleOutline(record, highlight)
    local alpha = highlight and HOVER_ALPHA or self.getOpacity()
    if record.outlineMode == highlight and record.outlineAlpha == alpha then return end
    record.outlineMode, record.outlineAlpha = highlight, alpha
    for _, entry in ipairs(record.lines) do
        local color = highlight and entry.color or QUIET_COLOR
        entry.line:SetVertexColor(color[1], color[2], color[3], alpha)
    end
end

function Adapter:Restore(record)
    if record.outlineMode ~= nil then
        for _, entry in ipairs(record.lines) do
            -- Retain the native setter for rollback if the live contract changes.
            entry.setColor(entry.line, unpack(entry.color))
        end
        record.outlineMode, record.outlineAlpha = nil, nil
    end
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
    if self.shading then pcall(self.shading.Clear, self.shading) end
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
    for _, record in ipairs(state.records) do
        self:Restore(record)
        if self.shading then
            local ok, reason = pcall(self.shading.Drop, self.shading, record)
            if not ok then self:FailShading(reason) end
        end
    end
    for i = #self.visible, 1, -1 do
        if self.visible[i].set == set then table.remove(self.visible, i) end
    end
    if #self.visible == 0 then self.tracker:Hide() end
    state.records, state.pending, state.pendingLines = {}, {}, {}
end

function Adapter:TrackPath(set, path, firstLine)
    local state = self.sets[set]
    if not state then return end
    if not validPath(path) then error("Exploration path contract changed") end
    if #set.lines - firstLine + 1 ~= #path / 2 - 1 then error("Exploration outline contract changed") end
    for i = firstLine, #set.lines do
        local line = set.lines[i]
        if type(line.GetVertexColor) ~= "function" or type(line.SetVertexColor) ~= "function" then
            error("Exploration outline contract changed")
        end
        local color = { line:GetVertexColor() }
        for j = 1, 4 do if not finite(color[j]) then error("Exploration outline color changed") end end
        state.pendingLines[#state.pendingLines + 1] = { line = line, color = color, setColor = line.SetVertexColor }
    end
    state.pending[#state.pending + 1] = path
end

function Adapter:TrackPin(set, pin)
    local state = self.sets[set]
    if not state then return end
    -- A few native entries (indoor locations) have no boundary at all. Retain
    -- their original marker rather than removing their only interaction.
    local record = { pin = pin, set = set, mapID = state.mapID, paths = state.pending, lines = state.pendingLines,
        left = math.huge, right = -math.huge, top = math.huge, bottom = -math.huge }
    for _, path in ipairs(record.paths) do
        for i = 1, #path, 2 do
            record.left, record.right = math.min(record.left, path[i]), math.max(record.right, path[i])
            record.top, record.bottom = math.min(record.top, path[i + 1]), math.max(record.bottom, path[i + 1])
        end
    end
    state.pending, state.pendingLines = {}, {}
    state.records[#state.records + 1] = record
end

function Adapter:LayerActive()
    return not self.failed and self.mod.db and self.mod.db.explore
        and self.api.Showing() == "stitched" and not self.mod.instanceWorldHidden
end

function Adapter:Active()
    return self.getEnabled() and self:LayerActive()
end

function Adapter:Sync()
    local active = self:Active()
    local visible = self.visible
    for i = #visible, 1, -1 do visible[i] = nil end
    -- Validate the complete batch before touching ANY native pin or line. Metadata and
    -- scripts are assigned by BuildZone only after S.AddPin has returned.
    for set, state in pairs(self.sets) do
        if #state.pending ~= 0 or #state.pendingLines ~= 0 or #state.records ~= #set.pins then
            error("Exploration set contract changed")
        end
        local lineIndex = 0
        for i, record in ipairs(state.records) do
            local pin = record.pin
            if set.pins[i] ~= pin or pin.mapID ~= state.mapID or type(pin.area) ~= "number"
                or type(pin.GetScript) ~= "function" or type(pin:GetScript("OnEnter")) ~= "function"
                or type(pin:GetScript("OnLeave")) ~= "function" or type(pin.GetAlpha) ~= "function"
                or type(pin.SetAlpha) ~= "function" or type(pin.IsMouseEnabled) ~= "function"
                or type(pin.EnableMouse) ~= "function" then error("Exploration marker contract changed") end
            for _, entry in ipairs(record.lines) do
                lineIndex = lineIndex + 1
                if set.lines[lineIndex] ~= entry.line or type(entry.line.SetVertexColor) ~= "function" then
                    error("Exploration outline contract changed")
                end
            end
        end
        if lineIndex ~= #set.lines then error("Exploration outline contract changed") end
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
                self:StyleOutline(record, record == self.hover and shown)
                if shown then visible[#visible + 1] = record end
            else
                self:Restore(record)
            end
            self:StyleShade(record, active and record == self.hover and shown)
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
        self:StyleOutline(hit, true)
        self:StyleShade(hit, true)
        -- SpotEnter's verified contract uses only area/mapID. A tiny inert owner
        -- lets its original formatting work even when the native dot's cell is
        -- culled beyond the viewport. It captures no mouse or map interaction.
        local owner = self.tooltipOwner
        owner.area, owner.mapID = hit.pin.area, hit.pin.mapID
        owner:Show()
        hit.pin:GetScript("OnEnter")(owner)
    end
end

function Adapter:Install(getEnabled, getOpacity, getShading, getShadeOpacity)
    if self.installed then return not self.failed, self.reason end
    local api, upstream = self.api, self.upstream
    if type(api) ~= "table" or api.major ~= 1 or not finite(api.version) or api.version < 7 or type(upstream) ~= "table"
        or upstream.Client ~= "Forever" or not Adapter.SupportsVersion(upstream.version) or type(upstream.L) ~= "table"
        or type(upstream.GetModule) ~= "function" then return false, "Requires Forever OpenMap v0.8.18+ (API major 1, version 7+)" end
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
    self.getOpacity = getOpacity or function() return Adapter.DEFAULT_OPACITY end
    self.getShading = getShading or function() return false end
    self.getShadeOpacity = getShadeOpacity or function() return Adapter.DEFAULT_SHADE_OPACITY end
    for key, mapID in pairs(keys) do
        local set = S.GetPinSet(key)
        if set then self.sets[set] = { mapID = mapID, records = {}, pending = {}, pendingLines = {} } end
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
            self.sets[set] = { mapID = keys[key], records = {}, pending = {}, pendingLines = {} }
        end
        return set
    end
    S.AddPath = function(set, path, ...)
        local firstLine = not self.failed and self.sets[set] and #set.lines + 1
        local result = addPath(set, path, ...)
        self:Guard(self.TrackPath, set, path, firstLine)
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
