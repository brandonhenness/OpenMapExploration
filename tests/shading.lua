return function(test, equal)
    local ns = {}
    assert(loadfile("OpenMapShade.lua"))("OpenMapExploration", ns)
    local Shade = ns.Shade
    local square = { 0, 0, 1, 0, 1, 1, 0, 1, 0, 0 }
    local function area(quads)
        local total = 0
        for _, q in ipairs(quads) do
            total = total + (q.rightTop - q.leftTop + q.rightBottom - q.leftBottom) * (q.bottom - q.top) / 2
        end
        return total
    end
    local function near(actual, expected) equal(math.abs(actual - expected) < 1e-10, true) end
    local function contains(quads, x, y)
        local hits = 0
        for _, q in ipairs(quads) do
            if y > q.top and y < q.bottom then
                local t = (y - q.top) / (q.bottom - q.top)
                local left = q.leftTop + (q.leftBottom - q.leftTop) * t
                local right = q.rightTop + (q.rightBottom - q.rightTop) * t
                if x > left and x < right then hits = hits + 1 end
            end
        end
        return hits
    end
    test("shading decomposes a square once with conserved area", function()
        local quads = Shade.Decompose({ square })
        equal(#quads, 1)
        near(area(quads), 1)
        equal(contains(quads, 0.4, 0.6), 1)
        equal(contains(quads, 1.1, 0.6), 0)
    end)
    test("shading follows sloping boundaries without filling their bounding rectangle", function()
        local quads = Shade.Decompose({ { 0, 0, 1, 0, 0.5, 1, 0, 0 } })
        equal(#quads, 1)
        near(area(quads), 0.5)
        equal(contains(quads, 0.5, 0.8), 1)
        equal(contains(quads, 0.1, 0.8), 0)
    end)
    test("shading preserves a concave cutout and has no overlapping strips", function()
        local quads = Shade.Decompose({ { 0, 0, 1, 0, 1, 0.25, 0.25, 0.25, 0.25, 1, 0, 1, 0, 0 } })
        near(area(quads), 0.4375)
        equal(contains(quads, 0.1, 0.7), 1)
        equal(contains(quads, 0.7, 0.1), 1)
        equal(contains(quads, 0.7, 0.7), 0)
    end)
    test("shading keeps holes empty regardless of loop winding", function()
        local hole = { 0.25, 0.25, 0.75, 0.25, 0.75, 0.75, 0.25, 0.75, 0.25, 0.25 }
        local quads = Shade.Decompose({ square, hole })
        near(area(quads), 0.75)
        equal(contains(quads, 0.5, 0.5), 0)
        equal(contains(quads, 0.1, 0.5), 1)
        local reverse = {}
        for i = #hole - 1, 1, -2 do reverse[#reverse + 1], reverse[#reverse + 2] = hole[i], hole[i + 1] end
        near(area(Shade.Decompose({ square, reverse })), 0.75)
    end)
    test("shading supports disconnected islands and an island inside a hole", function()
        local hole = { 0.2, 0.2, 0.8, 0.2, 0.8, 0.8, 0.2, 0.8, 0.2, 0.2 }
        local inner = { 0.4, 0.4, 0.6, 0.4, 0.6, 0.6, 0.4, 0.6, 0.4, 0.4 }
        local other = { 2, 0, 3, 0, 3, 1, 2, 1, 2, 0 }
        local quads = Shade.Decompose({ square, hole, inner, other })
        near(area(quads), 1.68)
        equal(contains(quads, 0.5, 0.5), 1)
        equal(contains(quads, 0.3, 0.5), 0)
        equal(contains(quads, 1.5, 0.5), 0)
        equal(contains(quads, 2.5, 0.5), 1)
    end)
    test("shading ignores repeated vertices and cancels duplicate loops evenly", function()
        local repeated = { 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0 }
        near(area(Shade.Decompose({ repeated })), 1)
        near(area(Shade.Decompose({ square, square })), 0)
    end)
    test("shading rejects nonfinite open and crossing geometry", function()
        for _, paths in ipairs({ { { 0, 0, 1, 0, 1, 1, 0, 2 } },
            { { 0, 0, math.huge, 0, 1, 1, 0, 0 } },
            { { 0, 0, 1, 1, 0, 1, 1, 0, 0, 0 } } }) do
            local ok = pcall(Shade.Decompose, paths)
            equal(ok, false)
        end
    end)

    local function fixture(callback)
        local state = { textures = {}, placed = {}, places = 0, unplaces = 0, root = {}, artTop = 50 }
        local S = { artTop = state.artTop }
        function S.Root() return state.root end
        function S.Size() return 1000, 500 end
        function S.PlaceWorld(texture, left, top, right, bottom)
            state.placed[texture] = { left, top, right, bottom }
            state.places = state.places + 1
        end
        function S.UnplaceWorld(texture) state.placed[texture] = nil state.unplaces = state.unplaces + 1 end
        function S.NewFrame(kind, parent)
            local f = { parent = parent }
            function f:Hide() self.shown = false end
            function f:Show() self.shown = true end
            function f:SetAllPoints(parent) self.allPoints = parent end
            function f:SetFrameLevel(level) self.level = level end
            function f:EnableMouse(value) self.mouse = value end
            function f:CreateTexture(_, layer)
                local texture = { offsets = {}, parent = self, layer = layer, colors = 0 }
                function texture:Hide() self.shown = false end
                function texture:Show() self.shown = true end
                function texture:ClearAllPoints() self.cleared = true end
                function texture:SetColorTexture(...) self.baseColor = { ... } end
                function texture:SetVertexColor(...) self.color = { ... } self.colors = self.colors + 1 end
                function texture:SetVertexOffset(index, x, y) self.offsets[index] = { x, y } end
                state.textures[#state.textures + 1] = texture
                if #state.textures == state.failVertexAt then
                    function texture:SetVertexOffset() error("Changed vertex contract") end
                end
                return texture
            end
            return f
        end
        state.renderer = Shade.New(S)
        state.record = { paths = { square } }
        state.S = S
        callback(state)
    end
    test("shading renderer uses the scaled native art top and an inert frame", function()
        fixture(function(s)
            s.renderer:Show(s.record, false)
            local frame = s.renderer.frame
            equal(frame.parent, s.root)
            equal(frame.level, s.artTop)
            equal(frame.mouse, false)
            equal(frame.shown, true)
            local texture = s.textures[1]
            equal(texture.layer, "OVERLAY")
            equal(texture.color[1], 0.1)
            equal(texture.color[4], 0.16)
            equal(s.placed[texture][3], 1)
        end)
    end)
    test("shading renderer offsets trapezoid vertices in world units", function()
        fixture(function(s)
            s.record.paths = { { 0, 0, 1, 0, 0.5, 1, 0, 0 } }
            s.renderer:Show(s.record)
            local offsets = s.textures[1].offsets
            equal(offsets[1][1], 0)
            equal(offsets[2][1], 500)
            equal(offsets[3][1], 0)
            equal(offsets[4][1], -500)
            for i = 1, 4 do equal(offsets[i][2], 0) end
        end)
    end)
    test("shading hover only changes color and avoids rebuilding or anchoring geometry", function()
        fixture(function(s)
            s.renderer:Show(s.record)
            local texture, quads = s.textures[1], s.renderer.records[s.record].quads
            s.renderer:Show(s.record)
            equal(texture.colors, 1)
            equal(s.places, 1)
            s.renderer:Show(s.record, true)
            equal(texture.color[1], 1)
            equal(texture.color[4], 0.20)
            equal(s.places, 1)
            equal(s.renderer.records[s.record].quads, quads)
            s.renderer:Show(s.record, false)
            equal(texture.color[4], 0.16)
        end)
    end)
    test("shading opacity changes live without rebuilding geometry or anchors", function()
        fixture(function(s)
            s.renderer:Show(s.record, false, 0.25)
            local texture, quads = s.textures[1], s.renderer.records[s.record].quads
            equal(texture.color[4], 0.25)
            s.renderer:Show(s.record, false, 0.6)
            equal(texture.color[4], 0.6)
            equal(texture.colors, 2)
            s.renderer:Show(s.record, false, 0.6)
            equal(texture.colors, 2)
            s.renderer:Show(s.record, true, 0.6)
            equal(texture.color[1], 1)
            near(texture.color[4], 0.75)
            s.renderer:Show(s.record, true, 0.4)
            near(texture.color[4], 0.5)
            equal(s.places, 1)
            equal(#s.textures, 1)
            equal(s.renderer.records[s.record].quads, quads)
        end)
    end)
    test("shading opacity clamps and stays transparent on hover at zero", function()
        fixture(function(s)
            s.renderer:Show(s.record, true, 0)
            equal(s.textures[1].color[4], 0)
            s.renderer:Show(s.record, false, -0.2)
            equal(s.textures[1].color[4], 0)
            s.renderer:Show(s.record, true, 0.9)
            equal(s.textures[1].color[4], 1)
            s.renderer:Show(s.record, false, 2)
            equal(s.textures[1].color[4], 1)
            for _, value in ipairs({ false, "0.4", 0 / 0, math.huge, -math.huge }) do
                s.renderer:Show(s.record, false, value)
                equal(s.textures[1].color[4], Shade.DEFAULT_OPACITY)
            end
        end)
    end)
    test("hiding shading unregisters anchors and retains reusable geometry", function()
        fixture(function(s)
            s.renderer:Show(s.record)
            local texture, quads = s.textures[1], s.renderer.records[s.record].quads
            s.renderer:Hide(s.record)
            equal(texture.shown, false)
            equal(texture.cleared, true)
            equal(s.placed[texture], nil)
            equal(s.unplaces, 1)
            s.renderer:Show(s.record)
            equal(#s.textures, 1)
            equal(s.renderer.records[s.record].quads, quads)
            equal(s.places, 2)
        end)
    end)
    test("dropping a shaded region pools its textures for a fresh native area", function()
        fixture(function(s)
            s.renderer:Show(s.record)
            local texture = s.textures[1]
            s.renderer:Drop(s.record)
            equal(s.renderer.records[s.record], nil)
            equal(#s.renderer.pool, 1)
            local nextRecord = { paths = { { 2, 0, 3, 0, 3, 1, 2, 1, 2, 0 } } }
            s.renderer:Show(nextRecord, true, 0.4)
            equal(#s.textures, 1)
            equal(s.textures[1], texture)
            equal(s.placed[texture][1], 2)
            equal(texture.color[4], 0.5)
        end)
    end)
    test("clearing shading hides every region even after one texture contract changes", function()
        fixture(function(s)
            s.renderer:Show(s.record)
            local second = { paths = { square } }
            s.renderer:Show(second)
            s.textures[1].ClearAllPoints = function() error("Changed texture contract") end
            s.renderer:Clear()
            equal(s.renderer.frame.shown, false)
            equal(next(s.renderer.records), nil)
            equal(next(s.placed), nil)
            equal(#s.renderer.pool, 2)
            equal(s.textures[2].shown, false)
        end)
    end)
    test("partial shading failure can clear already visible and half-anchored siblings", function()
        fixture(function(s)
            s.record.paths = { { 0, 0, 1, 0, 1, 0.25, 0.25, 0.25, 0.25, 1, 0, 1, 0, 0 } }
            s.failVertexAt = 2
            equal(pcall(s.renderer.Show, s.renderer, s.record), false)
            equal(s.textures[1].shown, true, "First quad was drawn before the failure")
            equal(s.placed[s.textures[2]] ~= nil, true, "Second quad was anchored before the failure")
            s.renderer:Clear()
            equal(s.renderer.frame.shown, false)
            equal(next(s.placed), nil)
            equal(next(s.renderer.records), nil)
            equal(#s.renderer.pool, 2)
            for _, texture in ipairs(s.textures) do equal(texture.shown, false) end
        end)
    end)
    test("shading refuses missing private world anchoring contracts", function()
        equal(pcall(Shade.New, {}), false)
    end)
end
