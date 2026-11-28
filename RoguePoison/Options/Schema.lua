local addonName, ns = ...

local ANCHOR_POINTS = {
    "CENTER", "LEFT", "RIGHT", "TOP", "BOTTOM",
    "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT",
}

local function Profile()
    return ns.db.profile
end

local function Toggle(label, key)
    return {
        type = "toggle", label = label,
        get = function() return Profile()[key] end,
        set = function(v) Profile()[key] = v end,
    }
end

local function Slider(label, key, min, max, step)
    return {
        type = "slider", label = label, min = min, max = max, step = step or 1,
        get = function() return Profile()[key] end,
        set = function(v) Profile()[key] = v end,
    }
end

local function AnchorChoices()
    local values = {}
    for _, p in ipairs(ANCHOR_POINTS) do values[p] = ns.L["ANCHOR_" .. p] end
    return values, ANCHOR_POINTS
end

local function AnchorSlider(label, key, min, max)
    return {
        type = "slider", label = label, min = min, max = max, step = 1,
        get = function() return Profile().anchor[key] end,
        set = function(v) Profile().anchor[key] = v end,
    }
end

local function AnchorDropdown(label, key)
    return {
        type = "dropdown", label = label, choices = AnchorChoices,
        get = function() return Profile().anchor[key] end,
        set = function(v) Profile().anchor[key] = v end,
    }
end

local function LanguageChoices()
    local values, order = { auto = ns.L["LANG_AUTO"] }, { "auto" }
    for _, lang in ipairs(ns.LANGUAGES) do
        values[lang.code] = lang.name
        order[#order + 1] = lang.code
    end
    return values, order
end

local function AlertModeChoices()
    local L = ns.L
    return { sound = L["ALERT_SOUND"], tts = L["ALERT_TTS"], none = L["ALERT_NONE"] }, { "sound", "tts", "none" }
end

local function ProfileChoices(exceptCurrent)
    local values, order = {}, {}
    local current = ns.db:GetCurrentProfile()
    for _, name in ipairs(ns.db:GetProfiles()) do
        if not (exceptCurrent and name == current) then
            values[name] = name
            order[#order + 1] = name
        end
    end
    table.sort(order)
    return values, order
end

local function NoOtherProfile()
    local _, order = ProfileChoices(true)
    return #order == 0
end

local function GeneralPage()
    return {
        key = "general", title = "TAB_GENERAL",
        sections = {
            { title = "TAB_GENERAL", controls = {
                { type = "dropdown", label = "OPT_LANGUAGE", choices = LanguageChoices, rebuild = true,
                  get = function() return ns.db.global.locale end,
                  set = function(v) ns:SetLanguage(v) end },
                Toggle("OPT_ENABLED", "enabled"),
                Toggle("OPT_LOCKED", "locked"),
                { type = "toggle", label = "OPT_MINIMAP_ICON",
                  get = function() return not ns.db.global.minimap.hide end,
                  set = function(v)
                      ns.db.global.minimap.hide = not v
                      ns:SetupMinimapIcon()
                      local icon = LibStub("LibDBIcon-1.0", true)
                      if icon and icon:IsRegistered(addonName) then
                          icon:Refresh(addonName, ns.db.global.minimap)
                      end
                  end },
            } },
            { title = "SEC_APPEARANCE", controls = {
                Slider("OPT_ICON_SIZE", "iconSize", 16, 80),
                Slider("OPT_ICON_SPACING", "spacing", 0, 30),
                Slider("OPT_FONT_SIZE", "fontSize", 8, 32),
                { type = "dropdown", label = "OPT_FONT", choices = function() return ns:FontChoices() end,
                  get = function() return Profile().font end,
                  set = function(v) Profile().font = v end },
            } },
            { title = "SEC_POSITION", controls = {
                AnchorDropdown("OPT_ANCHOR_POINT", "point"),
                AnchorDropdown("OPT_RELATIVE_POINT", "relativePoint"),
                AnchorSlider("OPT_X_OFFSET", "x", -1200, 1200),
                AnchorSlider("OPT_Y_OFFSET", "y", -800, 800),
            } },
        },
    }
end

local function ChecksPage()
    local function AlertMode() return Profile().alertMode end
    return {
        key = "checks", title = "TAB_CHECKS",
        sections = {
            { title = "SEC_BUFF_CHECK", controls = {
                Slider("OPT_TIME_THRESHOLD", "timeThreshold", 0, 60),
                Slider("OPT_CHARGES_THRESHOLD", "chargesThreshold", 0, 100),
                Toggle("OPT_READY_CHECK", "readyCheck"),
                Toggle("OPT_EXPIRE_SOUND", "expireSound"),
            } },
            { title = "SEC_ALERT", controls = {
                { type = "dropdown", label = "OPT_ALERT_MODE", choices = AlertModeChoices,
                  get = AlertMode,
                  set = function(v) Profile().alertMode = v end },
                { type = "dropdown", label = "OPT_ALERT_SOUND", choices = function() return ns:AlertSoundChoices() end,
                  disabled = function() return AlertMode() ~= "sound" end,
                  get = function() return Profile().alertSound end,
                  set = function(v)
                      Profile().alertSound = v
                      ns:TestAlert()
                  end },
                { type = "dropdown", label = "OPT_TTS_VOICE", choices = function() return ns:TtsVoiceChoices() end,
                  disabled = function()
                      local _, order = ns:TtsVoiceChoices()
                      return AlertMode() ~= "tts" or #order == 0
                  end,
                  get = function()
                      local _, order = ns:TtsVoiceChoices()
                      return Profile().ttsVoice or order[1]
                  end,
                  set = function(v) Profile().ttsVoice = v end },
                { type = "dropdown", label = "OPT_ALERT_CHANNEL", choices = function() return ns:AlertChannelChoices() end,
                  disabled = function() return AlertMode() ~= "sound" end,
                  get = function() return Profile().alertChannel end,
                  set = function(v)
                      Profile().alertChannel = v
                      ns:TestAlert()
                  end },
                { type = "input", label = "OPT_TTS_TEXT", wide = true,
                  disabled = function() return AlertMode() ~= "tts" end,
                  get = function()
                      local text = Profile().alertText
                      return text ~= "" and text or ns.L["TTS_EXPIRED"]
                  end,
                  set = function(v)
                      v = strtrim(v)
                      Profile().alertText = (v == ns.L["TTS_EXPIRED"]) and "" or v
                  end },
                { type = "button", label = "BUTTON_TEST", wide = true,
                  disabled = function() return AlertMode() ~= "tts" end,
                  onClick = function() ns:TestAlert() end },
            } },
            { title = "SEC_STOCK_CHECK", controls = {
                Toggle("OPT_SHOW_WARNINGS", "showWarnings"),
                Toggle("OPT_TRACK_FLASH", "trackFlash"),
                Toggle("OPT_TRACK_BLIND", "trackBlind"),
                Slider("OPT_POISON_THRESHOLD", "poisonThreshold", 0, 100),
                Slider("OPT_FLASH_THRESHOLD", "flashThreshold", 0, 100),
                Slider("OPT_BLIND_THRESHOLD", "blindThreshold", 0, 100),
                Toggle("OPT_FLASH_RESTOCK", "flashRestock"),
                Slider("OPT_FLASH_RESTOCK_TO", "flashRestockTo", 1, 100),
            } },
        },
    }
end

local function PoisonsPage()
    local controls = {}
    for _, poison in ipairs(ns.POISON_TYPES) do
        local key = poison.key
        controls[#controls + 1] = {
            type = "toggle", label = "POISON_" .. key,
            icon = C_Item.GetItemIconByID(poison.ranks[1]),
            get = function() return Profile().poisons[key] end,
            set = function(v) Profile().poisons[key] = v end,
        }
    end
    controls[#controls + 1] = { type = "text", text = "OPT_POISONS_HELP" }
    return {
        key = "poisons", title = "TAB_POISONS",
        sections = { { title = "TAB_POISONS", controls = controls } },
    }
end

local function ProfilesPage()
    return {
        key = "profiles", title = "TAB_PROFILES",
        sections = {
            { title = "TAB_PROFILES", controls = {
                { type = "dropdown", label = "PROFILE_CURRENT", choices = function() return ProfileChoices(false) end, rebuild = true,
                  get = function() return ns.db:GetCurrentProfile() end,
                  set = function(v) ns.db:SetProfile(v) end },
                { type = "input", label = "PROFILE_NEW", rebuild = true,
                  get = function() return "" end,
                  set = function(v)
                      v = strtrim(v)
                      if v ~= "" then ns.db:SetProfile(v) end
                  end },
                { type = "dropdown", label = "PROFILE_COPY", choices = function() return ProfileChoices(true) end, rebuild = true,
                  disabled = NoOtherProfile,
                  get = function() return nil end,
                  set = function(v) ns.db:CopyProfile(v) end },
                { type = "dropdown", label = "PROFILE_DELETE", choices = function() return ProfileChoices(true) end,
                  disabled = NoOtherProfile,
                  get = function() return nil end,
                  set = function(v)
                      ns:Confirm(ns.L["PROFILE_DELETE_CONFIRM"]:format(v), function() ns.db:DeleteProfile(v) end)
                  end },
                { type = "button", label = "PROFILE_RESET",
                  onClick = function()
                      ns:Confirm(ns.L["PROFILE_RESET_CONFIRM"]:format(ns.db:GetCurrentProfile()), function() ns.db:ResetProfile() end)
                  end },
            } },
        },
    }
end

function ns:OptionPages()
    return { GeneralPage(), ChecksPage(), PoisonsPage(), ProfilesPage() }
end

function ns:ApplyOption(control, value)
    control.set(value)
    self:RefreshAll()
    self:RefreshOptionsUI(control.rebuild)
end

function ns:Confirm(text, onAccept)
    StaticPopupDialogs.ROGUEPOISON_CONFIRM = {
        text = "%s",
        button1 = YES,
        button2 = NO,
        OnAccept = function()
            onAccept()
            ns:RefreshAll()
            ns:RefreshOptionsUI(true)
        end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show("ROGUEPOISON_CONFIRM", text)
end
