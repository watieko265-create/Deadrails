
--========================================================
-- DRX HUB V4.0 | MODERN UI
-- Developer: Ralz
-- Four menus | Live theme | Live language
-- Draggable floating text logo | Mobile + PC
--
-- UI only. Does not manipulate Dead Rails gameplay.
--========================================================

-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local CONFIG = {
    Developer = "Ralz",
    Since = "29 December 2026",
    SupportedGame = "Dead Rails (Roblox)",
    Version = "4.0"
}

local Themes = {
    ["Electric Blue"] = {
        Background = Color3.fromRGB(8, 13, 25),
        Sidebar = Color3.fromRGB(12, 20, 37),
        Panel = Color3.fromRGB(17, 28, 49),
        Panel2 = Color3.fromRGB(23, 37, 61),
        Accent = Color3.fromRGB(35, 130, 255),
        Text = Color3.fromRGB(245, 249, 255),
        Muted = Color3.fromRGB(148, 165, 190),
        Border = Color3.fromRGB(38, 68, 105)
    },

    Purple = {
        Background = Color3.fromRGB(15, 10, 29),
        Sidebar = Color3.fromRGB(22, 15, 39),
        Panel = Color3.fromRGB(31, 23, 52),
        Panel2 = Color3.fromRGB(43, 31, 68),
        Accent = Color3.fromRGB(155, 95, 255),
        Text = Color3.fromRGB(250, 245, 255),
        Muted = Color3.fromRGB(178, 160, 200),
        Border = Color3.fromRGB(85, 58, 120)
    },

    Red = {
        Background = Color3.fromRGB(25, 10, 14),
        Sidebar = Color3.fromRGB(36, 14, 19),
        Panel = Color3.fromRGB(49, 21, 28),
        Panel2 = Color3.fromRGB(65, 28, 35),
        Accent = Color3.fromRGB(255, 65, 85),
        Text = Color3.fromRGB(255, 245, 247),
        Muted = Color3.fromRGB(195, 155, 163),
        Border = Color3.fromRGB(110, 47, 58)
    },

    Green = {
        Background = Color3.fromRGB(8, 20, 17),
        Sidebar = Color3.fromRGB(12, 29, 23),
        Panel = Color3.fromRGB(17, 40, 31),
        Panel2 = Color3.fromRGB(24, 53, 40),
        Accent = Color3.fromRGB(40, 210, 135),
        Text = Color3.fromRGB(240, 255, 247),
        Muted = Color3.fromRGB(145, 185, 165),
        Border = Color3.fromRGB(40, 95, 70)
    }
}

local Language = "ID"
local CurrentTheme = "Electric Blue"
local CurrentPage = "Information"

local function T(id)
    local words = {
        ID = {
            Information = "Information",
            MainMenu = "Main Menu",
            BringItem = "Bring Item",
            Setting = "Setting",

            InfoTitle = "Informasi DRX HUB",
            InfoDesc = "Informasi developer dan kompatibilitas.",
            Developer = "Developer",
            Since = "Dibuat Sejak",
            Game = "Game Tersedia",
            Version = "Versi",

            MainTitle = "Main Menu",
            MainDesc = "Daftar fitur utama DRX HUB.",

            Farm = "Auto Farm Bond",
            FarmDesc = "Rekomendasi class: Cowboy.",
            Win = "Auto Win",
            WinDesc = "Fitur otomatis penyelesaian permainan.",
            Coin = "Auto Infinite Coin",
            CoinDesc = "Dupe Item / Sell Item.",

            Demo = "UI DEMO",
            DemoButton = "Lihat Status",
            DemoMessage = "Fitur gameplay belum dihubungkan.",

            BringTitle = "Bring Item",
            BringDesc = "Pencarian katalog item.",
            Search = "Cari nama item...",
            NoCatalog = "Katalog item belum terhubung.",
            SearchActive = "Pencarian aktif. Katalog belum tersedia.",

            SettingTitle = "Pengaturan",
            SettingDesc = "Ubah tampilan secara langsung.",
            Theme = "Warna Tema",
            Language = "Bahasa",
            Active = "Aktif",

            Minimized = "Dashboard disembunyikan.",
            Closed = "DRX HUB ditutup."
        },

        EN = {
            Information = "Information",
            MainMenu = "Main Menu",
            BringItem = "Bring Item",
            Setting = "Setting",

            InfoTitle = "DRX HUB Information",
            InfoDesc = "Developer and compatibility information.",
            Developer = "Developer",
            Since = "Created Since",
            Game = "Supported Game",
            Version = "Version",

            MainTitle = "Main Menu",
            MainDesc = "DRX HUB main features.",

            Farm = "Auto Farm Bond",
            FarmDesc = "Recommended class: Cowboy.",
            Win = "Auto Win",
            WinDesc = "Automatic game completion feature.",
            Coin = "Auto Infinite Coin",
            CoinDesc = "Dupe Item / Sell Item.",

            Demo = "UI DEMO",
            DemoButton = "View Status",
            DemoMessage = "Gameplay feature is not connected.",

            BringTitle = "Bring Item",
            BringDesc = "Search the item catalog.",
            Search = "Search item name...",
            NoCatalog = "Item catalog is not connected.",
            SearchActive = "Search is active. Catalog is unavailable.",

            SettingTitle = "Settings",
            SettingDesc = "Change the appearance instantly.",
            Theme = "Theme Color",
            Language = "Language",
            Active = "Active",

            Minimized = "Dashboard minimized.",
            Closed = "DRX HUB closed."
        }
    }

    return words[Language][id] or id
end

local Theme = Themes[CurrentTheme]

--========================================================
-- HELPERS
--========================================================

local function Make(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function AddCorner(parent, radius)
    return Make("UICorner", {
        CornerRadius = UDim.new(0, radius or 12)
    }, parent)
end

local function AddStroke(parent, color, thickness)
    return Make("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
end

local function AddLabel(parent, text, size, position, dimensions, font)
    return Make("TextLabel", {
        BackgroundTransparency = 1,
        Position = position,
        Size = dimensions,
        Text = text,
        TextSize = size,
        TextColor3 = Theme.Text,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function Notify(message)
    local Toast = Make("TextLabel", {
        Size = UDim2.new(0.7, 0, 0, 42),
        Position = UDim2.new(0.15, 0, 1, -65),
        BackgroundColor3 = Theme.Panel2,
        Text = message,
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextWrapped = true,
        ZIndex = 100
    }, Gui)

    AddCorner(Toast, 12)
    AddStroke(Toast, Theme.Accent, 1)

    Toast.BackgroundTransparency = 1
    Toast.TextTransparency = 1

    TweenService:Create(Toast, TweenInfo.new(0.2), {
        BackgroundTransparency = 0,
        TextTransparency = 0
    }):Play()

    task.delay(2.2, function()
        if Toast.Parent then
            TweenService:Create(Toast, TweenInfo.new(0.2), {
                BackgroundTransparency = 1,
                TextTransparency = 1
            }):Play()

            task.wait(0.25)
            Toast:Destroy()
        end
    end)
end

--========================================================
-- REMOVE OLD GUI
--========================================================

local OldGui = PlayerGui:FindFirstChild("DRX_HUB_V4")

if OldGui then
    OldGui:Destroy()
end

--========================================================
-- SCREEN GUI
--========================================================

Gui = Make("ScreenGui", {
    Name = "DRX_HUB_V4",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100
}, PlayerGui)

--========================================================
-- MAIN WINDOW
--========================================================

local Main = Make("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.94, 0.84),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Gui)

AddCorner(Main, 16)
AddStroke(Main, Theme.Border, 1.5)

--========================================================
-- HEADER
--========================================================

local Header = Make("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Main)

local HeaderTitle = AddLabel(
    Header,
    "DRX HUB  /  CONTROL PANEL",
    17,
    UDim2.new(0, 18, 0, 0),
    UDim2.new(0.6, 0, 1, 0),
    Enum.Font.GothamBlack
)

local HeaderVersion = AddLabel(
    Header,
    "V" .. CONFIG.Version,
    11,
    UDim2.new(0.63, 0, 0, 0),
    UDim2.new(0.12, 0, 1, 0),
    Enum.Font.GothamBold
)

HeaderVersion.TextColor3 = Theme.Accent

local Minimize = Make("TextButton", {
    Size = UDim2.fromOffset(38, 34),
    Position = UDim2.new(1, -91, 0.5, -17),
    BackgroundColor3 = Theme.Panel2,
    Text = "−",
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    TextColor3 = Theme.Text,
    AutoButtonColor = true
}, Header)

AddCorner(Minimize, 9)

local Close = Make("TextButton", {
    Size = UDim2.fromOffset(38, 34),
    Position = UDim2.new(1, -45, 0.5, -17),
    BackgroundColor3 = Color3.fromRGB(170, 42, 55),
    Text = "×",
    TextSize = 21,
    Font = Enum.Font.GothamBold,
    TextColor3 = Color3.new(1, 1, 1),
    AutoButtonColor = true
}, Header)

AddCorner(Close, 9)

--========================================================
-- BODY
--========================================================

local Body = Make("Frame", {
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1
}, Main)

--========================================================
-- SIDEBAR
--========================================================

local Sidebar = Make("Frame", {
    Size = UDim2.new(0, 165, 1, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Body)

local SidebarLogo = AddLabel(
    Sidebar,
    "DRX HUB",
    23,
    UDim2.new(0, 16, 0, 19),
    UDim2.new(1, -30, 0, 35),
    Enum.Font.GothamBlack
)

SidebarLogo.TextColor3 = Theme.Accent

AddLabel(
    Sidebar,
    "DEVELOPED BY RALZ",
    9,
    UDim2.new(0, 17, 0, 51),
    UDim2.new(1, -25, 0, 20),
    Enum.Font.GothamBold
).TextColor3 = Theme.Muted

local NavContainer = Make("Frame", {
    Position = UDim2.new(0, 10, 0, 94),
    Size = UDim2.new(1, -20, 0, 220),
    BackgroundTransparency = 1
}, Sidebar)

local NavLayout = Make("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, NavContainer)

local NavButtons = {}

local MenuData = {
    {"Information", 1},
    {"MainMenu", 2},
    {"BringItem", 3},
    {"Setting", 4}
}

for _, data in ipairs(MenuData) do
    local key = data[1]

    local Button = Make("TextButton", {
        Name = key,
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = Theme.Panel,
        Text = "   " .. T(key),
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = data[2]
    }, NavContainer)

    AddCorner(Button, 10)
    NavButtons[key] = Button

    Button.Activated:Connect(function()
        CurrentPage = key
        RefreshNavigation()
        RenderPage()
    end)
end

--========================================================
-- CONTENT AREA
--========================================================

local Content = Make("Frame", {
    Position = UDim2.new(0, 165, 0, 0),
    Size = UDim2.new(1, -165, 1, 0),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, Body)

local PageScroll = Make("ScrollingFrame", {
    Position = UDim2.new(0, 14, 0, 12),
    Size = UDim2.new(1, -28, 1, -24),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Content)

local PageLayout = Make("UIListLayout", {
    Padding = UDim.new(0, 11),
    SortOrder = Enum.SortOrder.LayoutOrder
}, PageScroll)

local PagePadding = Make("UIPadding", {
    PaddingBottom = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 5)
}, PageScroll)

--========================================================
-- PAGE HELPERS
--========================================================

local function ClearPage()
    for _, child in ipairs(PageScroll:GetChildren()) do
        if child ~= PageLayout and child ~= PagePadding then
            child:Destroy()
        end
    end
end

local function AddPageHeading(title, description)
    local Frame = Make("Frame", {
        Size = UDim2.new(1, -5, 0, 66),
        BackgroundTransparency = 1
    }, PageScroll)

    AddLabel(
        Frame,
        title,
        22,
        UDim2.new(0, 0, 0, 0),
        UDim2.new(1, 0, 0, 34),
        Enum.Font.GothamBlack
    )

    local desc = AddLabel(
        Frame,
        description,
        11,
        UDim2.new(0, 0, 0, 34),
        UDim2.new(1, 0, 0, 25)
    )

    desc.TextColor3 = Theme.Muted
end

local function AddInfoCard(title, value)
    local Card = Make("Frame", {
        Size = UDim2.new(1, -5, 0, 74),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, PageScroll)

    AddCorner(Card, 11)
    AddStroke(Card)

    local titleLabel = AddLabel(
        Card,
        title,
        11,
        UDim2.new(0, 14, 0, 8),
        UDim2.new(1, -25, 0, 20),
        Enum.Font.GothamSemibold
    )

    titleLabel.TextColor3 = Theme.Muted

    AddLabel(
        Card,
        value,
        15,
        UDim2.new(0, 14, 0, 30),
        UDim2.new(1, -25, 0, 32),
        Enum.Font.GothamBold
    )
end

local function AddFeatureCard(title, description)
    local Card = Make("Frame", {
        Size = UDim2.new(1, -5, 0, 112),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, PageScroll)

    AddCorner(Card, 11)
    AddStroke(Card)

    AddLabel(
        Card,
        title,
        14,
        UDim2.new(0, 14, 0, 9),
        UDim2.new(0.68, 0, 0, 25),
        Enum.Font.GothamBold
    )

    local Status = Make("TextLabel", {
        Size = UDim2.fromOffset(85, 23),
        Position = UDim2.new(1, -98, 0, 10),
        BackgroundColor3 = Theme.Panel2,
        Text = T("Demo"),
        TextColor3 = Theme.Accent,
        TextSize = 9,
        Font = Enum.Font.GothamBold
    }, Card)

    AddCorner(Status, 7)

    local desc = AddLabel(
        Card,
        description,
        11,
        UDim2.new(0, 14, 0, 38),
        UDim2.new(1, -25, 0, 24)
    )

    desc.TextColor3 = Theme.Muted

    local Button = Make("TextButton", {
        Size = UDim2.fromOffset(105, 27),
        Position = UDim2.new(0, 14, 1, -36),
        BackgroundColor3 = Theme.Accent,
        Text = T("DemoButton"),
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 10,
        Font = Enum.Font.GothamBold
    }, Card)

    AddCorner(Button, 7)

    Button.Activated:Connect(function()
        Notify(T("DemoMessage"))
    end)
end

local function AddSettingButton(parent, text, callback, selected)
    local Button = Make("TextButton", {
        Size = UDim2.new(1, -12, 0, 34),
        BackgroundColor3 = selected and Theme.Accent or Theme.Panel2,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = true
    }, parent)

    AddCorner(Button, 8)

    Button.Activated:Connect(callback)
    return Button
end

--========================================================
-- NAVIGATION REFRESH
--========================================================

function RefreshNavigation()
    for key, button in pairs(NavButtons) do
        button.Text = "   " .. T(key)

        if key == CurrentPage then
            button.BackgroundColor3 = Theme.Accent
            button.TextColor3 = Color3.new(1, 1, 1)
        else
            button.BackgroundColor3 = Theme.Panel
            button.TextColor3 = Theme.Muted
        end
    end
end

--========================================================
-- PAGE RENDERING
--========================================================

function RenderPage()
    ClearPage()

    if CurrentPage == "Information" then

        AddPageHeading(T("InfoTitle"), T("InfoDesc"))

        AddInfoCard(T("Developer"), CONFIG.Developer)
        AddInfoCard(T("Since"), CONFIG.Since)
        AddInfoCard(T("Game"), CONFIG.SupportedGame)
        AddInfoCard(T("Version"), CONFIG.Version)

    elseif CurrentPage == "MainMenu" then

        AddPageHeading(T("MainTitle"), T("MainDesc"))

        AddFeatureCard(T("Farm"), T("FarmDesc"))
        AddFeatureCard(T("Win"), T("WinDesc"))
        AddFeatureCard(T("Coin"), T("CoinDesc"))

    elseif CurrentPage == "BringItem" then

        AddPageHeading(T("BringTitle"), T("BringDesc"))

        local SearchCard = Make("Frame", {
            Size = UDim2.new(1, -5, 0, 125),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0
        }, PageScroll)

        AddCorner(SearchCard, 11)
        AddStroke(SearchCard)

        local SearchBox = Make("TextBox", {
            Position = UDim2.new(0, 13, 0, 15),
            Size = UDim2.new(1, -26, 0, 39),
            BackgroundColor3 = Theme.Panel2,
            PlaceholderText = T("Search"),
            PlaceholderColor3 = Theme.Muted,
            Text = "",
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            ClearTextOnFocus = false
        }, SearchCard)

        AddCorner(SearchBox, 9)

        local SearchStatus = AddLabel(
            SearchCard,
            T("NoCatalog"),
            11,
            UDim2.new(0, 14, 0, 67),
            UDim2.new(1, -25, 0, 36)
        )

        SearchStatus.TextColor3 = Theme.Muted

        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            if SearchBox.Text == "" then
                SearchStatus.Text = T("NoCatalog")
            else
                SearchStatus.Text = T("SearchActive")
            end
        end)

    elseif CurrentPage == "Setting" then

        AddPageHeading(T("SettingTitle"), T("SettingDesc"))

        -- THEME SETTINGS
        local ThemeCard = Make("Frame", {
            Size = UDim2.new(1, -5, 0, 225),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0
        }, PageScroll)

        AddCorner(ThemeCard, 11)
        AddStroke(ThemeCard)

        AddLabel(
            ThemeCard,
            T("Theme"),
            14,
            UDim2.new(0, 14, 0, 10),
            UDim2.new(1, -25, 0, 25),
            Enum.Font.GothamBold
        )

        local ThemeList = Make("Frame", {
            Position = UDim2.new(0, 12, 0, 43),
            Size = UDim2.new(1, -24, 0, 170),
            BackgroundTransparency = 1
        }, ThemeCard)

        Make("UIListLayout", {
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, ThemeList)

        for _, name in ipairs({
            "Electric Blue",
            "Purple",
            "Red",
            "Green"
        }) do
            AddSettingButton(
                ThemeList,
                name .. (CurrentTheme == name and "  ✓" or ""),
                function()
                    CurrentTheme = name
                    Theme = Themes[CurrentTheme]

                    ApplyTheme()
                    RenderPage()
                    RefreshNavigation()

                    Notify("Theme: " .. name)
                end,
                CurrentTheme == name
            )
        end

        -- LANGUAGE SETTINGS
        local LanguageCard = Make("Frame", {
            Size = UDim2.new(1, -5, 0, 125),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0
        }, PageScroll)

        AddCorner(LanguageCard, 11)
        AddStroke(LanguageCard)

        AddLabel(
            LanguageCard,
            T("Language"),
            14,
            UDim2.new(0, 14, 0, 9),
            UDim2.new(1, -25, 0, 25),
            Enum.Font.GothamBold
        )

        local LanguageList = Make("Frame", {
            Position = UDim2.new(0, 12, 0, 43),
            Size = UDim2.new(1, -24, 0, 75),
            BackgroundTransparency = 1
        }, LanguageCard)

        Make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, LanguageList)

        for _, code in ipairs({"ID", "EN"}) do
            local Button = Make("TextButton", {
                Size = UDim2.new(0.5, -4, 0, 38),
                BackgroundColor3 = Language == code
                    and Theme.Accent or Theme.Panel2,
                Text = code == "ID" and "Indonesia" or "English",
                TextColor3 = Theme.Text,
                TextSize = 11,
                Font = Enum.Font.GothamBold
            }, LanguageList)

            AddCorner(Button, 8)

            Button.Activated:Connect(function()
                Language = code

                RenderPage()
                RefreshNavigation()

                Notify("Language: " .. code)
            end)
        end
    end

    PageScroll.CanvasPosition = Vector2.new(0, 0)
end

--========================================================
-- APPLY THEME
--========================================================

function ApplyTheme()
    Main.BackgroundColor3 = Theme.Background
    Header.BackgroundColor3 = Theme.Sidebar
    Sidebar.BackgroundColor3 = Theme.Sidebar
    Content.BackgroundColor3 = Theme.Background

    SidebarLogo.TextColor3 = Theme.Accent
    HeaderTitle.TextColor3 = Theme.Text
    HeaderVersion.TextColor3 = Theme.Accent

    PageScroll.ScrollBarImageColor3 = Theme.Accent

    RefreshNavigation()
end

--========================================================
-- FLOATING TEXT LOGO
--========================================================

local FloatingLogo = Make("TextButton", {
    Name = "DRX_FLOATING_TEXT",
    Size = UDim2.fromOffset(116, 48),
    Position = UDim2.new(0.76, 0, 0.48, 0),
    BackgroundColor3 = Theme.Panel,
    Text = "DRX HUB",
    TextColor3 = Theme.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false,
    Visible = false,
    ZIndex = 50
}, Gui)

AddCorner(FloatingLogo, 13)

local LogoStroke = AddStroke(
    FloatingLogo,
    Theme.Accent,
    2
)

-- Logo glow
task.spawn(function()
    while Gui.Parent do
        TweenService:Create(
            LogoStroke,
            TweenInfo.new(1, Enum.EasingStyle.Sine),
            {Transparency = 0.6}
        ):Play()

        task.wait(1)

        TweenService:Create(
            LogoStroke,
            TweenInfo.new(1, Enum.EasingStyle.Sine),
            {Transparency = 0}
        ):Play()

        task.wait(1)
    end
end)

--========================================================
-- LOGO DRAG SYSTEM
--========================================================

local Dragging = false
local DragMoved = false
local DragStart = nil
local StartPosition = nil
local ActiveInput = nil

FloatingLogo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        Dragging = true
        DragMoved = false
        ActiveInput = input

        DragStart = input.Position
        StartPosition = FloatingLogo.AbsolutePosition
    end
end)

UIS.InputChanged:Connect(function(input)
    if not Dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then

        local delta = input.Position - DragStart

        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            DragMoved = true
        end

        if DragMoved then
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize
                or Vector2.new(800, 600)

            local x = math.clamp(
                StartPosition.X + delta.X,
                0,
                viewport.X - FloatingLogo.AbsoluteSize.X
            )

            local y = math.clamp(
                StartPosition.Y + delta.Y,
                0,
                viewport.Y - FloatingLogo.AbsoluteSize.Y
            )

            FloatingLogo.Position = UDim2.fromOffset(x, y)
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    if not Dragging or not ActiveInput then return end

    local isTouchEnd =
        ActiveInput.UserInputType == Enum.UserInputType.Touch
        and input.UserInputType == Enum.UserInputType.Touch

    local isMouseEnd =
        ActiveInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1

    if isTouchEnd or isMouseEnd then
        if not DragMoved then
            Main.Visible = true
            FloatingLogo.Visible = false
        end

        Dragging = false
        ActiveInput = nil
    end
end)

--========================================================
-- MINIMIZE / CLOSE
--========================================================

Minimize.Activated:Connect(function()
    Main.Visible = false
    FloatingLogo.Visible = true
    Notify(T("Minimized"))
end)

Close.Activated:Connect(function()
    Gui:Destroy()
end)

--========================================================
-- RESPONSIVE LAYOUT
--========================================================

local function UpdateResponsive()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local width = camera.ViewportSize.X
    local sidebarWidth = width < 600 and 112 or 165

    Sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
    Content.Position = UDim2.new(0, sidebarWidth, 0, 0)
    Content.Size = UDim2.new(1, -sidebarWidth, 1, 0)

    if width < 600 then
        SidebarLogo.TextSize = 18

        for _, button in pairs(NavButtons) do
            button.TextSize = 10
        end

        HeaderTitle.TextSize = 13
    else
        SidebarLogo.TextSize = 23

        for _, button in pairs(NavButtons) do
            button.TextSize = 12
        end

        HeaderTitle.TextSize = 17
    end
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(
        UpdateResponsive
    )
end

--========================================================
-- START
--========================================================

ApplyTheme()
UpdateResponsive()
RefreshNavigation()
RenderPage()

print("DRX HUB V" .. CONFIG.Version .. " loaded successfully.")
