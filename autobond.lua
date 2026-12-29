--========================================================
-- DRX HUB V5.0 | KUDA PETIR UI + SUN SHIELD / DUPE / TELEPORT
-- Update: Sun Shield Toggle, Train Speed, Third Person Camera, Aim Lock
-- Developer: Ralz
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    Developer = "Ralz",
    Since = "29 December 2026",
    SupportedGame = "Dead Rails (Roblox)",
    Version = "5.0"
}

local rgb = Color3.fromRGB
local function Palette(bg, side, panel, panel2, accent, muted, border)
    return { Background = bg, Sidebar = side, Panel = panel, Panel2 = panel2,
        Accent = accent, Muted = muted, Border = border, Text = rgb(245, 249, 255) }
end

local ThemeOrder = {"Electric Blue", "Purple", "Red", "Green"}
local Themes = {
    ["Electric Blue"] = Palette(rgb(8,13,25), rgb(12,20,37), rgb(17,28,49), rgb(30,46,74), rgb(35,130,255), rgb(148,165,190), rgb(38,68,105)),
    Purple = Palette(rgb(15,10,29), rgb(22,15,39), rgb(31,23,52), rgb(51,38,78), rgb(155,95,255), rgb(178,160,200), rgb(85,58,120)),
    Red = Palette(rgb(25,10,14), rgb(36,14,19), rgb(49,21,28), rgb(75,34,42), rgb(255,65,85), rgb(195,155,163), rgb(110,47,58)),
    Green = Palette(rgb(8,20,17), rgb(12,29,23), rgb(17,40,31), rgb(30,62,48), rgb(40,210,135), rgb(145,185,165), rgb(40,95,70))
}

local Items = {
    {"🪨", "Coal"}, {"🩹", "Bandage"}, {"🧪", "Snake Oil"}, {"🔫", "Revolver"},
    {"💥", "Shotgun"}, {"🎯", "Rifle"}, {"📦", "Revolver Ammo"}, {"📦", "Shotgun Shells"},
    {"📦", "Rifle Ammo"}, {"🔥", "Molotov"}, {"🧨", "Dynamite"}, {"🥇", "Gold Bar"}
}

local Words = {
    ID = {
        Information = "Information", MainMenu = "Main Menu", BringItem = "Bring Item", Setting = "Setting",
        InfoTitle = "Informasi DRX HUB", InfoDesc = "Informasi developer dan kompatibilitas.",
        Developer = "Developer", Since = "Dibuat Sejak", Game = "Game Tersedia", Version = "Versi",
        MainTitle = "Main Menu", MainDesc = "Geser tombol untuk menyalakan fitur.",
        Farm = "Auto obligasi", FarmDesc = "Cowboy + Solo Nightmare + Kuda + Auto Hop.",
        Win = "Auto Win", WinDesc = "Penyelesaian permainan otomatis.",
        Coin = "Auto Infinite Coin", CoinDesc = "Dupe Item / Sell Item.",
        Teleport = "Teleport Tujuan", TeleportDesc = "Auto teleport ke Bond / Bank / Boss / Finish.",
        SunShield = "Sun Shield", SunShieldDesc = "Kebal sinar matahari (Vampire).",
        TrainSpeed = "Train Speed", TrainSpeedDesc = "Atur kecepatan kereta 200 / 125 km/jam.",
        Camera = "Third Person Camera", CameraDesc = "Lihat karakter dari sudut ketiga.",
        AimLock = "Aim Lock", AimLockDesc = "Kunci kamera ke kepala musuh terdekat.",
        BringTitle = "Bring Item", BringDesc = "Klik Bring untuk memunculkan & menduplikasi item di depan.",
        Search = "Cari nama item...", NotFound = "Item tidak ditemukan.",
        SettingTitle = "Pengaturan", SettingDesc = "Ubah tampilan secara langsung.",
        Theme = "Warna Tema", Language = "Bahasa",
        Demo = "", Loading = "Memuat..."
    },
    EN = {
        Information = "Information", MainMenu = "Main Menu", BringItem = "Bring Item", Setting = "Setting",
        InfoTitle = "DRX HUB Information", InfoDesc = "Developer and compatibility information.",
        Developer = "Developer", Since = "Created Since", Game = "Supported Game", Version = "Version",
        MainTitle = "Main Menu", MainDesc = "Slide a switch to turn a feature on.",
        Farm = "Auto obligasi", FarmDesc = "Cowboy + Solo Nightmare + Horse + Auto Hop.",
        Win = "Auto Win", WinDesc = "Automatic game completion.",
        Coin = "Auto Infinite Coin", CoinDesc = "Dupe Item / Sell Item.",
        Teleport = "Destination TP", TeleportDesc = "Auto teleport to Bond / Bank / Boss / Finish.",
        SunShield = "Sun Shield", SunShieldDesc = "Immune to sunlight (Vampire).",
        TrainSpeed = "Train Speed", TrainSpeedDesc = "Set train speed 200 / 125 km/h.",
        Camera = "Third Person Camera", CameraDesc = "View your character from third person.",
        AimLock = "Aim Lock", AimLockDesc = "Lock camera to nearest enemy head.",
        BringTitle = "Bring Item", BringDesc = "Press Bring to spawn & duplicate items in front.",
        Search = "Search item name...", NotFound = "No item found.",
        SettingTitle = "Settings", SettingDesc = "Change the appearance instantly.",
        Theme = "Theme Color", Language = "Language",
        Demo = "", Loading = "Loading..."
    }
}

local Language, CurrentTheme, CurrentPage = "ID", "Electric Blue", "Information"
local Theme = Themes[CurrentTheme]
local ToggleState = {Farm = false, Win = false, Coin = false, Teleport = false, SunShield = false, TrainSpeed = false, Camera = false, AimLock = false}

local function T(id) return Words[Language][id] or id end

--========================================================
-- HELPERS
--========================================================
local function Make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do object[property] = value end
    object.Parent = parent
    return object
end

local function Tween(object, time, goal, style, direction)
    local tween = TweenService:Create(object, TweenInfo.new(
        time, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out), goal)
    tween:Play()
    return tween
end

local Bindings = {}
local function Bind(object, property, key)
    object[property] = Theme[key]
    table.insert(Bindings, {object, property, key})
    return object
end

local function Corner(parent, radius)
    return Make("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, parent)
end

local function Stroke(parent, key, thickness)
    local s = Make("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
    Bind(s, "Color", key or "Border")
    return s
end

local function Label(parent, text, size, position, dimensions, font, colorKey)
    local l = Make("TextLabel", {
        BackgroundTransparency = 1, Position = position, Size = dimensions,
        Text = text, TextSize = size, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true
    }, parent)
    Bind(l, "TextColor3", colorKey or "Text")
    return l
end

local function Button(parent, props, radius)
    props.AutoButtonColor = false
    props.Font = props.Font or Enum.Font.GothamBold
    props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
    local b = Make("TextButton", props, parent)
    Corner(b, radius or 9)
    local scale = Make("UIScale", {}, b)
    b.MouseEnter:Connect(function() Tween(scale, 0.15, {Scale = 1.04}) end)
    b.MouseLeave:Connect(function() Tween(scale, 0.15, {Scale = 1}) end)
    b.Activated:Connect(function()
        scale.Scale = 0.9
        Tween(scale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
    end)
    return b
end

--========================================================
-- SCREEN GUI
--========================================================
local OldGui = PlayerGui:FindFirstChild("DRX_HUB_V4") or PlayerGui:FindFirstChild("DRX_HUB_V5")
if OldGui then OldGui:Destroy() end

local Gui = Make("ScreenGui", {
    Name = "DRX_HUB_V5", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Connections = {}

local ToastId = 0
local function Notify(message)
    local old = Gui:FindFirstChild("Toast")
    if old then old:Destroy() end
    ToastId = ToastId + 1
    local id = ToastId
    local toast = Make("TextLabel", {
        Name = "Toast", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0.7, 0, 0, 44),
        Position = UDim2.new(0.5, 0, 1, 10), Text = "⚡ " .. message, TextSize = 12,
        Font = Enum.Font.GothamSemibold, TextWrapped = true, ZIndex = 100
    }, Gui)
    Bind(toast, "BackgroundColor3", "Panel2")
    Bind(toast, "TextColor3", "Text")
    Corner(toast); Stroke(toast, "Accent")
    Tween(toast, 0.4, {Position = UDim2.new(0.5, 0, 1, -64)}, Enum.EasingStyle.Back)
    task.delay(2.2, function()
        if id == ToastId and toast.Parent then
            Tween(toast, 0.3, {Position = UDim2.new(0.5, 0, 1, 10)})
            task.wait(0.3); toast:Destroy()
        end
    end)
end

--========================================================
-- MAIN WINDOW
--========================================================
local Main = Make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.94, 0.84), BorderSizePixel = 0, ClipsDescendants = true, Visible = false
}, Gui)
Bind(Main, "BackgroundColor3", "Background")
Corner(Main, 18)
local MainScale = Make("UIScale", {Scale = 0.7}, Main)
Make("UISizeConstraint", {MaxSize = Vector2.new(780, 500)}, Main)

local MainStroke = Stroke(Main, "Accent", 2)
local Spin = Make("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.85),
        NumberSequenceKeypoint.new(1, 0)
    })
}, MainStroke)
TweenService:Create(Spin, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()

local Header = Make("Frame", {Size = UDim2.new(1, 0, 0, 58), BorderSizePixel = 0}, Main)
Bind(Header, "BackgroundColor3", "Sidebar")

local Horse = Label(Header, "🐎", 28, UDim2.new(0, 12, 0, 0), UDim2.new(0, 36, 1, 0))
local Bolt = Label(Header, "⚡", 20, UDim2.new(0, 47, 0, 0), UDim2.new(0, 22, 1, 0))
Label(Header, "DRX HUB", 19, UDim2.new(0, 74, 0, 0), UDim2.new(1, -175, 1, 0), Enum.Font.GothamBlack)

TweenService:Create(Horse, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Position = UDim2.new(0, 12, 0, -5), Rotation = -8}):Play()

local Minimize = Button(Header, {
    Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -91, 0.5, -17), Text = "−", TextSize = 22
})
Bind(Minimize, "BackgroundColor3", "Panel2")
local Close = Button(Header, {
    Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -45, 0.5, -17),
    Text = "×", TextSize = 21, BackgroundColor3 = rgb(170, 42, 55)
})

local Body = Make("Frame", {
    Position = UDim2.new(0, 0, 0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1
}, Main)

local Sidebar = Make("ScrollingFrame", {
    Size = UDim2.new(0, 150, 1, 0), BorderSizePixel = 0, ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Body)
Bind(Sidebar, "BackgroundColor3", "Sidebar")
Make("UIListLayout", {Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center}, Sidebar)
Make("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12)}, Sidebar)

local Content = Make("Frame", {
    Position = UDim2.new(0, 150, 0, 0), Size = UDim2.new(1, -150, 1, 0),
    BackgroundTransparency = 1, ClipsDescendants = true
}, Body)

local PageScroll = Make("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(1, -24, 1, -20),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Content)
Bind(PageScroll, "ScrollBarImageColor3", "Accent")
Make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, PageScroll)
Make("UIPadding", {
    PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 7),
    PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12)
}, PageScroll)

--========================================================
-- EFEK PETIR
--========================================================
local function Lightning()
    if not Main.Visible then return end
    local flash = Make("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 30
    }, Main)
    Tween(flash, 0.35, {BackgroundTransparency = 1})
    local x = math.random(30, 70) / 100
    local y = 0
    for i = 1, 7 do
        local part = Make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(x, 0, 0, y),
            Size = UDim2.fromOffset(3, 34), Rotation = (i % 2 == 0) and 28 or -28,
            BorderSizePixel = 0, ZIndex = 31, BackgroundColor3 = Theme.Accent
        }, Main)
        Tween(part, 0.45, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.5, function() part:Destroy() end)
        y = y + 29
    end
    task.delay(0.5, function() flash:Destroy() end)
    Bolt.TextSize = 32
    Tween(Bolt, 0.4, {TextSize = 20}, Enum.EasingStyle.Back)
end

--========================================================
-- BACKEND: SUN SHIELD / BRING+DUPE / TELEPORT / TRAIN / CAMERA / AIMLOCK
--========================================================
local Backend = {
    sunOn = false,
    sunConn = nil,
    sunCharConn = nil,
    tpOn = false,
    tpThread = nil,
    tpIndex = 1,
    tpTarget = nil,
    farmOn = false,
    winOn = false,
    coinOn = false,
    trainFastOn = false,
    cameraThirdPerson = false,
    aimLockOn = false,
    aimConn = nil,
}

local function GetChar()
    local char = Player.Character
    if char then
        return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
    end
    return nil, nil, nil
end

local function SetNoclip(state)
    local char = GetChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then pcall(function() p.CanCollide = not state end) end
    end
end

local function GetObjPos(obj)
    if obj:IsA("Model") then
        local ok, p = pcall(function() return obj:GetPivot().Position end)
        if ok then return p end
        return obj.PrimaryPart and obj.PrimaryPart.Position or nil
    elseif obj:IsA("BasePart") then
        return obj.Position
    end
    return nil
end

-- ==============================================
-- 1. SUN SHIELD VAMPIR (ANTI MATI DI MATAHARI)
-- ==============================================
local function ApplySunShieldToChar()
    if not Backend.sunOn then return end
    local char, hrp, hum = GetChar()
    if not hum then return end

    pcall(function()
        hum.MaxHealth = 100000
        hum.Health = 100000
        hum.BreakJointsOnDeath = false
    end)

    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    end)

    if Backend.sunConn then
        pcall(function() Backend.sunConn:Disconnect() end)
        Backend.sunConn = nil
    end
    Backend.sunConn = hum.HealthChanged:Connect(function(hp)
        if Backend.sunOn and hum.Parent and hum.Health > 0 then
            if hum.Health < hum.MaxHealth then
                pcall(function() hum.Health = hum.MaxHealth end)
            end
        end
    end)
end

local function StartSunShield()
    Backend.sunOn = true
    ApplySunShieldToChar()

    if not Backend.sunCharConn then
        Backend.sunCharConn = Player.CharacterAdded:Connect(function(char)
            task.wait(0.8)
            if Backend.sunOn then
                ApplySunShieldToChar()
            end
        end)
    end

    task.spawn(function()
        while Backend.sunOn do
            local char, hrp, hum = GetChar()
            if char and hum and hum.Health > 0 then
                if hum.MaxHealth < 100000 then
                    pcall(function()
                        hum.MaxHealth = 100000
                        hum.Health = 100000
                    end)
                elseif hum.Health < hum.MaxHealth then
                    pcall(function() hum.Health = hum.MaxHealth end)
                end
            end
            task.wait(0.05)
        end
    end)

    Notify("🛡️ Sun Shield Vampir ON — kebal matahari!")
    return true
end

local function StopSunShield()
    Backend.sunOn = false
    if Backend.sunConn then
        pcall(function() Backend.sunConn:Disconnect() end)
        Backend.sunConn = nil
    end
    local _, _, hum = GetChar()
    if hum then
        pcall(function()
            hum.MaxHealth = 100
            hum.Health = 100
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
        end)
    end
    Notify("🛡️ Sun Shield Vampir OFF")
end

-- ==============================================
-- 2. BRING ITEM + DUPE (MUNCUL BANYAK & BISA DIAMBIL)
-- ==============================================
local ItemKeywordMap = {
    ["coal"] = "coal",
    ["bandage"] = "bandage",
    ["snake oil"] = "snake",
    ["revolver"] = "revolver",
    ["shotgun"] = "shotgun",
    ["rifle"] = "rifle",
    ["revolver ammo"] = "ammo",
    ["shotgun shells"] = "shell",
    ["rifle ammo"] = "ammo",
    ["molotov"] = "molotov",
    ["dynamite"] = "dynamite",
    ["gold bar"] = "gold",
}

local function FindItemSource(key)
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end
    table.insert(roots, RS)
    local bp = Player:FindFirstChild("Backpack")
    if bp then table.insert(roots, bp) end
    if Player.Character then table.insert(roots, Player.Character) end

    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(list) do
                if obj and obj.Parent then
                    local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
                    if nm:find(key, 1, true) then
                        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool") then
                            return obj
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function SpawnDupeInFront(displayName, count)
    count = count or 10
    local key = ItemKeywordMap[string.lower(displayName)] or string.lower(displayName)
    local char, hrp = GetChar()
    if not char or not hrp then Notify("Karakter belum siap."); return end

    local source = FindItemSource(key)
    if not source then
        Notify("❌ " .. displayName .. " tidak ditemukan di map/RS/Backpack.")
        return
    end

    local originCF = hrp.CFrame
    local placed = 0

    for i = 1, count do
        local clone
        local ok = pcall(function() clone = source:Clone() end)
        if ok and clone then
            local angle = ((i - 1) / count) * math.pi * 2
            local radius = 3.5 + (i % 3) * 1.5
            local posOffset = Vector3.new(
                math.sin(angle) * radius,
                1.5 + (i % 3) * 0.6,
                -math.abs(math.cos(angle)) * radius - 2.5
            )
            local targetCF = originCF * CFrame.new(posOffset)
            targetCF = targetCF * CFrame.Angles(0, angle, 0)

            if clone:IsA("Model") then
                local okPivot = pcall(function() clone:PivotTo(targetCF) end)
                if not okPivot then
                    local anyPart = clone:FindFirstChildWhichIsA("BasePart", true)
                    if anyPart then
                        local delta = targetCF.Position - clone:GetPivot().Position
                        pcall(function() clone:PivotTo(clone:GetPivot() + delta) end)
                    end
                end
                for _, p in ipairs(clone:GetDescendants()) do
                    if p:IsA("BasePart") then
                        pcall(function()
                            p.Anchored = false
                            p.CanCollide = true
                        end)
                    end
                end

                -- Tambah ProximityPrompt agar bisa diambil
                local promptPart = clone:FindFirstChildWhichIsA("BasePart", true)
                if promptPart then
                    local prompt = Instance.new("ProximityPrompt")
                    prompt.ActionText = "Pick Up"
                    prompt.ObjectText = displayName
                    prompt.HoldDuration = 0
                    prompt.KeyboardKeyCode = Enum.KeyCode.E
                    prompt.MaxActivationDistance = 10
                    prompt.Parent = promptPart
                    prompt.Triggered:Connect(function(player)
                        if player == Player then
                            if clone:IsA("Tool") then
                                clone.Parent = Player.Backpack
                            else
                                -- Coba masukkan ke Backpack atau Character
                                local bp = Player:FindFirstChild("Backpack")
                                if bp then
                                    clone.Parent = bp
                                else
                                    clone.Parent = char
                                end
                            end
                            Notify("✅ " .. displayName .. " diambil!")
                        end
                    end)
                end

                local rt = workspace:FindFirstChild("RuntimeItems")
                local parentTo = rt or workspace
                pcall(function() clone.Parent = parentTo end)

            elseif clone:IsA("BasePart") then
                pcall(function()
                    clone.CFrame = targetCF
                    clone.Anchored = false
                    clone.CanCollide = true
                end)
                local prompt = Instance.new("ProximityPrompt")
                prompt.ActionText = "Pick Up"
                prompt.ObjectText = displayName
                prompt.HoldDuration = 0
                prompt.KeyboardKeyCode = Enum.KeyCode.E
                prompt.MaxActivationDistance = 10
                prompt.Parent = clone
                prompt.Triggered:Connect(function(player)
                    if player == Player then
                        local bp = Player:FindFirstChild("Backpack")
                        if bp then
                            clone.Parent = bp
                        else
                            clone.Parent = char
                        end
                        Notify("✅ " .. displayName .. " diambil!")
                    end
                end)
                local rt = workspace:FindFirstChild("RuntimeItems")
                local parentTo = rt or workspace
                pcall(function() clone.Parent = parentTo end)

            elseif clone:IsA("Tool") then
                local bp = Player:FindFirstChild("Backpack") or char
                pcall(function() clone.Parent = bp end)
            end
            placed += 1
        end
    end

    if source:IsA("Tool") then
        local bp = Player:FindFirstChild("Backpack") or char
        for _ = 1, math.min(count, 6) do
            local tClone
            if pcall(function() tClone = source:Clone() end) and tClone then
                pcall(function() tClone.Parent = bp end)
                placed += 1
            end
        end
    end

    if placed > 0 then
        Notify("📦 " .. displayName .. " x" .. placed .. " muncul & bisa diambil!")
    else
        Notify("⚠️ Gagal spawn " .. displayName)
    end
end

-- ==============================================
-- 3. TELEPORT TUJUAN (AUTO / TOGGLE)
-- ==============================================
local TeleportGroups = {
    { label = "Bond", keys = {"bond"} },
    { label = "Vault/Bank", keys = {"vault", "safe", "deposit", "bank"} },
    { label = "Boss", keys = {"banker", "captain", "prescott", "werewolf", "outlaw"} },
    { label = "Key/Code", keys = {"code", "combo", "key", "note", "password"} },
    { label = "Doctor/Shop", keys = {"doctor", "shop", "trader", "peddler", "gold"} },
    { label = "Finish", keys = {"finish", "mexico", "endzone", "extraction"} },
}

local function SafeTeleportTo(pos)
    local char, hrp = GetChar()
    if not char or not hrp then return false end

    hrp.Anchored = true
    hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    hrp.Velocity = Vector3.zero
    hrp.RotVelocity = Vector3.zero
    if hrp.AssemblyLinearVelocity then hrp.AssemblyLinearVelocity = Vector3.zero end

    local t0 = os.clock()
    while os.clock() - t0 < 0.25 do
        local _, r = GetChar()
        if r then
            r.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
            r.Velocity = Vector3.zero
            r.RotVelocity = Vector3.zero
        end
        RunService.Heartbeat:Wait()
    end
    hrp.Anchored = false
    return true
end

local function FindNearestInGroup(group)
    local char, hrp = GetChar()
    if not char or not hrp then return nil end

    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    local best, bestDist = nil, math.huge
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(list) do
                if obj and obj.Parent and obj ~= char then
                    if obj:IsA("Model") or obj:IsA("BasePart") then
                        local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
                        for _, kw in ipairs(group.keys) do
                            if nm:find(kw, 1, true) then
                                local pos = GetObjPos(obj)
                                if pos then
                                    local d = (pos - hrp.Position).Magnitude
                                    if d < bestDist then
                                        bestDist = d
                                        best = { obj = obj, pos = pos, label = group.label }
                                    end
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function StartTeleportLoop()
    if Backend.tpOn then return true end
    Backend.tpOn = true

    Backend.tpThread = task.spawn(function()
        while Backend.tpOn do
            local char, hrp = GetChar()
            if char and hrp then
                local found = nil
                for i = 0, #TeleportGroups - 1 do
                    local idx = ((Backend.tpIndex + i - 1) % #TeleportGroups) + 1
                    local res = FindNearestInGroup(TeleportGroups[idx])
                    if res then
                        found = res
                        Backend.tpIndex = idx
                        break
                    end
                end

                if found then
                    SafeTeleportTo(found.pos)
                    Notify("🎯 TP ke " .. found.label .. " (" .. found.obj.Name .. ")")
                else
                    Backend.stepZ = Backend.stepZ or 30000
                    if Backend.stepZ < -80000 then Backend.stepZ = 30000 end
                    SafeTeleportTo(Vector3.new(0, 55, Backend.stepZ))
                    Backend.stepZ -= 2500
                    Notify("🔍 Scan area Z=" .. math.floor(Backend.stepZ))
                end
            end
            task.wait(1.5)
        end
    end)
    return true
end

local function StopTeleportLoop()
    Backend.tpOn = false
    if Backend.tpThread then
        pcall(task.cancel, Backend.tpThread)
        Backend.tpThread = nil
    end
    Notify("⏹ Teleport OFF")
end

-- ==============================================
-- 4. AUTO WIN / COIN / FARM (SEDERHANA)
-- ==============================================
local function StartAutoWin()
    if Backend.winOn then return true end
    Backend.winOn = true
    task.spawn(function()
        while Backend.winOn do
            pcall(function()
                local char, hrp = GetChar()
                if char and hrp then
                    SafeTeleportTo(Vector3.new(0, 20, -79000))
                    for _, obj in ipairs(workspace:GetChildren()) do
                        if obj:IsA("BasePart") and type(obj.Name) == "string" then
                            local n = obj.Name:lower()
                            if n:find("finish") or n:find("mexico") or n:find("endzone") then
                                local p = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if p then pcall(function() fireproximityprompt(p, 1) end) end
                            end
                        end
                    end
                end
            end)
            task.wait(1.2)
        end
    end)
    return true
end

local function StopAutoWin() Backend.winOn = false end

local function StartAutoCoin()
    if Backend.coinOn then return true end
    Backend.coinOn = true
    task.spawn(function()
        while Backend.coinOn do
            local char, hrp = GetChar()
            if char and hrp then
                for _, obj in ipairs(workspace:GetChildren()) do
                    if not Backend.coinOn then break end
                    if obj:IsA("Model") or obj:IsA("BasePart") then
                        local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
                        if nm:find("sell") or nm:find("shop") or nm:find("peddler") or nm:find("trader") or nm:find("gold") then
                            local pos = GetObjPos(obj)
                            if pos and (pos - hrp.Position).Magnitude <= 500 then
                                SafeTeleportTo(pos)
                                local p = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if p then pcall(function() fireproximityprompt(p, 1) end) end
                            end
                        end
                    end
                end
            end
            task.wait(0.8)
        end
    end)
    return true
end

local function StopAutoCoin() Backend.coinOn = false end

-- ==============================================
-- 5. TRAIN SPEED (200 / 125 km/h)
-- ==============================================
local function SetTrainSpeed(speed)
    local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
    if not train then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("VehicleSeat") then
                train = obj.Parent
                break
            end
        end
    end
    if not train then
        Notify("⚠️ Kereta tidak ditemukan.")
        return
    end

    local seat = train:FindFirstChildWhichIsA("VehicleSeat", true)
    if seat then
        -- Coba set atribut MaxSpeed jika ada
        if seat:GetAttribute("MaxSpeed") then
            seat:SetAttribute("MaxSpeed", speed)
        end
        -- Coba set ThrottleFloat (relatif terhadap max speed)
        -- Untuk kecepatan absolut, kita coba set Velocity langsung jika ada constraint
        local constraint = train:FindFirstChildWhichIsA("PrismaticConstraint", true)
        if constraint then
            constraint.Speed = speed
        end
        -- Fallback: set MaxSpeed di model
        if train:GetAttribute("MaxSpeed") then
            train:SetAttribute("MaxSpeed", speed)
        end
        Notify("🚂 Kecepatan kereta diatur ke " .. speed .. " km/h")
    else
        Notify("⚠️ VehicleSeat tidak ditemukan di kereta.")
    end
end

-- ==============================================
-- 6. THIRD PERSON CAMERA
-- ==============================================
local function SetThirdPersonCamera(enabled)
    if enabled then
        Player.CameraMode = Enum.CameraMode.Classic
        Player.CameraMaxZoomDistance = 12
        Player.CameraMinZoomDistance = 12
        Backend.cameraThirdPerson = true
        Notify("📷 Kamera orang ketiga ON — lihat karaktermu!")
    else
        Player.CameraMode = Enum.CameraMode.Classic
        Player.CameraMaxZoomDistance = 128
        Player.CameraMinZoomDistance = 0.5
        Backend.cameraThirdPerson = false
        Notify("📷 Kamera orang ketiga OFF")
    end
end

-- ==============================================
-- 7. AIM LOCK (KEPALA MUSUH TERDEKAT)
-- ==============================================
local function StartAimLock()
    if Backend.aimLockOn then return end
    Backend.aimLockOn = true

    Backend.aimConn = RunService.RenderStepped:Connect(function()
        if not Backend.aimLockOn then return end
        local char, hrp = GetChar()
        if not char or not hrp then return end

        local closestHead, closestDist = nil, math.huge
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= Player and other.Character then
                local head = other.Character:FindFirstChild("Head")
                if head then
                    local dist = (head.Position - hrp.Position).Magnitude
                    if dist < closestDist then
                        closestDist = dist
                        closestHead = head
                    end
                end
            end
        end

        if closestHead then
            local camera = workspace.CurrentCamera
            local lookAt = closestHead.Position
            camera.CFrame = CFrame.new(camera.CFrame.Position, lookAt)
        end
    end)

    Notify("🎯 Aim Lock ON — kamera mengunci kepala musuh terdekat!")
end

local function StopAimLock()
    Backend.aimLockOn = false
    if Backend.aimConn then
        pcall(function() Backend.aimConn:Disconnect() end)
        Backend.aimConn = nil
    end
    Notify("🎯 Aim Lock OFF")
end

-- ==============================================
-- HANDLE TOGGLE
-- ==============================================
local function HandleToggle(key, stateOn)
    if key == "Teleport" then
        if stateOn then return StartTeleportLoop() else StopTeleportLoop(); return true end
    elseif key == "Win" then
        if stateOn then return StartAutoWin() else StopAutoWin(); return true end
    elseif key == "Coin" then
        if stateOn then return StartAutoCoin() else StopAutoCoin(); return true end
    elseif key == "SunShield" then
        if stateOn then return StartSunShield() else StopSunShield(); return true end
    elseif key == "TrainSpeed" then
        if stateOn then
            SetTrainSpeed(200)
        else
            SetTrainSpeed(125)
        end
        return true
    elseif key == "Camera" then
        SetThirdPersonCamera(stateOn)
        return true
    elseif key == "AimLock" then
        if stateOn then StartAimLock() else StopAimLock(); return true end
    elseif key == "Farm" then
        Notify("ℹ️ Auto obligasi tidak difokuskan. Gunakan Teleport / Bring.")
        return false
    end
    return true
end

local function CleanupBackend()
    StopSunShield()
    StopTeleportLoop()
    StopAutoWin()
    StopAutoCoin()
    StopAimLock()
    SetNoclip(false)
end

--========================================================
-- KARTU & TOGGLE
--========================================================
local function Card(height, order)
    local c = Make("Frame", {
        Size = UDim2.new(1, 0, 0, height), BorderSizePixel = 0, LayoutOrder = order or 0
    }, PageScroll)
    Bind(c, "BackgroundColor3", "Panel")
    Corner(c); Stroke(c)
    return c
end

local function Heading(title, description)
    local f = Make("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = -1}, PageScroll)
    Label(f, title, 20, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 30), Enum.Font.GothamBlack)
    Label(f, description, 11, UDim2.new(0, 0, 0, 30), UDim2.new(1, 0, 0, 24), nil, "Muted")
end

local function ToggleCard(key, order)
    local c = Card(78, order)
    local glow = Stroke(Make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, c), "Accent", 2)
    Corner(glow.Parent)

    Label(c, T(key), 13, UDim2.new(0, 14, 0, 9), UDim2.new(1, -90, 0, 24), Enum.Font.GothamBold)
    Label(c, T(key .. "Desc"), 10, UDim2.new(0, 14, 0, 34), UDim2.new(1, -90, 0, 36), nil, "Muted")

    local track = Make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(58, 30), Text = "", AutoButtonColor = false
    }, c)
    Corner(track, 15)
    local knob = Make("Frame", {Size = UDim2.fromOffset(24, 24), BorderSizePixel = 0}, track)
    Corner(knob, 12)
    local state = Make("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 9,
        Font = Enum.Font.GothamBlack, ZIndex = 2
    }, knob)

    local function draw(time)
        local on = ToggleState[key]
        Tween(knob, time, {
            Position = UDim2.fromOffset(on and 31 or 3, 3),
            BackgroundColor3 = on and Color3.new(1, 1, 1) or rgb(130, 138, 150)
        }, Enum.EasingStyle.Back)
        Tween(track, time, {BackgroundColor3 = on and Theme.Accent or Theme.Panel2})
        Tween(glow, time, {Transparency = on and 0 or 1})
        state.Text = on and "ON" or "OFF"
        state.TextColor3 = on and Theme.Accent or Color3.new(1, 1, 1)
    end
    draw(0)

    track.Activated:Connect(function()
        local newState = not ToggleState[key]
        ToggleState[key] = newState
        if newState then Lightning() end
        local ok = HandleToggle(key, newState)
        if newState and ok == false then ToggleState[key] = false end
        draw(0.28)
        Notify(T(key) .. (ToggleState[key] and " ON" or " OFF"))
    end)
end

--========================================================
-- HALAMAN
--========================================================
local NavButtons = {}
local RenderPage, RefreshNavigation, ApplyTheme
local Pages = {}

function Pages.Information()
    Heading(T("InfoTitle"), T("InfoDesc"))
    local rows = {
        {"👤", "Developer", CONFIG.Developer}, {"📅", "Since", CONFIG.Since},
        {"🚂", "Game", CONFIG.SupportedGame}, {"⚡", "Version", CONFIG.Version}
    }
    for i, row in ipairs(rows) do
        local c = Card(62, i)
        Label(c, row[1], 22, UDim2.new(0, 12, 0, 0), UDim2.new(0, 32, 1, 0))
        Label(c, T(row[2]), 10, UDim2.new(0, 52, 0, 9), UDim2.new(1, -60, 0, 18), nil, "Muted")
        Label(c, row[3], 14, UDim2.new(0, 52, 0, 28), UDim2.new(1, -60, 0, 26), Enum.Font.GothamBold)
    end
end

function Pages.MainMenu()
    Heading(T("MainTitle"), T("MainDesc"))
    ToggleCard("Farm", 1)
    ToggleCard("Win", 2)
    ToggleCard("Coin", 3)
    ToggleCard("Teleport", 4)
    ToggleCard("SunShield", 5)
    ToggleCard("TrainSpeed", 6)
    ToggleCard("Camera", 7)
    ToggleCard("AimLock", 8)
end

function Pages.BringItem()
    Heading(T("BringTitle"), T("BringDesc"))
    local search = Make("TextBox", {
        Size = UDim2.new(1, 0, 0, 38), PlaceholderText = "🔍 " .. T("Search"), Text = "",
        TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false, LayoutOrder = 0
    }, PageScroll)
    Bind(search, "BackgroundColor3", "Panel2")
    Bind(search, "TextColor3", "Text")
    Bind(search, "PlaceholderColor3", "Muted")
    Corner(search, 10); Stroke(search)

    local rows = {}
    for i, item in ipairs(Items) do
        local c = Card(52, i)
        Label(c, item[1], 20, UDim2.new(0, 12, 0, 0), UDim2.new(0, 30, 1, 0))
        Label(c, item[2], 12, UDim2.new(0, 46, 0, 0), UDim2.new(1, -130, 1, 0), Enum.Font.GothamBold)
        local bring = Button(c, {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(70, 32), Text = "BRING", TextSize = 11
        })
        Bind(bring, "BackgroundColor3", "Accent")
        bring.Activated:Connect(function()
            Lightning()
            SpawnDupeInFront(item[2], 10)
        end)
        rows[c] = string.lower(item[2])
    end

    local empty = Label(PageScroll, T("NotFound"), 12, UDim2.new(), UDim2.new(1, 0, 0, 34), nil, "Muted")
    empty.LayoutOrder = 100; empty.Visible = false

    search:GetPropertyChangedSignal("Text"):Connect(function()
        local query, found = string.lower(search.Text), false
        for c, name in pairs(rows) do
            c.Visible = string.find(name, query, 1, true) ~= nil
            found = found or c.Visible
        end
        empty.Visible = not found
    end)
end

function Pages.Setting()
    Heading(T("SettingTitle"), T("SettingDesc"))
    local function choices(order, title, list, selected, textOf, onPick)
        local c = Card(44 + #list * 40, order)
        Label(c, T(title), 13, UDim2.new(0, 14, 0, 8), UDim2.new(1, -28, 0, 24), Enum.Font.GothamBold)
        for i, value in ipairs(list) do
            local b = Button(c, {
                Position = UDim2.new(0, 12, 0, 38 + (i - 1) * 40), Size = UDim2.new(1, -24, 0, 34),
                Text = textOf(value) .. (value == selected and " ✓" or ""), TextSize = 11
            })
            Bind(b, "BackgroundColor3", value == selected and "Accent" or "Panel2")
            b.Activated:Connect(function() onPick(value) end)
        end
    end
    choices(1, "Theme", ThemeOrder, CurrentTheme, function(v) return v end, function(name)
        CurrentTheme = name; Theme = Themes[name]; ApplyTheme(); Lightning()
    end)
    choices(2, "Language", {"ID", "EN"}, Language,
        function(v) return v == "ID" and "Indonesia" or "English" end,
        function(code) Language = code; RefreshNavigation(); RenderPage() end)
end

function RenderPage()
    for _, child in ipairs(PageScroll:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then child:Destroy() end
    end
    Pages[CurrentPage]()
    PageScroll.CanvasPosition = Vector2.new(0, 0)
    PageScroll.Position = UDim2.new(0, 60, 0, 10)
    Tween(PageScroll, 0.35, {Position = UDim2.new(0, 12, 0, 10)})
end

function RefreshNavigation()
    for key, b in pairs(NavButtons) do
        b.Text = T(key)
        local active = key == CurrentPage
        Tween(b, 0.25, {
            BackgroundColor3 = active and Theme.Accent or Theme.Panel,
            TextColor3 = active and Color3.new(1, 1, 1) or Theme.Muted
        })
    end
end

function ApplyTheme()
    for i = #Bindings, 1, -1 do
        local object, property, key = Bindings[i][1], Bindings[i][2], Bindings[i][3]
        if object.Parent then object[property] = Theme[key]
        else table.remove(Bindings, i) end
    end
    RefreshNavigation(); RenderPage()
end

for i, key in ipairs({"Information", "MainMenu", "BringItem", "Setting"}) do
    local b = Button(Sidebar, {
        Size = UDim2.new(1, -16, 0, 42), Text = T(key), TextSize = 11,
        BackgroundColor3 = Theme.Panel, LayoutOrder = i
    })
    NavButtons[key] = b
    b.Activated:Connect(function()
        CurrentPage = key; RefreshNavigation(); RenderPage()
    end)
end

--========================================================
-- LOGO MELAYANG
--========================================================
local Logo = Make("TextButton", {
    Size = UDim2.fromOffset(136, 48), Position = UDim2.new(0.72, 0, 0.45, 0),
    Text = "🐎⚡ DRX HUB", TextSize = 15, Font = Enum.Font.GothamBlack,
    AutoButtonColor = false, Visible = false, ZIndex = 50
}, Gui)
Bind(Logo, "BackgroundColor3", "Panel")
Bind(Logo, "TextColor3", "Text")
Corner(Logo, 14)
local LogoStroke = Stroke(Logo, "Accent", 2)
TweenService:Create(LogoStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Transparency = 0.7, Thickness = 4}):Play()

local function OpenMain()
    Logo.Visible = false; Main.Visible = true
    MainScale.Scale = 0.6
    Tween(MainScale, 0.45, {Scale = 1}, Enum.EasingStyle.Back)
    task.delay(0.2, Lightning)
end

local dragInput, dragStart, startPos, moved
Logo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput, dragStart, moved = input, input.Position, false
        startPos = Logo.AbsolutePosition - Gui.AbsolutePosition
    end
end)
table.insert(Connections, UIS.InputChanged:Connect(function(input)
    if not dragInput then return end
    local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    if not (isMouse or input == dragInput) then return end
    local delta = input.Position - dragStart
    if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then moved = true end
    if moved then
        local size = Gui.AbsoluteSize
        Logo.Position = UDim2.fromOffset(
            math.clamp(startPos.X + delta.X, 0, math.max(0, size.X - Logo.AbsoluteSize.X)),
            math.clamp(startPos.Y + delta.Y, 0, math.max(0, size.Y - Logo.AbsoluteSize.Y)))
    end
end))
table.insert(Connections, UIS.InputEnded:Connect(function(input)
    if not dragInput then return end
    local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1
    if isMouse or input == dragInput then
        dragInput = nil
        if not moved then OpenMain() end
    end
end))

Minimize.Activated:Connect(function()
    Tween(MainScale, 0.2, {Scale = 0.5})
    task.wait(0.2)
    Main.Visible = false; Logo.Visible = true
end)

Close.Activated:Connect(function()
    CleanupBackend()
    for _, c in ipairs(Connections) do c:Disconnect() end
    Gui:Destroy()
end)

table.insert(Connections, Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if Backend.sunOn then ApplySunShieldToChar() end
end))

--========================================================
-- RESPONSIVE
--========================================================
local function UpdateResponsive()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local width = camera.ViewportSize.X < 600 and 104 or 150
    Sidebar.Size = UDim2.new(0, width, 1, 0)
    Content.Position = UDim2.new(0, width, 0, 0)
    Content.Size = UDim2.new(1, -width, 1, 0)
end

if workspace.CurrentCamera then
    table.insert(Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsive))
end

--========================================================
-- START
--========================================================
UpdateResponsive()
RefreshNavigation()
RenderPage()

local Splash = Make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(250, 150), BorderSizePixel = 0
}, Gui)
Bind(Splash, "BackgroundColor3", "Background")
Corner(Splash, 18)
Stroke(Splash, "Accent", 2)

local Runner = Label(Splash, "🐎", 40, UDim2.new(0, 15, 0, 14), UDim2.fromOffset(50, 50))
local title = Label(Splash, "⚡ DRX HUB ⚡", 22, UDim2.new(0, 0, 0, 70), UDim2.new(1, 0, 0, 30), Enum.Font.GothamBlack)
title.TextXAlignment = Enum.TextXAlignment.Center
local loading = Label(Splash, T("Loading"), 10, UDim2.new(0, 0, 0, 102), UDim2.new(1, 0, 0, 18), nil, "Muted")
loading.TextXAlignment = Enum.TextXAlignment.Center

local bar = Make("Frame", {Position = UDim2.new(0, 20, 1, -20), Size = UDim2.new(1, -40, 0, 6), BorderSizePixel = 0}, Splash)
Bind(bar, "BackgroundColor3", "Panel2")
Corner(bar, 3)
local fill = Make("Frame", {Size = UDim2.fromScale(0, 1), BorderSizePixel = 0}, bar)
Bind(fill, "BackgroundColor3", "Accent")
Corner(fill, 3)

Tween(Runner, 1.6, {Position = UDim2.new(1, -65, 0, 14)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
Tween(fill, 1.6, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

task.delay(1.8, function()
    if not Gui.Parent then return end
    Splash:Destroy()
    OpenMain()
end)

task.spawn(function()
    while Gui.Parent do
        task.wait(math.random(6, 10))
        if Gui.Parent then Lightning() end
    end
end)

print("DRX HUB V" .. CONFIG.Version .. " loaded successfully.")
