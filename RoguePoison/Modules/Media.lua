local _, ns = ...

local BUILTIN_FONTS = { "STANDARD_TEXT_FONT", "UNIT_NAME_FONT", "DAMAGE_TEXT_FONT" }

function ns:SharedMedia()
    return LibStub("LibSharedMedia-3.0", true)
end

function ns:FontChoices()
    local L = self.L
    local values, order = { default = L["FONT_DEFAULT"] }, { "default" }
    for _, key in ipairs(BUILTIN_FONTS) do
        if type(_G[key]) == "string" then
            local id = "kit:" .. key
            values[id] = L["FONT_" .. key]
            order[#order + 1] = id
        end
    end
    local lsm = self:SharedMedia()
    if lsm then
        for _, name in ipairs(lsm:List("font")) do
            local id = "lsm:" .. name
            values[id] = name
            order[#order + 1] = id
        end
    end
    return values, order
end

function ns:FontPath(choice)
    local source, name = (choice or ""):match("^(%a+):(.+)$")
    if source == "kit" and type(_G[name]) == "string" then
        return _G[name]
    elseif source == "lsm" then
        local lsm = self:SharedMedia()
        local path = lsm and lsm:Fetch("font", name, true)
        if path then return path end
    end
    return (NumberFontNormal:GetFont())
end
