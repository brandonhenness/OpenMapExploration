-- Fill native exploration polygons without receiving any mouse input. All loops
-- share an even/odd sweep, so islands and holes keep the same meaning as hover.
local _, ns = ...
local Shade = {}
ns.Shade = Shade
local EPSILON = 1e-12
local MAX_VERTICES, MAX_QUADS, MAX_SWEEP_WORK = 2048, 8192, 131072
local IDLE = { 0.1, 0.1, 0.1 }
local HOVER = { 1, 0.82, 0.25 }
Shade.DEFAULT_OPACITY = 0.16

local function finite(value)
    return type(value) == "number" and not (issecretvalue and issecretvalue(value))
        and value == value and math.abs(value) < math.huge
end

local function at(edge, y) return edge.x + (y - edge.top) * edge.slope end

function Shade.Decompose(paths)
    assert(type(paths) == "table", "Invalid shading paths")
    local edges, ys, vertices = {}, {}, 0
    for _, path in ipairs(paths) do
        assert(type(path) == "table" and #path >= 8 and #path % 2 == 0, "Invalid shading path")
        assert(path[1] == path[#path - 1] and path[2] == path[#path], "Open shading path")
        for i = 1, #path do assert(finite(path[i]), "Invalid shading coordinate") end
        vertices = vertices + #path / 2 - 1
        assert(vertices <= MAX_VERTICES, "Shading geometry limit exceeded")
        for i = 1, #path - 3, 2 do
            local x0, y0, x1, y1 = path[i], path[i + 1], path[i + 2], path[i + 3]
            ys[#ys + 1] = y0
            if y0 ~= y1 then
                if y0 > y1 then x0, y0, x1, y1 = x1, y1, x0, y0 end
                local slope = (x1 - x0) / (y1 - y0)
                assert(finite(slope), "Invalid shading edge")
                edges[#edges + 1] = { x = x0, top = y0, bottom = y1,
                    slope = slope, id = #edges + 1 }
            end
        end
    end
    table.sort(ys)
    local levels = {}
    for _, y in ipairs(ys) do if y ~= levels[#levels] then levels[#levels + 1] = y end end
    table.sort(edges, function(a, b)
        if a.top ~= b.top then return a.top < b.top end
        return a.id < b.id
    end)
    local active, quads, nextEdge, work = {}, {}, 1, 0
    for level = 1, #levels - 1 do
        local top, bottom = levels[level], levels[level + 1]
        for i = #active, 1, -1 do
            if active[i].bottom <= top then table.remove(active, i) end
        end
        while edges[nextEdge] and edges[nextEdge].top <= top do
            local edge = edges[nextEdge]
            if edge.bottom > top then active[#active + 1] = edge end
            nextEdge = nextEdge + 1
        end
        work = work + #active
        assert(work <= MAX_SWEEP_WORK, "Shading geometry limit exceeded")
        local middle = (top + bottom) / 2
        table.sort(active, function(a, b)
            local ax, bx = at(a, middle), at(b, middle)
            if ax ~= bx then return ax < bx end
            return a.id < b.id
        end)
        assert(#active % 2 == 0, "Unpaired shading edges")
        -- Native outlines are simple. Reject a changed contract which crosses
        -- within a strip rather than drawing a folded quad over the wrong area.
        for i = 2, #active do
            assert(at(active[i - 1], top) <= at(active[i], top) + EPSILON
                and at(active[i - 1], bottom) <= at(active[i], bottom) + EPSILON,
                "Intersecting shading edges")
        end
        for i = 1, #active, 2 do
            local left, right = active[i], active[i + 1]
            local lt, rt, lb, rb = at(left, top), at(right, top), at(left, bottom), at(right, bottom)
            if lt > rt then lt, rt = (lt + rt) / 2, (lt + rt) / 2 end
            if lb > rb then lb, rb = (lb + rb) / 2, (lb + rb) / 2 end
            if (rt - lt) + (rb - lb) > 0 then
                quads[#quads + 1] = { top = top, bottom = bottom,
                    leftTop = lt, rightTop = rt, leftBottom = lb, rightBottom = rb }
                assert(#quads <= MAX_QUADS, "Shading geometry limit exceeded")
            end
        end
    end
    return quads
end

function Shade.New(S)
    assert(type(S) == "table", "Missing shading renderer")
    for _, name in ipairs({ "Root", "Size", "PlaceWorld", "UnplaceWorld", "NewFrame" }) do
        assert(type(S[name]) == "function", "Missing shading contract: " .. name)
    end
    return setmetatable({ S = S, records = {}, pool = {} }, { __index = Shade })
end

function Shade:Frame()
    if self.frame then return self.frame end
    local root = self.S.Root()
    assert(root and finite(self.S.artTop), "Missing shading world layer")
    local frame = self.S.NewFrame("Frame", root)
    assert(frame, "Missing shading texture frame")
    for _, method in ipairs({ "CreateTexture", "Hide", "Show", "SetAllPoints", "SetFrameLevel", "EnableMouse" }) do
        assert(type(frame[method]) == "function", "Missing shading frame contract: " .. method)
    end
    self.frame = frame
    frame:Hide()
    frame:SetAllPoints(root)
    frame:SetFrameLevel(self.S.artTop)
    frame:EnableMouse(false)
    return frame
end

function Shade:Texture()
    local texture = table.remove(self.pool) or self:Frame():CreateTexture(nil, "OVERLAY")
    assert(texture, "Missing shading texture")
    for _, method in ipairs({ "SetColorTexture", "SetVertexColor", "SetVertexOffset", "Hide", "Show", "ClearAllPoints" }) do
        assert(type(texture[method]) == "function", "Missing shading texture contract: " .. method)
    end
    texture:Hide()
    texture:SetColorTexture(1, 1, 1, 1)
    if texture.SetSnapToPixelGrid then texture:SetSnapToPixelGrid(false) end
    if texture.SetTexelSnappingBias then texture:SetTexelSnappingBias(0) end
    return texture
end

function Shade:Place(texture, quad)
    local width, height = self.S.Size()
    assert(finite(width) and finite(height) and width > 0 and height > 0, "Invalid shading world size")
    local left = math.min(quad.leftTop, quad.leftBottom)
    local right = math.max(quad.rightTop, quad.rightBottom)
    self.S.PlaceWorld(texture, left, quad.top, right, quad.bottom)
    -- Vertex offsets are in root's own scaled units, just like PlaceWorld.
    -- WoW orders them upper-left, lower-left, upper-right, lower-right.
    texture:SetVertexOffset(1, (quad.leftTop - left) * width, 0)
    texture:SetVertexOffset(2, (quad.leftBottom - left) * width, 0)
    texture:SetVertexOffset(3, (quad.rightTop - right) * width, 0)
    texture:SetVertexOffset(4, (quad.rightBottom - right) * width, 0)
end

function Shade:Show(record, highlighted, opacity)
    local state = self.records[record]
    if not state then
        state = { quads = Shade.Decompose(record.paths), textures = {}, shown = false }
        self.records[record] = state
        for i = 1, #state.quads do state.textures[i] = self:Texture() end
    end
    highlighted = highlighted and true or false
    if not finite(opacity) then opacity = Shade.DEFAULT_OPACITY end
    local alpha = math.max(0, math.min(1, opacity))
    if highlighted then alpha = math.min(1, alpha * 1.25) end
    if state.shown and state.highlighted == highlighted and state.alpha == alpha then return end
    local color = highlighted and HOVER or IDLE
    for i, texture in ipairs(state.textures) do
        if not state.shown then self:Place(texture, state.quads[i]) end
        texture:SetVertexColor(color[1], color[2], color[3], alpha)
        texture:Show()
    end
    state.shown, state.highlighted, state.alpha = true, highlighted, alpha
    self:Frame():Show()
end

function Shade:Hide(record)
    local state = self.records[record]
    if not state or not state.shown then return end
    for _, texture in ipairs(state.textures) do
        texture:Hide()
        self.S.UnplaceWorld(texture)
        texture:ClearAllPoints()
    end
    state.shown = false
end

function Shade:Drop(record)
    local state = self.records[record]
    if not state then return end
    self:Hide(record)
    for _, texture in ipairs(state.textures) do self.pool[#self.pool + 1] = texture end
    self.records[record] = nil
end

function Shade:Clear()
    if self.frame then pcall(self.frame.Hide, self.frame) end
    -- Clear is also the last resort after a changed drawing contract. One bad
    -- region must not leave any of its siblings visible or world-anchored.
    for record, state in pairs(self.records) do
        for _, texture in ipairs(state.textures) do
            pcall(texture.Hide, texture)
            pcall(self.S.UnplaceWorld, texture)
            pcall(texture.ClearAllPoints, texture)
            self.pool[#self.pool + 1] = texture
        end
        self.records[record] = nil
    end
end
