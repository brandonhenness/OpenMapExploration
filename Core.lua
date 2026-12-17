local ADDON, ns = ...
local LABEL = "Hide exploration markers"
local DESCRIPTION = "Hide the yellow exploration markers, fade unexplored area outlines, and highlight an area with exploration information when hovering over it."
local OPACITY_LABEL = "Area border opacity"
local OPACITY_DESCRIPTION = "Opacity of unexplored area borders when not hovered. Hovered areas remain highlighted."
local SHADE_LABEL = "Shade unexplored areas"
local SHADE_DESCRIPTION = "Add a translucent fill inside unexplored area outlines. Holes and gaps remain clear."
local SHADE_OPACITY_LABEL = "Area shading opacity"
local SHADE_OPACITY_DESCRIPTION = "Opacity of the fill inside unexplored areas. Hovered areas use a slightly stronger gold fill."

local function opacity(value, default)
    if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
        return default
    end
    return math.floor(math.max(0, math.min(1, value)) * 100 + 0.5) / 100
end

function ns.Initialize()
    if ns.initialized then return end
    ns.initialized = true
    if type(OpenMapExplorationDB) ~= "table" then OpenMapExplorationDB = {} end
    if type(OpenMapExplorationDB.hideMarkers) ~= "boolean" then OpenMapExplorationDB.hideMarkers = true end
    if type(OpenMapExplorationDB.shadeAreas) ~= "boolean" then OpenMapExplorationDB.shadeAreas = false end
    OpenMapExplorationDB.outlineOpacity = opacity(OpenMapExplorationDB.outlineOpacity, ns.Adapter.DEFAULT_OPACITY)
    OpenMapExplorationDB.shadeOpacity = opacity(OpenMapExplorationDB.shadeOpacity, ns.Adapter.DEFAULT_SHADE_OPACITY)
    local function get() return OpenMapExplorationDB.hideMarkers end
    local function getOpacity() return OpenMapExplorationDB.outlineOpacity end
    local function getShading() return OpenMapExplorationDB.shadeAreas end
    local function getShadeOpacity() return OpenMapExplorationDB.shadeOpacity end
    local adapter = ns.Adapter.New(OpenMapAPI, OpenMap)
    ns.adapter = adapter
    local initialized, supported, reason = pcall(adapter.Install, adapter, get, getOpacity, getShading, getShadeOpacity)
    if not initialized then
        adapter:Fail(tostring(supported))
        ns.compatibilityReason = tostring(supported)
        return
    end
    if not supported then ns.compatibilityReason = reason return end
    local mod = adapter.mod
    local function notifyOptions()
        if type(OpenMap.NotifyOptions) ~= "function" then return end
        local ok, err = pcall(OpenMap.NotifyOptions)
        if not ok then adapter.optionsReason = tostring(err) end
    end
    local function refreshMenu()
        if type(OpenMapAPI.RefreshMenuToggles) == "function" then
            local ok, err = pcall(OpenMapAPI.RefreshMenuToggles)
            if ok then return end
            adapter.menuToggleReason = tostring(err)
        end
        if type(mod.RefreshPanel) == "function" then
            local ok, err = pcall(mod.RefreshPanel, mod)
            if not ok then adapter.menuToggleReason = tostring(err) end
        end
    end
    local function refreshSlider(name)
        if type(adapter[name]) ~= "function" then return end
        local ok, err = pcall(adapter[name])
        if not ok then adapter.menuReason = tostring(err) end
    end
    local function setOpacity(value)
        value = opacity(value, ns.Adapter.DEFAULT_OPACITY)
        if value == getOpacity() then return end
        OpenMapExplorationDB.outlineOpacity = value
        adapter:Guard(adapter.Sync)
        refreshSlider("refreshOpacitySlider")
        notifyOptions()
    end
    adapter.setOpacity = setOpacity
    local function setShadeOpacity(value)
        value = opacity(value, ns.Adapter.DEFAULT_SHADE_OPACITY)
        if value == getShadeOpacity() then return end
        OpenMapExplorationDB.shadeOpacity = value
        adapter:Guard(adapter.Sync)
        refreshSlider("refreshShadeOpacitySlider")
        notifyOptions()
    end
    adapter.setShadeOpacity = setShadeOpacity
    local function set(value)
        OpenMapExplorationDB.hideMarkers = value and true or false
        adapter:Guard(adapter.Sync)
        refreshMenu()
        notifyOptions()
    end
    local function setShading(value)
        if value and (not adapter.mod.db.explore or adapter.shadingFailed) then return end
        OpenMapExplorationDB.shadeAreas = value and true or false
        adapter:Guard(adapter.Sync)
        refreshMenu()
        notifyOptions()
    end
    local registered, registrationError = pcall(function()
        OpenMapAPI.RegisterMenuToggle(ADDON, {
            id = "hideMarkers", label = LABEL, tab = "look", section = OpenMap.L["Unexplored areas"],
            icon = "Interface\\Icons\\Ability_Hunter_Pathfinding", get = get, set = set,
        })
        OpenMapAPI.RegisterMenuToggle(ADDON, {
            id = "shadeAreas", label = SHADE_LABEL, tab = "look", section = OpenMap.L["Unexplored areas"],
            icon = "Interface\\Icons\\Spell_Shadow_Twilight", get = getShading, set = setShading,
            grey = function() return not getShading() or not adapter.mod.db.explore or adapter.shadingFailed end,
        })
    end)
    if not registered then adapter.menuToggleReason = tostring(registrationError) end
    -- The menu API does not register an AceConfig option or support descriptions.
    -- This exported method is a separately verified internal integration point.
    local options = mod.Options
    if type(options) == "function" then
        mod.Options = function(...)
            local result = options(...)
            if type(result) == "table" and type(result.explore) == "table" then
                result.openMapExplorationHideMarkers = {
                    type = "toggle", name = LABEL, desc = DESCRIPTION, order = 23.58,
                    get = get, set = function(_, value) set(value) end,
                    disabled = result.explore.disabled,
                }
                local nativeDisabled = result.explore.disabled
                result.openMapExplorationShadeAreas = {
                    type = "toggle", name = SHADE_LABEL, desc = SHADE_DESCRIPTION, order = 23.575,
                    get = getShading, set = function(_, value) setShading(value) end,
                    disabled = function(info)
                        local disabled = nativeDisabled
                        if type(disabled) == "function" then disabled = disabled(info) end
                        return disabled or not adapter.mod.db.explore or adapter.shadingFailed or false
                    end,
                }
                result.openMapExplorationShadeOpacity = {
                    type = "range", name = SHADE_OPACITY_LABEL, desc = SHADE_OPACITY_DESCRIPTION, order = 23.577,
                    min = 0, max = 1, step = 0.01, isPercent = true,
                    get = getShadeOpacity, set = function(_, value) setShadeOpacity(value) end,
                    disabled = function(info)
                        local disabled = nativeDisabled
                        if type(disabled) == "function" then disabled = disabled(info) end
                        return disabled or not adapter.mod.db.explore or not getShading() or adapter.shadingFailed or false
                    end,
                }
                result.openMapExplorationOutlineOpacity = {
                    type = "range", name = OPACITY_LABEL, desc = OPACITY_DESCRIPTION, order = 23.59,
                    min = 0, max = 1, step = 0.01, isPercent = true,
                    get = getOpacity, set = function(_, value) setOpacity(value) end,
                    disabled = function(info)
                        local disabled = nativeDisabled
                        if type(disabled) == "function" then disabled = disabled(info) end
                        return disabled or not adapter.mod.db.explore or not get()
                    end,
                }
            end
            return result
        end
    else
        adapter.optionsReason = "Native options are unavailable"
    end
    if ns.Menu then
        local menuOK, installed, menuReason = pcall(ns.Menu.Install, adapter)
        if not menuOK then adapter.menuReason = tostring(installed)
        elseif not installed then adapter.menuReason = menuReason end
    end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    ns.Initialize()
end)
