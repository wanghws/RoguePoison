local addonName, ns = ...

local MODULE_KEY = "Settings"

local Ellesmere = {}
ns.EllesmerePanel = Ellesmere

local pageNames = {}

local function Available()
    return EllesmereUI ~= nil and EllesmereUI.RegisterPlugin ~= nil
end

local function Apply(control, value)
    ns:ApplyOption(control, value)
end

local function HalfConfig(control)
    local L = ns.L
    local cfg = { text = L[control.label], disabled = control.disabled }
    local t = control.type
    if t == "toggle" then
        cfg.type = "toggle"
        cfg.getValue = function() return control.get() and true or false end
        cfg.setValue = function(v) Apply(control, v) end
    elseif t == "slider" then
        cfg.type = "slider"
        cfg.min, cfg.max, cfg.step = control.min, control.max, control.step or 1
        cfg.getValue = control.get
        cfg.setValue = function(v) Apply(control, v) end
    elseif t == "dropdown" then
        local values, order = control.choices()
        local copy = { _noLoc = true }
        for k, v in pairs(values) do copy[k] = v end
        cfg.type = "dropdown"
        cfg.values, cfg.order = copy, order
        cfg.getValue = control.get
        cfg.setValue = function(v) Apply(control, v) end
    elseif t == "input" then
        cfg.type = "input"
        cfg.inputStyle = "popup"
        cfg.inputWidth = control.wide and 260 or 170
        cfg.getValue = control.get
        cfg.setValue = function(v)
            if v ~= control.get() then Apply(control, v) end
        end
    elseif t == "button" then
        cfg.type = "button"
        cfg.onClick = control.onClick
    end
    return cfg
end

local function BuildPage(page, parent, yOffset)
    local L = ns.L
    local W = EllesmereUI.Widgets
    local y = yOffset
    local h
    for _, section in ipairs(page.sections) do
        h = select(2, W:SectionHeader(parent, L[section.title], y))
        y = y - h
        local pending
        local function Flush()
            if pending then
                h = select(2, W:DualRow(parent, y, pending, { type = "spacer" }))
                y = y - h
                pending = nil
            end
        end
        for _, control in ipairs(section.controls) do
            if control.type == "text" then
                Flush()
                if EllesmereUI.BuildNoteRow then y = EllesmereUI.BuildNoteRow(parent, y, L[control.text]) end
            elseif control.wide then
                Flush()
                h = select(2, W:DualRow(parent, y, HalfConfig(control)))
                y = y - h
            elseif pending then
                h = select(2, W:DualRow(parent, y, pending, HalfConfig(control)))
                y = y - h
                pending = nil
            else
                pending = HalfConfig(control)
            end
        end
        Flush()
    end
    return math.abs(y)
end

function Ellesmere:Register()
    if not Available() or EllesmereUI.IsPluginRegistered(addonName) then return Available() end
    local L = ns.L
    local pages = ns:OptionPages()
    local names = {}
    wipe(pageNames)
    for _, page in ipairs(pages) do
        local name = L[page.title]
        names[#names + 1] = name
        pageNames[page.key] = name
    end
    local ok = EllesmereUI.RegisterPlugin(addonName, {
        label = L["ADDON_TITLE"],
        modules = {
            {
                key = MODULE_KEY,
                title = L["ADDON_TITLE"],
                pages = names,
                buildPage = function(pageName, parent, yOffset)
                    for _, page in ipairs(ns:OptionPages()) do
                        if pageNames[page.key] == pageName then
                            return BuildPage(page, parent, yOffset)
                        end
                    end
                    return 0
                end,
                onModuleLeave = function() ns:SetLocked(true) end,
            },
        },
    })
    if ok and EllesmereUI.RegisterOnHide then
        EllesmereUI:RegisterOnHide(function()
            if not ns.db.profile.locked then ns:SetLocked(true) end
        end)
    end
    return ok
end

function Ellesmere:IsActive()
    return Available() and EllesmereUI.IsPluginRegistered(addonName)
end

function Ellesmere:Open(key)
    return EllesmereUI.OpenPlugin(addonName, MODULE_KEY, key and pageNames[key])
end

function Ellesmere:Refresh(rebuild)
    local moduleKey = EllesmereUI.GetPluginModuleKey(addonName, MODULE_KEY)
    if moduleKey and EllesmereUI:GetActiveModule() == moduleKey then
        EllesmereUI:RefreshPage(rebuild)
    end
end
