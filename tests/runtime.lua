return function(test, equal)
    local function withRuntime(callback, options)
        options = options or {}
        local names = { "CreateFrame", "OpenMap", "OpenMapAPI", "OpenMapExplorationDB", "WorldMapFrame",
            "GameTooltip", "GameTooltip_Hide", "GetMouseFoci", "GetMouseFocus", "IsMouseButtonDown",
            "C_AddOns", "GetAddOnMetadata", "C_Timer", "issecretvalue", "DEFAULT_CHAT_FRAME", "GetTime",
            "GetCursorPosition", "UIParent" }
        local previous = {}
        for _, name in ipairs(names) do previous[name] = _G[name] end
        local state = { frames = {}, sets = {}, callbacks = {}, time = 0, cursorX = 0.2, cursorY = 0.2,
            showing = "stitched", messages = {}, tooltipShows = 0, nativeEntries = 0, notify = 0 }
        local function frame(parent)
            local result = { scripts = {}, parent = parent, shown = true, mouse = true, alpha = 1 }
            function result:SetScript(key, fn) self.scripts[key] = fn end
            function result:GetScript(key) return self.scripts[key] end
            function result:HookScript(key, fn)
                local old = self.scripts[key]
                self.scripts[key] = function(...)
                    if old then old(...) end
                    fn(...)
                end
            end
            function result:RegisterEvent(key) self.events = self.events or {} self.events[key] = true end
            function result:UnregisterEvent(key) if self.events then self.events[key] = nil end end
            function result:Show() self.shown = true end
            function result:Hide() self.shown = false end
            function result:SetShown(value) self.shown = value end
            function result:IsShown() return self.shown end
            function result:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
            function result:EnableMouse(value) self.mouse = value end
            function result:IsMouseEnabled() return self.mouse end
            function result:GetParent() return self.parent end
            function result:SetParent(value) self.parent = value end
            function result:SetAlpha(value) self.alpha = value end
            function result:GetAlpha() return self.alpha end
            function result:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } end
            function result:GetVertexColor() return unpack(self.color) end
            function result:SetColorTexture(r, g, b, a) self.color = { r, g, b, a } end
            function result:SetVertexOffset(index, x, y)
                self.offsets = self.offsets or {} self.offsets[index] = { x, y }
            end
            function result:CreateTexture() return frame(self) end
            function result:GetThickness() return self.thickness end
            function result:IsMouseOver() return self.over ~= false end
            function result:SetAllPoints() end
            function result:SetSize() end
            function result:SetPoint() end
            function result:ClearAllPoints() end
            function result:GetFrameLevel() return 10 end
            function result:GetFrameStrata() return "MEDIUM" end
            function result:SetFrameLevel() end
            function result:GetObjectType() return "Frame" end
            function result:GetName() return nil end
            function result:GetMouseOverUnits() return self.units end
            function result:GetEffectiveScale() return 1 end
            state.frames[#state.frames + 1] = result
            return result
        end
        _G.CreateFrame = function(_, _, parent) return frame(parent) end
        local map = frame()
        _G.UIParent = frame()
        map.ScrollContainer = frame(map)
        map.canvas = frame(map.ScrollContainer)
        function map:GetCanvas() return self.canvas end
        function map:IsCanvasMouseFocus() return state.focus == self.ScrollContainer end
        _G.WorldMapFrame = map
        state.focus = map.ScrollContainer
        _G.GetMouseFoci = function() return { state.focus } end
        _G.GetMouseFocus = function() return state.focus end
        _G.IsMouseButtonDown = function() return state.mouseDown or false end
        _G.issecretvalue = function() return false end
        _G.GetTime = function() return state.time end
        _G.GetCursorPosition = function() return 300, 400 end
        _G.C_Timer = { After = function(_, fn) fn() end }
        _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) state.messages[#state.messages + 1] = text end }
        _G.C_AddOns = { GetAddOnMetadata = function() return options.version or "v0.8.18" end }
        _G.GetAddOnMetadata = _G.C_AddOns.GetAddOnMetadata
        local tooltip = frame()
        tooltip.shown = false
        tooltip.lines = {}
        function tooltip:SetOwner(owner) self.owner = owner self.lines = {} end
        function tooltip:GetOwner() return self.owner end
        function tooltip:IsOwned(owner) return self.owner == owner end
        function tooltip:AddLine(text) self.lines[#self.lines + 1] = text end
        function tooltip:ClearLines() self.lines = {} end
        function tooltip:Show() self.shown = true state.tooltipShows = state.tooltipShows + 1 end
        function tooltip:Hide() self.shown = false self.owner = nil end
        _G.GameTooltip = tooltip
        _G.GameTooltip_Hide = function() tooltip:Hide() end
        local stitch = { viewHooks = {}, exploredHooks = {}, artTop = 1 }
        function stitch.Root() return map.canvas end
        function stitch.Size() return 1000, 800 end
        function stitch.NewFrame(_, parent) return frame(parent) end
        function stitch.PlaceWorld(region, ...) region.placed = { ... } end
        function stitch.UnplaceWorld(region) region.placed = nil end
        function stitch.IsBuilt() return true end
        function stitch.Rect(mapID) return 0, 1, 0, 1 end
        function stitch.PinSets() return state.sets end
        function stitch.GetPinSet(key) return state.sets[key] end
        function stitch.PinSet(key, minZoom)
            if not state.sets[key] then
                state.sets[key] = { frame = frame(map.ScrollContainer), pins = {}, lines = {}, pinPool = {}, linePool = {},
                    on = true, shownNow = true, minZoom = minZoom or 1 }
            end
            return state.sets[key]
        end
        function stitch.AddPath(set, points, thickness, r, g, b, a)
            for i = 3, #points - 1, 2 do
                local line = table.remove(set.linePool) or frame(set.frame)
                line.points, line.startIndex, line.thickness = points, i - 2, thickness or 3
                line:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
                line:Show()
                set.lines[#set.lines + 1] = line
            end
        end
        function stitch.AddPin(set, x, y, look)
            local pin = table.remove(set.pinPool) or frame(set.frame)
            pin.alpha = options.alpha or 1
            pin.u, pin.v, pin.look = x, y, look
            pin:EnableMouse(true)
            pin:SetScript("OnEnter", nil)
            pin:SetScript("OnLeave", nil)
            pin:Show()
            set.pins[#set.pins + 1] = pin
            return pin
        end
        function stitch.ClearPinSet(set)
            for _, pin in ipairs(set.pins) do pin:Hide() set.pinPool[#set.pinPool + 1] = pin end
            for _, line in ipairs(set.lines) do line:Hide() set.linePool[#set.linePool + 1] = line end
            set.pins, set.lines = {}, {}
        end
        function stitch.SetPinSetOn(set, on)
            set.on, set.shownNow = on, on
            set.frame:SetShown(on)
        end
        local mod = { db = { explore = true }, defaults = {}, instanceWorldHidden = false }
        function mod.RefreshExplore() end
        function mod:Options()
            return { explore = { type = "toggle", order = 23.57 }, unexplored = { type = "select", order = 23 } }
        end
        function mod:RefreshPanel() state.refreshPanels = (state.refreshPanels or 0) + 1 end
        function mod:IsPainting() return state.painting or false end
        function mod:IsSketching() return state.sketching or false end
        function mod.PinMode() return state.pinMode or false end
        function mod.OwnCanvas() return nil end
        local upstream = { Client = "Forever", version = options.version or "v0.8.18", MapStitch = stitch,
            MapExplore = { achievements = { [100] = { 1411, 1 }, [200] = { 1412, 2 } }, pieces = {} },
            L = setmetatable({}, { __index = function(_, key) return key end }) }
        function upstream:GetModule(key) if key == "worldmap" then return mod end end
        function upstream.NotifyOptions() state.notify = state.notify + 1 end
        function upstream:Print(text) state.messages[#state.messages + 1] = text end
        local api = { major = 1, version = 7 }
        function api.RegisterMenuToggle(owner, spec)
            state.registrationCalls = (state.registrationCalls or 0) + 1
            state.toggles = state.toggles or {}
            state.toggles[spec.id] = spec
            if spec.id == "hideMarkers" then state.toggle, state.toggleOwner = spec, owner end
            if spec.id == "shadeAreas" then state.shadeToggle = spec end
        end
        function api.RefreshMenuToggles() state.menuRefreshes = (state.menuRefreshes or 0) + 1 end
        function api.RegisterCallback(owner, event, method)
            state.callbacks[event] = function(...)
                if type(method) == "string" then owner[method](owner, event, ...)
                else method(event, ...) end
            end
        end
        function api.UnregisterAllCallbacks() state.callbacks = {} end
        function api.Showing() return state.showing end
        function api.IsStitched() return state.showing == "stitched" end
        function api.CursorPosition()
            if state.showing == "stitched" and map:IsShown() and map.ScrollContainer:IsMouseOver() then
                return state.cursorX, state.cursorY
            end
        end
        function api.GetView() return 0.5, 0.5, state.zoom or 4 end
        function api.WorldFromMap(_, x, y) return x, y end
        _G.OpenMap = options.missing and nil or upstream
        _G.OpenMapAPI = options.missing and nil or api
        if options.missing then _G.OpenMap, _G.OpenMapAPI = nil, nil end
        _G.OpenMapExplorationDB = options.saved
        state.stitch, state.mod, state.upstream, state.api, state.tooltip, state.map = stitch, mod, upstream, api, tooltip, map
        function state:Event(event, argument)
            for _, item in ipairs(self.frames) do
                if item.events and item.events[event] and item.scripts.OnEvent then item.scripts.OnEvent(item, event, argument) end
            end
        end
        function state:Tick()
            self.time = self.time + 0.1
            for _, item in ipairs(self.frames) do
                if item:IsVisible() and item.scripts.OnUpdate then item.scripts.OnUpdate(item, 0.1) end
            end
        end
        function state:View()
            for _, fn in ipairs(stitch.viewHooks) do fn(0.5, 0.5, 0.5, 0.5, self.zoom or 4) end
            if self.callbacks.OpenMap_ViewChanged then self.callbacks.OpenMap_ViewChanged(0.5, 0.5, self.zoom or 4) end
            self:Tick()
        end
        function state:Showing(value)
            self.showing = value
            map:SetShown(value ~= false)
            if self.callbacks.OpenMap_Showing then self.callbacks.OpenMap_Showing(value) end
            self:Tick()
        end
        function state:Build(loops, area, mapID, setKey)
            mapID = mapID or 1411
            local set = stitch.PinSet(setKey or ("explore" .. mapID), 3, 2)
            local nativeColor = options.outlineColor or { 1, 0.82, 0.25, 0.55 }
            for _, points in ipairs(loops or {}) do stitch.AddPath(set, points, 2, unpack(nativeColor)) end
            local pin = stitch.AddPin(set, 0.2, 0.2, { size = 12 })
            pin.area, pin.mapID = area or 1, mapID
            pin:SetScript("OnEnter", function(self)
                state.nativeEntries = state.nativeEntries + 1
                tooltip:SetOwner(self, "ANCHOR_RIGHT")
                tooltip:AddLine("Area " .. self.area)
                tooltip:AddLine("Explore Zone " .. self.mapID .. " " .. (state.progress or "1/5"))
                tooltip:Show()
            end)
            pin:SetScript("OnLeave", GameTooltip_Hide)
            mod.RefreshExplore()
            self:View()
            return pin, set
        end
        if options.mutate then options.mutate(state) end
        local ns = {}
        assert(loadfile("OpenMapShade.lua"))("OpenMapExploration", ns)
        assert(loadfile("OpenMapAdapter.lua"))("OpenMapExploration", ns)
        assert(loadfile("OpenMapMenu.lua"))("OpenMapExploration", ns)
        assert(loadfile("Core.lua"))("OpenMapExploration", ns)
        state:Event("ADDON_LOADED", "OpenMapExploration")
        state:Event("PLAYER_LOGIN")
        state.ns = ns
        local ok, message = pcall(callback, state, ns)
        for _, name in ipairs(names) do _G[name] = previous[name] end
        if not ok then error(message, 0) end
    end

    local square = { 0.1, 0.1, 0.6, 0.1, 0.6, 0.6, 0.1, 0.6, 0.1, 0.1 }
    local concave = { 0.1, 0.1, 0.7, 0.1, 0.7, 0.3, 0.3, 0.3, 0.3, 0.7, 0.1, 0.7, 0.1, 0.1 }
    local function color(lines, r, g, b, a)
        for _, line in ipairs(lines) do
            local lr, lg, lb, la = line:GetVertexColor()
            equal(lr, r, "outline red")
            equal(lg, g, "outline green")
            equal(lb, b, "outline blue")
            equal(la, a, "outline opacity")
        end
    end

    test("default preference is enabled and registered in Look", function()
        withRuntime(function(state)
            equal(type(OpenMapExplorationDB), "table")
            equal(state.toggle.get(), true)
            equal(state.toggle.label, "Hide exploration markers")
            equal(state.toggle.tab, "look")
            equal(state.toggle.section, "Unexplored areas")
        end)
    end)

    test("saved disabled preference is retained across initialization", function()
        withRuntime(function(state)
            equal(state.toggle.get(), false)
        end, { saved = { hideMarkers = false } })
    end)

    test("invalid SavedVariables container is repaired safely", function()
        withRuntime(function(state)
            equal(type(OpenMapExplorationDB), "table")
            equal(state.toggle.get(), true)
        end, { saved = "damaged" })
    end)

    test("invalid preference is defaulted without erasing unrelated own saved values", function()
        withRuntime(function(state)
            equal(state.toggle.get(), true)
            equal(OpenMapExplorationDB.keep, 12)
        end, { saved = { hideMarkers = "bad", keep = 12 } })
    end)

    test("saved enabled preference remains enabled", function()
        withRuntime(function(state)
            equal(state.toggle.get(), true)
        end, { saved = { hideMarkers = true } })
    end)

    test("shading starts off and registers beside the existing exploration setting", function()
        withRuntime(function(state)
            equal(OpenMapExplorationDB.shadeAreas, false)
            equal(OpenMapExplorationDB.shadeOpacity, 0.16)
            equal(state.ns.adapter.getShadeOpacity(), 0.16)
            equal(state.shadeToggle.id, "shadeAreas")
            equal(state.shadeToggle.label, "Shade unexplored areas")
            equal(state.shadeToggle.tab, "look")
            equal(state.shadeToggle.section, "Unexplored areas")
            state:Build({ square })
            equal(state.ns.adapter.shading, nil, "Disabled shading must not allocate geometry")
        end)
    end)

    test("shading preference is saved independently of marker hiding and border opacity", function()
        withRuntime(function(state)
            local saved = OpenMapExplorationDB
            state:Build({ square })
            state.shadeToggle.set(true)
            equal(OpenMapExplorationDB, saved)
            equal(saved.shadeAreas, true)
            equal(saved.outlineOpacity, 0.4)
            equal(saved.hideMarkers, true)
            local renderer = state.ns.adapter.shading
            equal(type(renderer), "table")
            local record = state.ns.adapter.hover
            equal(renderer.records[record].shown, true)
            state.toggle.set(false)
            equal(saved.shadeAreas, true)
            equal(renderer.records[record].shown, true)
            equal(renderer.records[record].highlighted, false)
            state.shadeToggle.set(false)
            equal(saved.shadeAreas, false)
            equal(renderer.records[record].shown, false)
        end)
    end)

    test("saved shading shows with native dots when marker hiding is off", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            equal(state.tooltip:IsShown(), false)
            local adapter = state.ns.adapter
            local record = adapter.sets[set].records[1]
            equal(adapter.shading.records[record].shown, true)
            equal(adapter.shading.records[record].highlighted, false)
            equal(adapter.shading.records[record].textures[1].color[4], 0.35)
            color(set.lines, 1, 0.82, 0.25, 0.55)
        end, { saved = { shadeAreas = true, hideMarkers = false, shadeOpacity = 0.35 } })
    end)

    test("shading follows hover exit, native visibility and map closure", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            local adapter = state.ns.adapter
            local record = adapter.hover
            local fill = adapter.shading.records[record]
            equal(fill.highlighted, true)
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Tick()
            equal(fill.shown, true)
            equal(fill.highlighted, false)
            state.stitch.SetPinSetOn(set, false)
            state:View()
            equal(fill.shown, false)
            state.stitch.SetPinSetOn(set, true)
            state:View()
            equal(fill.shown, true)
            state:Showing(false)
            equal(fill.shown, false)
            state:Showing("stitched")
            state:View()
            equal(fill.shown, true)
        end, { saved = { shadeAreas = true } })
    end)

    test("shading releases a discovered region before its native pins are reused", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            local adapter = state.ns.adapter
            local record, renderer = adapter.hover, adapter.shading
            state.stitch.ClearPinSet(set)
            equal(renderer.records[record], nil)
            local reused = state:Build({ square }, 9)
            equal(reused, pin)
            equal(renderer.records[adapter.hover].shown, true)
            equal(renderer.records[record], nil)
        end, { saved = { shadeAreas = true } })
    end)

    test("shading failure preserves border and marker functionality", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            state.shadeToggle.set(true)
            equal(state.ns.adapter.shadingFailed, true)
            equal(state.ns.adapter.failed, false)
            equal(pin:GetAlpha(), 0)
            color(set.lines, 1, 0.82, 0.25, 0.9)
            state.toggle.set(false)
            equal(pin:GetAlpha(), 1)
            color(set.lines, 1, 0.82, 0.25, 0.55)
        end, { mutate = function(state) state.stitch.PlaceWorld = nil end })
    end)

    test("shading options follow the native layer independently of marker hiding", function()
        withRuntime(function(state)
            local option = state.mod:Options().openMapExplorationShadeAreas
            equal(option.type, "toggle")
            equal(option.name, "Shade unexplored areas")
            local options = state.mod:Options()
            equal(option.order > options.explore.order, true)
            equal(option.order < options.openMapExplorationHideMarkers.order, true)
            equal(option.get(), false)
            equal(option.disabled(), false)
            state.toggle.set(false)
            equal(option.disabled(), false)
            option.set(nil, true)
            equal(OpenMapExplorationDB.shadeAreas, true)
            state.mod.db.explore = false
            equal(option.disabled(), true)
            option.set(nil, false)
            option.set(nil, true)
            equal(OpenMapExplorationDB.shadeAreas, false)
        end)
    end)

    test("border opacity defaults to 40 percent for existing marker preferences", function()
        withRuntime(function(state)
            equal(OpenMapExplorationDB.outlineOpacity, 0.4)
            equal(state.ns.adapter.getOpacity(), 0.4)
        end, { saved = { hideMarkers = true } })
    end)

    test("saved shading opacity is normalized without changing other preferences", function()
        for _, entry in ipairs({ { "bad", 0.16 }, { 0 / 0, 0.16 }, { math.huge, 0.16 },
            { -math.huge, 0.16 }, { false, 0.16 }, { -1, 0 }, { 2, 1 }, { 0.426, 0.43 }, { 0, 0 } }) do
            withRuntime(function(state)
                equal(state.ns.adapter.getShadeOpacity(), entry[2])
                equal(OpenMapExplorationDB.shadeOpacity, entry[2])
                equal(OpenMapExplorationDB.outlineOpacity, 0.61)
                equal(OpenMapExplorationDB.hideMarkers, false)
                equal(OpenMapExplorationDB.keep, 12)
            end, { saved = { shadeOpacity = entry[1], outlineOpacity = 0.61, hideMarkers = false, keep = 12 } })
        end
    end)

    test("shading opacity changes existing fills live independently of border opacity", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local _, set = state:Build({ square })
            local adapter = state.ns.adapter
            local record = adapter.sets[set].records[1]
            local fill = adapter.shading.records[record]
            local texture, quads = fill.textures[1], fill.quads
            local option = state.mod:Options().openMapExplorationShadeOpacity
            local saved, refreshes = OpenMapExplorationDB, state.menuRefreshes
            local sliderRefreshes = 0
            adapter.refreshShadeOpacitySlider = function() sliderRefreshes = sliderRefreshes + 1 end
            option.set(nil, 0.4)
            equal(OpenMapExplorationDB, saved)
            equal(saved.shadeOpacity, 0.4)
            equal(option.get(), 0.4)
            equal(texture.color[4], 0.4)
            equal(sliderRefreshes, 1)
            equal(state.menuRefreshes, refreshes, "dragging must not rebuild the native menu")
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            state.cursorX, state.cursorY = 0.2, 0.2
            state:Tick()
            equal(texture.color[4], 0.5)
            option.set(nil, 0)
            equal(texture.color[4], 0)
            color(set.lines, 1, 0.82, 0.25, 0.9)
            option.set(nil, 1)
            equal(texture.color[4], 1)
            state.toggle.set(false)
            option.set(nil, 0.36)
            equal(texture.color[4], 0.36)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            equal(fill.textures[1], texture)
            equal(fill.quads, quads)
            equal(saved.outlineOpacity, 0.4)
            state.shadeToggle.set(false)
            equal(fill.shown, false)
            option.set(nil, 0.25)
            equal(fill.shown, false)
            state.shadeToggle.set(true)
            equal(fill.shown, true)
            equal(texture.color[4], 0.25)
        end, { saved = { shadeAreas = true } })
    end)

    test("shading opacity range follows shading and native availability independently of marker hiding", function()
        withRuntime(function(state)
            local options = state.mod:Options()
            local option = options.openMapExplorationShadeOpacity
            equal(option.type, "range")
            equal(option.name, "Area shading opacity")
            equal(option.min, 0)
            equal(option.max, 1)
            equal(option.step, 0.01)
            equal(option.isPercent, true)
            equal(option.order > options.openMapExplorationShadeAreas.order, true)
            equal(option.order < options.openMapExplorationHideMarkers.order, true)
            equal(option.disabled(), true)
            state.shadeToggle.set(true)
            equal(option.disabled(), false)
            state.toggle.set(false)
            equal(option.disabled(), false)
            state.mod.db.explore = false
            equal(option.disabled(), true)
            state.mod.db.explore = true
            equal(option.disabled(), false)
            state.ns.adapter.shadingFailed = true
            equal(option.disabled(), true)
        end)
    end)

    test("saved opacity is retained and applied to idle borders", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local _, set = state:Build({ square })
            equal(OpenMapExplorationDB.outlineOpacity, 0.42)
            color(set.lines, 0.65, 0.65, 0.65, 0.42)
        end, { saved = { outlineOpacity = 0.42 } })
    end)

    test("the raised default preserves an existing saved 25 percent preference", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local _, set = state:Build({ square })
            equal(state.ns.adapter.getOpacity(), 0.25)
            color(set.lines, 0.65, 0.65, 0.65, 0.25)
        end, { saved = { outlineOpacity = 0.25 } })
    end)

    test("invalid opacity values default without erasing other saved preferences", function()
        for _, value in ipairs({ "bad", 0 / 0, math.huge, -math.huge, true }) do
            withRuntime(function(state)
                equal(state.ns.adapter.getOpacity(), 0.4)
                equal(OpenMapExplorationDB.hideMarkers, false)
                equal(OpenMapExplorationDB.keep, 12)
            end, { saved = { outlineOpacity = value, hideMarkers = false, keep = 12 } })
        end
    end)

    test("saved opacity is clamped and rounded to the slider's percent steps", function()
        for _, entry in ipairs({ { -1, 0 }, { 2, 1 }, { 0.426, 0.43 }, { 0, 0 }, { 1, 1 } }) do
            withRuntime(function(state)
                equal(state.ns.adapter.getOpacity(), entry[2])
            end, { saved = { outlineOpacity = entry[1] } })
        end
    end)

    test("opacity changes update idle borders immediately and preserve hover highlights", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local _, set = state:Build({ square })
            local option = state.mod:Options().openMapExplorationOutlineOpacity
            local saved, refreshes = OpenMapExplorationDB, state.menuRefreshes
            local sliderRefreshes = 0
            state.ns.adapter.refreshOpacitySlider = function() sliderRefreshes = sliderRefreshes + 1 end
            option.set(nil, 0.61)
            equal(OpenMapExplorationDB, saved)
            equal(saved.outlineOpacity, 0.61)
            equal(option.get(), 0.61)
            color(set.lines, 0.65, 0.65, 0.65, 0.61)
            equal(sliderRefreshes, 1)
            equal(state.menuRefreshes, refreshes, "dragging must not rebuild the native menu")
            state.cursorX, state.cursorY = 0.2, 0.2
            state:Tick()
            option.set(nil, 0)
            color(set.lines, 1, 0.82, 0.25, 0.9)
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Tick()
            color(set.lines, 0.65, 0.65, 0.65, 0)
            option.set(nil, 1)
            color(set.lines, 0.65, 0.65, 0.65, 1)
            state.toggle.set(false)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            option.set(nil, 0.44)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            state.toggle.set(true)
            color(set.lines, 0.65, 0.65, 0.65, 0.44)
        end)
    end)

    test("native opacity range uses percentages and follows exploration availability", function()
        withRuntime(function(state)
            local options = state.mod:Options()
            local option = options.openMapExplorationOutlineOpacity
            equal(option.type, "range")
            equal(option.name, "Area border opacity")
            equal(option.min, 0)
            equal(option.max, 1)
            equal(option.step, 0.01)
            equal(option.isPercent, true)
            equal(option.order > options.openMapExplorationHideMarkers.order, true)
            equal(option.disabled(), false)
            state.toggle.set(false)
            equal(option.disabled(), true)
            state.toggle.set(true)
            state.mod.db.explore = false
            equal(option.disabled(), true)
        end)
    end)

    test("enabled setting removes native dot and its mouse hit region", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            equal(pin:GetAlpha(), 0)
            equal(pin:IsMouseEnabled(), false)
            equal(#set.lines, 4)
            equal(set.lines[1].points, square)
        end)
    end)

    test("unhovered outlines are faint gray without changing their geometry or width", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local _, set = state:Build({ square })
            equal(state.ns.adapter.failed, false)
            equal(state.tooltip:IsShown(), false)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            for _, line in ipairs(set.lines) do
                equal(line.points, square)
                equal(line:GetThickness(), 2)
                equal(line:IsShown(), true)
            end
        end)
    end)

    test("hover highlights every loop of only the selected area in a shared set", function()
        withRuntime(function(state)
            local hole = { 0.3, 0.3, 0.4, 0.3, 0.4, 0.4, 0.3, 0.4, 0.3, 0.3 }
            local right = { 0.7, 0.1, 0.9, 0.1, 0.9, 0.6, 0.7, 0.6, 0.7, 0.1 }
            local _, set = state:Build({ square, hole }, 1)
            local first = {}
            for _, line in ipairs(set.lines) do first[#first + 1] = line end
            state:Build({ right }, 2)
            local second = {}
            for i = #first + 1, #set.lines do second[#second + 1] = set.lines[i] end
            equal(#first, 8)
            equal(#second, 4)
            color(first, 1, 0.82, 0.25, 0.9)
            color(second, 0.65, 0.65, 0.65, 0.4)
            state.cursorX = 0.8
            state:Tick()
            color(first, 0.65, 0.65, 0.65, 0.4)
            color(second, 1, 0.82, 0.25, 0.9)
            equal(state.tooltip.lines[1], "Area 2")
            state.cursorX, state.cursorY = 0.35, 0.35
            state:Tick()
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("outline toggling restores the captured native color and opacity exactly", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            color(set.lines, 0.2, 0.4, 0.6, 0.9)
            for i = 1, 3 do
                state.toggle.set(false)
                color(set.lines, 0.2, 0.4, 0.6, 0.37)
                state.toggle.set(true)
                state:Tick()
                color(set.lines, 0.2, 0.4, 0.6, 0.9)
            end
        end, { outlineColor = { 0.2, 0.4, 0.6, 0.37 } })
    end)

    test("pooled outlines restore native styling before release and highlight their new area", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            color(set.lines, 1, 0.82, 0.25, 0.9)
            state.stitch.ClearPinSet(set)
            equal(#set.linePool, 4)
            color(set.linePool, 1, 0.82, 0.25, 0.55)
            local recycled = set.linePool[1]
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Build({ square }, 9)
            equal(#set.linePool, 0)
            equal(set.lines[4], recycled)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            state.cursorX, state.cursorY = 0.2, 0.2
            state:Tick()
            color(set.lines, 1, 0.82, 0.25, 0.9)
            equal(state.tooltip.lines[1], "Area 9")
        end)
    end)

    test("changed native line count restores prior outlines and leaves all markers usable", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            state.breakRenderer = true
            local second = state:Build({ square }, 2)
            equal(state.ns.adapter.failed, true)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            equal(second:GetAlpha(), 1)
            equal(second:IsMouseEnabled(), true)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            equal(state.tooltip:IsShown(), false)
        end, { mutate = function(state)
            local native = state.stitch.AddPath
            state.stitch.AddPath = function(set, ...)
                native(set, ...)
                if state.breakRenderer then table.remove(set.lines) end
            end
        end })
    end)

    test("a failing highlight setter rolls back even the lines already recolored", function()
        withRuntime(function(state)
            state.cursorX, state.cursorY = 0.8, 0.8
            local pin, set = state:Build({ square })
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            set.lines[2].SetVertexColor = function() error("renderer setter changed") end
            state.cursorX, state.cursorY = 0.2, 0.2
            state:Tick()
            equal(state.ns.adapter.failed, true)
            color(set.lines, 1, 0.82, 0.25, 0.55)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("disabling restores native dot, mouse and scripts immediately", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            local enter, leave = pin:GetScript("OnEnter"), pin:GetScript("OnLeave")
            state.toggle.set(false)
            equal(pin:IsShown(), true)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            equal(pin:GetScript("OnEnter"), enter)
            equal(pin:GetScript("OnLeave"), leave)
            state:Tick()
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("setting toggles survive with the same SavedVariables table", function()
        withRuntime(function(state)
            local saved = OpenMapExplorationDB
            state.toggle.set(false)
            equal(OpenMapExplorationDB, saved)
            equal(state.toggle.get(), false)
            state.toggle.set(true)
            equal(state.toggle.get(), true)
        end)
    end)

    test("disabled setting keeps native dot behavior from the first build", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square })
            color(set.lines, 1, 0.82, 0.25, 0.55)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            equal(state.tooltip:IsShown(), false)
            pin:GetScript("OnEnter")(pin)
            equal(state.tooltip.lines[1], "Area 1")
        end, { saved = { hideMarkers = false } })
    end)

    test("restoration keeps the native original opacity", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(pin:GetAlpha(), 0)
            state.toggle.set(false)
            equal(pin:GetAlpha(), 0.65)
        end, { alpha = 0.65 })
    end)

    test("entries without outlines retain their native dot beside outlined areas", function()
        withRuntime(function(state)
            local indoor = state:Build({}, 7)
            local outlined = state:Build({ square }, 8)
            equal(indoor:GetAlpha(), 1)
            equal(indoor:IsMouseEnabled(), true)
            equal(outlined:GetAlpha(), 0)
            equal(outlined:IsMouseEnabled(), false)
            equal(state.ns.adapter.failed, false)
        end)
    end)

    test("area hover delegates exact native tooltip and avoids rebuilding it every tick", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(state.tooltip:GetOwner(), state.ns.adapter.tooltipOwner)
            equal(state.tooltip:GetOwner().area, pin.area)
            equal(state.tooltip.lines[1], "Area 1")
            equal(state.tooltip.lines[2], "Explore Zone 1411 1/5")
            local entries = state.nativeEntries
            state:Tick()
            state:Tick()
            equal(state.nativeEntries, entries)
        end)
    end)

    test("native refresh and view callbacks preserve an unchanged visible tooltip", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            local owner, entries = state.tooltip:GetOwner(), state.nativeEntries
            for i = 1, 3 do
                state.mod.RefreshExplore()
                state:View()
            end
            equal(state.tooltip:GetOwner(), owner)
            equal(state.nativeEntries, entries)
            color(set.lines, 1, 0.82, 0.25, 0.9)
        end)
    end)

    test("outside polygon clears its tooltip", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
        end)
    end)

    test("concave outline excludes its rectangular cutout", function()
        withRuntime(function(state)
            state:Build({ concave })
            equal(state.tooltip:IsShown(), true)
            state.cursorX, state.cursorY = 0.5, 0.5
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            state.cursorX, state.cursorY = 0.2, 0.6
            state:Tick()
            equal(state.tooltip:IsShown(), true)
        end)
    end)

    test("multiple loops keep enclosed holes empty", function()
        withRuntime(function(state)
            local hole = { 0.3, 0.3, 0.4, 0.3, 0.4, 0.4, 0.3, 0.4, 0.3, 0.3 }
            state:Build({ square, hole })
            state.cursorX, state.cursorY = 0.35, 0.35
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            state.cursorX, state.cursorY = 0.5, 0.5
            state:Tick()
            equal(state.tooltip:IsShown(), true)
        end)
    end)

    test("polygon edges and vertices are included while neighboring points outside are excluded", function()
        withRuntime(function(_, ns)
            equal(ns.Adapter.Contains({ square }, 0.1, 0.1), true)
            equal(ns.Adapter.Contains({ square }, 0.1, 0.3), true)
            equal(ns.Adapter.Contains({ square }, 0.6, 0.3), true)
            equal(ns.Adapter.Contains({ square }, 0.100001, 0.3), true)
            equal(ns.Adapter.Contains({ square }, 0.099999, 0.3), false)
        end)
    end)

    test("disconnected loops do not fill their gap", function()
        withRuntime(function(state)
            local other = { 0.7, 0.7, 0.9, 0.7, 0.9, 0.9, 0.7, 0.9, 0.7, 0.7 }
            state:Build({ square, other })
            state.cursorX, state.cursorY = 0.65, 0.65
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Tick()
            equal(state.tooltip:IsShown(), true)
        end)
    end)

    test("adjacent zones update the native tooltip", function()
        withRuntime(function(state)
            local first = state:Build({ square })
            local right = { 0.6, 0.1, 0.9, 0.1, 0.9, 0.6, 0.6, 0.6, 0.6, 0.1 }
            local second = state:Build({ right }, 2, 1412)
            equal(state.tooltip:GetOwner().area, first.area)
            state.cursorX = 0.8
            state:Tick()
            equal(state.tooltip:GetOwner().area, second.area)
            equal(state.tooltip.lines[1], "Area 2")
        end)
    end)

    test("overlapping regions hold their current tooltip while inside it", function()
        withRuntime(function(state)
            local first = state:Build({ square })
            state:Build({ square }, 2, 1412)
            state:Tick()
            local selected = state.tooltip:GetOwner()
            equal(selected ~= nil, true)
            local entries = state.nativeEntries
            state:Tick()
            state:Tick()
            equal(state.tooltip:GetOwner(), selected)
            equal(state.nativeEntries, entries)
        end)
    end)

    test("native counts and unrelated player markers remain unchanged", function()
        withRuntime(function(state)
            local count = state:Build({}, 1, 1411, "exploreCount")
            local friend, set = state:Build({ square }, 2, 1411, "friends")
            equal(count:IsShown(), true)
            equal(count:IsMouseEnabled(), true)
            equal(friend:IsShown(), true)
            equal(friend:IsMouseEnabled(), true)
            color(set.lines, 1, 0.82, 0.25, 0.55)
        end)
    end)

    test("native exploration visibility turns off area hover", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            state.stitch.SetPinSetOn(set, false)
            state:View()
            equal(state.tooltip:IsShown(), false)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
        end)
    end)

    test("hidden native frame at low zoom prevents hover independently of set on flag", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            set.shownNow = false
            set.frame:Hide()
            state:View()
            equal(state.tooltip:IsShown(), false)
            equal(set.on, true)
        end)
    end)

    test("off-map or nonfinite cursor removes area tooltip", function()
        withRuntime(function(state)
            state:Build({ square })
            state.cursorX = 0 / 0
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            state.cursorX = 0.2
            state:Tick()
            equal(state.tooltip:IsShown(), true)
            state.map.ScrollContainer.over = false
            state:Tick()
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("native Show places to explore off removes transferred tooltip", function()
        withRuntime(function(state)
            state:Build({ square })
            state.mod.db.explore = false
            state.mod.RefreshExplore()
            state:Tick()
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("map closure cleans tooltip and reopening can show it again", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            for i = 1, 3 do
                state:Showing(false)
                equal(state.tooltip:IsShown(), false)
                color(set.lines, 1, 0.82, 0.25, 0.55)
                state:Showing("stitched")
                state:View()
                equal(state.tooltip:IsShown(), true)
                color(set.lines, 1, 0.82, 0.25, 0.9)
            end
        end)
    end)

    test("native pool clear cleans tooltip and reused pin has fresh area information", function()
        withRuntime(function(state)
            local pin, set = state:Build({ square }, 1)
            state.stitch.ClearPinSet(set)
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            state.progress = "2/5"
            local reused = state:Build({ square }, 9)
            equal(reused, pin)
            equal(state.tooltip.lines[1], "Area 9")
            equal(state.tooltip.lines[2], "Explore Zone 1411 2/5")
        end)
    end)

    test("discovered region never leaves stale hover information", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            state.stitch.ClearPinSet(set)
            state.mod.RefreshExplore()
            state:View()
            equal(state.tooltip:IsShown(), false)
        end)
    end)

    test("another tooltip owner takes priority and is never hidden", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            local other = state.map.canvas
            state.tooltip:SetOwner(other)
            state.tooltip:AddLine("Quest marker")
            state.tooltip:Show()
            state:Tick()
            equal(state.tooltip:GetOwner(), other)
            equal(state.tooltip.lines[1], "Quest marker")
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
            state.toggle.set(false)
            equal(state.tooltip:IsShown(), true)
        end)
    end)

    test("interactive focus yields even before another element opens a tooltip", function()
        withRuntime(function(state)
            local _, set = state:Build({ square })
            state.focus = { GetParent = function() return state.map.canvas end }
            state:Tick()
            equal(state.tooltip:IsShown(), false)
            color(set.lines, 0.65, 0.65, 0.65, 0.4)
        end)
    end)

    for _, action in ipairs({ "mouseDown", "painting", "sketching", "pinMode" }) do
        test("area tooltip yields during " .. action, function()
            withRuntime(function(state)
                local _, set = state:Build({ square })
                state[action] = true
                state:Tick()
                equal(state.tooltip:IsShown(), false)
                color(set.lines, 0.65, 0.65, 0.65, 0.4)
            end)
        end)
    end

    test("missing dependency leaves native functions intact", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(pin:IsShown(), true)
            equal(pin:IsMouseEnabled(), true)
            equal(state.tooltip:IsShown(), false)
        end, { missing = true })
    end)

    test("four-part OpenMap hotfix preserves area hover, shading and saved preferences", function()
        withRuntime(function(state)
            local adapter = state.ns.adapter
            equal(adapter.installed, true)
            equal(state.ns.compatibilityReason, nil)
            local pin, set = state:Build({ square })
            equal(pin:GetAlpha(), 0)
            equal(pin:IsMouseEnabled(), false)
            equal(state.tooltip:IsShown(), true)
            color(set.lines, 1, 0.82, 0.25, 0.9)
            local fill = adapter.shading.records[adapter.hover]
            equal(fill.textures[1].color[4], 0.5)
            state.cursorX, state.cursorY = 0.8, 0.8
            state:Tick()
            color(set.lines, 0.65, 0.65, 0.65, 0.27)
            equal(fill.textures[1].color[4], 0.4)
            equal(OpenMapExplorationDB.outlineOpacity, 0.27)
            equal(OpenMapExplorationDB.shadeOpacity, 0.4)
            state.toggle.set(false)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
            color(set.lines, 1, 0.82, 0.25, 0.55)
        end, { version = "v0.8.19.1", saved = { shadeAreas = true, outlineOpacity = 0.27, shadeOpacity = 0.4 } })
    end)

    test("newer OpenMap releases and additive API versions keep area features enabled", function()
        for _, version in ipairs({ "v0.8.20", "v0.8.100", "v0.9.0", "v1.0.0", "v9.0.0", "0.8.20" }) do
            withRuntime(function(state)
                local adapter = state.ns.adapter
                equal(adapter.installed, true)
                equal(state.ns.compatibilityReason, nil)
                local pin, set = state:Build({ square })
                equal(pin:GetAlpha(), 0)
                equal(pin:IsMouseEnabled(), false)
                equal(state.tooltip:IsShown(), true)
                equal(adapter.shading.records[adapter.hover].textures[1].color[4], 0.2)
                color(set.lines, 1, 0.82, 0.25, 0.9)
                equal(state.mod:Options().openMapExplorationOutlineOpacity.get(), 0.4)
            end, { version = version, saved = { shadeAreas = true },
                mutate = function(state) state.api.version = 8 end })
        end
    end)

    test("release label formats cannot disable compatible OpenMap features", function()
        for _, entry in ipairs({ { "v0.8.19.1.2" }, { "v0.8.19-dev" }, { "vendor build" }, { "" }, {}, { 19 } }) do
            withRuntime(function(state)
                local pin = state:Build({ square })
                equal(state.ns.adapter.installed, true)
                equal(state.ns.compatibilityReason, nil)
                equal(pin:GetAlpha(), 0)
                equal(pin:IsShown(), true)
                equal(pin:IsMouseEnabled(), false)
                equal(state.tooltip:IsShown(), true)
            end, { mutate = function(state) state.upstream.version = entry[1] end })
        end
    end)

    test("unknown public API major refuses private integration", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
        end, { mutate = function(state) state.api.major = 2 end })
    end)

    test("old or invalid public API versions refuse private integration", function()
        for _, entry in ipairs({ {}, { 6 }, { "8" }, { false }, { 0 / 0 }, { math.huge }, { -math.huge } }) do
            withRuntime(function(state)
                local pin = state:Build({ square })
                equal(pin:GetAlpha(), 1)
                equal(pin:IsMouseEnabled(), true)
                equal(state.ns.adapter.installed, nil)
                equal(state.ns.adapter.failed, false)
                equal(type(state.ns.compatibilityReason), "string")
            end, { mutate = function(state) state.api.version = entry[1] end })
        end
    end)

    test("throwing callback installation leaves native builds functional", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(state.ns.adapter.failed, true)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
        end, { mutate = function(state)
            state.api.RegisterCallback = function() error("callback contract changed") end
        end })
    end)

    test("throwing menu registration leaves area features and native options functional", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(state.ns.adapter.failed, false)
            equal(pin:GetAlpha(), 0)
            equal(pin:IsMouseEnabled(), false)
            equal(state.tooltip:IsShown(), true)
            equal(state.ns.compatibilityReason, nil)
            equal(type(state.ns.adapter.menuToggleReason), "string")
            local options = state.mod:Options()
            options.openMapExplorationHideMarkers.set(nil, false)
            equal(pin:GetAlpha(), 1)
            equal(pin:IsMouseEnabled(), true)
        end, { mutate = function(state)
            state.api.RegisterMenuToggle = function() error("menu contract changed") end
        end })
    end)

    test("missing native options leaves public controls and area features functional", function()
        for _, entry in ipairs({ {}, { false }, { "changed" } }) do
            withRuntime(function(state)
                local pin, set = state:Build({ square })
                equal(state.ns.adapter.failed, false)
                equal(state.ns.compatibilityReason, nil)
                equal(type(state.ns.adapter.optionsReason), "string")
                equal(pin:GetAlpha(), 0)
                equal(state.tooltip:IsShown(), true)
                state.shadeToggle.set(true)
                equal(type(state.ns.adapter.shading), "table")
                state.toggle.set(false)
                equal(pin:GetAlpha(), 1)
                color(set.lines, 1, 0.82, 0.25, 0.55)
            end, { mutate = function(state) state.mod.Options = entry[1] end })
        end
    end)

    test("missing optional menu APIs still allows native options and saved map preferences", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(state.ns.adapter.failed, false)
            equal(pin:GetAlpha(), 0)
            equal(type(state.ns.adapter.menuToggleReason), "string")
            local options = state.mod:Options()
            options.openMapExplorationHideMarkers.set(nil, false)
            equal(pin:GetAlpha(), 1)
            options.openMapExplorationHideMarkers.set(nil, true)
            equal(pin:GetAlpha(), 0)
            equal((state.refreshPanels or 0) > 0, true)
        end, { mutate = function(state)
            state.api.RegisterMenuToggle, state.api.RefreshMenuToggles = nil, nil
        end })
    end)

    test("optional settings refresh failures cannot interrupt saved changes or area rendering", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            state.toggle.set(false)
            equal(pin:GetAlpha(), 1)
            equal(OpenMapExplorationDB.hideMarkers, false)
            state.toggle.set(true)
            equal(pin:GetAlpha(), 0)
            state.shadeToggle.set(true)
            equal(OpenMapExplorationDB.shadeAreas, true)
            state.ns.adapter.setOpacity(0.64)
            state.ns.adapter.setShadeOpacity(0.32)
            equal(OpenMapExplorationDB.outlineOpacity, 0.64)
            equal(OpenMapExplorationDB.shadeOpacity, 0.32)
            equal(state.ns.adapter.failed, false)
            equal((state.refreshPanels or 0) > 0, true)
        end, { mutate = function(state)
            state.api.RefreshMenuToggles = function() error("Menu refresh changed") end
            state.upstream.NotifyOptions = function() error("Options notification changed") end
        end })
    end)

    test("missing required contract refuses suppression", function()
        withRuntime(function(state)
            local set = state.stitch.PinSet("explore1411", 3, 2)
            local pin = state.stitch.AddPin(set, 0.2, 0.2, {})
            equal(pin:IsShown(), true)
            equal(pin:IsMouseEnabled(), true)
        end, { mutate = function(state) state.stitch.AddPath = nil end })
    end)

    test("changed metadata in a later build restores all suppressed markers", function()
        withRuntime(function(state)
            local first, set = state:Build({ square }, 1)
            equal(first:GetAlpha(), 0)
            local invalid = state:Build({ square }, "changed")
            equal(first:GetAlpha(), 1)
            equal(first:IsMouseEnabled(), true)
            equal(invalid:GetAlpha(), 1)
            equal(invalid:IsMouseEnabled(), true)
            equal(state.ns.adapter.failed, true)
            equal(state.tooltip:IsShown(), false)
            color(set.lines, 1, 0.82, 0.25, 0.55)
        end)
    end)

    test("malformed native path fails open and subsequent native builds remain functional", function()
        withRuntime(function(state)
            local first = state:Build({ square })
            local second = state:Build({ { 0.1, 0.1, 0.5, 0.5 } }, 2)
            equal(state.ns.adapter.failed, true)
            equal(first:GetAlpha(), 1)
            equal(second:GetAlpha(), 1)
            local third = state:Build({ square }, 3)
            equal(third:IsMouseEnabled(), true)
            equal(third:GetAlpha(), 1)
        end)
    end)

    test("preexisting populated exploration sets fail safely without touching their pins", function()
        withRuntime(function(state)
            local set = state.stitch.GetPinSet("explore1411")
            equal(state.ns.adapter.installed, nil)
            equal(set.pins[1]:GetAlpha(), 1)
            equal(set.pins[1]:IsMouseEnabled(), true)
        end, { mutate = function(state)
            local set = state.stitch.PinSet("explore1411", 3)
            state.stitch.AddPin(set, 0.2, 0.2, {})
        end })
    end)

    test("preexisting empty exploration set is tracked on its first subsequent build", function()
        withRuntime(function(state)
            local pin = state:Build({ square })
            equal(pin:GetAlpha(), 0)
            equal(pin:IsMouseEnabled(), false)
        end, { mutate = function(state) state.stitch.PinSet("explore1411", 3) end })
    end)

    test("repeated addon/login notifications do not duplicate registration", function()
        withRuntime(function(state)
            local count = state.registrationCalls
            state:Event("ADDON_LOADED", "OpenMapExploration")
            state:Event("PLAYER_LOGIN")
            state:Event("ADDON_LOADED", "UnrelatedAddon")
            equal(state.registrationCalls, count)
        end)
    end)

    test("native options include requested description beside exploration", function()
        withRuntime(function(state)
            local opts = state.mod:Options()
            local own
            for key, value in pairs(opts) do
                if value.name == "Hide exploration markers" then own = value end
            end
            equal(type(own), "table")
            equal(own.type, "toggle")
            equal(own.desc, "Hide the yellow exploration markers, fade unexplored area outlines, and highlight an area with exploration information when hovering over it.")
            equal(own.order > opts.explore.order, true)
            equal(own.get(), state.toggle.get())
        end)
    end)
end
