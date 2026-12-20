--[[
    KRYPTON | Matcha-inspired Roblox interface recreation
    Single-file executor UI preview. All module controls are presentation-only.
    No targeting, automation, game-state modification, remotes, or memory access.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Environment = _G

if type(getgenv) == "function" then
    local ok, executorEnvironment = pcall(getgenv)
    if ok and type(executorEnvironment) == "table" then
        Environment = executorEnvironment
    end
end

if type(Environment.__KryptonCleanup) == "function" then
    pcall(Environment.__KryptonCleanup)
end

local Connections = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    Connections[#Connections + 1] = connection
    return connection
end

local COLORS = {
    panel = Color3.fromRGB(29, 32, 40),
    panelEdge = Color3.fromRGB(101, 105, 117),
    card = Color3.fromRGB(48, 51, 61),
    cardEdge = Color3.fromRGB(100, 104, 117),
    control = Color3.fromRGB(61, 65, 75),
    controlHover = Color3.fromRGB(70, 74, 85),
    controlDark = Color3.fromRGB(43, 46, 55),
    checkbox = Color3.fromRGB(83, 87, 98),
    checkboxOn = Color3.fromRGB(116, 121, 135),
    text = Color3.fromRGB(190, 192, 201),
    bright = Color3.fromRGB(229, 230, 235),
    muted = Color3.fromRGB(112, 116, 127),
    faint = Color3.fromRGB(83, 87, 98),
    border = Color3.fromRGB(76, 80, 91),
    accent = Color3.fromRGB(194, 197, 207),
    green = Color3.fromRGB(145, 193, 103),
}

local UIState = {}
local CurrentTab = "Combat"
local ActiveSliderUpdate = nil
local KeybindCapture = nil
local ActivePopup = nil
local Dragging = false
local DragStart = nil
local DragPosition = nil
local CardCounter = 0
local showTab
local VisualPreviewPanel = nil

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, hiddenGui = pcall(gethui)
        if ok and hiddenGui then
            return hiddenGui
        end
    end

    local ok = pcall(function()
        return CoreGui.Name
    end)

    if ok then
        return CoreGui
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local GUI_PARENT = getGuiParent()
local oldGui = GUI_PARENT:FindFirstChild("Krypton")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Krypton"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GUI_PARENT

local function create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    if object:IsA("GuiObject") and parent and parent:IsA("GuiObject") then
        if properties == nil or properties.ZIndex == nil then
            object.ZIndex = parent.ZIndex + 1
        end
    end

    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or COLORS.border,
        Transparency = transparency or 0.55,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = color or COLORS.text,
        TextSize = size or 10,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

local function makeTextButton(parent, text, properties)
    local settings = properties or {}
    settings.Text = text or ""
    settings.AutoButtonColor = false
    settings.BorderSizePixel = settings.BorderSizePixel or 0
    return create("TextButton", settings, parent)
end

local function stateKey(parent, controlName)
    return CurrentTab .. "." .. parent.Name .. "." .. controlName
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function closePopup()
    if ActivePopup then
        if ActivePopup.Popup and ActivePopup.Popup.Parent then
            ActivePopup.Popup:Destroy()
        end
        if ActivePopup.Backdrop and ActivePopup.Backdrop.Parent then
            ActivePopup.Backdrop:Destroy()
        end
        ActivePopup = nil
    end
end

local function makeHud()
    local left = create("Frame", {
        Name = "TopLeftHud",
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(120, 38),
        BackgroundColor3 = Color3.fromRGB(13, 15, 19),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(left, 20)
    stroke(left, Color3.fromRGB(120, 124, 136), 0.86, 1)

    local logo = label(left, "◇", 20, COLORS.bright, Enum.Font.GothamBold)
    logo.Position = UDim2.fromOffset(10, 0)
    logo.Size = UDim2.fromOffset(25, 36)
    logo.TextXAlignment = Enum.TextXAlignment.Center

    local chat = label(left, "▤", 17, COLORS.text)
    chat.Position = UDim2.fromOffset(47, 0)
    chat.Size = UDim2.fromOffset(22, 36)
    chat.TextXAlignment = Enum.TextXAlignment.Center

    local mic = label(left, "♩", 17, Color3.fromRGB(213, 87, 115))
    mic.Position = UDim2.fromOffset(82, 0)
    mic.Size = UDim2.fromOffset(20, 36)
    mic.TextXAlignment = Enum.TextXAlignment.Center

    local hd = create("Frame", {
        Name = "HdIndicator",
        Position = UDim2.fromOffset(137, 1),
        Size = UDim2.fromOffset(37, 36),
        BackgroundColor3 = Color3.fromRGB(12, 14, 18),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(hd, 18)
    stroke(hd, COLORS.border, 0.78, 1)
    local hdText = label(hd, "HD", 11, COLORS.bright, Enum.Font.GothamBold)
    hdText.Size = UDim2.fromScale(1, 1)
    hdText.TextXAlignment = Enum.TextXAlignment.Center
    local hdBadge = create("Frame", {
        Position = UDim2.new(1, -5, 0, -3),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = Color3.fromRGB(45, 48, 56),
        BorderSizePixel = 0,
        ZIndex = 12,
    }, hd)
    corner(hdBadge, 8)
    stroke(hdBadge, COLORS.border, 0.4, 1)
    local badgeText = label(hdBadge, "1", 8, COLORS.bright, Enum.Font.GothamSemibold)
    badgeText.Size = UDim2.fromScale(1, 1)
    badgeText.TextXAlignment = Enum.TextXAlignment.Center

    local center = create("Frame", {
        Name = "TopCenterTools",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 17),
        Size = UDim2.fromOffset(284, 42),
        BackgroundColor3 = Color3.fromRGB(30, 32, 39),
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(center, 15)
    stroke(center, Color3.fromRGB(160, 164, 175), 0.82, 1)

    local toolSymbols = {"⌁", "♙", "⌗", "✣"}
    for index, symbol in ipairs(toolSymbols) do
        local item = label(center, symbol, 18, Color3.fromRGB(192, 195, 205))
        item.Position = UDim2.fromOffset(14 + (index - 1) * 62, 2)
        item.Size = UDim2.fromOffset(38, 36)
        item.TextXAlignment = Enum.TextXAlignment.Center
    end

    local right = create("Frame", {
        Name = "TopRightStatus",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -13, 0, 9),
        Size = UDim2.fromOffset(490, 26),
        BackgroundColor3 = Color3.fromRGB(13, 15, 19),
        BackgroundTransparency = 0.17,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(right, 14)
    stroke(right, Color3.fromRGB(110, 114, 126), 0.86, 1)

    local status = label(right, "☷  Hotkeys     M   ▮ 60 FPS   ▴ 38 MS   ◷ 00:35:43   ◉ London, GB   ♟ holikozz", 9, COLORS.bright)
    status.Position = UDim2.fromOffset(12, 0)
    status.Size = UDim2.new(1, -24, 1, 0)

    local noBinds = create("Frame", {
        Name = "NoBinds",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -13, 0, 39),
        Size = UDim2.fromOffset(126, 18),
        BackgroundColor3 = Color3.fromRGB(17, 19, 24),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(noBinds, 8)
    local noBindsText = label(noBinds, "No binds active", 8, COLORS.muted)
    noBindsText.Position = UDim2.fromOffset(10, 0)
    noBindsText.Size = UDim2.new(1, -16, 1, 0)

    local notice = create("Frame", {
        Name = "SessionNotice",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, -14),
        Size = UDim2.fromOffset(290, 56),
        BackgroundColor3 = Color3.fromRGB(31, 43, 39),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, ScreenGui)
    corner(notice, 11)
    stroke(notice, Color3.fromRGB(135, 153, 143), 0.78, 1)

    local noticeIcon = label(notice, "◉", 23, Color3.fromRGB(206, 217, 211))
    noticeIcon.Position = UDim2.fromOffset(12, 5)
    noticeIcon.Size = UDim2.fromOffset(32, 43)
    noticeIcon.TextXAlignment = Enum.TextXAlignment.Center

    local noticeTitle = label(notice, "Session Validated", 9, COLORS.bright, Enum.Font.GothamSemibold)
    noticeTitle.Position = UDim2.fromOffset(52, 8)
    noticeTitle.Size = UDim2.new(1, -62, 0, 14)

    local noticeBody = label(notice, "Krypton interface preview. Controls are local-only.", 8, Color3.fromRGB(157, 169, 161))
    noticeBody.Position = UDim2.fromOffset(52, 23)
    noticeBody.Size = UDim2.new(1, -62, 0, 23)
    noticeBody.TextWrapped = true
end

makeHud()

local Shadow = create("ImageLabel", {
    Name = "PanelShadow",
    BackgroundTransparency = 1,
    Image = "rbxassetid://6014261993",
    ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.38,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    Position = UDim2.new(0.055, -22, 0.057, -22),
    Size = UDim2.fromOffset(564, 879),
    ZIndex = 19,
}, ScreenGui)

local Main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(0.055, 0, 0.057, 0),
    Size = UDim2.fromOffset(520, 835),
    BackgroundColor3 = COLORS.panel,
    BackgroundTransparency = 0.035,
    BorderSizePixel = 0,
    ClipsDescendants = false,
    ZIndex = 20,
}, ScreenGui)
corner(Main, 13)
stroke(Main, COLORS.panelEdge, 0.72, 1)

local Header = create("Frame", {
    Name = "Header",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 38),
    Active = true,
}, Main)

local Brand = label(Header, "Krypton", 11, COLORS.bright, Enum.Font.GothamSemibold)
Brand.Position = UDim2.fromOffset(15, 9)
Brand.Size = UDim2.fromOffset(43, 18)

local InterfaceText = label(Header, "Interface", 9, COLORS.muted)
InterfaceText.Position = UDim2.fromOffset(61, 9)
InterfaceText.Size = UDim2.fromOffset(43, 18)

local Standard = create("TextLabel", {
    BackgroundColor3 = COLORS.controlDark,
    BackgroundTransparency = 0.08,
    Position = UDim2.fromOffset(108, 10),
    Size = UDim2.fromOffset(48, 15),
    Text = "Standard",
    TextColor3 = COLORS.text,
    TextSize = 9,
    Font = Enum.Font.Gotham,
    BorderSizePixel = 0,
    TextXAlignment = Enum.TextXAlignment.Center,
}, Header)
corner(Standard, 4)
stroke(Standard, COLORS.border, 0.6, 1)

local Profile = label(Header, "holikozz", 9, COLORS.muted)
Profile.AnchorPoint = Vector2.new(1, 0)
Profile.Position = UDim2.new(1, -14, 0, 9)
Profile.Size = UDim2.fromOffset(70, 18)
Profile.TextXAlignment = Enum.TextXAlignment.Right

local HeaderLine = create("Frame", {
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
}, Header)

local TabBar = create("Frame", {
    Name = "TabBar",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(10, 39),
    Size = UDim2.new(1, -20, 0, 32),
}, Main)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, TabBar)

local Content = create("Frame", {
    Name = "Content",
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(10, 74),
    Size = UDim2.new(1, -20, 1, -108),
}, Main)

local Footer = create("Frame", {
    Name = "Footer",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, 0, 0, 23),
}, Main)

create("Frame", {
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 1),
}, Footer)

local Online = label(Footer, "♧  9158 online", 8, COLORS.muted)
Online.Position = UDim2.fromOffset(14, 5)
Online.Size = UDim2.fromOffset(100, 15)

local LinkText = label(Footer, "krypton / discord", 8, COLORS.muted)
LinkText.AnchorPoint = Vector2.new(0.5, 0)
LinkText.Position = UDim2.new(0.5, 0, 0, 5)
LinkText.Size = UDim2.fromOffset(110, 15)
LinkText.TextXAlignment = Enum.TextXAlignment.Center

local Build = label(Footer, "Build: Oct 4 2026", 8, COLORS.muted)
Build.AnchorPoint = Vector2.new(1, 0)
Build.Position = UDim2.new(1, -14, 0, 5)
Build.Size = UDim2.fromOffset(110, 15)
Build.TextXAlignment = Enum.TextXAlignment.Right

local function makeCard(parent, title, height, subtabs)
    CardCounter = CardCounter + 1

    local safeName = string.gsub(title, "[^%w]", "")
    local card = create("Frame", {
        Name = safeName .. "Card",
        BackgroundColor3 = COLORS.card,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = CardCounter,
        ClipsDescendants = false,
    }, parent)
    corner(card, 10)
    stroke(card, COLORS.cardEdge, 0.84, 1)

    local heading = label(card, title, 10, COLORS.bright, Enum.Font.GothamSemibold)
    heading.Position = UDim2.fromOffset(12, 8)
    local headingWidth = title == "ESP" and 29 or (title == "Indicators" and 58 or 66)
    heading.Size = UDim2.new(0, headingWidth, 0, 17)

    if subtabs then
        local offsets = {}
        local widths = {}
        if title == "Aimbot" then
            offsets, widths = {66, 124, 188}, {48, 58, 34}
        elseif title == "Silent Aim" then
            offsets, widths = {77, 139}, {48, 34}
        elseif title == "ESP" then
            offsets, widths = {43, 101, 143}, {54, 35, 35}
        elseif title == "Indicators" then
            offsets, widths = {76, 139}, {58, 38}
        else
            offsets, widths = {70, 132, 194}, {48, 48, 48}
        end

        local activeKey = stateKey(card, "HeaderTab")
        local selectedState = UIState[activeKey] or subtabs[1]

        for index, tabName in ipairs(subtabs) do
            local selectedSubtab = tabName
            local tabButton = makeTextButton(card, selectedSubtab, {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(offsets[index] or (70 + (index - 1) * 58), 8),
                Size = UDim2.fromOffset(widths[index] or 48, 17),
                TextColor3 = selectedState == selectedSubtab and Color3.fromRGB(205, 207, 215) or COLORS.muted,
                TextSize = 8,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
            })

            tabButton.MouseButton1Click:Connect(function()
                UIState[activeKey] = selectedSubtab

                for _, sibling in ipairs(card:GetChildren()) do
                    if sibling:IsA("TextButton") and sibling ~= tabButton and sibling.Position.Y.Offset == 8 then
                        tween(sibling, 0.1, {TextColor3 = COLORS.muted})
                    end
                end

                tween(tabButton, 0.1, {TextColor3 = COLORS.bright})
            end)
        end
    end

    return card
end

local function makeToggle(parent, text, y)
    local key = stateKey(parent, text)
    if UIState[key] == nil then
        UIState[key] = false
    end

    local row = create("Frame", {
        Name = string.gsub(text, "%s", "") .. "Row",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 16),
    }, parent)

    local button = makeTextButton(row, "", {
        BackgroundColor3 = UIState[key] and COLORS.checkboxOn or COLORS.checkbox,
        BackgroundTransparency = 0.04,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(15, 15),
    })
    corner(button, 5)
    stroke(button, Color3.fromRGB(130, 134, 146), 0.72, 1)

    local indicator = create("Frame", {
        BackgroundColor3 = COLORS.accent,
        BackgroundTransparency = UIState[key] and 0 or 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(7, 7),
    }, button)
    corner(indicator, 2)

    local textLabel = label(row, text, 9, COLORS.text)
    textLabel.Position = UDim2.fromOffset(23, 0)
    textLabel.Size = UDim2.new(1, -23, 1, 0)

    button.MouseEnter:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = COLORS.controlHover})
    end)

    button.MouseLeave:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = UIState[key] and COLORS.checkboxOn or COLORS.checkbox})
    end)

    button.MouseButton1Click:Connect(function()
        UIState[key] = not UIState[key]
        local enabled = UIState[key]

        tween(button, 0.12, {
            BackgroundColor3 = enabled and COLORS.checkboxOn or COLORS.checkbox,
        })
        tween(indicator, 0.1, {
            BackgroundTransparency = enabled and 0 or 1,
        })
        textLabel.TextColor3 = enabled and COLORS.bright or COLORS.text
    end)

    return row
end

local function makeKey(parent, defaultText, y)
    local key = stateKey(parent, "Keybind")
    if UIState[key] == nil then
        UIState[key] = defaultText
    end

    local chip = makeTextButton(parent, UIState[key], {
        BackgroundColor3 = Color3.fromRGB(65, 69, 80),
        BackgroundTransparency = 0.12,
        Position = UDim2.new(1, -48, 0, y),
        Size = UDim2.fromOffset(36, 18),
        TextColor3 = COLORS.text,
        TextSize = 9,
        Font = Enum.Font.Gotham,
    })
    corner(chip, 8)
    stroke(chip, COLORS.border, 0.55, 1)

    chip.MouseEnter:Connect(function()
        tween(chip, 0.1, {BackgroundColor3 = COLORS.controlHover})
    end)

    chip.MouseLeave:Connect(function()
        tween(chip, 0.1, {BackgroundColor3 = Color3.fromRGB(65, 69, 80)})
    end)

    chip.MouseButton1Click:Connect(function()
        KeybindCapture = {Button = chip, StateKey = key}
        chip.Text = "..."
        chip.TextColor3 = COLORS.bright
    end)

    return chip
end

local function makeSlider(parent, title, y, initialValue, maxValue, formatValue)
    local key = stateKey(parent, title)
    if UIState[key] == nil then
        UIState[key] = initialValue
    end

    local value = math.clamp(UIState[key], 0, maxValue)
    local wrap = create("Frame", {
        Name = string.gsub(title, "%s", "") .. "Slider",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 29),
    }, parent)

    local titleLabel = label(wrap, title, 9, COLORS.text)
    titleLabel.Position = UDim2.fromOffset(0, 0)
    titleLabel.Size = UDim2.new(1, -48, 0, 12)

    local valueLabel = label(wrap, formatValue(value), 9, COLORS.bright)
    valueLabel.AnchorPoint = Vector2.new(1, 0)
    valueLabel.Position = UDim2.new(1, 0, 0, 0)
    valueLabel.Size = UDim2.fromOffset(44, 12)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = makeTextButton(wrap, "", {
        BackgroundColor3 = Color3.fromRGB(83, 87, 98),
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 5),
    })
    corner(track, 4)

    local thumb = create("Frame", {
        Name = "Thumb",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.accent,
        BorderSizePixel = 0,
        Position = UDim2.new(value / maxValue, 0, 0.5, 0),
        Size = UDim2.fromOffset(10, 8),
    }, track)
    corner(thumb, 2)

    local function setFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local ratio = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        local nextValue = math.floor(ratio * maxValue + 0.5)

        UIState[key] = nextValue
        thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
        valueLabel.Text = formatValue(nextValue)
    end

    track.MouseButton1Down:Connect(function()
        ActiveSliderUpdate = setFromX
        setFromX(UserInputService:GetMouseLocation().X)
    end)

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            ActiveSliderUpdate = setFromX
            setFromX(input.Position.X)
        end
    end)

    return wrap
end

local function makeDropdown(parent, title, y, options)
    local key = stateKey(parent, title)
    if UIState[key] == nil then
        UIState[key] = 1
    end

    local selected = math.clamp(UIState[key], 1, #options)
    local wrap = create("Frame", {
        Name = string.gsub(title, "%s", "") .. "Dropdown",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 43),
    }, parent)

    local titleLabel = label(wrap, title, 9, COLORS.text)
    titleLabel.Size = UDim2.new(1, 0, 0, 13)

    local button = makeTextButton(wrap, "", {
        BackgroundColor3 = COLORS.control,
        BackgroundTransparency = 0.08,
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 25),
    })
    corner(button, 6)
    stroke(button, COLORS.border, 0.78, 1)

    local value = label(button, options[selected], 9, COLORS.text)
    value.Position = UDim2.fromOffset(10, 0)
    value.Size = UDim2.new(1, -27, 1, 0)

    local arrow = label(button, "⌄", 12, COLORS.muted)
    arrow.AnchorPoint = Vector2.new(1, 0)
    arrow.Position = UDim2.new(1, -8, 0, 0)
    arrow.Size = UDim2.fromOffset(14, 25)
    arrow.TextXAlignment = Enum.TextXAlignment.Center

    button.MouseEnter:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = COLORS.controlHover})
    end)

    button.MouseLeave:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = COLORS.control})
    end)

    button.MouseButton1Click:Connect(function()
        closePopup()

        local popupHeight = (#options * 25) + 8
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local popupX = math.clamp(button.AbsolutePosition.X, 8, math.max(8, viewport.X - button.AbsoluteSize.X - 8))
        local popupY = button.AbsolutePosition.Y + button.AbsoluteSize.Y + 4
        if popupY + popupHeight > viewport.Y - 8 then
            popupY = math.max(8, button.AbsolutePosition.Y - popupHeight - 4)
        end

        local backdrop = makeTextButton(ScreenGui, "", {
            Name = "DropdownBackdrop",
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 100,
        })

        local popup = create("Frame", {
            Name = "DropdownPopup",
            Position = UDim2.fromOffset(popupX, popupY),
            Size = UDim2.fromOffset(button.AbsoluteSize.X, popupHeight),
            BackgroundColor3 = Color3.fromRGB(43, 46, 55),
            BorderSizePixel = 0,
            ZIndex = 101,
        }, ScreenGui)
        corner(popup, 7)
        stroke(popup, COLORS.border, 0.28, 1)

        local popupRoot = create("Frame", {
            Name = "PopupRoot",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 102,
        }, popup)
        ActivePopup = {Backdrop = backdrop, Popup = popup}

        for index, option in ipairs(options) do
            local optionIndex = index
            local optionText = option
            local optionButton = makeTextButton(popupRoot, optionText, {
                BackgroundColor3 = optionIndex == selected and Color3.fromRGB(62, 66, 77) or Color3.fromRGB(43, 46, 55),
                BackgroundTransparency = optionIndex == selected and 0.12 or 1,
                Position = UDim2.fromOffset(4, 4 + (index - 1) * 25),
                Size = UDim2.new(1, -8, 0, 24),
                TextColor3 = optionIndex == selected and COLORS.bright or COLORS.text,
                TextSize = 9,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 103,
            })
            corner(optionButton, 5)

            optionButton.MouseEnter:Connect(function()
                if optionIndex ~= selected then
                    tween(optionButton, 0.08, {BackgroundTransparency = 0.35})
                end
            end)

            optionButton.MouseLeave:Connect(function()
                if optionIndex ~= selected then
                    tween(optionButton, 0.08, {BackgroundTransparency = 1})
                end
            end)

            optionButton.MouseButton1Click:Connect(function()
                selected = optionIndex
                UIState[key] = optionIndex
                value.Text = optionText
                closePopup()
            end)
        end

        backdrop.MouseButton1Click:Connect(closePopup)
    end)

    return wrap
end

local function makeActionButton(parent, text, y, callback)
    local button = makeTextButton(parent, text, {
        BackgroundColor3 = COLORS.control,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 26),
        TextColor3 = COLORS.text,
        TextSize = 9,
        Font = Enum.Font.GothamSemibold,
    })
    corner(button, 6)
    stroke(button, COLORS.border, 0.78, 1)

    button.MouseEnter:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = COLORS.controlHover})
    end)
    button.MouseLeave:Connect(function()
        tween(button, 0.1, {BackgroundColor3 = COLORS.control})
    end)
    button.MouseButton1Click:Connect(callback)

    return button
end

local function makeColorSwatch(parent, initialColor, y, index)
    local palette = {
        initialColor,
        Color3.fromRGB(242, 70, 82),
        Color3.fromRGB(91, 178, 245),
        Color3.fromRGB(120, 232, 80),
        Color3.fromRGB(235, 235, 239),
        Color3.fromRGB(171, 132, 241),
    }
    local colorKey = stateKey(parent, "Color" .. tostring(index or 1) .. tostring(y))
    local selected = math.clamp(UIState[colorKey] or 1, 1, #palette)

    local swatch = makeTextButton(parent, "", {
        Name = "ColorSwatch" .. tostring(index or 1),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -11 - ((index or 1) - 1) * 21, 0, y),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = palette[selected],
        BackgroundTransparency = 0,
    })
    corner(swatch, 4)
    stroke(swatch, Color3.fromRGB(255, 255, 255), 0.78, 1)

    swatch.MouseEnter:Connect(function()
        tween(swatch, 0.1, {Size = UDim2.fromOffset(17, 17)})
    end)
    swatch.MouseLeave:Connect(function()
        tween(swatch, 0.1, {Size = UDim2.fromOffset(16, 16)})
    end)
    swatch.MouseButton1Click:Connect(function()
        selected = selected % #palette + 1
        swatch.BackgroundColor3 = palette[selected]
        UIState[colorKey] = selected
    end)

    return swatch
end

local function updateVisualPreviewLayout()
    if not VisualPreviewPanel then
        return
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
    local origin = Main.AbsolutePosition
    local xPosition = origin.X + Main.AbsoluteSize.X + 8
    local yPosition = origin.Y
    local availableWidth = viewport.X - xPosition - 12
    local availableHeight = viewport.Y - yPosition - 12
    local scale = math.clamp(math.min(1, availableWidth / 326, availableHeight / 298), 0.55, 1)

    VisualPreviewPanel.Position = UDim2.fromOffset(xPosition, yPosition)
    VisualPreviewPanel.Visible = availableWidth >= 180 and availableHeight >= 160

    local scaleObject = VisualPreviewPanel:FindFirstChildOfClass("UIScale")
    if scaleObject then
        scaleObject.Scale = scale
    end
end

local function makeEspPreviewWindow()
    if VisualPreviewPanel then
        VisualPreviewPanel:Destroy()
        VisualPreviewPanel = nil
    end

    local panel = create("Frame", {
        Name = "ESPPreviewWindow",
        Position = UDim2.fromOffset(633, 62),
        Size = UDim2.fromOffset(326, 298),
        BackgroundColor3 = Color3.fromRGB(29, 32, 40),
        BackgroundTransparency = 0.045,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 20,
    }, ScreenGui)
    VisualPreviewPanel = panel
    create("UIScale", {Scale = 1}, panel)
    corner(panel, 12)
    stroke(panel, COLORS.panelEdge, 0.72, 1)

    local top = create("Frame", {
        Name = "PreviewHeader",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
        ZIndex = 21,
    }, panel)

    local names = {"ESP", "Preview", "3D"}
    local widths = {20, 44, 20}
    local x = 13
    for index, name in ipairs(names) do
        local selectedName = name
        local tab = makeTextButton(top, selectedName, {
            Position = UDim2.fromOffset(x, 0),
            Size = UDim2.fromOffset(widths[index], 37),
            BackgroundTransparency = 1,
            TextColor3 = (UIState["Visuals.PreviewTab"] or "ESP") == selectedName and COLORS.bright or COLORS.muted,
            TextSize = 9,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 22,
        })
        tab.MouseButton1Click:Connect(function()
            for _, child in ipairs(top:GetChildren()) do
                if child:IsA("TextButton") then
                    child.TextColor3 = COLORS.muted
                end
            end
            tab.TextColor3 = COLORS.bright
            UIState["Visuals.PreviewTab"] = selectedName
        end)
        x = x + widths[index] + 8
    end

    create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 38),
        Size = UDim2.new(1, 0, 0, 1),
        ZIndex = 21,
    }, panel)

    local previewArea = create("Frame", {
        Name = "PreviewViewport",
        Position = UDim2.fromOffset(1, 39),
        Size = UDim2.new(1, -2, 1, -40),
        BackgroundColor3 = Color3.fromRGB(47, 49, 58),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 21,
    }, panel)

    local function block(name, position, size, color)
        local part = create("Frame", {
            Name = name,
            Position = position,
            Size = size,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, previewArea)
        corner(part, 5)
        create("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, color:Lerp(Color3.new(1, 1, 1), 0.13)),
                ColorSequenceKeypoint.new(1, color:Lerp(Color3.new(0, 0, 0), 0.12)),
            }),
        }, part)
        return part
    end

    local yellow = Color3.fromRGB(255, 211, 0)
    local blue = Color3.fromRGB(0, 119, 222)
    local green = Color3.fromRGB(117, 206, 0)

    block("LeftLeg", UDim2.fromOffset(126, 137), UDim2.fromOffset(43, 74), green)
    block("RightLeg", UDim2.fromOffset(169, 137), UDim2.fromOffset(43, 76), green)
    block("LeftArm", UDim2.fromOffset(91, 59), UDim2.fromOffset(45, 78), yellow)
    block("RightArm", UDim2.fromOffset(201, 59), UDim2.fromOffset(29, 78), yellow)
    block("Torso", UDim2.fromOffset(136, 60), UDim2.fromOffset(90, 77), blue)
    block("Head", UDim2.fromOffset(143, 25), UDim2.fromOffset(42, 41), yellow)

    for _, xEye in ipairs({155, 170}) do
        local eye = create("Frame", {
            Position = UDim2.fromOffset(xEye, 39),
            Size = UDim2.fromOffset(4, 6),
            BackgroundColor3 = Color3.fromRGB(30, 28, 20),
            BorderSizePixel = 0,
            ZIndex = 24,
        }, previewArea)
        corner(eye, 2)
    end

    local smile = label(previewArea, "⌣", 16, Color3.fromRGB(30, 28, 20), Enum.Font.GothamBold)
    smile.Position = UDim2.fromOffset(155, 43)
    smile.Size = UDim2.fromOffset(22, 16)
    smile.TextXAlignment = Enum.TextXAlignment.Center
    smile.ZIndex = 24

    local shade = create("Frame", {
        Name = "PreviewFloorShadow",
        Position = UDim2.fromOffset(104, 211),
        Size = UDim2.fromOffset(124, 8),
        BackgroundColor3 = Color3.fromRGB(10, 11, 14),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 21,
    }, previewArea)
    corner(shade, 12)

    updateVisualPreviewLayout()
    return panel
end

local function makeInfo(parent, text, y, height)
    local info = label(parent, text, 8, COLORS.muted)
    info.Position = UDim2.fromOffset(12, y)
    info.Size = UDim2.new(1, -24, 0, height or 24)
    info.TextWrapped = true
    info.TextYAlignment = Enum.TextYAlignment.Top
    return info
end

local function makeColumn(parent, name, xScale, widthScale)
    local column = create("Frame", {
        Name = name,
        BackgroundTransparency = 1,
        Position = UDim2.new(xScale, 0, 0, 0),
        Size = UDim2.new(widthScale, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)

    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
    }, column)

    return column
end

local function makeTwoColumnRoot(page)
    local columns = create("Frame", {
        Name = "Columns",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, page)

    local left = makeColumn(columns, "LeftColumn", 0, 0.488)
    local right = makeColumn(columns, "RightColumn", 0.506, 0.488)

    return left, right, columns
end

local function buildCombat(page)
    local left, right = makeTwoColumnRoot(page)

    local aimbot = makeCard(left, "Aimbot", 398, {"Prediction", "Smoothness", "FOV"})
    makeKey(aimbot, "rmb", 40)
    makeToggle(aimbot, "Enabled", 42)
    makeToggle(aimbot, "Team Check", 65)
    makeToggle(aimbot, "Visible Check", 88)
    makeToggle(aimbot, "Health Check", 111)
    makeToggle(aimbot, "Sticky Aim", 134)
    makeSlider(aimbot, "Distance", 155, 500, 10000, function(value) return tostring(value) end)
    makeSlider(aimbot, "Sensitivity", 188, 40, 250, function(value) return string.format("%.2f", value / 100) end)
    makeDropdown(aimbot, "Hit Part", 222, {"Head", "Upper Torso", "Humanoid Root Part"})
    makeDropdown(aimbot, "Aim Type", 275, {"Mouse", "Camera"})
    makeToggle(aimbot, "Rage Method", 329)
    makeDropdown(aimbot, "Type", 350, {"Camera Teleport", "Mouse Move"})

    local misc = makeCard(left, "Misc", 65)
    makeToggle(misc, "Resolver", 38)

    local silent = makeCard(right, "Silent Aim", 292, {"Prediction", "FOV"})
    makeKey(silent, "e", 40)
    makeToggle(silent, "Enabled", 42)
    makeToggle(silent, "Team Check", 65)
    makeToggle(silent, "Visible Check", 88)
    makeToggle(silent, "Health Check", 111)
    makeToggle(silent, "Sticky Aim", 134)
    makeSlider(silent, "Distance", 155, 500, 10000, function(value) return tostring(value) end)
    makeDropdown(silent, "Hit Part", 189, {"Head", "Upper Torso", "Humanoid Root Part"})
    makeDropdown(silent, "Method", 242, {"Experimental", "Raycast"})

    local trigger = makeCard(right, "Trigger Bot", 207)
    makeKey(trigger, "q", 35)
    makeToggle(trigger, "Enabled", 35)
    makeToggle(trigger, "Visible Check", 57)
    makeToggle(trigger, "Team Check", 79)
    makeSlider(trigger, "Hitbox Mul", 103, 100, 2000, function(value) return string.format("%.2f", value / 100) end)
    makeSlider(trigger, "Delay (ms)", 137, 1, 100, function(value) return tostring(value) end)
    makeSlider(trigger, "Release (ms)", 171, 10, 200, function(value) return tostring(value) end)
end

local function buildVisuals(page)
    local left, right = makeTwoColumnRoot(page)

    local esp = makeCard(left, "ESP", 332, {"Crosshair", "Misc", "Skies"})
    makeKey(esp, "none", 40)
    makeToggle(esp, "Enabled", 39)
    makeToggle(esp, "Team Check", 62)
    makeToggle(esp, "Visible Check", 85)
    makeColorSwatch(esp, Color3.fromRGB(106, 194, 246), 84, 2)
    makeColorSwatch(esp, Color3.fromRGB(238, 43, 55), 84, 1)
    makeToggle(esp, "Team Based Color", 108)
    makeToggle(esp, "Text Gradient", 131)
    makeToggle(esp, "Text Background", 154)
    makeToggle(esp, "Outline", 177)
    makeToggle(esp, "Glow", 200)
    makeToggle(esp, "Self ESP", 223)
    makeDropdown(esp, "Sizing Type", 245, {"Bounding", "Scale", "Pixel"})
    makeSlider(esp, "Render Distance", 291, 3000, 30000, function(value) return tostring(value) end)

    local box = makeCard(left, "Box", 135)
    makeToggle(box, "Enabled", 35)
    makeColorSwatch(box, Color3.fromRGB(245, 245, 247), 34, 1)
    makeToggle(box, "Fill Box", 58)
    makeDropdown(box, "Box Type", 80, {"2D", "Corner", "3D"})

    local name = makeCard(left, "Name", 113)
    makeToggle(name, "Enabled", 35)
    makeColorSwatch(name, Color3.fromRGB(245, 245, 247), 34, 1)
    makeDropdown(name, "Type", 58, {"Name", "Display Name", "Username"})

    local indicators = makeCard(right, "Indicators", 182, {"OOF Arrow", "Radar"})
    makeToggle(indicators, "Distance", 39)
    makeColorSwatch(indicators, Color3.fromRGB(245, 245, 247), 38, 1)
    makeToggle(indicators, "Equipped Item", 62)
    makeColorSwatch(indicators, Color3.fromRGB(245, 245, 247), 61, 1)
    makeToggle(indicators, "Skeleton", 85)
    makeColorSwatch(indicators, Color3.fromRGB(245, 245, 247), 84, 1)
    makeToggle(indicators, "Head Dot", 108)
    makeColorSwatch(indicators, Color3.fromRGB(245, 245, 247), 107, 1)
    makeToggle(indicators, "Head Dot Glow", 131)
    makeColorSwatch(indicators, Color3.fromRGB(245, 245, 247), 130, 1)
    makeToggle(indicators, "Profile Picture", 154)

    local health = makeCard(right, "Health", 158)
    makeToggle(health, "Health Bar", 40)
    makeColorSwatch(health, Color3.fromRGB(0, 239, 36), 39, 1)
    makeToggle(health, "Health Based", 63)
    makeToggle(health, "Health Text", 86)
    makeDropdown(health, "Text Pos", 104, {"Above Name", "Below Name", "Left", "Right"})

    local chams = makeCard(right, "Chams", 185)
    makeDropdown(chams, "Mode", 35, {"Default", "Visible", "Outline"})
    makeToggle(chams, "Enabled", 83)
    makeColorSwatch(chams, Color3.fromRGB(166, 169, 174), 82, 2)
    makeColorSwatch(chams, Color3.fromRGB(245, 245, 247), 82, 1)
    makeToggle(chams, "Filled", 106)
    makeDropdown(chams, "Rendering Type", 135, {"Static", "Animated", "Pulse"})

    local tracer = makeCard(right, "Tracer", 113)
    makeToggle(tracer, "Enabled", 35)
    makeColorSwatch(tracer, Color3.fromRGB(245, 245, 247), 34, 1)
    makeDropdown(tracer, "Origin", 58, {"Top", "Center", "Bottom"})

    makeEspPreviewWindow()
end

local function buildWorld(page)
    local left, right = makeTwoColumnRoot(page)

    local environment = makeCard(left, "Environment", 205, {"Lighting", "Atmosphere", "Effects"})
    makeToggle(environment, "Fullbright Preview", 39)
    makeToggle(environment, "Fog Preview", 62)
    makeToggle(environment, "Shadows Preview", 85)
    makeSlider(environment, "Clock Time", 112, 14, 24, function(value) return tostring(value) end)
    makeSlider(environment, "Brightness", 148, 50, 100, function(value) return string.format("%.1f", value / 10) end)

    local worldVisuals = makeCard(left, "World Visuals", 150)
    makeToggle(worldVisuals, "Show Markers", 39)
    makeToggle(worldVisuals, "Show Locations", 62)
    makeDropdown(worldVisuals, "Marker Style", 85, {"Default", "Minimal", "Detailed"})

    local atmosphere = makeCard(right, "Atmosphere", 180)
    makeToggle(atmosphere, "Enable Preview", 39)
    makeToggle(atmosphere, "Color Correction", 62)
    makeToggle(atmosphere, "Bloom Preview", 85)
    makeDropdown(atmosphere, "Preset", 108, {"Neutral", "Warm", "Cool", "Muted"})

    local detail = makeCard(right, "Detail Settings", 150)
    makeToggle(detail, "Show Particles", 39)
    makeToggle(detail, "Show Effects", 62)
    makeDropdown(detail, "Quality", 85, {"Low", "Medium", "High"})
end

local function buildCharacter(page)
    local left, right = makeTwoColumnRoot(page)

    local information = makeCard(left, "Character Preview", 185, {"Display", "Status", "Style"})
    makeToggle(information, "Show Character Info", 39)
    makeToggle(information, "Show Status", 62)
    makeToggle(information, "Show Equipped Items", 85)
    makeDropdown(information, "Info Layout", 108, {"Compact", "Expanded", "Minimal"})

    local camera = makeCard(left, "Camera Preview", 150)
    makeToggle(camera, "Show Camera Marker", 39)
    makeToggle(camera, "Show View Bounds", 62)
    makeSlider(camera, "View FOV", 89, 70, 120, function(value) return tostring(value) end)

    local display = makeCard(right, "Display", 180)
    makeToggle(display, "Show Nameplate", 39)
    makeToggle(display, "Show Health Preview", 62)
    makeToggle(display, "Show Distance", 85)
    makeDropdown(display, "Nameplate Style", 108, {"Default", "Minimal", "Compact"})

    local indicators = makeCard(right, "Indicators", 150)
    makeToggle(indicators, "Show State Icons", 39)
    makeToggle(indicators, "Show Equipment", 62)
    makeDropdown(indicators, "Icon Style", 85, {"Line", "Solid", "Classic"})
end

local function buildOptions(page)
    local left, right = makeTwoColumnRoot(page)

    local interface = makeCard(left, "Interface", 205, {"General", "Layout", "Input"})
    makeToggle(interface, "Show Watermark", 39)
    makeToggle(interface, "Show Keybind List", 62)
    makeToggle(interface, "Compact Mode", 85)
    makeToggle(interface, "Remember Tab", 108)
    makeSlider(interface, "UI Scale", 139, 100, 125, function(value) return string.format("%d%%", value) end)

    local input = makeCard(left, "Input", 150)
    makeToggle(input, "Menu Toggle Preview", 39)
    makeToggle(input, "Close On Escape", 62)
    makeDropdown(input, "Menu Key", 85, {"RightControl", "Insert", "Home"})

    local theme = makeCard(right, "Appearance", 180)
    makeDropdown(theme, "Theme", 39, {"Krypton Dark", "Graphite", "Midnight"})
    makeDropdown(theme, "Accent", 92, {"Silver", "Blue", "Purple", "Green"})

    local notices = makeCard(right, "Notifications", 150)
    makeToggle(notices, "Show Notifications", 39)
    makeToggle(notices, "Compact Notifications", 62)
    makeDropdown(notices, "Position", 85, {"Bottom Right", "Top Right", "Bottom Left"})
end

local function buildConfigs(page)
    local left, right = makeTwoColumnRoot(page)

    local presets = makeCard(left, "Configurations", 180, {"Local", "Recent", "Saved"})
    makeDropdown(presets, "Selected Config", 39, {"Default", "Minimal", "Tournament"})
    makeInfo(presets, "Configuration controls are local preview state only.", 86, 24)
    makeActionButton(presets, "Load Preview", 119, function()
        UIState[CurrentTab .. ".LastAction"] = "Load Preview"
    end)
    makeActionButton(presets, "Reset Preview Values", 150, function()
        UIState = {}
        closePopup()
        showTab("Configs")
    end)

    local createConfig = makeCard(left, "Create Configuration", 118)
    makeInfo(createConfig, "Use the selector above to switch the displayed preset.", 39, 30)
    makeActionButton(createConfig, "Create Preview Entry", 78, function()
        UIState[CurrentTab .. ".LastAction"] = "Create Preview Entry"
    end)

    local details = makeCard(right, "Configuration Details", 180)
    makeInfo(details, "Krypton preview\nLocal interface settings\nNo files are written.", 39, 52)
    makeDropdown(details, "Format", 100, {"Default", "Compact", "Full"})
    makeToggle(details, "Remember Selection", 151)

    local management = makeCard(right, "Management", 118)
    makeToggle(management, "Show Config Names", 39)
    makeToggle(management, "Confirm Reset", 62)
end

local function buildNPC(page)
    local left, right = makeTwoColumnRoot(page)

    local npcVisuals = makeCard(left, "NPC Visuals", 190, {"Display", "Filters", "Style"})
    makeToggle(npcVisuals, "Enabled", 39)
    makeToggle(npcVisuals, "Names", 62)
    makeToggle(npcVisuals, "Boxes", 85)
    makeToggle(npcVisuals, "Health Preview", 108)
    makeDropdown(npcVisuals, "Display Mode", 135, {"Default", "Compact", "Detailed"})

    local npcFilters = makeCard(left, "NPC Filters", 150)
    makeToggle(npcFilters, "Include Neutral", 39)
    makeToggle(npcFilters, "Show Distances", 62)
    makeDropdown(npcFilters, "Category", 85, {"All", "Hostile", "Friendly"})

    local npcOptions = makeCard(right, "Options", 180)
    makeToggle(npcOptions, "Show Indicators", 39)
    makeToggle(npcOptions, "Show Health", 62)
    makeToggle(npcOptions, "Show Names", 85)
    makeDropdown(npcOptions, "Indicator Style", 108, {"Line", "Dot", "Box"})

    local npcPreview = makeCard(right, "Preview", 150)
    makeToggle(npcPreview, "Show Preview", 39)
    makeToggle(npcPreview, "Use Team Colors", 62)
    makeDropdown(npcPreview, "Preview Style", 85, {"Standard", "Minimal"})
end

local function buildTeams(page)
    local left, right = makeTwoColumnRoot(page)

    local teamDisplay = makeCard(left, "Team Display", 190, {"Names", "Colors", "Indicators"})
    makeToggle(teamDisplay, "Show Team Names", 39)
    makeToggle(teamDisplay, "Show Team Colors", 62)
    makeToggle(teamDisplay, "Show Team Icons", 85)
    makeToggle(teamDisplay, "Highlight Teammates", 108)
    makeDropdown(teamDisplay, "Color Style", 135, {"Default", "Soft", "High Contrast"})

    local teamFilter = makeCard(left, "Team Filters", 150)
    makeToggle(teamFilter, "Include Allies", 39)
    makeToggle(teamFilter, "Include Enemies", 62)
    makeDropdown(teamFilter, "Filter Mode", 85, {"All Teams", "Selected", "Current Team"})

    local teamOptions = makeCard(right, "Options", 180)
    makeToggle(teamOptions, "Show Team List", 39)
    makeToggle(teamOptions, "Show Player Count", 62)
    makeToggle(teamOptions, "Compact Team Rows", 85)
    makeDropdown(teamOptions, "List Position", 108, {"Left", "Right", "Auto"})

    local teamPreview = makeCard(right, "Preview", 150)
    makeToggle(teamPreview, "Show Preview", 39)
    makeToggle(teamPreview, "Remember Selection", 62)
    makeDropdown(teamPreview, "Preview Style", 85, {"Standard", "Compact"})
end

local TABS = {
    "Combat",
    "Visuals",
    "World",
    "Character",
    "Options",
    "Configs",
    "NPC",
    "Teams",
}

local TAB_LABELS = {
    Combat = "⚔  Combat",
    Visuals = "◉  Visuals",
    World = "◉  World",
    Character = "♙  Character",
    Options = "☷  Options",
    Configs = "▧  Configs",
    NPC = "♟  NPC",
    Teams = "♧  Teams",
}

local TAB_WIDTHS = {
    Combat = 58,
    Visuals = 56,
    World = 52,
    Character = 74,
    Options = 54,
    Configs = 56,
    NPC = 48,
    Teams = 49,
}

local TAB_BUILDERS = {
    Combat = buildCombat,
    Visuals = buildVisuals,
    World = buildWorld,
    Character = buildCharacter,
    Options = buildOptions,
    Configs = buildConfigs,
    NPC = buildNPC,
    Teams = buildTeams,
}

local TabButtons = {}
local CurrentPage = nil

showTab = function(tabName)
    closePopup()
    ActiveSliderUpdate = nil
    KeybindCapture = nil
    if VisualPreviewPanel then
        VisualPreviewPanel:Destroy()
        VisualPreviewPanel = nil
    end
    CurrentTab = tabName

    if CurrentPage then
        CurrentPage:Destroy()
        CurrentPage = nil
    end

    for name, button in pairs(TabButtons) do
        local active = name == tabName
        tween(button, 0.1, {
            BackgroundColor3 = active and Color3.fromRGB(57, 61, 72) or COLORS.panel,
            TextColor3 = active and COLORS.bright or COLORS.muted,
        })
    end

    CurrentPage = create("ScrollingFrame", {
        Name = tabName .. "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COLORS.muted,
        ScrollBarImageTransparency = 0.25,
    }, Content)

    TAB_BUILDERS[tabName](CurrentPage)
end

for index, tabName in ipairs(TABS) do
    local tabButton = makeTextButton(TabBar, TAB_LABELS[tabName], {
        Name = tabName .. "Tab",
        BackgroundColor3 = COLORS.panel,
        BackgroundTransparency = 0.05,
        LayoutOrder = index,
        Size = UDim2.fromOffset(TAB_WIDTHS[tabName], 25),
        TextColor3 = COLORS.muted,
        TextSize = 9,
        Font = Enum.Font.GothamSemibold,
    })

    corner(tabButton, 5)
    TabButtons[tabName] = tabButton

    local selectedName = tabName
    tabButton.MouseButton1Click:Connect(function()
        showTab(selectedName)
    end)
end

showTab("Combat")

connect(UserInputService.InputBegan, function(input, gameProcessed)
    if KeybindCapture then
        local capturedName = nil

        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
            capturedName = input.KeyCode.Name
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            capturedName = "Mouse1"
        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
            capturedName = "Mouse2"
        end

        if capturedName then
            local capture = KeybindCapture
            UIState[capture.StateKey] = capturedName
            capture.Button.Text = capturedName
            capture.Button.TextColor3 = COLORS.text
            KeybindCapture = nil
            return
        end
    end

    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightControl then
        if Main.Visible then
            closePopup()
        end
        Main.Visible = not Main.Visible
    end
end)

connect(UserInputService.InputChanged, function(input)
    if ActiveSliderUpdate then
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            ActiveSliderUpdate(UserInputService:GetMouseLocation().X)
        elseif input.UserInputType == Enum.UserInputType.Touch then
            ActiveSliderUpdate(input.Position.X)
        end
    end

    if Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - DragStart
        Main.Position = UDim2.new(
            DragPosition.X.Scale,
            DragPosition.X.Offset + delta.X,
            DragPosition.Y.Scale,
            DragPosition.Y.Offset + delta.Y
        )
        Shadow.Position = UDim2.new(
            Main.Position.X.Scale,
            Main.Position.X.Offset - 22,
            Main.Position.Y.Scale,
            Main.Position.Y.Offset - 22
        )
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
        ActiveSliderUpdate = nil
    end
end)

connect(Header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        DragPosition = Main.Position
    end
end)

connect(Header.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

local menuScale = create("UIScale", {
    Name = "ResponsiveScale",
    Scale = 1,
}, Main)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local widthScale = (viewport.X - 24) / 520
    local heightScale = (viewport.Y - 24) / 835
    menuScale.Scale = math.clamp(math.min(1, widthScale, heightScale), 0.55, 1)

    local scaledWidth = 520 * menuScale.Scale
    local scaledHeight = 835 * menuScale.Scale
    Shadow.Size = UDim2.fromOffset(scaledWidth + 44, scaledHeight + 44)
    Shadow.Position = UDim2.new(
        Main.Position.X.Scale,
        Main.Position.X.Offset - 22,
        Main.Position.Y.Scale,
        Main.Position.Y.Offset - 22
    )

    updateVisualPreviewLayout()
end

updateScale()

local camera = workspace.CurrentCamera
if camera then
    connect(camera:GetPropertyChangedSignal("ViewportSize"), updateScale)
end

Environment.__KryptonCleanup = function()
    closePopup()

    for _, connection in ipairs(Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

print("[Krypton] Matcha-inspired visual interface loaded.")
print("[Krypton] All modules are interface-only; no gameplay actions are connected.")
