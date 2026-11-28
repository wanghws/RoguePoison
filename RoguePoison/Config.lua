local _, ns = ...

local defaults = {
    profile = {
        enabled           = true,
        locked            = true,
        iconSize          = 36,
        spacing           = 4,
        fontSize          = 14,
        font              = "default",
        anchor            = { point = "TOP", relativePoint = "TOP", x = 0, y = -120 },
        timeThreshold     = 10,
        chargesThreshold  = 10,
        showWarnings      = true,
        poisonThreshold   = 10,
        trackFlash        = true,
        flashThreshold    = 10,
        trackBlind        = true,
        blindThreshold    = 10,
        readyCheck        = true,
        expireSound       = true,
        alertMode         = "sound",
        alertSound        = "kit:RAID_WARNING",
        alertChannel      = "SFX",
        alertText         = "",
        flashRestock      = true,
        flashRestockTo    = 20,
        buyAmount         = { stacks = 1, items = 1 },
        poisons = {
            instant     = true,
            deadly      = true,
            wound       = true,
            crippling   = true,
            mindnumbing = true,
            sharpening  = true,
            weightstone = true,
            elemental   = true,
            consecrated = true,
        },
    },
    char = {
        seen = {},
        lastPoison = {},
        craftable = {},
    },
    global = {
        minimap = { hide = false },
        locale  = "auto",
    },
}

function ns:InitializeDB()
    self.db = LibStub("AceDB-3.0"):New("RoguePoisonDB", defaults, true)
    local function Changed()
        self:RefreshAll()
        if self.RefreshOptionsUI then self:RefreshOptionsUI(true) end
    end
    self.db.RegisterCallback(self, "OnProfileChanged", Changed)
    self.db.RegisterCallback(self, "OnProfileCopied",  Changed)
    self.db.RegisterCallback(self, "OnProfileReset",   Changed)
end

ns.defaults = defaults
