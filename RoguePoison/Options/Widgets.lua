local _, ns = ...

local T = {
    window   = { 0.067, 0.071, 0.086, 0.97 },
    sidebar  = { 0.047, 0.051, 0.063, 1 },
    control  = { 0.137, 0.145, 0.169, 1 },
    hover    = { 0.180, 0.192, 0.224, 1 },
    rowHover = { 1, 1, 1, 0.03 },
    border   = { 1, 1, 1, 0.08 },
    text     = { 0.93, 0.94, 0.96 },
    dim      = { 0.60, 0.63, 0.68 },
    accent   = { 0.44, 0.86, 0.44 },
    accentBg = { 0.44, 0.86, 0.44, 0.14 },
    accentHover = { 0.44, 0.86, 0.44, 0.28 },
}
ns.UITheme = T

local ROW_H = 34
local WIDE_ROW_H = 58
local CONTROL_W = 210
local MENU_ROW_H = 22
local MENU_MAX_ROWS = 10
local ARROW_TEXTURE = "Interface\\ChatFrame\\ChatFrameExpandArrow"

local W = {}
ns.UIWidgets = W

function W.Fill(frame, layer, color)
    local t = frame:CreateTexture(nil, layer)
    t:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return t
end

function W.Border(frame, color)
    color = color or T.border
    local edges = {}
    for i, spec in ipairs({
        { "TOPLEFT", "TOPRIGHT", nil, 1 },
        { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
        { "TOPLEFT", "BOTTOMLEFT", 1, nil },
        { "TOPRIGHT", "BOTTOMRIGHT", 1, nil },
    }) do
        local t = W.Fill(frame, "BORDER", color)
        t:SetPoint(spec[1])
        t:SetPoint(spec[2])
        if spec[3] then t:SetWidth(spec[3]) else t:SetHeight(spec[4]) end
        edges[i] = t
    end
    function edges.SetColor(_, c)
        for _, t in ipairs(edges) do t:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
    end
    return edges
end

function W.Text(parent, fontObject, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFontObject(fontObject or GameFontHighlight)
    local c = color or T.text
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    return fs
end

local function SetColor(texture, color)
    texture:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
end

local function NewRow(parent, width, height, clickable)
    local row = CreateFrame(clickable and "Button" or "Frame", nil, parent)
    row:SetSize(width, height)
    row.hover = W.Fill(row, "BACKGROUND", T.rowHover)
    row.hover:SetAllPoints()
    row.hover:Hide()
    row.inputs = {}
    return row
end

local function RowLabel(row, control, text)
    local label = W.Text(row)
    if control.icon then
        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetPoint("LEFT", 8, 0)
        icon:SetTexture(control.icon)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        label:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    else
        label:SetPoint("LEFT", 8, 0)
    end
    label:SetPoint("RIGHT", row, "RIGHT", -(CONTROL_W + 16), 0)
    label:SetText(text)
    return label
end

local function HookHover(frame, row)
    frame:HookScript("OnEnter", function() row.hover:Show() end)
    frame:HookScript("OnLeave", function() row.hover:Hide() end)
end

local function IsDisabled(control)
    return control.disabled and control.disabled() or false
end

local function ApplyDisabled(row, disabled)
    row:SetAlpha(disabled and 0.4 or 1)
    if row.EnableMouse and row:IsObjectType("Button") then row:EnableMouse(not disabled) end
    for _, input in ipairs(row.inputs) do
        if input:IsObjectType("EditBox") then
            input:SetEnabled(not disabled)
            if disabled then input:ClearFocus() end
        else
            input:EnableMouse(not disabled)
        end
    end
end

local function RoundToStep(value, control)
    local step = control.step or 1
    value = math.floor((value - control.min) / step + 0.5) * step + control.min
    return math.max(control.min, math.min(control.max, value))
end

local function StyledEditBox(parent)
    local box = CreateFrame("EditBox", nil, parent)
    box:SetAutoFocus(false)
    box:SetFontObject(GameFontHighlightSmall)
    box:SetTextInsets(8, 8, 0, 0)
    box:SetHeight(24)
    W.Fill(box, "BACKGROUND", T.control):SetAllPoints()
    local border = W.Border(box)
    box:SetScript("OnEditFocusGained", function() border:SetColor(T.accent) end)
    box:HookScript("OnEditFocusLost", function() border:SetColor(T.border) end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return box
end

function W.SectionHeader(parent, width, text)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, 36)
    local label = W.Text(row, GameFontNormalSmall, T.accent)
    label:SetPoint("BOTTOMLEFT", 8, 8)
    label:SetText(text)
    local line = W.Fill(row, "ARTWORK", T.border)
    line:SetHeight(1)
    line:SetPoint("LEFT", label, "RIGHT", 10, 0)
    line:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    return row, 36
end

function W.Toggle(parent, width, control)
    local L = ns.L
    local row = NewRow(parent, width, ROW_H, true)
    RowLabel(row, control, L[control.label])
    local switch = CreateFrame("Frame", nil, row)
    switch:SetSize(34, 18)
    switch:SetPoint("RIGHT", -8, 0)
    local track = W.Fill(switch, "BACKGROUND", T.control)
    track:SetAllPoints()
    W.Border(switch)
    local knob = W.Fill(switch, "ARTWORK", T.text)
    knob:SetSize(12, 12)
    HookHover(row, row)
    row:SetScript("OnClick", function() ns:ApplyOption(control, not control.get()) end)
    function row:Refresh()
        local on = control.get() and true or false
        SetColor(track, on and T.accent or T.control)
        knob:ClearAllPoints()
        knob:SetPoint(on and "RIGHT" or "LEFT", on and -3 or 3, 0)
        ApplyDisabled(row, IsDisabled(control))
    end
    return row, ROW_H
end

function W.Slider(parent, width, control)
    local row = NewRow(parent, width, ROW_H)
    RowLabel(row, control, ns.L[control.label])

    local valueBox = StyledEditBox(row)
    valueBox:SetSize(52, 22)
    valueBox:SetPoint("RIGHT", -8, 0)
    valueBox:SetJustifyH("CENTER")
    valueBox:SetTextInsets(2, 2, 0, 0)

    local slider = CreateFrame("Slider", nil, row)
    slider:SetOrientation("HORIZONTAL")
    slider:SetHeight(16)
    slider:SetPoint("RIGHT", valueBox, "LEFT", -10, 0)
    slider:SetWidth(CONTROL_W - 52 - 10)
    slider:SetMinMaxValues(control.min, control.max)
    slider:SetValueStep(control.step or 1)
    slider:SetObeyStepOnDrag(true)
    local track = W.Fill(slider, "BACKGROUND", T.control)
    track:SetHeight(4)
    track:SetPoint("LEFT")
    track:SetPoint("RIGHT")
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(T.text[1], T.text[2], T.text[3], 1)
    thumb:SetSize(8, 14)
    slider:SetThumbTexture(thumb)
    local fill = W.Fill(slider, "ARTWORK", T.accent)
    fill:SetHeight(4)
    fill:SetPoint("LEFT", track, "LEFT")
    fill:SetPoint("RIGHT", thumb, "CENTER")

    slider:SetScript("OnValueChanged", function(_, value, userInput)
        if not userInput then return end
        value = RoundToStep(value, control)
        if value ~= control.get() then ns:ApplyOption(control, value) end
    end)
    valueBox:SetScript("OnEnterPressed", function(self)
        local value = tonumber(self:GetText())
        self:ClearFocus()
        if value then ns:ApplyOption(control, RoundToStep(value, control)) end
    end)
    valueBox:HookScript("OnEditFocusLost", function(self) self:SetText(tostring(control.get())) end)
    HookHover(slider, row)

    row.inputs = { slider, valueBox }
    function row:Refresh()
        local value = control.get()
        slider:SetValue(value)
        if not valueBox:HasFocus() then valueBox:SetText(tostring(value)) end
        ApplyDisabled(row, IsDisabled(control))
    end
    return row, ROW_H
end

local menu

local function CloseMenu()
    if menu then menu.catcher:Hide() end
end
W.CloseMenu = CloseMenu

local function RenderMenu()
    local values, order = menu.values, menu.order
    local visible = #menu.rows
    for i, button in ipairs(menu.rows) do
        local key = order[menu.offset + i]
        if key ~= nil and i <= math.min(#order, MENU_MAX_ROWS) then
            button.key = key
            button.text:SetText(values[key])
            local selected = key == menu.selected
            local c = selected and T.accent or T.text
            button.text:SetTextColor(c[1], c[2], c[3])
            button:Show()
        else
            button:Hide()
        end
    end
    local shown = math.min(#order, MENU_MAX_ROWS)
    if #order > shown then
        local trackH = shown * MENU_ROW_H
        local thumbH = math.max(12, trackH * shown / #order)
        local maxOffset = #order - shown
        menu.thumb:SetHeight(thumbH)
        menu.thumb:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -2, -4 - (trackH - thumbH) * menu.offset / maxOffset)
        menu.thumb:Show()
    else
        menu.thumb:Hide()
    end
    return visible
end

local function EnsureMenu()
    if menu then return menu end
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("FULLSCREEN_DIALOG")
    catcher:RegisterForClicks("AnyUp")
    catcher:SetScript("OnClick", CloseMenu)
    catcher:Hide()

    menu = CreateFrame("Frame", nil, catcher)
    menu.catcher = catcher
    menu:SetFrameLevel(catcher:GetFrameLevel() + 10)
    menu:EnableMouse(true)
    menu:EnableMouseWheel(true)
    W.Fill(menu, "BACKGROUND", T.sidebar):SetAllPoints()
    W.Border(menu)
    menu.thumb = W.Fill(menu, "OVERLAY", T.dim)
    menu.thumb:SetWidth(2)
    menu.rows = {}
    for i = 1, MENU_MAX_ROWS do
        local button = CreateFrame("Button", nil, menu)
        button:SetHeight(MENU_ROW_H)
        button:SetPoint("TOPLEFT", 4, -4 - (i - 1) * MENU_ROW_H)
        button:SetPoint("TOPRIGHT", -6, -4 - (i - 1) * MENU_ROW_H)
        local hl = W.Fill(button, "BACKGROUND", T.hover)
        hl:SetAllPoints()
        hl:Hide()
        button:SetScript("OnEnter", function() hl:Show() end)
        button:SetScript("OnLeave", function() hl:Hide() end)
        button.text = W.Text(button, GameFontHighlightSmall)
        button.text:SetPoint("LEFT", 6, 0)
        button.text:SetPoint("RIGHT", -6, 0)
        button:SetScript("OnClick", function(self)
            local control = menu.control
            CloseMenu()
            ns:ApplyOption(control, self.key)
        end)
        menu.rows[i] = button
    end
    menu:SetScript("OnMouseWheel", function(_, delta)
        local maxOffset = math.max(0, #menu.order - MENU_MAX_ROWS)
        menu.offset = math.max(0, math.min(maxOffset, menu.offset - delta))
        RenderMenu()
    end)
    return menu
end

local function OpenMenu(owner, control)
    EnsureMenu()
    local values, order = control.choices()
    if #order == 0 then return end
    menu.control, menu.values, menu.order = control, values, order
    menu.selected = control.get()
    local shown = math.min(#order, MENU_MAX_ROWS)
    menu.offset = 0
    for i, key in ipairs(order) do
        if key == menu.selected then
            menu.offset = math.max(0, math.min(#order - shown, i - shown))
        end
    end
    local height = shown * MENU_ROW_H + 8
    menu:SetSize(owner:GetWidth(), height)
    menu:ClearAllPoints()
    local bottom = owner:GetBottom() or height
    if bottom - height < 0 then
        menu:SetPoint("BOTTOMLEFT", owner, "TOPLEFT", 0, 2)
    else
        menu:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2)
    end
    RenderMenu()
    menu.catcher:Show()
end

function W.Dropdown(parent, width, control)
    local row = NewRow(parent, width, ROW_H)
    RowLabel(row, control, ns.L[control.label])
    local button = CreateFrame("Button", nil, row)
    button:SetSize(CONTROL_W, 24)
    button:SetPoint("RIGHT", -8, 0)
    local bg = W.Fill(button, "BACKGROUND", T.control)
    bg:SetAllPoints()
    W.Border(button)
    local text = W.Text(button, GameFontHighlightSmall)
    text:SetPoint("LEFT", 8, 0)
    text:SetPoint("RIGHT", -24, 0)
    local arrow = button:CreateTexture(nil, "ARTWORK")
    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetSize(12, 12)
    arrow:SetPoint("RIGHT", -6, 0)
    arrow:SetRotation(-math.pi / 2)
    arrow:SetVertexColor(T.dim[1], T.dim[2], T.dim[3])
    button:SetScript("OnEnter", function() SetColor(bg, T.hover); row.hover:Show() end)
    button:SetScript("OnLeave", function() SetColor(bg, T.control); row.hover:Hide() end)
    button:SetScript("OnClick", function(self) OpenMenu(self, control) end)
    row.inputs = { button }
    function row:Refresh()
        local values = control.choices()
        local value = control.get()
        text:SetText(value ~= nil and values[value] or "")
        ApplyDisabled(row, IsDisabled(control))
    end
    return row, ROW_H
end

function W.Input(parent, width, control)
    local height = control.wide and WIDE_ROW_H or ROW_H
    local row = NewRow(parent, width, height)
    local box = StyledEditBox(row)
    if control.wide then
        local label = W.Text(row)
        label:SetPoint("TOPLEFT", 8, -6)
        label:SetPoint("TOPRIGHT", -8, -6)
        label:SetText(ns.L[control.label])
        box:SetPoint("BOTTOMLEFT", 8, 6)
        box:SetPoint("BOTTOMRIGHT", -8, 6)
    else
        RowLabel(row, control, ns.L[control.label])
        box:SetWidth(CONTROL_W)
        box:SetPoint("RIGHT", -8, 0)
    end
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self)
        self.reverting = true
        self:ClearFocus()
    end)
    box:HookScript("OnEditFocusLost", function(self)
        local value = self:GetText()
        if not self.reverting and value ~= control.get() then ns:ApplyOption(control, value) end
        self.reverting = false
        self:SetText(control.get())
    end)
    row.inputs = { box }
    function row:Refresh()
        if not box:HasFocus() then box:SetText(control.get()) end
        ApplyDisabled(row, IsDisabled(control))
    end
    return row, height
end

function W.Button(parent, width, control)
    local row = NewRow(parent, width, ROW_H)
    local button = CreateFrame("Button", nil, row)
    button:SetHeight(24)
    if control.wide then
        button:SetPoint("CENTER")
    else
        button:SetPoint("LEFT", 8, 0)
    end
    local bg = W.Fill(button, "BACKGROUND", T.accentBg)
    bg:SetAllPoints()
    W.Border(button, T.accent)
    local text = W.Text(button, GameFontHighlightSmall, T.accent)
    text:SetPoint("CENTER")
    text:SetText(ns.L[control.label])
    button:SetWidth(math.max(96, (text:GetStringWidth() or 0) + 32))
    button:SetScript("OnEnter", function() SetColor(bg, T.accentHover) end)
    button:SetScript("OnLeave", function() SetColor(bg, T.accentBg) end)
    button:SetScript("OnClick", function() control.onClick() end)
    row.inputs = { button }
    function row:Refresh()
        ApplyDisabled(row, IsDisabled(control))
    end
    return row, ROW_H
end

function W.Note(parent, width, control)
    local row = NewRow(parent, width, ROW_H)
    local text = W.Text(row, GameFontHighlightSmall, T.dim)
    text:SetWordWrap(true)
    text:SetPoint("TOPLEFT", 8, -8)
    text:SetWidth(width - 16)
    text:SetText(ns.L[control.text])
    local height = math.max(ROW_H, (text:GetStringHeight() or 0) + 16)
    row:SetHeight(height)
    function row:Refresh() end
    return row, height
end

W.BUILDERS = {
    toggle   = W.Toggle,
    slider   = W.Slider,
    dropdown = W.Dropdown,
    input    = W.Input,
    button   = W.Button,
    text     = W.Note,
}
