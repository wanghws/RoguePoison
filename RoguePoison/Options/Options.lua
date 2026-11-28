local _, ns = ...

local Native = ns.NativePanel
local Ellesmere = ns.EllesmerePanel

function ns:OpenOptions(page)
    if InCombatLockdown() then
        self._reopenOptions = self._reopenOptions or { page = page }
        return
    end
    if Ellesmere:IsActive() and Ellesmere:Open(page) then return end
    Native:Open(page)
end

function ns:RefreshOptionsUI(rebuild)
    Native:Refresh()
    if Ellesmere:IsActive() then Ellesmere:Refresh(rebuild) end
end

function ns:RelocalizeOptions()
    Native:Relocalize()
    if Ellesmere:IsActive() then Ellesmere:Refresh(true) end
end

Native.onHide = function()
    ns.db.profile.locked = true
    ns:RefreshAll()
end

local function HideForCombat()
    if not Native:IsShown() then return end
    ns._reopenOptions = { page = Native:Current(), locked = ns.db.profile.locked }
    Native:Close()
end

local function RestoreAfterCombat()
    local state = ns._reopenOptions
    if not state then return end
    ns._reopenOptions = nil
    ns:OpenOptions(state.page)
    if state.locked ~= nil then ns:SetLocked(state.locked) end
end

local function RegisterBlizzardCategory()
    local L = ns.L
    local panel = CreateFrame("Frame")
    panel.name = L["ADDON_TITLE"]

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L["ADDON_TITLE"])

    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    button:SetSize(180, 22)
    button:SetText("/rpoison")
    button:SetScript("OnClick", function()
        HideUIPanel(SettingsPanel)
        HideUIPanel(GameMenuFrame)
        ns:OpenOptions()
    end)

    local category = Settings.RegisterCanvasLayoutCategory(panel, L["ADDON_TITLE"])
    Settings.RegisterAddOnCategory(category)
end

local options = {}
ns:RegisterModule("options", options)

function options:OnPlayerLogin()
    RegisterBlizzardCategory()
    Ellesmere:Register()
    local events = CreateFrame("Frame")
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            HideForCombat()
        else
            RestoreAfterCombat()
        end
    end)
end
