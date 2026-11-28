local _, ns = ...

local BUILTIN_SOUNDS = {
    "RAID_WARNING",
    "READY_CHECK",
    "ALARM_CLOCK_WARNING_3",
    "UI_RAID_BOSS_WHISPER_WARNING",
    "TELL_MESSAGE",
    "MAP_PING",
}
local LSM_SILENT = "None"
local CHANNELS = { "Master", "SFX", "Music", "Ambience", "Dialog" }

local function SharedMedia()
    return ns:SharedMedia()
end

function ns:AlertChannelChoices()
    local values = {}
    for _, channel in ipairs(CHANNELS) do values[channel] = self.L["CHANNEL_" .. channel] end
    return values, CHANNELS
end

function ns:AlertSoundChoices()
    local L = self.L
    local values, order = {}, {}
    for _, key in ipairs(BUILTIN_SOUNDS) do
        if SOUNDKIT[key] then
            local id = "kit:" .. key
            values[id] = L["SOUND_" .. key]
            order[#order + 1] = id
        end
    end
    local lsm = SharedMedia()
    if lsm then
        for _, name in ipairs(lsm:List("sound")) do
            local id = "lsm:" .. name
            if name ~= LSM_SILENT and not values[id] then
                values[id] = name
                order[#order + 1] = id
            end
        end
    end
    return values, order
end

function ns:TtsVoiceChoices()
    local values, order = {}, {}
    for _, voice in ipairs(C_VoiceChat.GetTtsVoices() or {}) do
        values[voice.voiceID] = voice.name
        order[#order + 1] = voice.voiceID
    end
    return values, order
end

local function PlayChosenSound(choice, channel)
    local source, name = (choice or ""):match("^(%a+):(.+)$")
    if source == "lsm" then
        local lsm = SharedMedia()
        local file = lsm and lsm:Fetch("sound", name, true)
        if file then
            PlaySoundFile(file, channel)
            return
        end
    elseif source == "kit" and SOUNDKIT[name] then
        PlaySound(SOUNDKIT[name], channel)
        return
    end
    PlaySound(SOUNDKIT.RAID_WARNING, channel)
end

local function VoiceID(chosen)
    local voices = C_VoiceChat.GetTtsVoices() or {}
    for _, voice in ipairs(voices) do
        if voice.voiceID == chosen then return chosen end
    end
    return voices[1] and voices[1].voiceID
end

local function Speak(text)
    local voiceID = VoiceID(ns.db.profile.ttsVoice)
    if not voiceID then return false end
    C_VoiceChat.SpeakText(voiceID, text, C_TTSSettings.GetSpeechRate(), C_TTSSettings.GetSpeechVolume())
    return true
end

function ns:ExpiryText(hand, item)
    local template = self.db.profile.alertText
    if template == "" then template = self.L["TTS_EXPIRED"] end
    return (template:gsub("{(%a+)}", function(key)
        if key == "hand" then return hand end
        if key == "kind" then return item end
    end))
end

function ns:PlayAlert(spoken)
    local db = self.db.profile
    if db.alertMode == "sound" then
        PlayChosenSound(db.alertSound, db.alertChannel)
    elseif db.alertMode == "tts" and not Speak(spoken) then
        PlayChosenSound(db.alertSound, db.alertChannel)
    end
end

function ns:TestAlert()
    local L = self.L
    self:PlayAlert(self:ExpiryText(L["TTS_MAIN_HAND"], L["POISON_deadly"]))
end
