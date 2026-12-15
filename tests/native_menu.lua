-- Optional integration test. Execute the inspected native Panel.lua Fill routine
-- from an external OpenMap installation; no upstream source is redistributed.
return function(test, equal)
    local source = os.getenv("OPENMAP_SOURCE")
    if not source or source == "" then
        print("SKIP native Panel.lua layout smoke test (set OPENMAP_SOURCE)")
        return
    end
    local file = assert(io.open(source .. "/Map/Panel.lua", "rb"))
    local text = file:read("*a"):gsub("\r\n", "\n")
    file:close()
    local first = assert(text:find("Fill = function()", 1, true), "Native Fill contract missing")
    local last = assert(text:find("\nend\n\n-- the menu stays", first, true), "Native Fill boundary missing")
    local fillSource = text:sub(first, last + 3)
    local sourceVersion = assert(loadfile("tests/native_version.lua"))()(source)

    local function fixture(options)
        options = options or {}
        local env = setmetatable({}, { __index = _G })
        env._G = env
        env.shade = false
        local noop = function() end
        local function frame(kind, parent, region)
            local f = { kind = kind or "Frame", parent = parent, children = {}, shown = true,
                width = 200, height = 22, scripts = {}, points = {}, value = 0, minimum = 0, maximum = 1 }
            if parent and not region then parent.children[#parent.children + 1] = f end
            function f:GetObjectType() return self.kind end
            function f:GetParent() return self.parent end
            function f:GetChildren() return unpack(self.children) end
            function f:SetPoint(point, relative, relativePoint, x, y)
                if type(relative) == "number" then
                    x, y, relative, relativePoint = relative, relativePoint, self.parent, point
                elseif relative == nil then
                    relative, relativePoint, x, y = self.parent, point, 0, 0
                end
                self.points[1] = { point, relative, relativePoint, x or 0, y or 0 }
            end
            function f:GetPoint(index) return unpack(self.points[index or 1] or {}) end
            function f:GetNumPoints() return #self.points end
            function f:ClearAllPoints() self.points = {} end
            function f:Show() self.shown = true end
            function f:Hide() self.shown = false end
            function f:SetShown(value) self.shown = value and true or false end
            function f:IsShown() return self.shown end
            function f:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
            function f:SetWidth(value) self.width = value end
            function f:SetHeight(value) self.height = value end
            function f:SetSize(width, height) self.width, self.height = width, height end
            function f:GetWidth() return self.width end
            function f:GetHeight() return self.height end
            function f:GetEffectiveScale() return 1 end
            function f:SetText(value) self.text = value end
            function f:GetText() return self.text end
            function f:GetStringWidth() return #(self.text or "") * 6 end
            function f:GetStringHeight()
                if not self.text or self.text == "" then return 0 end
                local advance = self.font == "GameFontHighlight" and 7 or 6
                return math.max(1, math.ceil(#self.text * advance / math.max(1, self.width))) * 12
            end
            function f:SetScript(key, callback) self.scripts[key] = callback end
            function f:GetScript(key) return self.scripts[key] end
            function f:HookScript(key, callback)
                local old = self.scripts[key]
                self.scripts[key] = function(...) if old then old(...) end callback(...) end
            end
            function f:SetChecked(value) self.checked = value end
            function f:GetChecked() return self.checked end
            function f:Click() if self.scripts.OnClick then self.scripts.OnClick(self) end end
            function f:CreateTexture() return frame("Texture", self, true) end
            function f:CreateFontString(_, _, font)
                local text = frame("FontString", self, true) text.font = font return text
            end
            function f:SetTexture(value) self.texture = value end
            function f:SetTexCoord(...) self.texCoord = { ... } end
            function f:SetScrollChild(child) self.scrollChild = child end
            function f:GetScrollChild() return self.scrollChild end
            function f:SetVerticalScroll(value) self.scrollValue = value end
            function f:GetVerticalScroll() return self.scrollValue or 0 end
            function f:SetMinMaxValues(minimum, maximum) self.minimum, self.maximum = minimum, maximum end
            function f:GetMinMaxValues() return self.minimum, self.maximum end
            function f:SetValue(value)
                self.value = value
                if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
            end
            function f:GetValue() return self.value end
            function f:SetEnabled(value) self.enabled = value end
            function f:SetValueStep(value) self.step = value end
            for _, key in ipairs({ "SetTextColor", "SetWordWrap", "SetJustifyH", "SetHighlightTexture",
                "SetFrameLevel", "SetAlpha", "SetAllPoints", "LockHighlight", "UnlockHighlight",
                "SetOrientation", "SetBackdrop", "SetThumbTexture" }) do f[key] = noop end
            return f
        end
        env.MinimalSliderWithSteppersMixin = { Label = { Right = "right" }, Event = { OnValueChanged = "valueChanged" } }
        env.CreateFrame = function(kind, _, parent, template)
            local f = frame(kind, parent)
            f.template = template
            if template == "MinimalSliderWithSteppersTemplate" then
                f.Slider = frame("Slider", f)
                function f:Init(value, minimum, maximum, steps, formatters)
                    self.steps, self.formatters = steps, formatters
                    self.Slider:SetMinMaxValues(minimum, maximum)
                    self.Slider:SetValueStep((maximum - minimum) / steps)
                    self:SetValue(value)
                end
                function f:RegisterCallback(event, callback, owner)
                    self.callback, self.callbackOwner = callback, owner
                end
                function f:SetValue(value)
                    self.value, self.Slider.value = value, value
                    self.rightLabel = self.formatters.right(value)
                    if self.callback then self.callback(self.callbackOwner, value) end
                end
                function f:SetEnabled(value) self.enabled, self.Slider.enabled = value, value end
                function f:Step(direction) self:SetValue(self.value + direction / self.steps) end
                f.Slider.SetValue = function(_, value) f:SetValue(value) end
            end
            return f
        end
        env.hooksecurefunc = function(object, key, callback)
            local original = assert(object[key], "Missing hook method " .. key)
            object[key] = function(...)
                local result = original(...)
                callback(...)
                return result
            end
        end
        env.UIParent = frame()
        env.UIParent.height = 1080
        env.menu = frame("Frame", env.UIParent)
        env.OpenMapMenu = env.menu
        env.bodyScroll = frame("ScrollFrame", env.menu)
        env.scrollBody = frame("Frame", env.bodyScroll)
        env.bodyScroll:SetScrollChild(env.scrollBody)
        env.checks = frame("Frame", env.scrollBody)
        env.checks.top = 180
        env.menu.sliders = frame("Frame", env.scrollBody)
        env.menu.sliders:SetPoint("TOPLEFT", env.checks, "BOTTOMLEFT", 0, -10)
        env.menu.sliders.height = 100
        env.bodyBar = frame("Slider", env.menu)
        env.bodyBar:SetPoint("TOPLEFT", env.bodyScroll, "TOPRIGHT", 4, -2)
        env.bodyBar:SetScript("OnValueChanged", function(_, value) env.bodyScroll:SetVerticalScroll(value) end)
        env.sc = env.bodyScroll
        env.mod = { db = { menuTab = "look", menuHeight = options.height, explore = true } }
        env.mod.SetupPanel = noop
        env.COL, env.ROW_H, env.NOTE_H, env.PAD, env.PAD_ABOVE = options.column or 316, 22, 12, 16, 56
        env.HEAD = { 1, 0.8, 0.5 }
        env.RefreshTiles, env.RefreshFavorites, env.SetStar = noop, noop, noop
        env.PadView = function() return false end
        env.Rule = function(parent) return frame("Texture", parent, true) end
        env.CheckBox = function(parent) return frame("CheckButton", parent) end
        env.IconBorder = function(parent) return frame("Texture", parent, true) end
        env.MakeStar = function(parent) return frame("Button", parent) end
        env.Icon = function() return {} end
        env.SetIcon = function() return true end
        env.S = { Look = noop }
        env.zoomRow, env.miniRow, env.opacityRow = { Fill = noop }, { Fill = noop }, { Fill = noop }
        local function row(label, id, note)
            return { label, function() return true end, noop, id = id, note = note }
        end
        local rows = {
            { "Unexplored areas", tab = "look" },
            row("Darken unexplored areas", "unexplored.dim"),
            row("Hide unexplored areas", "unexplored.hide"),
            row("Only for this character", "unexploredOwn"),
            row("Show places to explore", "explore"),
            { "Up close", tab = "look" },
            row("Terrain view", "terrain"), row("Minimap detail", "detail"),
            row("Minimap detail in major cities", "cities"), row("Caves underground", "caves"),
            { "Tools", tab = "look" },
            row("An ordinary native option", "other"),
            { "Unexplored areas", tab = "look" },
            row("Hide exploration markers", "ext.OpenMapExploration.hideMarkers", options.note),
            { "Shade unexplored areas", function() return env.shade end,
                function(value) env.shade = value env.shadeCalls = (env.shadeCalls or 0) + 1 end,
                id = "ext.OpenMapExploration.shadeAreas", note = options.shadeNote },
        }
        if options.other then rows[#rows + 1] = row("Another addon option", "ext.OtherAddon.test") end
        local otherTab = { { "On the map", tab = "show" }, row("Native map option", "native.show") }
        env.Rows = function() return env.mod.db.menuTab == "look" and rows or otherTab end
        env.TabRows = function(value) return value end
        local chunk = assert(loadstring(fillSource, "@external-native-Panel-Fill"))
        setfenv(chunk, env)
        chunk()
        local ns = {}
        local adapterModule = assert(loadfile("OpenMapAdapter.lua"))
        setfenv(adapterModule, env)
        adapterModule("OpenMapExploration", ns)
        local module = assert(loadfile("OpenMapMenu.lua"))
        setfenv(module, env)
        module("OpenMapExploration", ns)
        local adapter = { installed = true, failed = false, mod = env.mod,
            upstream = { Client = "Forever", version = sourceVersion, L = setmetatable({}, { __index = function(_, key) return key end }) } }
        env.opacity, env.shadeOpacity, env.enabled = 0.4, 0.16, true
        adapter.getEnabled = function() return env.enabled end
        adapter.getShading = function() return env.shade end
        adapter.getOpacity = function() return env.opacity end
        adapter.setOpacity = function(value)
            env.opacity = value
            if adapter.refreshOpacitySlider then adapter.refreshOpacitySlider() end
        end
        adapter.getShadeOpacity = function() return env.shadeOpacity end
        adapter.setShadeOpacity = function(value)
            env.shadeOpacity = value
            if adapter.refreshShadeOpacitySlider then adapter.refreshShadeOpacitySlider() end
        end
        ns.Menu.Install(adapter)
        env.adapter = adapter
        function env:Find(id)
            for _, box in ipairs(self.checks.boxes or {}) do if box:IsShown() and box.row.id == id then return box end end
        end
        function env:HeadCount(label)
            local count = 0
            for _, head in ipairs(self.checks.heads or {}) do if head:IsShown() and head:GetText() == label then count = count + 1 end end
            return count
        end
        function env:AssertMerged()
            equal(self.adapter.menuReason, nil, "Menu contract rejected native Fill")
            local native, own = assert(self:Find("explore")), assert(self:Find("ext.OpenMapExploration.hideMarkers"))
            local _, _, _, nx, ny = native:GetPoint(1)
            local _, _, _, ox, oy = own:GetPoint(1)
            equal(ox, nx, "Companion must use native exploration column")
            local shade = assert(self:Find("ext.OpenMapExploration.shadeAreas"))
            local _, _, _, shadeX, shadeY = shade:GetPoint(1)
            equal(shadeX, nx, "Shading shares the exploration column")
            equal(shadeY, ny - native.hit:GetHeight(), "Shading immediately follows native exploration")
            local shadeSlider = self.adapter.shadeOpacitySlider
            equal(shadeSlider:IsShown(), true)
            local _, _, _, shadeSliderX, shadeSliderY = shadeSlider:GetPoint(1)
            equal(shadeSliderX, nx, "Shading opacity shares the exploration column")
            equal(shadeSlider:GetWidth(), self.COL)
            equal(shadeSliderY, shadeY + 1 - shade.hit:GetHeight() - 4,
                "Shading opacity follows the full wrapped shading checkbox")
            equal(oy, shadeY - shade.hit:GetHeight() - shadeSlider:GetHeight() - 4,
                "Marker hiding follows the complete shading opacity row")
            local _, _, _, _, sy = own.star:GetPoint(1)
            equal(sy, oy - 3, "Favorite star follows the moved checkbox")
            local slider = self.adapter.opacitySlider
            equal(slider:IsShown(), true)
            local _, _, _, sx, sy = slider:GetPoint(1)
            equal(sx, nx, "Opacity control uses native slider column alignment")
            equal(slider:GetWidth(), self.COL, "Opacity control uses native slider column width")
            equal(sy, oy + 1 - own.hit:GetHeight() - 4, "Opacity follows full wrapped checkbox height")
            equal(slider:GetHeight() >= 46, true)
            local _, _, _, starX, starY = shade.star:GetPoint(1)
            equal(starX, nx + self.COL - 16)
            equal(starY, shadeY - 3, "Shading favorite follows its checkbox")
            local body = self.checks:GetHeight() + 10 + self.menu.sliders:GetHeight()
            local viewport = self.bodyScroll:GetHeight()
            equal(self.scrollBody:GetHeight(), math.max(body, viewport), "Native scroll content covers reflowed rows")
            local _, maximum = self.bodyBar:GetMinMaxValues()
            equal(maximum, math.max(1, body - viewport), "Scrollbar matches reflowed content")
        end
        return env
    end

    test("native Panel Fill merges companion into its original exploration section", function()
        local env = fixture()
        env.Fill()
        env:AssertMerged()
        equal(env:HeadCount("Unexplored areas"), 1)
        local own = env:Find("ext.OpenMapExploration.hideMarkers")
        local _, _, _, x, y = own:GetPoint(1)
        env.bodyScroll:SetVerticalScroll(0)
        local _, _, _, x2, y2 = own:GetPoint(1)
        equal(x2, x) equal(y2, y)
    end)

    test("native Panel refills preserve merged placement after width and height changes", function()
        local env = fixture()
        for _, column in ipairs({ 316, 164, 516, 200, 316 }) do
            env.COL = column
            env.mod.db.menuHeight = column == 164 and 320 or false
            env.Fill()
            env:AssertMerged()
            equal(env:HeadCount("Unexplored areas"), 1)
        end
    end)

    test("native Panel retains another addon's extension heading and control", function()
        local env = fixture({ other = true })
        env.Fill()
        env:AssertMerged()
        equal(env:HeadCount("Unexplored areas"), 2)
        equal(env:Find("ext.OtherAddon.test"):IsShown(), true)
        env.Fill()
        env:AssertMerged()
    end)

    test("native Panel wraps companion labels and notes with accurate scrolling", function()
        local env = fixture({ column = 164, height = 310, note = "A sufficiently long fictional note wraps over multiple lines." })
        env.Fill()
        env:AssertMerged()
        local own = env:Find("ext.OpenMapExploration.hideMarkers")
        equal(own.hit:GetHeight() > 22, true)
        equal(env.bodyBar:IsShown(), true)
        env.bodyScroll:SetVerticalScroll(30)
        env.Fill()
        env:AssertMerged()
    end)

    test("native Panel tab transitions restore native controls then merge exploration again", function()
        local env = fixture()
        env.Fill()
        env:AssertMerged()
        env.mod.db.menuTab = "show"
        env.Fill()
        equal(env:Find("native.show"):IsShown(), true)
        equal(env:Find("ext.OpenMapExploration.hideMarkers"), nil)
        equal(env:Find("ext.OpenMapExploration.shadeAreas"), nil)
        equal(env.adapter.opacitySlider:IsShown(), false)
        equal(env.adapter.shadeOpacitySlider:IsShown(), false)
        env.mod.db.menuTab = "look"
        env.Fill()
        env:AssertMerged()
        equal(env:HeadCount("Unexplored areas"), 1)
    end)

    test("native Panel's final scroll callback clamps old bottom offsets after reflow", function()
        local env = fixture({ column = 164, height = 310,
            note = "A long fictional companion note produces enough scrollable content for bottom-offset testing." })
        env.Fill()
        local _, oldMaximum = env.bodyBar:GetMinMaxValues()
        env.bodyBar:SetValue(oldMaximum)
        env.bodyScroll:SetVerticalScroll(oldMaximum)
        env.COL = 516
        env.Fill()
        env:AssertMerged()
        local _, maximum = env.bodyBar:GetMinMaxValues()
        local scroll = env.bodyScroll:GetVerticalScroll()
        equal(maximum < oldMaximum, true, "Wider native Fill should shrink overflow")
        equal(scroll <= maximum, true, "Final native SetVerticalScroll must not restore the obsolete offset")
        equal(env.bodyBar:GetValue(), scroll, "Scrollbar thumb and actual scroll offset agree")
    end)

    test("native Panel opacity control keeps value and wrapped layout through resize", function()
        local env = fixture({ column = 164 })
        env.Fill()
        local row = env.adapter.opacitySlider
        local narrowHeight = row:GetHeight()
        equal(narrowHeight > 46, true, "Narrow opacity label wraps above the track")
        equal(row.minimal.rightLabel, "40%")
        row.slider:SetValue(0.48)
        equal(env.opacity, 0.48)
        equal(row.minimal.rightLabel, "48%")
        env.COL = 516
        env.Fill()
        env:AssertMerged()
        equal(row:GetHeight() < narrowHeight, true)
        equal(row.slider:GetValue(), 0.48)
        env.opacity = 0.76
        env.adapter.refreshOpacitySlider()
        equal(row.minimal.rightLabel, "76%")
        env.enabled = false
        env.Fill()
        equal(row.slider.enabled, false)
    end)
    test("native Panel shading checkbox preserves callback and preference across layouts", function()
        local env = fixture({ column = 164, height = 310,
            shadeNote = "Fill the real polygon interior while preserving holes and irregular coastlines." })
        env.Fill()
        env:AssertMerged()
        local shade = env:Find("ext.OpenMapExploration.shadeAreas")
        local setter = shade.row[3]
        equal(shade:GetChecked(), false)
        equal(shade.hit:GetHeight() > 22, true)
        shade:SetChecked(true)
        shade:Click()
        equal(env.shade, true)
        equal(env.shadeCalls, 1)
        env.enabled = false
        env.Fill()
        env:AssertMerged()
        shade = env:Find("ext.OpenMapExploration.shadeAreas")
        equal(shade.row[3], setter)
        equal(shade:GetChecked(), true)
        equal(env:HeadCount("Unexplored areas"), 1)
        env.COL = 516
        env.Fill()
        env:AssertMerged()
    end)
    test("native Panel shading opacity keeps independent value through wrapped layout changes", function()
        local env = fixture({ column = 164, height = 310 })
        env.shade = true
        env.Fill()
        env:AssertMerged()
        local row = env.adapter.shadeOpacitySlider
        local narrowHeight = row:GetHeight()
        equal(narrowHeight > 46, true, "Shading opacity label wraps above the track")
        equal(row.minimal.rightLabel, "16%")
        equal(row.slider.enabled, true)
        row.minimal:Step(1)
        equal(env.shadeOpacity, 0.17)
        equal(env.opacity, 0.4)
        equal(row.minimal.rightLabel, "17%")
        env.enabled = false
        env.COL = 516
        env.Fill()
        env:AssertMerged()
        equal(row.slider.enabled, true, "Shading opacity remains usable with native markers shown")
        equal(row:GetHeight() < narrowHeight, true)
        equal(row.slider:GetValue(), 0.17)
        env.shadeOpacity = 0.65
        env.adapter.refreshShadeOpacitySlider()
        equal(row.minimal.rightLabel, "65%")
        env.shade = false
        env.Fill()
        equal(row.slider.enabled, false)
    end)
end
