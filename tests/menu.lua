return function(test, equal)
    local function withMenu(callback, options)
        options = options or {}
        local oldMenu, oldHook, oldCreate, oldMixin = _G.OpenMapMenu, _G.hooksecurefunc, _G.CreateFrame, _G.MinimalSliderWithSteppersMixin
        local function frame(parent, kind)
            local f = { parent = parent, children = {}, kind = kind or "Frame", shown = true,
                height = 22, width = 316, value = 0, minimum = 0, maximum = 1, vertical = 0, scripts = {} }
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
            function f:SetWidth(value) self.width = value end
            function f:GetWidth() return self.width end
            function f:SetSize(width, height) self.width, self.height = width, height end
            function f:GetText() return self.text end
            function f:SetText(value) self.text = value end
            function f:GetStringHeight()
                local advance = self.font == "GameFontHighlight" and 7 or 6
                return math.max(1, math.ceil(#(self.text or "") * advance / self.width)) * 12
            end
            function f:CreateFontString(_, _, font)
                local text = frame(self, "FontString") text.font = font return text
            end
            function f:CreateTexture() return frame(self, "Texture") end
            function f:SetTexture(value) self.texture = value end
            function f:SetTexCoord(...) self.texCoord = { ... } end
            function f:SetScript(key, fn) self.scripts[key] = fn end
            function f:SetEnabled(value) self.enabled = value end
            function f:SetAlpha(value) self.alpha = value end
            function f:SetValueStep(value) self.step = value end
            function f:SetOrientation() end
            function f:SetBackdrop() end
            function f:SetThumbTexture() end
            function f:SetWordWrap() end
            function f:SetJustifyH() end
            function f:SetMinMaxValues(low, high) self.minimum, self.maximum = low, high end
            function f:GetMinMaxValues() return self.minimum, self.maximum end
            function f:GetValue() return self.value end
            function f:SetValue(value)
                self.value = value
                if self.onValue then self.onValue(value) end
                if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
            end
            function f:GetVerticalScroll() return self.vertical end
            function f:SetVerticalScroll(value) self.vertical = value end
            function f:GetScrollChild() return self.child end
            return f
        end
        _G.MinimalSliderWithSteppersMixin = options.modern and { Label = { Right = "right" }, Event = { OnValueChanged = "valueChanged" } } or nil
        _G.CreateFrame = function(kind, _, parent, template)
            if template == "MinimalSliderWithSteppersTemplate" and options.unavailableTemplate then error("Template unavailable") end
            local f = frame(parent, kind)
            f.template = template
            if template == "MinimalSliderWithSteppersTemplate" and options.modern then
                f.Slider = frame(f, "Slider")
                function f:Init(value, minimum, maximum, steps, formatters)
                    self.steps, self.formatters = steps, formatters
                    self.Slider:SetMinMaxValues(minimum, maximum)
                    self.Slider:SetValueStep((maximum - minimum) / steps)
                    self:SetValue(value)
                end
                function f:RegisterCallback(event, callback, owner)
                    self.callback, self.callbackOwner, self.callbackEvent = callback, owner, event
                end
                function f:SetValue(value)
                    self.Slider.value, self.value, self.rightLabel = value, value, self.formatters.right(value)
                    if self.callback then self.callback(self.callbackOwner, value) end
                end
                function f:SetEnabled(value) self.enabled, self.Slider.enabled = value, value end
                function f:Step(direction) self:SetValue(self.value + direction / self.steps) end
                f.Slider.SetValue = function(_, value) f:SetValue(value) end
            end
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
        state.shade = false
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
            if id == "ext.OpenMapExploration.shadeAreas" then
                f.row[2] = function() return state.shade end
                f.row[3] = function(value) state.shade = value state.shadeCalls = (state.shadeCalls or 0) + 1 end
                state.nativeShadeSetter = f.row[3]
            end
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
            if not options.omitShade then
                if options.separateShadeSection then state.shadeHead = head(label, options.sameColumn and 0 or 350, base - 54) end
                box("ext.OpenMapExploration.shadeAreas", options.sameColumn and 0 or 350,
                    base - (options.separateShadeSection and 76 or 44), options.shadeHeight or 22)
                if options.wrongShadeHeader then state.shadeHead.text = "Unexpected shading section" end
            end
            if options.otherExtension then box("ext.Other.setting", options.sameColumn and 0 or 350, base - 98) end
            if options.wrongHeader then state.ownHead.text = "Unexpected section" end
            checks:SetHeight(250)
            body:SetHeight(410)
            bar:SetMinMaxValues(0, 210)
            bar:SetValue(options.scroll or 0)
            scroll:SetVerticalScroll(options.scroll or 0)
        end
        local function setupPanel() _G.OpenMapMenu = menu nativeFill() end
        local mod = { db = { explore = true }, SetupPanel = setupPanel }
        local adapter = { installed = not options.uninstalled, failed = options.failed or false,
            upstream = { version = options.version or "v0.8.18",
            L = setmetatable({}, { __index = function(_, key)
                if options.localized and key == "Unexplored areas" then return "Unerforschte Gebiete" end
                return key
            end }) }, mod = mod }
        if options.omitVersion then adapter.upstream.version = nil end
        if options.missingModule then adapter.mod = nil end
        if options.missingSetupPanel then mod.SetupPanel = nil end
        if options.missingHook then _G.hooksecurefunc = nil end
        state.adapter, state.Fill = adapter, nativeFill
        state.opacity, state.shadeOpacity, state.enabled = 0.4, 0.16, true
        adapter.getEnabled = function() return state.enabled end
        adapter.getShading = function() return state.shade end
        adapter.getOpacity = function() return state.opacity end
        adapter.setOpacity = function(value)
            state.opacity = value
            state.setterCalls = (state.setterCalls or 0) + 1
            if adapter.refreshOpacitySlider then adapter.refreshOpacitySlider() end
        end
        adapter.getShadeOpacity = function() return state.shadeOpacity end
        adapter.setShadeOpacity = function(value)
            state.shadeOpacity = value
            state.shadeSetterCalls = (state.shadeSetterCalls or 0) + 1
            if adapter.refreshShadeOpacitySlider then adapter.refreshShadeOpacitySlider() end
        end
        local ns = {}
        assert(loadfile("OpenMapMenu.lua"))("OpenMapExploration", ns)
        _G.OpenMapMenu = nil
        if options.preexisting then (mod.SetupPanel or setupPanel)() end
        local installed, reason = ns.Menu.Install(adapter)
        state.installed, state.installReason = installed, reason
        equal(installed, not options.rejected, reason)
        if not options.preexisting then (mod.SetupPanel or setupPanel)() end
        local ok, message = pcall(callback, state, ns)
        _G.OpenMapMenu, _G.hooksecurefunc, _G.CreateFrame, _G.MinimalSliderWithSteppersMixin = oldMenu, oldHook, oldCreate, oldMixin
        if not ok then error(message, 0) end
    end
    local function xy(object)
        local _, _, _, x, y = object:GetPoint(1)
        return x, y
    end
    test("menu keeps both native opacity sliders regardless of release label format", function()
        local function check(s)
            equal(s.installed, true)
            equal(s.adapter.menuReason, nil)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.shadeAreas"])), -67)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -139)
            equal(s.adapter.opacitySlider.minimal.rightLabel, "40%")
            equal(s.adapter.shadeOpacitySlider.minimal.rightLabel, "16%")
            s.adapter.opacitySlider.minimal:Step(1)
            equal(s.opacity, 0.41)
            equal(s.shadeOpacity, 0.16)
        end
        for _, version in ipairs({ "v0.8.18", "v0.8.19", "v0.8.19.1", "v0.8.19.1.2",
            "v1.0.0", "0.8.20", "v0.8.20-beta.1", "unknown", "" }) do
            withMenu(check, { version = version, modern = true })
        end
        withMenu(check, { omitVersion = true, modern = true })
    end)
    test("menu rejects missing capabilities or unavailable core without installing sliders", function()
        for _, options in ipairs({ { missingModule = true }, { missingSetupPanel = true }, { missingHook = true },
            { uninstalled = true }, { failed = true } }) do
            options.rejected = true
            withMenu(function(s)
                equal(s.installed, false)
                equal(s.installReason, "Native menu layout bridge is unavailable")
                equal(s.adapter.menuInstalled, nil)
                equal(s.adapter.opacitySlider, nil)
                equal(s.adapter.shadeOpacitySlider, nil)
                equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -23)
                equal(s.ownHead:IsShown(), true)
            end, options)
        end
    end)
    test("menu places shading directly after exploration followed by marker hiding", function()
        withMenu(function(s)
            local x, y = xy(s.byID["ext.OpenMapExploration.hideMarkers"])
            equal(x, 0) equal(y, -139)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.shadeAreas"])), -67)
            equal(s.ownHead:IsShown(), false)
            equal(s.ownHead.rule:IsShown(), false)
            equal(s.targetHead:IsShown(), true)
            equal(select(2, xy(s.byID.terrain)), -243)
        end)
    end)
    test("menu moves the row star while leaving its native row callbacks intact", function()
        withMenu(function(s)
            local own = s.byID["ext.OpenMapExploration.hideMarkers"]
            local x, y = xy(own.star)
            equal(x, 300) equal(y, -142)
            equal(own.row.id, "ext.OpenMapExploration.hideMarkers")
        end)
    end)
    test("menu reflow remains stable after native refill and ordinary scrolling", function()
        withMenu(function(s)
            for _ = 1, 4 do
                s.Fill()
                equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -139)
                s.scroll:SetVerticalScroll(30)
                equal(select(2, xy(s.byID.terrain)), -243)
            end
        end)
    end)
    test("menu preserves another extension row and its shared section heading", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), true)
            local x, y = xy(s.byID["ext.Other.setting"])
            equal(x, 350) equal(y, -23)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -139)
        end, { otherExtension = true })
    end)
    test("menu handles source and target sections in the same native column", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), false)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -139)
            equal(select(2, xy(s.byID.terrain)), -243)
        end, { sameColumn = true })
    end)
    test("menu respects measured wrapped row heights after native resizing", function()
        withMenu(function(s)
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -161)
            equal(select(2, xy(s.byID.terrain)), -298)
        end, { targetHeight = 44, ownHeight = 55 })
    end)
    test("menu clamps final native scroll to the reduced overflow", function()
        withMenu(function(s)
            equal(s.scroll:GetVerticalScroll(), s.bar.maximum)
            equal(s.bar:GetValue(), s.bar.maximum)
        end, { scroll = 210, viewport = 250 })
    end)
    test("menu accepts an already constructed native panel", function()
        withMenu(function(s) equal(s.ownHead:IsShown(), false) end, { preexisting = true })
    end)
    test("menu uses the localized native section name", function()
        withMenu(function(s) equal(s.ownHead:IsShown(), false) end, { localized = true })
    end)
    test("menu rejects an unknown heading before moving any row", function()
        withMenu(function(s)
            equal(s.adapter.installed, true)
            equal(s.adapter.failed, false, "Menu fallback must not disable exploration")
            equal(s.ownHead:IsShown(), true)
            equal(select(1, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), 350)
            equal(type(s.adapter.menuReason), "string")
        end, { wrongHeader = true })
    end)
    test("menu installation is idempotent", function()
        withMenu(function(s, ns)
            equal(ns.Menu.Install(s.adapter), true)
            s.Fill()
            equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -139)
        end)
    end)
    test("opacity slider sits below the companion row and updates saved percent live", function()
        withMenu(function(s)
            local row = s.adapter.opacitySlider
            equal(row:IsShown(), true)
            equal(select(1, xy(row)), 0)
            equal(select(2, xy(row)), -164)
            equal(row.value:GetText(), "40%")
            equal(row.slider.step, 0.01)
            equal(row.slider.minimum, 0)
            equal(row.slider.maximum, 1)
            equal(s.setterCalls, nil, "Filling must not invoke the setter")
            row.slider:SetValue(0.423)
            equal(s.opacity, 0.42)
            equal(row.value:GetText(), "42%")
            equal(s.setterCalls, 1)
            row.slider:SetValue(0)
            equal(s.opacity, 0)
            row.slider:SetValue(1)
            equal(s.opacity, 1)
        end)
    end)
    test("opacity slider refreshes external changes and follows exploration switches", function()
        withMenu(function(s)
            local row = s.adapter.opacitySlider
            s.opacity = 0.67
            s.adapter.refreshOpacitySlider()
            equal(row.slider:GetValue(), 0.67)
            equal(row.value:GetText(), "67%")
            equal(s.setterCalls, nil)
            s.enabled = false
            s.Fill()
            equal(row.slider.enabled, false)
            equal(row.alpha, 0.5)
            s.enabled, s.adapter.mod.db.explore = true, false
            s.Fill()
            equal(row.slider.enabled, false)
            s.adapter.mod.db.explore = true
            s.Fill()
            equal(row.slider.enabled, true)
            equal(row.alpha, 1)
            s.adapter.mod.Options = function()
                return { openMapExplorationOutlineOpacity = { disabled = function() return true end } }
            end
            s.adapter.refreshOpacitySlider()
            equal(row.slider.enabled, false, "Honor native options availability")
        end)
    end)
    test("optional native options failures leave both menu sliders usable", function()
        withMenu(function(s)
            s.shade = true
            for _, spec in ipairs({ {}, { factory = false }, { factory = "changed" },
                { factory = function() error("Options unavailable") end },
                { factory = function() return nil end }, { factory = function() return true end },
                { factory = function() return "changed" end },
                { factory = function() return { openMapExplorationOutlineOpacity = false,
                    openMapExplorationShadeOpacity = 12 } end },
                { factory = function()
                    local function disabled() error("Disabled callback changed") end
                    return { openMapExplorationOutlineOpacity = { disabled = disabled },
                        openMapExplorationShadeOpacity = { disabled = disabled } }
                end },
            }) do
                s.adapter.mod.Options = spec.factory
                s.Fill()
                equal(s.adapter.menuReason, nil)
                equal(s.adapter.failed, false)
                equal(s.adapter.opacitySlider.slider.enabled, true)
                equal(s.adapter.shadeOpacitySlider.slider.enabled, true)
                equal(s.adapter.opacitySlider.minimal.rightLabel, "40%")
                equal(s.adapter.shadeOpacitySlider.minimal.rightLabel, "16%")
            end
            s.enabled = false
            s.Fill()
            equal(s.adapter.opacitySlider.slider.enabled, false)
            equal(s.adapter.shadeOpacitySlider.slider.enabled, true)
            s.shade = false
            s.Fill()
            equal(s.adapter.shadeOpacitySlider.slider.enabled, false)
        end, { modern = true })
    end)
    test("opacity slider uses native stepper widget fonts icon and percent beside track", function()
        withMenu(function(s)
            local row = s.adapter.opacitySlider
            equal(row.minimal.template, "MinimalSliderWithSteppersTemplate")
            equal(row.minimal.steps, 100)
            equal(row.minimal.callbackEvent, "valueChanged")
            equal(row.minimal.callbackOwner, row)
            equal(row.minimal.rightLabel, "40%")
            equal(row.value:IsShown(), false)
            equal(row.label.font, "GameFontHighlight")
            equal(row.value.font, "GameFontNormal")
            equal(row.icon.texture, "Interface\\Icons\\Ability_Hunter_Pathfinding")
            equal(row.border.texture, "Interface\\Buttons\\UI-Quickslot2")
            equal(row:GetWidth(), 316)
            equal(row:GetHeight(), 46)
            local point, _, _, x, y = row.minimal:GetPoint(1)
            equal(point, "TOPRIGHT") equal(x, -40) equal(y, -18)
            equal(s.setterCalls, nil)
            row.minimal:Step(1)
            equal(s.opacity, 0.41)
            equal(row.minimal.rightLabel, "41%")
            equal(s.setterCalls, 1)
            row.minimal:Step(-1)
            equal(s.opacity, 0.4)
            equal(s.setterCalls, 2)
            s.opacity = 0.73
            s.adapter.refreshOpacitySlider()
            equal(row.minimal.rightLabel, "73%")
            equal(s.setterCalls, 2, "Native refresh must not invoke setter")
            s.enabled = false
            s.adapter.refreshOpacitySlider()
            equal(row.minimal.enabled, false)
            equal(row.alpha, 1, "Native widget handles its disabled appearance")
        end, { modern = true })
    end)
    test("opacity slider falls back when native stepper template is unavailable", function()
        withMenu(function(s)
            local row = s.adapter.opacitySlider
            equal(row.minimal, nil)
            equal(row.slider.template, "BackdropTemplate")
            equal(row.value:IsShown(), true)
            row.slider:SetValue(0.5)
            equal(s.opacity, 0.5)
            equal(row.value:GetText(), "50%")
        end, { modern = true, unavailableTemplate = true })
    end)
    test("shading opacity uses native steppers and stays independent of border opacity", function()
        withMenu(function(s)
            local row = s.adapter.shadeOpacitySlider
            equal(row:IsShown(), true)
            equal(row.label:GetText(), "Area shading opacity")
            equal(row.icon.texture, "Interface\\Icons\\Spell_Shadow_Twilight")
            equal(row.minimal.template, "MinimalSliderWithSteppersTemplate")
            equal(row.minimal.rightLabel, "16%")
            equal(row.slider.enabled, false, "Shading is off initially")
            equal(s.shadeSetterCalls, nil)
            s.shade = true
            s.Fill()
            equal(row.slider.enabled, true)
            row.minimal:Step(1)
            equal(s.shadeOpacity, 0.17)
            equal(row.minimal.rightLabel, "17%")
            equal(s.opacity, 0.4)
            equal(s.shadeSetterCalls, 1)
            row.slider:SetValue(0)
            equal(s.shadeOpacity, 0)
            row.slider:SetValue(1)
            equal(s.shadeOpacity, 1)
            s.shadeOpacity = 0.29
            s.adapter.refreshShadeOpacitySlider()
            equal(row.minimal.rightLabel, "29%")
            equal(s.shadeSetterCalls, 3, "Refreshing must not call the setter")
        end, { modern = true })
    end)
    test("shading opacity availability follows shading and native exploration independently", function()
        withMenu(function(s)
            local row = s.adapter.shadeOpacitySlider
            s.shade, s.enabled = true, false
            s.Fill()
            equal(row.slider.enabled, true, "Visible native dots do not disable shading opacity")
            equal(s.adapter.opacitySlider.slider.enabled, false)
            s.adapter.mod.db.explore = false
            s.Fill()
            equal(row.slider.enabled, false)
            s.adapter.mod.db.explore = true
            s.adapter.shadingFailed = true
            s.adapter.refreshShadeOpacitySlider()
            equal(row.slider.enabled, false)
            s.adapter.shadingFailed = false
            s.adapter.mod.Options = function()
                return { openMapExplorationShadeOpacity = { disabled = function() return true end } }
            end
            s.adapter.refreshShadeOpacitySlider()
            equal(row.slider.enabled, false, "Native availability is respected")
            s.adapter.mod.Options = nil
            s.adapter.refreshShadeOpacitySlider()
            equal(row.slider.enabled, true)
            s.shade = false
            s.adapter.refreshShadeOpacitySlider()
            equal(row.slider.enabled, false)
            equal(row.alpha, 0.5)
        end)
    end)
    test("shading opacity fallback snaps percent changes without writing border opacity", function()
        withMenu(function(s)
            s.shade = true
            s.Fill()
            local row = s.adapter.shadeOpacitySlider
            equal(row.minimal, nil)
            equal(row.slider.template, "BackdropTemplate")
            equal(row.value:GetText(), "16%")
            row.slider:SetValue(0.417)
            equal(s.shadeOpacity, 0.42)
            equal(row.value:GetText(), "42%")
            equal(s.opacity, 0.4)
            equal(s.shadeSetterCalls, 1)
        end, { modern = true, unavailableTemplate = true })
    end)
    test("menu moves shade checkbox below native exploration with its setter and favorite", function()
        withMenu(function(s)
            local shade, own = s.byID["ext.OpenMapExploration.shadeAreas"], s.byID["ext.OpenMapExploration.hideMarkers"]
            local sx, sy = xy(shade)
            equal(sx, 0)
            equal(sy, select(2, xy(s.byID.explore)) - s.byID.explore.hit:GetHeight())
            equal(select(2, xy(s.adapter.shadeOpacitySlider)), sy + 1 - shade.hit:GetHeight() - 4)
            equal(select(2, xy(own)), sy - shade.hit:GetHeight() - s.adapter.shadeOpacitySlider:GetHeight() - 4)
            equal(select(1, xy(shade.star)), 300)
            equal(select(2, xy(shade.star)), sy - 3)
            equal(shade.row[3], s.nativeShadeSetter)
            equal(shade.row[2](), false)
            shade.row[3](true)
            equal(s.shade, true)
            equal(s.shadeCalls, 1)
            s.enabled = false
            s.Fill()
            equal(s.byID["ext.OpenMapExploration.shadeAreas"].row[2](), true,
                "Shading preference is independent of hidden markers")
        end)
    end)
    test("menu merges both extension sections and preserves wrapped shading height", function()
        withMenu(function(s)
            equal(s.ownHead:IsShown(), false)
            equal(s.shadeHead:IsShown(), false)
            equal(s.shadeHead.rule:IsShown(), false)
            local shade = s.byID["ext.OpenMapExploration.shadeAreas"]
            equal(shade.hit:GetHeight(), 55)
            equal(select(2, xy(s.byID.terrain)), -276)
            for _ = 1, 3 do
                s.Fill()
                equal(select(2, xy(s.byID.terrain)), -276)
            end
        end, { separateShadeSection = true, shadeHeight = 55 })
    end)
    test("unknown shade heading leaves both native checkbox locations intact", function()
        withMenu(function(s)
            equal(type(s.adapter.menuReason), "string")
            equal(s.ownHead:IsShown(), true)
            equal(s.shadeHead:IsShown(), true)
            equal(select(1, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), 350)
            equal(select(1, xy(s.byID["ext.OpenMapExploration.shadeAreas"])), 350)
            equal(s.adapter.opacitySlider:IsShown(), false)
            equal(s.adapter.shadeOpacitySlider:IsShown(), false)
        end, { separateShadeSection = true, wrongShadeHeader = true })
    end)
    test("menu keeps marker hiding beside exploration when shade row is absent", function()
        withMenu(function(s)
            local own, opacity = s.byID["ext.OpenMapExploration.hideMarkers"], s.adapter.opacitySlider
            equal(s.byID["ext.OpenMapExploration.shadeAreas"], nil)
            equal(s.adapter.shadeOpacitySlider:IsShown(), false)
            equal(select(2, xy(own)), -67)
            equal(select(2, xy(opacity)), -92)
            equal(s.ownHead:IsShown(), false)
            for _ = 1, 3 do
                s.Fill()
                equal(select(2, xy(s.byID["ext.OpenMapExploration.hideMarkers"])), -67)
            end
        end, { omitShade = true })
    end)
end
