-- Optional interoperability smoke test: execute an external, unmodified OpenMap
-- Map/Explore.lua with tiny fictional map data. No upstream code/data is bundled.
-- OPENMAP_SOURCE must point at the directory containing Map/Explore.lua.
return function(test, equal)
    local source = os.getenv("OPENMAP_SOURCE")
    if not source or source == "" then
        print("SKIP native Explore.lua smoke test (set OPENMAP_SOURCE)")
        return
    end
    local version = assert(loadfile("tests/native_version.lua"))()(source)
    local function color(lines, r, g, b, a)
        for _, line in ipairs(lines) do
            local lr, lg, lb, la = line:GetVertexColor()
            equal(lr, r, "native outline red")
            equal(lg, g, "native outline green")
            equal(lb, b, "native outline blue")
            equal(la, a, "native outline opacity")
        end
    end
    local function smoke(callback)
        local names = { "CreateFrame", "GameTooltip", "GameTooltip_Hide", "UIParent", "WorldMapFrame",
            "C_Map", "C_MapExplorationInfo", "C_Timer", "GetAchievementInfo", "CreateVector2D",
            "GetCursorPosition", "GetMouseFoci", "IsMouseButtonDown", "issecretvalue", "strsplit",
            "wipe", "tinsert" }
        local previous = {}
        for _, key in ipairs(names) do previous[key] = _G[key] end
        local state = { sets = {}, events = {}, explored = {}, zoom = 4, x = 0.2, y = 0.2 }
        local function frame(parent)
            local f = { scripts = {}, parent = parent, shown = true, alpha = 1, mouse = true }
            function f:SetScript(key, value) self.scripts[key] = value end
            function f:GetScript(key) return self.scripts[key] end
            function f:HookScript(key, value)
                local old = self.scripts[key]
                self.scripts[key] = function(...) if old then old(...) end value(...) end
            end
            function f:Show() self.shown = true end
            function f:Hide() self.shown = false end
            function f:SetShown(value) self.shown = value end
            function f:IsShown() return self.shown end
            function f:IsVisible()
                return self.shown and (not self.parent or self.parent:IsVisible())
                    and (not self.set or (self.set.on and state.zoom >= self.set.minZoom
                        and (not self.set.maxZoom or state.zoom < self.set.maxZoom)))
            end
            function f:SetAlpha(value) self.alpha = value end
            function f:GetAlpha() return self.alpha end
            function f:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } end
            function f:GetVertexColor() return unpack(self.color) end
            function f:EnableMouse(value) self.mouse = value end
            function f:IsMouseEnabled() return self.mouse end
            function f:GetParent() return self.parent end
            function f:SetPoint() end
            function f:ClearAllPoints() end
            function f:SetSize() end
            function f:SetAllPoints() end
            function f:SetText(value) self.text = value end
            function f:CreateFontString() return frame(self) end
            function f:GetEffectiveScale() return 1 end
            return f
        end
        _G.CreateFrame = function(_, _, parent) return frame(parent) end
        _G.UIParent = frame()
        local map = frame()
        map.ScrollContainer = frame(map)
        function map:IsCanvasMouseFocus() return true end
        _G.WorldMapFrame = map
        _G.GetCursorPosition = function() return 100, 200 end
        _G.GetMouseFoci = function() return { map.ScrollContainer } end
        _G.IsMouseButtonDown = function() return false end
        _G.issecretvalue = function() return false end
        _G.wipe = function(t) for key in pairs(t) do t[key] = nil end end
        _G.tinsert = table.insert
        _G.strsplit = function(_, text) return text:match("([^:]+):([^:]+):([^:]+):([^:]+)") end
        _G.C_Timer = { After = function(_, fn) fn() end }
        _G.CreateVector2D = function(x, y) return { x = x, y = y } end
        _G.C_MapExplorationInfo = {
            GetExploredMapTextures = function() return state.explored end,
            GetExploredAreaIDsAtPosition = function() return {} end,
        }
        _G.GetAchievementInfo = function(id) return id, "Explore Fictional Zone", 0, false end
        _G.C_Map = {
            GetAreaInfo = function(id) return "Fictional Area " .. id end,
            GetMapInfo = function(id) return { name = "Fictional Zone " .. id } end,
        }
        local tip = frame()
        tip.shown, tip.lines, tip.shows = false, {}, 0
        function tip:SetOwner(owner) self.owner = owner self.lines = {} end
        function tip:IsOwned(owner) return owner == self.owner end
        function tip:AddLine(text) self.lines[#self.lines + 1] = text end
        function tip:Show() self.shown = true self.shows = self.shows + 1 end
        function tip:Hide() self.shown = false self.owner = nil end
        _G.GameTooltip = tip
        _G.GameTooltip_Hide = function() tip:Hide() end
        local S = { viewHooks = {}, exploredHooks = {} }
        function S.IsBuilt() return true end
        function S.Rect() return 0, 1, 0, 1 end
        function S.GetPinSet(key) return state.sets[key] end
        function S.PinSet(key, minZoom)
            local set = state.sets[key]
            if not set then
                set = { frame = frame(map), pins = {}, lines = {}, pool = {}, linePool = {}, on = true, minZoom = minZoom }
                set.frame.set = set
                state.sets[key] = set
            end
            return set
        end
        function S.ClearPinSet(set)
            for _, pin in ipairs(set.pins) do pin:Hide() set.pool[#set.pool + 1] = pin end
            for _, line in ipairs(set.lines) do line:Hide() set.linePool[#set.linePool + 1] = line end
            wipe(set.pins) wipe(set.lines)
        end
        function S.AddPath(set, points, thickness, r, g, b, a)
            for i = 3, #points - 1, 2 do
                local line = table.remove(set.linePool) or frame(set.frame)
                line.points, line.thickness = points, thickness or 3
                line:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
                line:Show()
                set.lines[#set.lines + 1] = line
            end
        end
        function S.AddPin(set, u, v)
            local pin = table.remove(set.pool) or frame(set.frame)
            pin.u, pin.v = u, v
            pin:SetScript("OnEnter", nil) pin:SetScript("OnLeave", nil)
            pin:EnableMouse(true) pin:Show()
            set.pins[#set.pins + 1] = pin
            return pin
        end
        function S.SetPinSetOn(set, on) set.on = on set.frame:SetShown(on) end
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local function enc(n)
            local value = math.floor((n + 0.125) / 1.25 * 4095 + 0.5)
            local hi, lo = math.floor(value / 64), value % 64
            return chars:sub(hi + 1, hi + 1) .. chars:sub(lo + 1, lo + 1)
        end
        local function loop(points)
            local out = {}
            for _, n in ipairs(points) do out[#out + 1] = enc(n) end
            return table.concat(out)
        end
        -- Concave L and a separate indoor-only piece exercise native sequencing.
        local outline = loop({ 0.1, 0.1, 0.7, 0.1, 0.7, 0.3, 0.3, 0.3, 0.3, 0.7, 0.1, 0.7 })
        local mod = { defaults = {}, db = { explore = true } }
        function mod:Options() return { explore = { order = 23.57 } } end
        function mod:IsPainting() return false end
        function mod:IsSketching() return false end
        function mod.PinMode() return false end
        function mod.OwnCanvas() return nil end
        local upstream = { Client = "Forever", version = version, MapStitch = S,
            L = setmetatable({}, { __index = function(_, key) return key end }),
            MapExplore = { achievements = { [100] = { 1411, 1 } }, pieces = { [1] = {
                ["10:10:0:0"] = { 100, { 501 }, 0.2, 0.2, outline },
                ["10:10:100:100"] = { 100, { 502 }, 0.8, 0.8, indoor = true },
            } } } }
        function upstream:GetModule() return mod end
        function upstream.RegisterEvent(_, event, fn) state.events[event] = fn end
        assert(loadfile(source .. "/Map/Explore.lua"))("OpenMap", upstream)
        local api = { major = 1, version = 7 }
        function api.Showing() return map:IsShown() and "stitched" or false end
        function api.CursorPosition() return state.x, state.y end
        function api.RegisterMenuToggle() end
        function api.RefreshMenuToggles() end
        function api.RegisterCallback() end
        local ns = {}
        assert(loadfile("OpenMapAdapter.lua"))("OpenMapExploration", ns)
        local adapter = ns.Adapter.New(api, upstream)
        local enabled = true
        assert(adapter:Install(function() return enabled end))
        function state:View(zoom)
            self.zoom = zoom or self.zoom
            for _, fn in ipairs(S.viewHooks) do fn(0.5, 0.5, 0.5, 0.5, self.zoom) end
        end
        function state:Hover(x, y)
            self.x, self.y = x or self.x, y or self.y
            adapter:Guard(adapter.Hover)
            equal(adapter.failed, false, adapter.reason)
        end
        function state:Enabled(on) enabled = on adapter:Guard(adapter.Sync) end
        state.S, state.mod, state.map, state.tip, state.adapter = S, mod, map, tip, adapter
        state:View()
        local ok, message = pcall(callback, state)
        for _, key in ipairs(names) do _G[key] = previous[key] end
        if not ok then error(message, 0) end
    end

    test("native Explore.lua builds captured outlines and preserves indoor/count pins", function()
        smoke(function(s)
            local set = s.sets.explore1411
            equal(s.adapter.failed, false, s.adapter.reason)
            equal(#set.pins, 2)
            equal(#set.lines, 6)
            equal(set.pins[1]:GetAlpha(), 0)
            equal(set.pins[1]:IsMouseEnabled(), false)
            equal(set.pins[2]:GetAlpha(), 1)
            equal(set.pins[2]:IsMouseEnabled(), true)
            equal(s.sets.exploreCount.pins[1]:GetAlpha(), 1)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            s:Hover(0.2, 0.2)
            color(set.lines, 1, 0.82, 0.25, 0.9)
            equal(s.tip.lines[1], "Fictional Area 501")
            equal(s.tip.lines[2], "Explore Fictional Zone 0/2")
            local shows = s.tip.shows
            s:View() s:Hover()
            equal(s.tip.shows, shows, "view updates must not rebuild tooltip")
            s:Hover(0.5, 0.5)
            equal(s.tip:IsShown(), false, "native concave cutout")
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            s:Enabled(false)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            equal(set.pins[1]:GetAlpha(), 1)
            equal(set.pins[1]:IsMouseEnabled(), true)
        end)
    end)

    test("native Explore.lua discovery rebuilds pooled pins and current native progress", function()
        smoke(function(s)
            local set = s.sets.explore1411
            s:Hover(0.2, 0.2)
            s.explored = { { textureWidth = 10, textureHeight = 10, offsetX = 100, offsetY = 100 } }
            s.mod.RefreshExplore()
            s:Hover()
            equal(#set.pins, 1)
            equal(s.tip.lines[1], "Fictional Area 501")
            equal(s.tip.lines[2], "Explore Fictional Zone 1/2")
            s.explored[#s.explored + 1] = { textureWidth = 10, textureHeight = 10, offsetX = 0, offsetY = 0 }
            s.mod.RefreshExplore()
            s:Hover()
            equal(#set.pins, 0)
            equal(s.tip:IsShown(), false)
            equal(#set.lines, 0)
            equal(#set.linePool, 6)
            color(set.linePool, 1, 0.82, 0.25, 0.55)
        end)
    end)

    test("native Explore.lua visibility and exploration toggle release transferred hover", function()
        smoke(function(s)
            s:Hover(0.2, 0.2)
            equal(s.tip:IsShown(), true)
            s:View(2)
            s:Hover()
            equal(s.tip:IsShown(), false)
            color(s.sets.explore1411.lines, 0.65, 0.65, 0.65, 0.4)
            s:View(4)
            s:Hover()
            equal(s.tip:IsShown(), true)
            color(s.sets.explore1411.lines, 1, 0.82, 0.25, 0.9)
            s.mod.db.explore = false
            s.mod.RefreshExplore()
            s:Hover()
            equal(s.tip:IsShown(), false)
            equal(#s.sets.explore1411.pins, 0)
            s.mod.db.explore = true
            s.mod.RefreshExplore()
            s:Hover()
            equal(s.tip:IsShown(), true)
        end)
    end)
end
