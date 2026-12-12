local ADDON, ns = ...
local LABEL = "Hide exploration markers"
local DESCRIPTION = "Hide the yellow exploration markers and display exploration information when hovering over an outlined unexplored area instead."

function ns.Initialize()
    if ns.initialized then return end
    ns.initialized = true
    if type(OpenMapExplorationDB) ~= "table" then OpenMapExplorationDB = {} end
    if type(OpenMapExplorationDB.hideMarkers) ~= "boolean" then OpenMapExplorationDB.hideMarkers = true end
    local function get() return OpenMapExplorationDB.hideMarkers end
    local adapter = ns.Adapter.New(OpenMapAPI, OpenMap)
    ns.adapter = adapter
    local initialized, supported, reason = pcall(adapter.Install, adapter, get)
    if not initialized then
        adapter:Fail(tostring(supported))
        ns.compatibilityReason = tostring(supported)
        return
    end
    if not supported then ns.compatibilityReason = reason return end
    local function set(value)
        OpenMapExplorationDB.hideMarkers = value and true or false
        adapter:Guard(adapter.Sync)
        OpenMapAPI.RefreshMenuToggles()
        if OpenMap.NotifyOptions then OpenMap.NotifyOptions() end
    end
    local registered, registrationError = pcall(OpenMapAPI.RegisterMenuToggle, ADDON, {
        id = "hideMarkers", label = LABEL, tab = "look", section = OpenMap.L["Unexplored areas"],
        icon = "Interface\\Icons\\Ability_Hunter_Pathfinding", get = get, set = set,
    })
    if not registered then
        adapter:Fail(tostring(registrationError))
        ns.compatibilityReason = tostring(registrationError)
        return
    end
    -- The menu API does not register an AceConfig option or support descriptions.
    -- This exported method is a separately verified internal integration point.
    local mod, options = adapter.mod, adapter.mod.Options
    mod.Options = function(...)
        local result = options(...)
        if type(result) == "table" and type(result.explore) == "table" then
            result.openMapExplorationHideMarkers = {
                type = "toggle", name = LABEL, desc = DESCRIPTION, order = 23.58,
                get = get, set = function(_, value) set(value) end,
                disabled = result.explore.disabled,
            }
        end
        return result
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
