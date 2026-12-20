--[[
    Krypton UI Preview
    Standalone Roblox Lua interface recreation.
    All settings in this file are visual-only local UI state.
    No game targeting, automation, memory access, remotes, or combat behavior.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local COLORS = {
    panel = Color3.fromRGB(26, 29, 37),
    card = Color3.fromRGB(48, 51, 61),
    cardTop = Color3.fromRGB(55, 58, 68),
    control = Color3.fromRGB(61, 65, 75),
    controlDark = Color3.fromRGB(43, 46, 55),
    text = Color3.fromRGB(190, 192, 201),
    bright = Color3.fromRGB(229, 230, 235),
    muted = Color3.fromRGB(112, 116, 127),
    border = Color3.fromRGB(76, 80, 91),
    accent = Color3.fromRGB(190, 194, 205),
}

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
local oldGui = GUI_PARENT:FindFirstChild("KryptonPreview")
if oldGui then
    oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KryptonPreview"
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
    }, parent)
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or COLORS.text,
        TextSize = size or 10,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

local Main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(0.055, 0, 0.057, 0),
    Size = UDim2.fromOffset(520, 835),
    BackgroundColor3 = COLORS.panel,
    BackgroundTransparency = 0.035,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
corner(Main, 13)
stroke(Main, Color3.fromRGB(105, 109, 122), 0.72, 1)

local Shadow = create("ImageLabel", {
    Name = "Shadow",
    BackgroundTransparency = 1,
    Image = "rbxassetid://6014261993",
    ImageColor3 = Color3.new(0, 0, 0),
    ImageTransparency = 0.42,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    Position = UDim2.new(0, -22, 0, -22),
    Size = UDim2.new(1, 44, 1, 44),
    ZIndex = 0,
}, Main)
Main.ZIndex = 1

local Header = create("Frame", {
    Name = "Header",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 57),
}, Main)

local Brand = label(Header, "Krypton", 11, COLORS.bright, Enum.Font.GothamSemibold)
Brand.Position = UDim2.fromOffset(15, 12)
Brand.Size = UDim2.fromOffset(65, 16)

local InterfaceText = label(Header, "Interface", 10, COLORS.muted)
InterfaceText.Position = UDim2.fromOffset(79, 12)
InterfaceText.Size = UDim2.fromOffset(48, 16)

local Standard = create("TextLabel", {
    BackgroundColor3 = COLORS.controlDark,
    BackgroundTransparency = 0.08,
    Position = UDim2.fromOffset(135, 13),
    Size = UDim2.fromOffset(47, 15),
    Text = "Standard",
    TextColor3 = COLORS.text,
    TextSize = 9,
    Font = Enum.Font.Gotham,
    BorderSizePixel = 0,
}, Header)
corner(Standard, 4)
stroke(Standard, COLORS.border, 0.6, 1)

local Profile = label(Header, "holikozz", 9, COLORS.muted)
Profile.AnchorPoint = Vector2.new(1, 0)
Profile.Position = UDim2.new(1, -15, 0, 13)
Profile.Size = UDim2.fromOffset(70, 15)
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
    Position = UDim2.fromOffset(10, 57),
    Size = UDim2.new(1, -20, 0, 39),
}, Main)

local TabLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, TabBar)

local Content = create("Frame", {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(10, 99),
    Size = UDim2.new(1, -20, 1, -133),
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

local LinkText = label(Footer, "krypton / preview", 8, COLORS.muted)
LinkText.AnchorPoint = Vector2.new(0.5, 0)
LinkText.Position = UDim2.new(0.5, 0, 0, 5)
LinkText.Size = UDim2.fromOffset(110, 15)
LinkText.TextXAlignment = Enum.TextXAlignment.Center

local Build = label(Footer, "Build: Dec 19 2026", 8, COLORS.muted)
Build.AnchorPoint = Vector2.new(1, 0)
Build.Position = UDim2.new(1, -14, 0, 5)
Build.Size = UDim2.fromOffset(110, 15)
Build.TextXAlignment = Enum.TextXAlignment.Right

local function makeCard(parent, title, height)
    local card = create("Frame", {
        BackgroundColor3 = COLORS.card,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height),
    }, parent)
    corner(card, 10)
    stroke(card, Color3.fromRGB(100, 104, 117), 0.84, 1)

    local heading = label(card, title, 10, COLORS.bright, Enum.Font.GothamSemibold)
    heading.Position = UDim2.fromOffset(12, 9)
    heading.Size = UDim2.new(1, -24, 0, 17)
    return card
end

local function makeToggle(parent, text, y)
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 16),
    }, parent)

    local button = create("TextButton", {
        BackgroundColor3 = Color3.fromRGB(83, 87, 98),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Text = "",
        Size = UDim2.fromOffset(15, 15),
        AutoButtonColor = false,
    }, row)
    corner(button, 5)
    stroke(button, Color3.fromRGB(130, 134, 146), 0.72, 1)

    local indicator = create("Frame", {
        BackgroundColor3 = COLORS.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(7, 7),
    }, button)
    corner(indicator, 2)

    local textLabel = label(row, text, 9, COLORS.text)
    textLabel.Position = UDim2.fromOffset(23, 0)
    textLabel.Size = UDim2.new(1, -23, 1, 0)

    local enabled = false
    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled and Color3.fromRGB(112, 117, 131) or Color3.fromRGB(83, 87, 98),
        }):Play()
        indicator.BackgroundTransparency = enabled and 0 or 1
    end)
    return row
end

local function makeKey(parent, text, y)
    local chip = create("TextLabel", {
        BackgroundColor3 = Color3.fromRGB(65, 69, 80),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -48, 0, y),
        Size = UDim2.fromOffset(36, 18),
        Text = text,
        TextColor3 = COLORS.text,
        TextSize = 9,
        Font = Enum.Font.Gotham,
    }, parent)
    corner(chip, 8)
    stroke(chip, COLORS.border, 0.55, 1)
    return chip
end

local function makeSlider(parent, title, y, initialValue, maxValue, formatValue)
    local wrap = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 29),
    }, parent)

    local titleLabel = label(wrap, title, 9, COLORS.text)
    titleLabel.Position = UDim2.fromOffset(0, 0)
    titleLabel.Size = UDim2.new(1, -48, 0, 12)

    local valueLabel = label(wrap, formatValue(initialValue), 9, COLORS.bright)
    valueLabel.AnchorPoint = Vector2.new(1, 0)
    valueLabel.Position = UDim2.new(1, 0, 0, 0)
    valueLabel.Size = UDim2.fromOffset(44, 12)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = create("TextButton", {
        BackgroundColor3 = Color3.fromRGB(83, 87, 98),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Position = UDim2.fromOffset(0, 18),
        Size = UDim2.new(1, 0, 0, 5),
    }, wrap)
    corner(track, 4)

    local fill = create("Frame", {
        BackgroundColor3 = Color3.fromRGB(194, 197, 207),
        BorderSizePixel = 0,
        Size = UDim2.new(math.clamp(initialValue / maxValue, 0, 1), 0, 1, 0),
    }, track)
    corner(fill, 4)

    local dragging = false
    local function setFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local ratio = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        local value = math.floor(ratio * maxValue + 0.5)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        valueLabel.Text = formatValue(value)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return wrap
end

local function makeDropdown(parent, title, y, options)
    local wrap = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(11, y),
        Size = UDim2.new(1, -22, 0, 43),
    }, parent)

    local titleLabel = label(wrap, title, 9, COLORS.text)
    titleLabel.Size = UDim2.new(1, 0, 0, 13)

    local selected = 1
    local button = create("TextButton", {
        BackgroundColor3 = COLORS.control,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 25),
        Text = "",
        AutoButtonColor = false,
    }, wrap)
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

    button.MouseButton1Click:Connect(function()
        selected = selected % #options + 1
        value.Text = options[selected]
    end)
    return wrap
end

local function makeColumn(parent, xScale, widthScale)
    local column = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(xScale, 0, 0, 0),
        Size = UDim2.new(widthScale, 0, 1, 0),
    }, parent)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
    }, column)
    return column
end

local function buildCombat(page)
    local columns = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
    }, page)

    local left = makeColumn(columns, 0, 0.495)
    local right = makeColumn(columns, 0.505, 0.495)

    local aimbot = makeCard(left, "Aimbot", 398)
    makeKey(aimbot, "rmb", 40)
    makeToggle(aimbot, "Enabled", 39)
    makeToggle(aimbot, "Team Check", 62)
    makeToggle(aimbot, "Visible Check", 85)
    makeToggle(aimbot, "Health Check", 108)
    makeToggle(aimbot, "Sticky Aim", 131)
    makeSlider(aimbot, "Distance", 155, 500, 1000, function(v) return tostring(v) end)
    makeSlider(aimbot, "Sensitivity", 188, 40, 100, function(v) return string.format("%.2f", v / 100) end)
    makeDropdown(aimbot, "Hit Part", 222, {"Head", "Upper Torso", "Humanoid Root Part"})
    makeDropdown(aimbot, "Aim Type", 275, {"Mouse", "Camera"})
    makeToggle(aimbot, "Rage Method", 329)
    makeDropdown(aimbot, "Type", 350, {"Camera Teleport", "Mouse Move"})

    local misc = makeCard(left, "Misc", 65)
    makeToggle(misc, "Resolver", 38)

    local silent = makeCard(right, "Silent Aim", 292)
    makeKey(silent, "e", 40)
    makeToggle(silent, "Enabled", 39)
    makeToggle(silent, "Team Check", 62)
    makeToggle(silent, "Visible Check", 85)
    makeToggle(silent, "Health Check", 108)
    makeToggle(silent, "Sticky Aim", 131)
    makeSlider(silent, "Distance", 155, 500, 1000, function(v) return tostring(v) end)
    makeDropdown(silent, "Hit Part", 189, {"Head", "Upper Torso", "Humanoid Root Part"})
    makeDropdown(silent, "Method", 242, {"Experimental", "Raycast"})

    local trigger = makeCard(right, "Trigger Bot", 207)
    makeKey(trigger, "q", 35)
    makeToggle(trigger, "Enabled", 35)
    makeToggle(trigger, "Visible Check", 57)
    makeToggle(trigger, "Team Check", 79)
    makeSlider(trigger, "Hitbox Mul", 103, 100, 200, function(v) return string.format("%.2f", v / 100) end)
    makeSlider(trigger, "Delay (ms)", 137, 1, 100, function(v) return tostring(v) end)
    makeSlider(trigger, "Release (ms)", 171, 10, 100, function(v) return tostring(v) end)
end

local function buildPreviewPage(page, tabName)
    local grid = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
    }, page)
    local left = makeColumn(grid, 0, 0.495)
    local right = makeColumn(grid, 0.505, 0.495)

    local cardA = makeCard(left, tabName .. " Settings", 190)
    makeToggle(cardA, "Enabled", 39)
    makeToggle(cardA, "Show Indicators", 62)
    makeToggle(cardA, "Team Check", 85)
    makeDropdown(cardA, "Display Mode", 112, {"Default", "Compact", "Detailed"})
    local cardB = makeCard(left, "Additional", 118)
    makeToggle(cardB, "Use Custom Color", 39)
    makeToggle(cardB, "Respect Visibility", 62)

    local cardC = makeCard(right, "Appearance", 150)
    makeDropdown(cardC, "Style", 39, {"Standard", "Minimal", "Classic"})
    makeDropdown(cardC, "Accent", 92, {"Silver", "Blue", "Purple"})
    local cardD = makeCard(right, "Preview Options", 118)
    makeToggle(cardD, "Show Preview", 39)
    makeToggle(cardD, "Remember Selection", 62)
end

local TABS = {"Combat", "Visuals", "World", "Character", "Options", "Configs", "NPC", "Teams"}
local tabButtons = {}
local currentPage

local function showTab(tabName)
    if currentPage then
        currentPage:Destroy()
        currentPage = nil
    end

    for name, button in pairs(tabButtons) do
        local active = name == tabName
        button.BackgroundColor3 = active and Color3.fromRGB(57, 61, 72) or COLORS.panel
        button.TextColor3 = active and COLORS.bright or COLORS.muted
    end

    currentPage = create("ScrollingFrame", {
        Name = tabName .. "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COLORS.muted,
    }, Content)

    if tabName == "Combat" then
        buildCombat(currentPage)
    else
        buildPreviewPage(currentPage, tabName)
    end
end

for index, tabName in ipairs(TABS) do
    local tabButton = create("TextButton", {
        Name = tabName .. "Tab",
        BackgroundColor3 = COLORS.panel,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        LayoutOrder = index,
        Size = UDim2.fromOffset(tabName == "Character" and 75 or 57, 25),
        Text = tabName == "Combat" and "⚔  Combat"
            or tabName == "Visuals" and "◉  Visuals"
            or tabName == "World" and "◉  World"
            or tabName == "Character" and "♙  Character"
            or tabName == "Options" and "☷  Options"
            or tabName == "Configs" and "▧  Configs"
            or tabName == "NPC" and "♟  NPC"
            or "♧  Teams",
        TextColor3 = COLORS.muted,
        TextSize = 9,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false,
    }, TabBar)
    corner(tabButton, 5)
    tabButtons[tabName] = tabButton
    local selectedName = tabName
    tabButton.MouseButton1Click:Connect(function()
        showTab(selectedName)
    end)
end

showTab("Combat")

-- Drag the window from its header, without blocking tab controls.
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Scale down the panel on smaller viewports to keep the complete menu on screen.
local camera = workspace.CurrentCamera
if camera then
    local viewport = camera.ViewportSize
    local scale = math.min(1, (viewport.X - 24) / 560, (viewport.Y - 24) / 875)
    local uiScale = create("UIScale", {
        Scale = math.max(0.62, scale),
    }, Main)
end

print("[Krypton] Visual-only interface loaded.")
