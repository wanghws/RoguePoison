local addonName, ns = ...

local T = ns.UITheme
local W = ns.UIWidgets

local WIDTH, HEIGHT = 760, 560
local SIDEBAR_W = 184
local HEADER_H = 56
local PAD = 20
local NAV_H = 34
local SCROLL_STEP = 48
local CLOSE_TEXTURE = "Interface\\Buttons\\UI-StopButton"

local Panel = {}
ns.NativePanel = Panel

local frame, scroll, title, version, navButtons, scrollThumb
local pages, pageFrames, current = {}, {}, nil

local function ContentWidth()
    return WIDTH - SIDEBAR_W - PAD * 2 - 8
end

local function UpdateScrollThumb()
    local child = scroll:GetScrollChild()
    local viewH = scroll:GetHeight()
    local contentH = child and child:GetHeight() or 0
    if contentH <= viewH or viewH <= 0 then
        scrollThumb:Hide()
        return
    end
    local thumbH = math.max(24, viewH * viewH / contentH)
    local maxScroll = contentH - viewH
    scrollThumb:SetHeight(thumbH)
    scrollThumb:ClearAllPoints()
    scrollThumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -(viewH - thumbH) * scroll:GetVerticalScroll() / maxScroll)
    scrollThumb:Show()
end

local function ScrollBy(delta)
    local child = scroll:GetScrollChild()
    if not child then return end
    local maxScroll = math.max(0, child:GetHeight() - scroll:GetHeight())
    local value = math.max(0, math.min(maxScroll, scroll:GetVerticalScroll() - delta * SCROLL_STEP))
    scroll:SetVerticalScroll(value)
    UpdateScrollThumb()
end

local function BuildPage(page)
    local L = ns.L
    local width = ContentWidth()
    local child = CreateFrame("Frame", nil, scroll)
    child:SetWidth(width)
    child.rows = {}
    local y = 0
    for _, section in ipairs(page.sections) do
        local header, h = W.SectionHeader(child, width, L[section.title])
        header:SetPoint("TOPLEFT", 0, y)
        y = y - h
        for _, control in ipairs(section.controls) do
            local row, rowH = W.BUILDERS[control.type](child, width, control)
            row:SetPoint("TOPLEFT", 0, y)
            child.rows[#child.rows + 1] = row
            y = y - rowH
        end
        y = y - 8
    end
    child:SetHeight(-y + PAD)
    child:Hide()
    return child
end

local function RefreshRows()
    local child = current and pageFrames[current]
    if not child then return end
    for _, row in ipairs(child.rows) do row:Refresh() end
end

local function UpdateNav()
    for _, button in ipairs(navButtons) do
        local selected = button.key == current
        button.bar:SetShown(selected)
        button.bg:SetShown(selected)
        local c = selected and T.text or T.dim
        button.text:SetTextColor(c[1], c[2], c[3])
    end
end

function Panel:Select(key)
    W.CloseMenu()
    local page
    for _, p in ipairs(pages) do
        if p.key == key then page = p end
    end
    page = page or pages[1]
    for _, child in pairs(pageFrames) do child:Hide() end
    current = page.key
    pageFrames[current] = pageFrames[current] or BuildPage(page)
    local child = pageFrames[current]
    scroll:SetScrollChild(child)
    child:Show()
    scroll:SetVerticalScroll(0)
    title:SetText(ns.L[page.title])
    UpdateNav()
    RefreshRows()
    UpdateScrollThumb()
end

local function BuildNav()
    local L = ns.L
    for _, button in ipairs(navButtons) do button:Hide() end
    for i, page in ipairs(pages) do
        local button = navButtons[i]
        if not button then
            button = CreateFrame("Button", nil, frame.sidebar)
            button:SetHeight(NAV_H)
            button:SetPoint("TOPLEFT", 0, -HEADER_H - 8 - (i - 1) * NAV_H)
            button:SetPoint("TOPRIGHT", 0, -HEADER_H - 8 - (i - 1) * NAV_H)
            button.bg = W.Fill(button, "BACKGROUND", T.accentBg)
            button.bg:SetAllPoints()
            button.hover = W.Fill(button, "BACKGROUND", T.rowHover)
            button.hover:SetAllPoints()
            button.hover:Hide()
            button.bar = W.Fill(button, "ARTWORK", T.accent)
            button.bar:SetWidth(3)
            button.bar:SetPoint("TOPLEFT")
            button.bar:SetPoint("BOTTOMLEFT")
            button.text = W.Text(button)
            button.text:SetPoint("LEFT", 20, 0)
            button:SetScript("OnEnter", function(self) self.hover:Show() end)
            button:SetScript("OnLeave", function(self) self.hover:Hide() end)
            button:SetScript("OnClick", function(self) Panel:Select(self.key) end)
            navButtons[i] = button
        end
        button.key = page.key
        button.text:SetText(L[page.title])
        button:Show()
    end
end

local function Create()
    frame = CreateFrame("Frame", addonName .. "OptionsPanel", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()
    W.Fill(frame, "BACKGROUND", T.window):SetAllPoints()
    W.Border(frame)
    tinsert(UISpecialFrames, frame:GetName())

    local sidebar = CreateFrame("Frame", nil, frame)
    sidebar:SetPoint("TOPLEFT")
    sidebar:SetPoint("BOTTOMLEFT")
    sidebar:SetWidth(SIDEBAR_W)
    W.Fill(sidebar, "BACKGROUND", T.sidebar):SetAllPoints()
    local divider = W.Fill(sidebar, "BORDER", T.border)
    divider:SetWidth(1)
    divider:SetPoint("TOPRIGHT")
    divider:SetPoint("BOTTOMRIGHT")
    frame.sidebar = sidebar

    local logo = sidebar:CreateTexture(nil, "ARTWORK")
    logo:SetSize(28, 28)
    logo:SetPoint("TOPLEFT", 16, -14)
    logo:SetTexture(ns.ICON)
    frame.brand = W.Text(sidebar, GameFontHighlightLarge)
    frame.brand:SetPoint("LEFT", logo, "RIGHT", 10, 0)
    frame.brand:SetPoint("RIGHT", sidebar, "RIGHT", -10, 0)

    version = W.Text(sidebar, GameFontHighlightSmall, T.dim)
    version:SetPoint("BOTTOMLEFT", 20, 14)

    title = W.Text(frame, GameFontHighlightLarge)
    title:SetPoint("TOPLEFT", SIDEBAR_W + PAD + 8, -20)

    local close = CreateFrame("Button", nil, frame)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -12, -14)
    local closeIcon = close:CreateTexture(nil, "ARTWORK")
    closeIcon:SetTexture(CLOSE_TEXTURE)
    closeIcon:SetAllPoints()
    closeIcon:SetDesaturated(true)
    closeIcon:SetVertexColor(T.dim[1], T.dim[2], T.dim[3])
    close:SetScript("OnEnter", function() closeIcon:SetVertexColor(T.text[1], T.text[2], T.text[3]) end)
    close:SetScript("OnLeave", function() closeIcon:SetVertexColor(T.dim[1], T.dim[2], T.dim[3]) end)
    close:SetScript("OnClick", function() frame:Hide() end)

    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", SIDEBAR_W + PAD, -HEADER_H)
    scroll:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        W.CloseMenu()
        ScrollBy(delta)
    end)
    scrollThumb = W.Fill(frame, "OVERLAY", T.border)
    scrollThumb:SetWidth(3)

    frame:SetScript("OnHide", function()
        W.CloseMenu()
        if Panel.onHide then Panel.onHide() end
    end)

    navButtons = {}
end

function Panel:Build()
    pages = ns:OptionPages()
    for _, child in pairs(pageFrames) do
        child:Hide()
        child:SetParent(nil)
    end
    wipe(pageFrames)
    frame.brand:SetText(ns.L["ADDON_TITLE"])
    version:SetText("v" .. ns.version)
    BuildNav()
end

function Panel:Open(key)
    if not frame then
        Create()
        self:Build()
    end
    frame:Show()
    self:Select(key or current)
end

function Panel:Close()
    if frame then frame:Hide() end
end

function Panel:IsShown()
    return frame ~= nil and frame:IsShown()
end

function Panel:Current()
    return current
end

function Panel:Refresh()
    if self:IsShown() then RefreshRows() end
end

function Panel:Relocalize()
    if not frame then return end
    self:Build()
    if frame:IsShown() then self:Select(current) end
end
