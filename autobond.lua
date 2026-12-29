
--========================================================
-- DRX HUB V6.0 | MODERN CLIENT HUB
-- Developer: Ralz
-- Date: 29 December 2026
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local CONFIG = {
    Name = "DRX HUB",
    Developer = "Ralz",
    Version = "6.0",
    Game = "Dead Rails",
    Since = "29 December 2026"
}

local Themes = {
    ["Electric Blue"] = {
        Background = Color3.fromRGB(8,13,25),
        Sidebar = Color3.fromRGB(12,20,37),
        Panel = Color3.fromRGB(17,28,49),
        Panel2 = Color3.fromRGB(30,46,74),
        Accent = Color3.fromRGB(35,130,255),
        Text = Color3.fromRGB(245,249,255),
        Muted = Color3.fromRGB(148,165,190),
        Border = Color3.fromRGB(38,68,105)
    },

    ["Purple"] = {
        Background = Color3.fromRGB(15,10,29),
        Sidebar = Color3.fromRGB(22,15,39),
        Panel = Color3.fromRGB(31,23,52),
        Panel2 = Color3.fromRGB(51,38,78),
        Accent = Color3.fromRGB(155,95,255),
        Text = Color3.fromRGB(245,249,255),
        Muted = Color3.fromRGB(178,160,200),
        Border = Color3.fromRGB(85,58,120)
    },

    ["Red"] = {
        Background = Color3.fromRGB(25,10,14),
        Sidebar = Color3.fromRGB(36,14,19),
        Panel = Color3.fromRGB(49,21,28),
        Panel2 = Color3.fromRGB(75,34,42),
        Accent = Color3.fromRGB(255,65,85),
        Text = Color3.fromRGB(245,249,255),
        Muted = Color3.fromRGB(195,155,163),
        Border = Color3.fromRGB(110,47,58)
    },

    ["Green"] = {
        Background = Color3.fromRGB(8,20,17),
        Sidebar = Color3.fromRGB(12,29,23),
        Panel = Color3.fromRGB(17,40,31),
        Panel2 = Color3.fromRGB(30,62,48),
        Accent = Color3.fromRGB(40,210,135),
        Text = Color3.fromRGB(245,249,255),
        Muted = Color3.fromRGB(145,185,165),
        Border = Color3.fromRGB(40,95,70)
    }
}

local ThemeName = "Electric Blue"
local Theme = Themes[ThemeName]

local ActivePage = "Information"
local States = {
    ThirdPerson = false,
    WideCamera = false
}

local Connections = {}
local Bindings = {}
local SavedCamera = nil

--========================================================
-- CLEAN OLD UI
--========================================================

local Old = PlayerGui:FindFirstChild("DRX_HUB_V6")
if Old then
    Old:Destroy()
end

--========================================================
-- HELPERS
--========================================================

local function Make(class, props, parent)
    local obj = Instance.new(class)

    for property, value in pairs(props or {}) do
        obj[property] = value
    end

    obj.Parent = parent
    return obj
end

local function Bind(obj, property, key)
    obj[property] = Theme[key]

    table.insert(Bindings, {
        Object = obj,
        Property = property,
        Key = key
    })

    return obj
end

local function Corner(obj, radius)
    Make("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function Stroke(obj)
    local s = Make("UIStroke", {
        Color = Theme.Border,
        Thickness = 1
    }, obj)

    table.insert(Bindings, {
        Object = s,
        Property = "Color",
        Key = "Border"
    })

    return s
end

local function Label(parent, text, size, pos, dimensions, bold)
    local obj = Make("TextLabel", {
        BackgroundTransparency = 1,
        Position = pos,
        Size = dimensions,
        Text = text,
        Font = bold and Enum.Font.GothamBold
            or Enum.Font.Gotham,
        TextSize = size,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextColor3 = Theme.Text
    }, parent)

    table.insert(Bindings, {
        Object = obj,
        Property = "TextColor3",
        Key = "Text"
    })

    return obj
end

local function Button(parent, text, size, pos)
    local obj = Make("TextButton", {
        Size = size,
        Position = pos,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Theme.Text,
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Panel2
    }, parent)

    Corner(obj, 9)
    Stroke(obj)

    obj.MouseButton1Down:Connect(function()
        TweenService:Create(obj, TweenInfo.new(0.1), {
            Size = size - UDim2.fromOffset(3,3)
        }):Play()
    end)

    obj.MouseButton1Up:Connect(function()
        TweenService:Create(obj, TweenInfo.new(0.1), {
            Size = size
        }):Play()
    end)

    return obj
end

--========================================================
-- GUI
--========================================================

local Gui = Make("ScreenGui", {
    Name = "DRX_HUB_V6",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100
}, PlayerGui)

local Main = Make("Frame", {
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.fromScale(0.5,0.5),
    Size = UDim2.fromScale(0.94,0.84),
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Gui)

Bind(Main, "BackgroundColor3", "Background")
Corner(Main, 16)
Stroke(Main)

Make("UISizeConstraint", {
    MaxSize = Vector2.new(780,520),
    MinSize = Vector2.new(300,270)
}, Main)

--========================================================
-- HEADER
--========================================================

local Header = Make("Frame", {
    Size = UDim2.new(1,0,0,55),
    BorderSizePixel = 0
}, Main)

Bind(Header, "BackgroundColor3", "Sidebar")

Label(
    Header,
    "🐎  ⚡ DRX HUB",
    19,
    UDim2.new(0,15,0,0),
    UDim2.new(0.6,0,1,0),
    true
)

local Minimize = Button(
    Header,
    "−",
    UDim2.fromOffset(35,32),
    UDim2.new(1,-83,0.5,-16)
)

local Close = Button(
    Header,
    "×",
    UDim2.fromOffset(35,32),
    UDim2.new(1,-43,0.5,-16)
)

--========================================================
-- BODY
--========================================================

local Body = Make("Frame", {
    Position = UDim2.new(0,0,0,55),
    Size = UDim2.new(1,0,1,-55),
    BackgroundTransparency = 1
}, Main)

local Sidebar = Make("Frame", {
    Size = UDim2.new(0,125,1,0),
    BorderSizePixel = 0
}, Body)

Bind(Sidebar, "BackgroundColor3", "Sidebar")

Make("UIListLayout", {
    Padding = UDim.new(0,8),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

Make("UIPadding", {
    PaddingTop = UDim.new(0,12)
}, Sidebar)

local Content = Make("ScrollingFrame", {
    Position = UDim2.new(0,125,0,0),
    Size = UDim2.new(1,-125,1,0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
}, Body)

Bind(Content, "ScrollBarImageColor3", "Accent")

Make("UIListLayout", {
    Padding = UDim.new(0,10),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

Make("UIPadding", {
    PaddingTop = UDim.new(0,12),
    PaddingLeft = UDim.new(0,10),
    PaddingRight = UDim.new(0,10),
    PaddingBottom = UDim.new(0,15)
}, Content)

--========================================================
-- NOTIFICATION
--========================================================

local function Notify(message)
    local toast = Make("TextLabel", {
        AnchorPoint = Vector2.new(0.5,1),
        Position = UDim2.new(0.5,0,1,-12),
        Size = UDim2.new(0.8,0,0,38),
        BackgroundColor3 = Theme.Panel2,
        TextColor3 = Theme.Text,
        Text = message,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 20
    }, Gui)

    Corner(toast)
    Stroke(toast)

    task.delay(2, function()
        if toast.Parent then
            toast:Destroy()
        end
    end)
end

--========================================================
-- CAMERA BACKEND
--========================================================

local function GetHumanoid()
    local char = Player.Character

    if not char then
        return nil
    end

    return char:FindFirstChildOfClass("Humanoid")
end

local function StartThirdPerson()
    local camera = Workspace.CurrentCamera
    local humanoid = GetHumanoid()

    if not camera or not humanoid then
        Notify("Karakter belum siap")
        return false
    end

    if not SavedCamera then
        SavedCamera = {
            Mode = Player.CameraMode,
            Min = Player.CameraMinZoomDistance,
            Max = Player.CameraMaxZoomDistance
        }
    end

    Player.CameraMode = Enum.CameraMode.Classic
    Player.CameraMinZoomDistance = 8
    Player.CameraMaxZoomDistance =
        States.WideCamera and 20 or 14

    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = humanoid

    Notify("Third Person ON")
    return true
end

local function StopThirdPerson()
    if SavedCamera then
        Player.CameraMode = SavedCamera.Mode
        Player.CameraMinZoomDistance = SavedCamera.Min
        Player.CameraMaxZoomDistance = SavedCamera.Max

        SavedCamera = nil
    end

    local camera = Workspace.CurrentCamera
    local humanoid = GetHumanoid()

    if camera and humanoid then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = humanoid
    end

    Notify("Third Person OFF")
end

local function SetWideCamera(state)
    States.WideCamera = state

    if States.ThirdPerson then
        Player.CameraMaxZoomDistance = state and 20 or 14
    end

    Notify(state and "Wide Camera ON" or "Wide Camera OFF")
end

--========================================================
-- UI COMPONENTS
--========================================================

local function ClearPage()
    for _, child in ipairs(Content:GetChildren()) do
        if not child:IsA("UIListLayout")
        and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function Heading(title, description)
    local frame = Make("Frame", {
        Size = UDim2.new(1,0,0,55),
        BackgroundTransparency = 1,
        LayoutOrder = 0
    }, Content)

    Label(
        frame,title,18,
        UDim2.new(0,0,0,0),
        UDim2.new(1,0,0,28),
        true
    )

    local desc = Label(
        frame,description,10,
        UDim2.new(0,0,0,30),
        UDim2.new(1,0,0,24),
        false
    )

    desc.TextColor3 = Theme.Muted
end

local function Card(title, description, order)
    local frame = Make("Frame", {
        Size = UDim2.new(1,0,0,75),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        LayoutOrder = order or 1
    }, Content)

    Corner(frame)
    Stroke(frame)

    Label(
        frame,title,12,
        UDim2.new(0,12,0,8),
        UDim2.new(1,-90,0,22),
        true
    )

    local desc = Label(
        frame,description,10,
        UDim2.new(0,12,0,34),
        UDim2.new(1,-90,0,34),
        false
    )

    desc.TextColor3 = Theme.Muted

    return frame
end

--========================================================
-- TOGGLE SWITCH
--========================================================

local function ToggleCard(title, description, key, callback, order)
    local frame = Card(title,description,order)

    local track = Make("TextButton", {
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-12,0.5,0),
        Size = UDim2.fromOffset(55,29),
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Panel2
    }, frame)

    Corner(track,20)

    local knob = Make("Frame", {
        Position = UDim2.fromOffset(3,3),
        Size = UDim2.fromOffset(23,23),
        BackgroundColor3 = Color3.fromRGB(170,175,185),
        BorderSizePixel = 0
    }, track)

    Corner(knob,20)

    local function Draw()
        local on = States[key]

        TweenService:Create(track,TweenInfo.new(0.2),{
            BackgroundColor3 = on and Theme.Accent or Theme.Panel2
        }):Play()

        TweenService:Create(knob,TweenInfo.new(0.2),{
            Position = UDim2.fromOffset(on and 29 or 3,3),
            BackgroundColor3 = Color3.new(1,1,1)
        }):Play()
    end

    track.Activated:Connect(function()
        local newState = not States[key]
        local result = callback(newState)

        if result == false then
            States[key] = false
        else
            States[key] = newState
        end

        Draw()
    end)

    Draw()
end

local function InfoCard(title, description, order)
    local frame = Card(title,description,order)

    local status = Label(
        frame,"SERVER REQUIRED",9,
        UDim2.new(1,-115,0,24),
        UDim2.fromOffset(105,20),
        true
    )

    status.TextColor3 = Theme.Muted
end

--========================================================
-- PAGES
--========================================================

local Pages = {}

function Pages.Information()
    Heading("DRX HUB INFORMATION",
        "Developer and game information.")

    local data = {
        {"Developer",CONFIG.Developer},
        {"Created",CONFIG.Since},
        {"Game",CONFIG.Game},
        {"Version",CONFIG.Version}
    }

    for i,v in ipairs(data) do
        local frame = Card(v[1],v[2],i)
    end
end

function Pages.MainMenu()
    Heading("MAIN MENU","Client features and status.")

    ToggleCard(
        "Third Person Camera",
        "Lihat karakter dari belakang.",
        "ThirdPerson",
        function(state)
            if state then
                return StartThirdPerson()
            else
                StopThirdPerson()
                return true
            end
        end,
        1
    )

    ToggleCard(
        "Wide Camera",
        "Perbesar jarak kamera.",
        "WideCamera",
        function(state)
            SetWideCamera(state)
            return true
        end,
        2
    )

    InfoCard(
        "Sun Shield",
        "Perlindungan matahari memerlukan dukungan server.",
        3
    )

    InfoCard(
        "Train Speed 125 / 200 KM/H",
        "Memerlukan kontrol kendaraan resmi server.",
        4
    )

    InfoCard(
        "Aim Lock",
        "Tidak tersedia pada build client ini.",
        5
    )
end

function Pages.BringItem()
    Heading("BRING ITEM",
        "Item inventory dan item dunia.")

    Card(
        "Server Item System",
        "Item harus diberikan oleh server agar dapat masuk Backpack, digunakan, dan dijual.",
        1
    )

    Card(
        "Local Clone Disabled",
        "Clone lokal hanya membuat objek visual dan bukan item asli.",
        2
    )

    Card(
        "Item Authority",
        "Gunakan sistem pemberian item resmi pada game yang kamu kembangkan sendiri.",
        3
    )
end

function Pages.Setting()
    Heading("SETTINGS",
        "Customize DRX HUB appearance.")

    local order = 1

    for name,_ in pairs(Themes) do
        local b = Button(
            Content,
            name,
            UDim2.new(1,0,0,38),
            UDim2.new()
        )

        b.LayoutOrder = order
        order += 1

        b.BackgroundColor3 =
            name == ThemeName and Theme.Accent or Theme.Panel2

        b.Activated:Connect(function()
            ThemeName = name
            Theme = Themes[name]

            for _,binding in ipairs(Bindings) do
                if binding.Object.Parent then
                    binding.Object[binding.Property] =
                        Theme[binding.Key]
                end
            end

            Notify("Theme: "..name)
            Refresh()
        end)
    end
end

--========================================================
-- NAVIGATION
--========================================================

local NavButtons = {}

local Navigation = {
    "Information",
    "MainMenu",
    "BringItem",
    "Setting"
}

local RenderPage

function Refresh()
    for name,button in pairs(NavButtons) do
        local active = name == ActivePage

        button.BackgroundColor3 =
            active and Theme.Accent or Theme.Panel

        button.TextColor3 =
            Theme.Text
    end
end

function RenderPage()
    ClearPage()

    Pages[ActivePage]()

    Refresh()
    Content.CanvasPosition = Vector2.zero
end

for index,name in ipairs(Navigation) do
    local button = Button(
        Sidebar,
        name,
        UDim2.new(1,-12,0,41),
        UDim2.new()
    )

    button.LayoutOrder = index
    button.BackgroundColor3 = Theme.Panel

    NavButtons[name] = button

    button.Activated:Connect(function()
        ActivePage = name
        RenderPage()
    end)
end

--========================================================
-- MINIMIZE LOGO
--========================================================

local Logo = Make("TextButton", {
    Size = UDim2.fromOffset(130,45),
    Position = UDim2.new(0.7,0,0.5,0),
    Text = "🐎 DRX HUB",
    Font = Enum.Font.GothamBlack,
    TextSize = 15,
    Visible = false,
    AutoButtonColor = false,
    BackgroundColor3 = Theme.Panel,
    TextColor3 = Theme.Text
}, Gui)

Corner(Logo)
Stroke(Logo)

Minimize.Activated:Connect(function()
    Main.Visible = false
    Logo.Visible = true
end)

Logo.Activated:Connect(function()
    Logo.Visible = false
    Main.Visible = true
end)

--========================================================
-- CLOSE / CLEANUP
--========================================================

Close.Activated:Connect(function()
    if States.ThirdPerson then
        StopThirdPerson()
        States.ThirdPerson = false
    end

    for _,connection in ipairs(Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    Gui:Destroy()
end)

--========================================================
-- RESPAWN SUPPORT
--========================================================

table.insert(Connections,
    Player.CharacterAdded:Connect(function()
        task.wait(0.8)

        if States.ThirdPerson then
            local camera = Workspace.CurrentCamera
            local humanoid = GetHumanoid()

            if camera and humanoid then
                camera.CameraType = Enum.CameraType.Custom
                camera.CameraSubject = humanoid
            end
        end
    end)
)

--========================================================
-- RESPONSIVE
--========================================================

local function UpdateResponsive()
    local camera = Workspace.CurrentCamera
    if not camera then return end

    local width = camera.ViewportSize.X < 600
        and 105 or 125

    Sidebar.Size = UDim2.new(0,width,1,0)
    Content.Position = UDim2.new(0,width,0,0)
    Content.Size = UDim2.new(1,-width,1,0)
end

UpdateResponsive()
RenderPage()

table.insert(Connections,
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(
        UpdateResponsive
    )
)

print("DRX HUB V6.0 LOADED")
