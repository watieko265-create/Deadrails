
--==================================================
-- DRX HUB V2.0 | DEAD RAILS
-- Developer: Ralz
-- Modern Blue UI
-- UI ONLY - GAMEPLAY PLACEHOLDERS
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CONFIG
local LOGO_ID = "YOUR_ROBLOX_IMAGE_ID"

local C = {
    Background = Color3.fromRGB(7, 13, 27),
    Panel = Color3.fromRGB(13, 25, 45),
    Card = Color3.fromRGB(18, 35, 61),
    Blue = Color3.fromRGB(30, 125, 255),
    LightBlue = Color3.fromRGB(75, 165, 255),
    White = Color3.fromRGB(245, 249, 255),
    Gray = Color3.fromRGB(150, 174, 205),
    Green = Color3.fromRGB(55, 205, 145),
    Red = Color3.fromRGB(210, 65, 75)
}

-- CLEAN OLD GUI
local old = PlayerGui:FindFirstChild("DRX_HUB")
if old then old:Destroy() end

-- ROOT
local Gui = Instance.new("ScreenGui")
Gui.Name = "DRX_HUB"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = PlayerGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function outline(obj, color, transparency)
    create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1
    }, obj)
end

local function animate(obj, properties, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quart,
        Enum.EasingDirection.Out),
        properties
    ):Play()
end

--==================================================
-- LOADING SCREEN
--==================================================

local Loading = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0
}, Gui)

local LoadLogo = create("ImageLabel", {
    Size = UDim2.fromOffset(115, 115),
    Position = UDim2.new(0.5, -57, 0.25, 0),
    BackgroundTransparency = 1,
    Image = "rbxassetid://" .. LOGO_ID,
    ScaleType = Enum.ScaleType.Fit
}, Loading)

local LoadTitle = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 50),
    Position = UDim2.new(0, 0, 0.48, 0),
    BackgroundTransparency = 1,
    Text = "DRX HUB",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 34
}, Loading)

local Horse = create("TextLabel", {
    Size = UDim2.fromOffset(65, 55),
    Position = UDim2.new(0, -70, 0.63, 0),
    BackgroundTransparency = 1,
    Text = "🐎",
    TextSize = 38
}, Loading)

local LoadInfo = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 25),
    Position = UDim2.new(0, 0, 0.77, 0),
    BackgroundTransparency = 1,
    Text = "INITIALIZING DRX SYSTEM...",
    TextColor3 = C.Gray,
    Font = Enum.Font.GothamMedium,
    TextSize = 11
}, Loading)

local BarBack = create("Frame", {
    Size = UDim2.new(0.48, 0, 0, 6),
    Position = UDim2.new(0.26, 0, 0.73, 0),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0
}, Loading)
round(BarBack, 8)

local Bar = create("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.Blue,
    BorderSizePixel = 0
}, BarBack)
round(Bar, 8)

task.spawn(function()
    while Loading.Parent do
        Horse.Position = UDim2.new(0, -70, 0.63, 0)
        local t = TweenService:Create(
            Horse,
            TweenInfo.new(2, Enum.EasingStyle.Linear),
            {Position = UDim2.new(1, 10, 0.63, 0)}
        )
        t:Play()
        t.Completed:Wait()
    end
end)

animate(Bar, {Size = UDim2.new(1, 0, 1, 0)}, 3)
task.wait(3.2)

--==================================================
-- MAIN WINDOW
--==================================================

Loading:Destroy()

local Main = create("Frame", {
    Size = UDim2.fromOffset(760, 470),
    Position = UDim2.new(0.5, -380, 0.5, -235),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0
}, Gui)
round(Main, 16)
outline(Main, C.Blue, 0.35)

-- Scale for mobile
local Scale = create("UIScale", {
    Scale = 1
}, Main)

local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        Scale.Scale = math.clamp(
            math.min(camera.ViewportSize.X / 790,
            camera.ViewportSize.Y / 500),
            0.48, 1
        )
    end
end
updateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(updateScale)
end

-- HEADER
local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, Main)
round(Header, 16)

local HeaderLogo = create("ImageLabel", {
    Size = UDim2.fromOffset(39, 39),
    Position = UDim2.fromOffset(15, 11),
    BackgroundTransparency = 1,
    Image = "rbxassetid://" .. LOGO_ID
}, Header)

local HeaderName = create("TextLabel", {
    Size = UDim2.fromOffset(180, 30),
    Position = UDim2.fromOffset(62, 8),
    BackgroundTransparency = 1,
    Text = "DRX HUB",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local HeaderSub = create("TextLabel", {
    Size = UDim2.fromOffset(180, 17),
    Position = UDim2.fromOffset(63, 34),
    BackgroundTransparency = 1,
    Text = "DEAD RAILS • V2.0",
    TextColor3 = C.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Developer = create("TextLabel", {
    Size = UDim2.fromOffset(150, 30),
    Position = UDim2.new(1, -225, 0, 16),
    BackgroundTransparency = 1,
    Text = "DEVELOPER | RALZ",
    TextColor3 = C.LightBlue,
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, Header)

-- MINIMIZE
local Minimize = create("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -80, 0, 14),
    BackgroundColor3 = C.Blue,
    Text = "−",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 22
}, Header)
round(Minimize, 8)

-- CLOSE
local Close = create("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -40, 0, 14),
    BackgroundColor3 = C.Red,
    Text = "X",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 14
}, Header)
round(Close, 8)

-- SIDEBAR
local Sidebar = create("Frame", {
    Size = UDim2.new(0, 205, 1, -75),
    Position = UDim2.fromOffset(10, 68),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, Main)
round(Sidebar, 12)

-- CONTENT
local Content = create("Frame", {
    Size = UDim2.new(1, -230, 1, -75),
    Position = UDim2.fromOffset(220, 68),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, Main)
round(Content, 12)

-- GREETING
local Greeting = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 55),
    Position = UDim2.fromOffset(12, 10),
    BackgroundTransparency = 1,
    Text = "Welcome Back!\n" .. Player.DisplayName,
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local MenuLabel = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 24),
    Position = UDim2.fromOffset(12, 73),
    BackgroundTransparency = 1,
    Text = "MAIN MENU",
    TextColor3 = C.LightBlue,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

-- PAGE SYSTEM
local CurrentPage = nil
local FeatureButtons = {}
local Lang = "ID"

local Pages = {}

local function clearPage()
    for _, obj in ipairs(Content:GetChildren()) do
        if obj.Name == "PageObject" then
            obj:Destroy()
        end
    end
end

local function label(text, position, size, parent, fontSize)
    return create("TextLabel", {
        Name = "PageObject",
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.White,
        Font = Enum.Font.GothamBold,
        TextSize = fontSize or 16,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

local function openPage(page, description)
    CurrentPage = page
    clearPage()

    label(page,
        UDim2.fromOffset(20, 15),
        UDim2.new(1, -40, 0, 35),
        Content, 22)

    label(description,
        UDim2.fromOffset(20, 53),
        UDim2.new(1, -40, 0, 25),
        Content, 11)

    if page == "Dashboard" or page == "Menu Utama" then
        local items = {
            {id = "farm", name = "Auto Farm Bond"},
            {id = "win", name = "Auto Win Dead Rails"},
            {id = "coin", name = "Auto Infinite Coin"}
        }

        for i, item in ipairs(items) do
            local y = 105 + (i - 1) * 83

            local card = create("Frame", {
                Name = "PageObject",
                Size = UDim2.new(1, -40, 0, 68),
                Position = UDim2.fromOffset(20, y),
                BackgroundColor3 = C.Card,
                BorderSizePixel = 0
            }, Content)
            round(card, 10)
            outline(card, C.Blue, 0.75)

            local itemName = label(
                item.name,
                UDim2.fromOffset(15, 8),
                UDim2.new(1, -130, 0, 25),
                card, 13
            )

            local status = label(
                "UI Preview • Not connected",
                UDim2.fromOffset(15, 36),
                UDim2.new(1, -130, 0, 20),
                card, 9
            )
            status.TextColor3 = C.Gray

            local button = create("TextButton", {
                Size = UDim2.fromOffset(95, 34),
                Position = UDim2.new(1, -108, 0.5, -17),
                BackgroundColor3 = C.Blue,
                Text = "Preview",
                TextColor3 = C.White,
                Font = Enum.Font.GothamBold,
                TextSize = 11
            }, card)
            round(button, 8)

            button.MouseButton1Click:Connect(function()
                status.Text = "No gameplay action connected"
                status.TextColor3 = C.LightBlue
            end)
        end

    elseif page == "Bring Item" then
        local info = label(
            Lang == "ID"
                and "Halaman Bring Item"
                or "Bring Item Page",
            UDim2.fromOffset(20, 115),
            UDim2.new(1, -40, 0, 35),
            Content, 16
        )
        info.TextColor3 = C.LightBlue

        local desc = label(
            Lang == "ID"
                and "Panel ini disediakan untuk pengembangan UI."
                or "This panel is reserved for UI development.",
            UDim2.fromOffset(20, 155),
            UDim2.new(1, -40, 0, 45),
            Content, 11
        )
        desc.TextColor3 = C.Gray

    elseif page == "Settings" then
        label(
            Lang == "ID" and "Pengaturan Bahasa"
                or "Language Settings",
            UDim2.fromOffset(20, 115),
            UDim2.new(1, -40, 0, 35),
            Content, 15
        )

        local langButton = create("TextButton", {
            Name = "PageObject",
            Size = UDim2.fromOffset(220, 45),
            Position = UDim2.fromOffset(20, 165),
            BackgroundColor3 = C.Blue,
            Text = Lang == "ID"
                and "Bahasa Indonesia  ✓"
                or "English  ✓",
            TextColor3 = C.White,
            Font = Enum.Font.GothamBold,
            TextSize = 12
        }, Content)
        round(langButton, 8)

        langButton.MouseButton1Click:Connect(function()
            Lang = Lang == "ID" and "EN" or "ID"
            openPage("Settings",
                Lang == "ID"
                and "Pilih bahasa tampilan."
                or "Choose display language.")
        end)

        local note = label(
            Lang == "ID"
                and "Bahasa saat ini: " .. (Lang == "ID" and "Indonesia" or "English")
                or "Current language: English",
            UDim2.fromOffset(20, 220),
            UDim2.new(1, -40, 0, 25),
            Content, 11
        )
        note.TextColor3 = C.Gray
    end
end

-- TRANSLATIONS
local T = {
    ID = {
        welcome = "Selamat Datang!",
        menu = "MENU UTAMA",
        dashboard = "Menu Utama",
        farm = "Auto Farm Bond",
        win = "Auto Win Dead Rails",
        coin = "Auto Infinite Coin",
        bring = "Bring Item",
        settings = "Pengaturan",
        description = "Pilih fitur yang ingin kamu lihat."
    },
    EN = {
        welcome = "Welcome Back!",
        menu = "MAIN MENU",
        dashboard = "Main Menu",
        farm = "Auto Farm Bond",
        win = "Auto Win Dead Rails",
        coin = "Auto Infinite Coin",
        bring = "Bring Item",
        settings = "Settings",
        description = "Select a feature to explore."
    }
}

local function makeNav(text, y, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, -20, 0, 37),
        Position = UDim2.fromOffset(10, y),
        BackgroundColor3 = C.Card,
        Text = "  " .. text,
        TextColor3 = C.Gray,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Sidebar)
    round(b, 7)

    b.MouseEnter:Connect(function()
        animate(b, {BackgroundColor3 = C.Blue}, 0.15)
    end)

    b.MouseLeave:Connect(function()
        animate(b, {BackgroundColor3 = C.Card}, 0.15)
    end)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function refreshLanguage()
    local t = T[Lang]

    Greeting.Text = t.welcome .. "\n" .. Player.DisplayName
    MenuLabel.Text = t.menu

    FeatureButtons[1].Text = "  " .. t.dashboard
    FeatureButtons[2].Text = "  " .. t.farm
    FeatureButtons[3].Text = "  " .. t.win
    FeatureButtons[4].Text = "  " .. t.coin
    FeatureButtons[5].Text = "  " .. t.bring
    FeatureButtons[6].Text = "  " .. t.settings

    if CurrentPage then
        local page = CurrentPage
        openPage(page, t.description)
    end
end

FeatureButtons[1] = makeNav("Menu Utama", 108, function()
    openPage(T[Lang].dashboard, T[Lang].description)
end)

FeatureButtons[2] = makeNav("Auto Farm Bond", 151, function()
    openPage(T[Lang].farm, "UI Preview - No gameplay action.")
end)

FeatureButtons[3] = makeNav("Auto Win Dead Rails", 194, function()
    openPage(T[Lang].win, "UI Preview - No gameplay action.")
end)

FeatureButtons[4] = makeNav("Auto Infinite Coin", 237, function()
    openPage(T[Lang].coin, "UI Preview - No gameplay action.")
end)

FeatureButtons[5] = makeNav("Bring Item", 280, function()
    openPage(T[Lang].bring, "Item interface.")
end)

FeatureButtons[6] = makeNav("Settings", 323, function()
    openPage("Settings", "Language settings.")
end)

-- LANGUAGE QUICK SWITCH
local LanguageButton = create("TextButton", {
    Size = UDim2.new(1, -20, 0, 34),
    Position = UDim2.fromOffset(10, 374),
    BackgroundColor3 = C.Blue,
    Text = "LANGUAGE: INDONESIA",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, Sidebar)
round(LanguageButton, 8)

LanguageButton.MouseButton1Click:Connect(function()
    Lang = Lang == "ID" and "EN" or "ID"
    LanguageButton.Text = Lang == "ID"
        and "LANGUAGE: INDONESIA"
        or "LANGUAGE: ENGLISH"
    refreshLanguage()
end)

-- FLOATING LOGO
local Floating = create("ImageButton", {
    Name = "DRX_FLOATING_LOGO",
    Size = UDim2.fromOffset(62, 62),
    Position = UDim2.new(0.82, 0, 0.43, 0),
    BackgroundColor3 = C.Panel,
    Image = "rbxassetid://" .. LOGO_ID,
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
    AutoButtonColor = true
}, Gui)
round(Floating, 18)
outline(Floating, C.Blue, 0)

-- MINIMIZE
Minimize.MouseButton1Click:Connect(function()
    Main.Visible = false
    Floating.Visible = true
end)

-- RESTORE
Floating.MouseButton1Click:Connect(function()
    Main.Visible = true
    Floating.Visible = false
end)

-- CLOSE ALL
Close.MouseButton1Click:Connect(function()
    Gui:Destroy()
end)

-- DEFAULT PAGE
openPage("Dashboard", T[Lang].description)

print("DRX HUB V2.0 | Developer Ralz | Loaded")
