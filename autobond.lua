
--[[
    DRX HUB | DEAD RAILS
    Developer : Ralz
    Version   : 1.0 UI Preview
    Theme     : Blue / Modern
    UI ONLY - Gameplay actions are placeholders
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- GUI ROOT
local gui = Instance.new("ScreenGui")
gui.Name = "DRX_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local parent = playerGui
pcall(function()
    if gethui then
        parent = gethui()
    else
        parent = CoreGui
    end
end)

gui.Parent = parent

-- COLORS
local BLUE = Color3.fromRGB(25, 125, 255)
local DARK = Color3.fromRGB(9, 15, 29)
local PANEL = Color3.fromRGB(15, 25, 44)
local LIGHT = Color3.fromRGB(180, 210, 255)
local WHITE = Color3.fromRGB(245, 249, 255)

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = transparency or 0
    s.Thickness = 1
    s.Parent = obj
end

local function tween(obj, props, time)
    TweenService:Create(
        obj,
        TweenInfo.new(time or 0.3, Enum.EasingStyle.Quart),
        props
    ):Play()
end

-- LOADING SCREEN
local loading = Instance.new("Frame")
loading.Size = UDim2.fromScale(1, 1)
loading.BackgroundColor3 = DARK
loading.Parent = gui

local logo = Instance.new("ImageLabel")
logo.Size = UDim2.fromOffset(110, 110)
logo.Position = UDim2.new(0.5, -55, 0.28, 0)
logo.BackgroundTransparency = 1
logo.Image = "rbxassetid://0" -- Ganti dengan ID logo DRX
logo.ScaleType = Enum.ScaleType.Fit
logo.Parent = loading

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 18)
logoCorner.Parent = logo

local brand = Instance.new("TextLabel")
brand.Size = UDim2.new(1, 0, 0, 45)
brand.Position = UDim2.new(0, 0, 0.48, 0)
brand.BackgroundTransparency = 1
brand.Text = "DRX HUB"
brand.TextColor3 = WHITE
brand.TextSize = 32
brand.Font = Enum.Font.GothamBlack
brand.Parent = loading

local horse = Instance.new("TextLabel")
horse.Size = UDim2.fromOffset(65, 55)
horse.Position = UDim2.new(0, -70, 0.65, 0)
horse.BackgroundTransparency = 1
horse.Text = "🐎"
horse.TextSize = 38
horse.Parent = loading

local barBack = Instance.new("Frame")
barBack.Size = UDim2.new(0.55, 0, 0, 6)
barBack.Position = UDim2.new(0.225, 0, 0.78, 0)
barBack.BackgroundColor3 = PANEL
barBack.Parent = loading
corner(barBack, 10)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0, 0, 1, 0)
bar.BackgroundColor3 = BLUE
bar.Parent = barBack
corner(bar, 10)

local loadingText = Instance.new("TextLabel")
loadingText.Size = UDim2.new(1, 0, 0, 30)
loadingText.Position = UDim2.new(0, 0, 0.82, 0)
loadingText.BackgroundTransparency = 1
loadingText.Text = "INITIALIZING DRX..."
loadingText.TextColor3 = LIGHT
loadingText.TextSize = 12
loadingText.Font = Enum.Font.GothamMedium
loadingText.Parent = loading

-- Horse animation
task.spawn(function()
    while loading.Parent do
        horse.Position = UDim2.new(0, -70, 0.65, 0)
        tween(horse, {
            Position = UDim2.new(1, 10, 0.65, 0)
        }, 2.3)
        task.wait(2.4)
    end
end)

tween(bar, {Size = UDim2.new(1, 0, 1, 0)}, 3)
task.wait(3.2)

-- MAIN WINDOW
loading:Destroy()

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(760, 460)
main.Position = UDim2.new(0.5, -380, 0.5, -230)
main.BackgroundColor3 = DARK
main.Parent = gui
corner(main, 16)
stroke(main, BLUE, 0.35)

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = main

-- RESPONSIVE SCALE
local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        scale.Scale = math.clamp(
            math.min(camera.ViewportSize.X / 790,
            camera.ViewportSize.Y / 490),
            0.55, 1
        )
    end
end
updateScale()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 65)
header.BackgroundColor3 = PANEL
header.Parent = main
corner(header, 16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 190, 1, 0)
title.Position = UDim2.fromOffset(20, 0)
title.BackgroundTransparency = 1
title.Text = "DRX HUB"
title.TextColor3 = WHITE
title.TextSize = 23
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local developer = Instance.new("TextLabel")
developer.Size = UDim2.fromOffset(180, 30)
developer.Position = UDim2.new(1, -260, 0, 17)
developer.BackgroundTransparency = 1
developer.Text = "DEVELOPER  |  RALZ"
developer.TextColor3 = LIGHT
developer.TextSize = 11
developer.Font = Enum.Font.GothamBold
developer.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -48, 0, 15)
close.BackgroundColor3 = Color3.fromRGB(170, 45, 60)
close.Text = "X"
close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = header
corner(close, 9)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- SIDEBAR
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 205, 1, -80)
sidebar.Position = UDim2.fromOffset(10, 72)
sidebar.BackgroundColor3 = PANEL
sidebar.Parent = main
corner(sidebar, 12)

local greeting = Instance.new("TextLabel")
greeting.Size = UDim2.new(1, -20, 0, 65)
greeting.Position = UDim2.fromOffset(10, 10)
greeting.BackgroundTransparency = 1
greeting.Text = "Welcome back!\n" .. player.DisplayName
greeting.TextColor3 = WHITE
greeting.TextSize = 15
greeting.Font = Enum.Font.GothamBold
greeting.TextXAlignment = Enum.TextXAlignment.Left
greeting.Parent = sidebar

local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -20, 0, 25)
menuTitle.Position = UDim2.fromOffset(10, 82)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "MAIN MENU"
menuTitle.TextColor3 = BLUE
menuTitle.TextSize = 11
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Parent = sidebar

-- CONTENT
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -230, 1, -80)
content.Position = UDim2.fromOffset(220, 72)
content.BackgroundColor3 = PANEL
content.Parent = main
corner(content, 12)

local pageTitle = Instance.new("TextLabel")
pageTitle.Size = UDim2.new(1, -35, 0, 50)
pageTitle.Position = UDim2.fromOffset(18, 12)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "Dashboard"
pageTitle.TextColor3 = WHITE
pageTitle.TextSize = 22
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = content

local pageDescription = Instance.new("TextLabel")
pageDescription.Size = UDim2.new(1, -35, 0, 30)
pageDescription.Position = UDim2.fromOffset(18, 57)
pageDescription.BackgroundTransparency = 1
pageDescription.Text = "Welcome to DRX Hub."
pageDescription.TextColor3 = LIGHT
pageDescription.TextSize = 12
pageDescription.Font = Enum.Font.Gotham
pageDescription.TextXAlignment = Enum.TextXAlignment.Left
pageDescription.Parent = content

-- EMPTY PAGE
local empty = Instance.new("TextLabel")
empty.Size = UDim2.new(1, -30, 1, -120)
empty.Position = UDim2.fromOffset(15, 105)
empty.BackgroundTransparency = 1
empty.Text = "DRX HUB\n\nSelect a menu on the left."
empty.TextColor3 = Color3.fromRGB(110, 140, 180)
empty.TextSize = 19
empty.Font = Enum.Font.GothamBold
empty.Parent = content

-- LANGUAGE
local language = "ID"

local translations = {
    ID = {
        hello = "Selamat datang!",
        menu = "MENU UTAMA",
        dashboard = "Menu Utama",
        settings = "Pengaturan",
        description = "Pilih fitur di sebelah kiri.",
        names = {
            "Auto Farm Bond",
            "Auto Win Dead Rails",
            "Auto Infinite Coin",
            "Bring Item",
        }
    },
    EN = {
        hello = "Welcome back!",
        menu = "MAIN MENU",
        dashboard = "Dashboard",
        settings = "Settings",
        description = "Select a feature on the left.",
        names = {
            "Auto Farm Bond",
            "Auto Win Dead Rails",
            "Auto Infinite Coin",
            "Bring Item",
        }
    }
}

local function setPage(name, description)
    pageTitle.Text = name
    pageDescription.Text = description
    empty.Text = "DRX HUB\n\n" .. name
end

local function createButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = DARK
    button.Text = "  " .. text
    button.TextColor3 = LIGHT
    button.TextSize = 12
    button.Font = Enum.Font.GothamMedium
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = sidebar
    corner(button, 8)

    button.MouseEnter:Connect(function()
        tween(button, {BackgroundColor3 = BLUE}, 0.2)
    end)

    button.MouseLeave:Connect(function()
        tween(button, {BackgroundColor3 = DARK}, 0.2)
    end)

    button.MouseButton1Click:Connect(callback)
    return button
end

local function refreshLanguage()
    local t = translations[language]

    greeting.Text = t.hello .. "\n" .. player.DisplayName
    menuTitle.Text = t.menu
    pageTitle.Text = t.dashboard
    pageDescription.Text = t.description
    empty.Text = "DRX HUB\n\n" .. t.dashboard

    for i, button in ipairs(featureButtons) do
        button.Text = "  " .. t.names[i]
    end
end

featureButtons = {}

for i, feature in ipairs(translations.ID.names) do
    local button = createButton(feature, 115 + ((i-1) * 46), function()
        setPage(feature, "UI Preview - No gameplay action connected.")
    end)
    table.insert(featureButtons, button)
end

createButton("⚙  Settings", 315, function()
    setPage("Settings", "Language / Bahasa")
end)

local langButton = Instance.new("TextButton")
langButton.Size = UDim2.new(1, -20, 0, 35)
langButton.Position = UDim2.fromOffset(10, 360)
langButton.BackgroundColor3 = BLUE
langButton.Text = "Language: Indonesia"
langButton.TextColor3 = WHITE
langButton.TextSize = 12
langButton.Font = Enum.Font.GothamBold
langButton.Parent = sidebar
corner(langButton, 8)

langButton.MouseButton1Click:Connect(function()
    language = language == "ID" and "EN" or "ID"
    langButton.Text = language == "ID"
        and "Language: Indonesia"
        or "Language: English"
    refreshLanguage()
end)

print("DRX HUB UI Loaded | Developer Ralz")
