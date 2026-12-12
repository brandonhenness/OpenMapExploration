return function(test, equal)
    local function withMenu(callback, options)
        options = options or {}
        local oldMenu, oldHook = _G.OpenMapMenu, _G.hooksecurefunc
        local function frame(parent, kind)
            local f = { parent = parent, children = {}, kind = kind or "Frame", shown = true,
                height = 22, value = 0, minimum = 0, maximum = 1, vertical = 0 }
            if parent then parent.children[#parent.children + 1] = f end
            function f:GetParent() return self.parent end
            function f:GetChildren() return unpack(self.children) end
            function f:GetObjectType() return self.kind end
            function f:SetPoint(...) self.point = { ... } end
            function f:GetPoint() return unpack(self.point or {}) end
            function f:ClearAllPoints() self.point = nil end
            function f:Show() self.shown = true end
            function f:Hide() self.shown = false end
            function f:SetShown(value) self.shown = value end
            function f:IsShown() return self.shown end
            function f:SetHeight(value) self.height = value end
            function f:GetHeight() return self.height end
            function f:GetText() return self.text end
            function f:SetMinMaxValues(low, high) self.minimum, self.maximum = low, high end
            function f:GetMinMaxValues() return self.minimum, self.maximum end
            function f:GetValue() return self.value end
            function f:SetValue(value) self.value = value if self.onValue then self.onValue(value) end end
            function f:GetVerticalScroll() return self.vertical end
            function f:SetVerticalScroll(value) self.vertical = value end
            function f:GetScrollChild() return self.child end
            return f
        end
        _G.hooksecurefunc = function(object, key, hook)
            local original = object[key]
            object[key] = function(...)
                local result = { original(...) }
                hook(...)
                return unpack(result)
            end
        end
        local menu = frame()
        local scroll = frame(menu, "ScrollFrame")
        scroll.height = options.viewport or 200
        local body = frame(scroll)
        scroll.child = body
        local checks = frame(body)
        checks.heads, checks.boxes = {}, {}
        menu.sliders = frame(body)
        menu.sliders:SetPoint("TOPLEFT", checks, "BOTTOMLEFT", 0, -10)
        menu.sliders.height = 150
        local bar = frame(menu, "Slider")
        bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, -2)
        bar.onValue = function(value) scroll:SetVerticalScroll(value) end
        local state = { menu = menu, checks = checks, scroll = scroll, body = body, bar = bar, byID = {} }
        local function head(text, x, y)
            local f = frame(checks)
            f.text, f.rule = text, frame(checks)
            f:SetPoint("TOPLEFT", checks, "TOPLEFT", x + 2, y)
            checks.heads[#checks.heads + 1] = f
            return f
        end
        local function box(id, x, y, height)
            local f = frame(checks)
            f.row, f.hit, f.star = { id = id }, frame(checks), frame(checks)
            f.hit.height = height or 22
            f:SetPoint("TOPLEFT", checks, "TOPLEFT", x, y - 1)
            f.star:SetPoint("TOPLEFT", checks, "TOPLEFT", x + 300, y - 4)
            checks.boxes[#checks.boxes + 1] = f
            state.byID[id] = f
            return f
        end
        local function nativeFill()
            checks.heads, checks.boxes, state.byID = {}, {}, {}
            local label = options.localized and "Unerforschte Gebiete" or "Unexplored areas"
            state.targetHead = head(label, 0, 0)
            box("dim", 0, -22)
            box("explore", 0, -44, options.targetHeight or 22)
            local nextY = -44 - (options.targetHeight or 22) - 10
            head("Up close", 0, nextY)
            box("terrain", 0, nextY - 22)
            state.ownHead = head(label, options.sameColumn and 0 or 350,
                options.sameColumn and nextY - 54 or 0)
            local base = options.sameColumn and nextY - 54 or 0
            box("ext.OpenMapExploration.hideMarkers", options.sameColumn and 0 or 350, base - 22, options.ownHeight or 22)
            if options.otherExtension then box("ext.Other.setting", options.sameColumn and 0 or 350, base - 44) end
            if options.wrongHeader then state.ownHead.text = "Unexpected section" end
            checks:SetHeight(250)
            body:SetHeight(410)
            bar:SetMinMaxValues(0, 210)
            bar:SetValue(options.scroll or 0)
            scroll:SetVerticalScroll(options.scroll or 0)
        end
        local mod = { SetupPanel = function() _G.OpenMapMenu = menu nativeFill() end }
        local adapter = { installed = true, upstream = { version = "v0.8.18",
            L = setmetatable({}, { __index = function(_, key)
                if options.localized and key == "Unexplored areas" then return "Unerforschte Gebiete" end
                return key
            end }) }, mod = mod }
        state.adapter, state.Fill = adapter, nativeFill
        local ns = {}
        assert(loadfile("OpenMapMenu.lua"))("OpenMapExploration", ns)
        _G.OpenMapMenu = nil
        if options.preexisting then mod.SetupPanel() end
        local installed, reason = ns.Menu.Install(adapter)
        equal(installed, true, reason)
        if not options.preexisting then mod.SetupPanel() end
        local ok, message = pcall(callback, state, ns)
        _G.OpenMapMenu, _G.hooksecurefunc = oldMenu, oldHook
        if not ok then error(message, 0) end
    end
    local function xy(object)
        local _, _, _, x, y = object:GetPoint(1)
        return x, y
    end
    test("menu places native companion checkbox directly after exploration", function()
        withMenu(function(s)
            local x, y = xy(s.byID["ext.OpenMapExploration.hideMarkers"])
            equal(x, 0) equal(y, -67)
            equal(s.ownHead:IsShown(), false)
            equal(s.ownHead.rule:IsShown(), false)
            equal(s.targetHead:IsShown(), true)
            equal(select(2, xy(s.byID.terrain)), -121)
        end)
    end)
    test("menu moves the row star while leaving its native row callbacks intact", function()
        withMenu(function(s)
            local own = s.byID["ext.OpenMapExploration.hideMarkers"]
            local x, y = xy(own.star)
            equal(x, 300) equal(y, -70)
            equal(own.row.id, "ext.OpenMapExploration.hideMarkers")
        end)
    end)
    test("menu reflow remains stable after native refill and ordinary scrolling", function()
        withMenu(function(s)
            for _ = 1, 4 do
                s.Fill()
                equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -67)
                s.scroll:SetVerticalScroll(30)
                equal(select(2, xy(s.byID.terrain)), -121)
            end
        end)
    end)
    test("menu preserves another extension row and its shared section heading", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), true)
            local x, y = xy(s.byID["ext.Other.setting"])
            equal(x, 350) equal(y, -23)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -67)
        end, { otherExtension = true })
    end)
    test("menu handles source and target sections in the same native column", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), false)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -67)
            equal(select(2, xy(s.byID.terrain)), -121)
        end, { sameColumn = true })
    end)
    test("menu respects measured wrapped row heights after native resizing", function()
        withMenu(function(s)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -89)
            equal(select(2, xy(s.byID.terrain)), -176)
        end, { targetHeight = 44, ownHeight = 55 })
    end)
    test("menu clamps final native scroll to the reduced overflow", function()
        withMenu(function(s)
            equal(s.scroll:GetVerticalScroll(), s.bar.maximum)
            equal(s.bar:GetValue(), s.bar.maximum)
        end, { scroll = 210, viewport = 200 })
    end)
    test("menu accepts an already constructed native panel", function()
        withMenu(function(s) equal(s.ownHead:IsShown(), false) end, { preexisting = true })
    end)
    test("menu uses the localized native section name", function()
        withMenu(function(s) equal(s.ownHead:IsShown(), false) end, { localized = true })
    end)
    test("menu rejects an unknown heading before moving any row", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), true)
            equal(select(1, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), 350)
            equal(type(s.adapter.menuReason), "string")
        end, { wrongHeader = true })
    end)
    test("menu installation is idempotent", function()
        withMenu(function(s, ns)
            equal(ns.Menu.Install(s.adapter), true)
            s.Fill()
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -67)
        end)
    end)
end
