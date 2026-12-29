--========================================================
-- DRX HUB V5.0 | KUDA PETIR UI + FUNCTIONAL BACKEND
-- Developer: Ralz
-- Toggle switch | Daftar item | Animasi | Mobile + PC
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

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
    return {
        Background = bg, Sidebar = side, Panel = panel, Panel2 = panel2,
        Accent = accent, Muted = muted, Border = border, Text = rgb(245, 249, 255)
    }
end

local ThemeOrder = {"Electric Blue", "Purple", "Red", "Green"}
local Themes = {
    ["Electric Blue"] = Palette(rgb(8,13,25), rgb(12,20,37), rgb(17,28,49), rgb(30,46,74), rgb(35,130,255), rgb(148,165,190), rgb(38,68,105)),
    Purple = Palette(rgb(15,10,29), rgb(22,15,39), rgb(31,23,52), rgb(51,38,78), rgb(155,95,255), rgb(178,160,200), rgb(85,58,120)),
    Red = Palette(rgb(25,10,14), rgb(36,14,19), rgb(49,21,28), rgb(75,34,42), rgb(255,65,85), rgb(195,155,163), rgb(110,47,58)),
    Green = Palette(rgb(8,20,17), rgb(12,29,23), rgb(17,40,31), rgb(30,62,48), rgb(40,210,135), rgb(145,185,165), rgb(40,95,70))
}

-- Daftar item untuk menu Bring Item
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
        Farm = "Auto Farm Bond", FarmDesc = "Rekomendasi class: Cowboy.",
        Win = "Auto Win", WinDesc = "Penyelesaian permainan otomatis.",
        Coin = "Auto Infinite Coin", CoinDesc = "Dupe Item / Sell Item.",
        BringTitle = "Bring Item", BringDesc = "Pilih item lalu tekan Bring.",
        Search = "Cari nama item...", NotFound = "Item tidak ditemukan.",
        SettingTitle = "Pengaturan", SettingDesc = "Ubah tampilan secara langsung.",
        Theme = "Warna Tema", Language = "Bahasa",
        Demo = "(demo, belum terhubung ke game)", Loading = "Memuat..."
    },
    EN = {
        Information = "Information", MainMenu = "Main Menu", BringItem = "Bring Item", Setting = "Setting",
        InfoTitle = "DRX HUB Information", InfoDesc = "Developer and compatibility information.",
        Developer = "Developer", Since = "Created Since", Game = "Supported Game", Version = "Version",
        MainTitle = "Main Menu", MainDesc = "Slide a switch to turn a feature on.",
        Farm = "Auto Farm Bond", FarmDesc = "Recommended class: Cowboy.",
        Win = "Auto Win", WinDesc = "Automatic game completion.",
        Coin = "Auto Infinite Coin", CoinDesc = "Dupe Item / Sell Item.",
        BringTitle = "Bring Item", BringDesc = "Pick an item and press Bring.",
        Search = "Search item name...", NotFound = "No item found.",
        SettingTitle = "Settings", SettingDesc = "Change the appearance instantly.",
        Theme = "Theme Color", Language = "Language",
        Demo = "(demo, not connected to the game)", Loading = "Loading..."
    }
}

local Language, CurrentTheme, CurrentPage = "ID", "Electric Blue", "Information"
local Theme = Themes[CurrentTheme]
local ToggleState = {Farm = false, Win = false, Coin = false}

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
    local s = Make("UIStroke", {
        Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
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
    Corner(toast)
    Stroke(toast, "Accent")
    Tween(toast, 0.4, {Position = UDim2.new(0.5, 0, 1, -64)}, Enum.EasingStyle.Back)

    task.delay(2.2, function()
        if id == ToastId and toast.Parent then
            Tween(toast, 0.3, {Position = UDim2.new(0.5, 0, 1, 10)})
            task.wait(0.3)
            toast:Destroy()
        end
    end)
end

--========================================================
-- MAIN WINDOW
--========================================================
local Main = Make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.94, 0.84), BorderSizePixel = 0, ClipsDescendants = true,
    Visible = false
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
TweenService:Create(Spin, TweenInfo.new(3, Enum.EasingStyle.Linear,
    Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()

local Header = Make("Frame", {Size = UDim2.new(1, 0, 0, 58), BorderSizePixel = 0}, Main)
Bind(Header, "BackgroundColor3", "Sidebar")

local Horse = Label(Header, "🐎", 28, UDim2.new(0, 12, 0, 0), UDim2.new(0, 36, 1, 0))
local Bolt = Label(Header, "⚡", 20, UDim2.new(0, 47, 0, 0), UDim2.new(0, 22, 1, 0))
local HeaderTitle = Label(Header, "DRX HUB", 19, UDim2.new(0, 74, 0, 0),
    UDim2.new(1, -175, 1, 0), Enum.Font.GothamBlack)

TweenService:Create(Horse, TweenInfo.new(0.35, Enum.EasingStyle.Sine,
    Enum.EasingDirection.InOut, -1, true), {Position = UDim2.new(0, 12, 0, -5), Rotation = -8}):Play()

local Minimize = Button(Header, {
    Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -91, 0.5, -17),
    Text = "−", TextSize = 22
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
-- BACKEND: FEATURES (AUTO BOND, WIN, COIN, BRING)
--========================================================
local Features = {}
local FarmRuntime = {
    running = false,
    lockConn = nil,
    lockCF = nil,
    lockOn = false,
    ecsClaimed = {},
    processed = setmetatable({}, {__mode = "k"}),
    tracked = setmetatable({}, {__mode = "k"}),
    vaultState = setmetatable({}, {__mode = "k"}),
    lastScan = 0,
    sessionStartBonds = 0,
    verifiedBonds = 0,
    claimedBonds = 0,
    targetsKilled = 0,
}
local WinRuntime = { running = false, thread = nil }
local CoinRuntime = { running = false, thread = nil }

local function InLobby()
    return workspace:FindFirstChild("TeleportZones") ~= nil
        or workspace:FindFirstChild("BondProductOptions") ~= nil
end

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
        if p:IsA("BasePart") then
            pcall(function() p.CanCollide = not state end)
        end
    end
end

local function StartLock(cf)
    FarmRuntime.lockCF = cf
    FarmRuntime.lockOn = true
    if not FarmRuntime.lockConn then
        FarmRuntime.lockConn = RunService.Heartbeat:Connect(function()
            if FarmRuntime.lockOn and FarmRuntime.lockCF then
                local _, hrp = GetChar()
                if hrp then
                    hrp.CFrame = FarmRuntime.lockCF
                    hrp.Velocity = Vector3.zero
                    hrp.RotVelocity = Vector3.zero
                end
            end
        end)
    end
end

local function StopLock()
    FarmRuntime.lockOn = false
    FarmRuntime.lockCF = nil
    if FarmRuntime.lockConn then
        pcall(function() FarmRuntime.lockConn:Disconnect() end)
        FarmRuntime.lockConn = nil
    end
end

local function StopMovement()
    StopLock()
    local char, hrp, hum = GetChar()
    if hrp then
        hrp.Anchored = false
        hrp.Velocity = Vector3.zero
        hrp.RotVelocity = Vector3.zero
    end
    if hum then
        hum.PlatformStand = false
        hum.Sit = false
    end
end

local function SmoothFlyTo(targetPos, duration)
    local char, hrp = GetChar()
    if not char or not hrp then return false end
    SetNoclip(true)
    local startPos = hrp.Position
    if (targetPos - startPos).Magnitude < 1 then return true end
    local dur = duration or math.clamp((targetPos - startPos).Magnitude / 4000, 0.12, 0.4)
    local look = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local targetCF = CFrame.new(targetPos) * (look - look.Position)
    local t0 = os.clock()
    while os.clock() - t0 < dur do
        if not FarmRuntime.running and not WinRuntime.running then break end
        local c, r = GetChar()
        if not c or not r then break end
        local alpha = math.clamp((os.clock() - t0) / dur, 0, 1)
        local eased = 1 - (1 - alpha) * (1 - alpha)
        r.CFrame = r.CFrame:Lerp(targetCF, math.clamp(eased * 0.45 + 0.12, 0, 1))
        RunService.Heartbeat:Wait()
    end
    local _, r = GetChar()
    if r then r.CFrame = targetCF end
    return true
end

-- ECS Setup
local ECS = { ready = false }
pcall(function()
    local w = require(RS.Shared.Universe.ECS.world)
    local c = require(RS.Shared.Universe.ECS.components)
    local rep = require(RS.Client.Universe.Replication.clientReplicator)
    local rem = require(RS.Shared.Universe.Remotes)
    local act = RS.Shared.Universe.Network.RemoteEvent.Actionable
    if w and c and rem and rem.Store then
        ECS.world = w
        ECS.comps = c
        ECS.replicator = rep
        ECS.Remotes = rem
        ECS.Event = act
        ECS.ready = true
    end
end)

local PickupRemote = RS:FindFirstChild("Pickup", true)
local InteractRemote = RS:FindFirstChild("Interact", true) or RS:FindFirstChild("C_Interact", true)
local ActivateRemote
pcall(function()
    ActivateRemote = RS:WaitForChild("Shared", 4)
        :WaitForChild("Network", 4)
        :WaitForChild("RemotePromise", 4)
        :WaitForChild("Remotes", 4)
        :WaitForChild("C_ActivateObject", 4)
end)

local function ReadSack()
    if not ECS.ready then return nil end
    local ok, sack = pcall(function()
        local comps = ECS.comps
        if not comps.ClientStateResource or not comps.Sack then return nil end
        local char = ECS.world:get_resource(comps.ClientStateResource)
        if not char then return nil end
        if not ECS.world:has(char, comps.Sack) then return nil end
        return ECS.world:get(char, comps.Sack)
    end)
    if ok and type(sack) == "table" then return sack end
    return nil
end

local function CountBondsInSack(sack)
    if type(sack) ~= "table" or type(sack.contents) ~= "table" then return 0 end
    local n = 0
    for _, item in pairs(sack.contents) do
        local id = nil
        if type(item) == "table" then
            id = item.ObjectId or item.objectId or item.id or item.name
        elseif type(item) == "string" then
            id = item
        end
        if type(id) == "string" and id:lower() == "bond" then
            n += 1
        end
    end
    return n
end

local function CountTotalInSack(sack)
    if type(sack) ~= "table" or type(sack.contents) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(sack.contents) do n += 1 end
    return n
end

local function InventorySnapshot()
    local sack = ReadSack()
    if sack then
        return CountBondsInSack(sack), CountTotalInSack(sack), "ECS.Sack"
    end
    local attr = Player:GetAttribute("Bonds") or Player:GetAttribute("Bond") or Player:GetAttribute("bond")
    if type(attr) == "number" then
        return attr, attr, "Attribute"
    end
    return 0, 0, "unknown"
end

local function SyncVerifiedBonds()
    local now, _, src = InventorySnapshot()
    if src == "unknown" then return now end
    FarmRuntime.verifiedBonds = math.max(0, now - FarmRuntime.sessionStartBonds)
    return now
end

local WeaponPriority = {
    "vampire knife", "pisau vampir", "vampire",
    "revolver", "rifle", "shotgun",
    "katana", "machete", "tomahawk", "sekop", "shovel", "knife"
}
local HealKeywords = {"snake oil", "snake", "blood", "medkit", "potion"}

local function EquipWeapon()
    local char, _, hum = GetChar()
    if not char or not hum then return nil end
    local eq = char:FindFirstChildOfClass("Tool")
    if eq then
        local nm = eq.Name:lower()
        for _, kw in ipairs(WeaponPriority) do
            if nm:find(kw) then return eq end
        end
    end
    local containers = {char, Player:FindFirstChild("Backpack")}
    for _, kw in ipairs(WeaponPriority) do
        for _, cont in ipairs(containers) do
            if cont then
                for _, item in ipairs(cont:GetChildren()) do
                    if item:IsA("Tool") and item.Name:lower():find(kw) then
                        if item.Parent ~= char then
                            pcall(function() hum:EquipTool(item) end)
                            task.wait(0.1)
                        end
                        if item.Parent == char then return item end
                    end
                end
            end
        end
    end
    return nil
end

local function UseHealItem()
    local char, _, hum = GetChar()
    if not char or not hum then return false end
    for _, cont in ipairs({char, Player:FindFirstChild("Backpack")}) do
        if cont then
            for _, item in ipairs(cont:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = item.Name:lower()
                    for _, kw in ipairs(HealKeywords) do
                        if nm:find(kw) then
                            if item.Parent ~= char then
                                pcall(function() hum:EquipTool(item) end)
                                task.wait(0.1)
                            end
                            pcall(function() item:Activate() end)
                            task.wait(0.1)
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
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

local LootKeywords = {"bond", "code", "combo", "key", "vault", "safe", "depot", "chest", "note", "password", "goldbar"}
local TargetKeywords = {"banker", "captain", "prescott", "werewolf", "outlaw", "sheriff", "general", "boss"}

local function IsLootObject(obj)
    if type(obj.Name) ~= "string" then return false, nil end
    local nm = obj.Name:lower()
    for _, kw in ipairs(LootKeywords) do
        if nm:find(kw) then return true, kw end
    end
    return false, nil
end

local function GetTrackRec(obj)
    local r = FarmRuntime.tracked[obj]
    if not r then
        r = { status = "pending", attempts = 0, maxAttempts = 3, kind = nil }
        FarmRuntime.tracked[obj] = r
    end
    return r
end

local function FirePrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return false end
    pcall(function() fireproximityprompt(prompt, 1) end)
    pcall(function()
        if prompt.InputHoldBegin and prompt.InputHoldEnd then
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end
    end)
    return true
end

local function TryLootObject(obj, kw)
    local char, hrp = GetChar()
    if not char or not hrp then return false end
    local rec = GetTrackRec(obj)
    if rec.status == "done" or rec.status == "failed" then return rec.status == "done" end
    if rec.attempts >= rec.maxAttempts then
        rec.status = "failed"; FarmRuntime.processed[obj] = true; return false
    end

    rec.kind = kw
    rec.attempts += 1
    local pos = GetObjPos(obj)
    if not pos then rec.status = "failed"; FarmRuntime.processed[obj] = true; return false end

    local beforeBonds, beforeTotal = InventorySnapshot()
    SmoothFlyTo(pos + Vector3.new(0, 2.5, 0), 0.22)
    task.wait(0.12)

    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then FirePrompt(prompt) end
    if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
    if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
    if InteractRemote then pcall(function() InteractRemote:FireServer(obj) end) end

    task.wait(0.25)
    local afterBonds, afterTotal = InventorySnapshot()
    local still = (obj.Parent ~= nil) and obj:IsDescendantOf(workspace)

    if kw == "bond" or (type(obj.Name) == "string" and obj.Name:lower():find("bond")) then
        if afterBonds > beforeBonds then
            rec.status = "done"; FarmRuntime.processed[obj] = true
            SyncVerifiedBonds()
            print("[DRX HUB] Bond confirmed +" .. (afterBonds - beforeBonds) .. " | Total: " .. FarmRuntime.verifiedBonds)
            return true
        elseif not still and rec.attempts >= rec.maxAttempts then
            rec.status = "failed"; FarmRuntime.processed[obj] = true
        end
    else
        if afterTotal > beforeTotal then
            rec.status = "done"; FarmRuntime.processed[obj] = true
            return true
        elseif not still and rec.attempts >= rec.maxAttempts then
            rec.status = "failed"; FarmRuntime.processed[obj] = true
        end
    end
    return false
end

local function LootNearby()
    local now = os.clock()
    if now - FarmRuntime.lastScan < 0.65 then return end
    FarmRuntime.lastScan = now

    local char, hrp = GetChar()
    if not char or not hrp then return end
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(list) do
                if not FarmRuntime.running then break end
                if not obj or not obj.Parent or obj == char then continue end
                if FarmRuntime.processed[obj] then continue end
                if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
                local ok2, kw = IsLootObject(obj)
                if ok2 then
                    local pos = GetObjPos(obj)
                    if pos and (pos - hrp.Position).Magnitude <= 250 then
                        local rec = GetTrackRec(obj)
                        if rec.attempts < rec.maxAttempts and rec.status == "pending" then
                            TryLootObject(obj, kw)
                            task.wait(0.08)
                        end
                    end
                end
            end
        end
    end
end

local function TryOpenVault()
    local char, hrp = GetChar()
    if not char or not hrp then return end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not FarmRuntime.running then break end
        if not obj or not obj.Parent or FarmRuntime.processed[obj] then continue end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
        if type(obj.Name) ~= "string" then continue end
        local nm = obj.Name:lower()
        if nm:find("vault") or nm:find("safe") or nm:find("deposit") then
            local pos = GetObjPos(obj)
            if not pos or (pos - hrp.Position).Magnitude > 250 then continue end
            local v = FarmRuntime.vaultState[obj]
            if not v then v = { attempts = 0, maxAttempts = 3, done = false }; FarmRuntime.vaultState[obj] = v end
            if v.done or v.attempts >= v.maxAttempts then continue end
            v.attempts += 1
            SmoothFlyTo(pos + Vector3.new(0, 3, 0), 0.25)
            task.wait(0.2)
            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt then FirePrompt(prompt) end
            if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
            if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
            task.wait(0.35)
            LootNearby()
            v.done = true
        end
    end
end

local function RunECSCycle()
    if not ECS.ready then return end
    pcall(function()
        local comps = ECS.comps
        local char = ECS.world:get_resource(comps.ClientStateResource)
        if not char then return end

        if not ECS.world:has(char, comps.Sack) then
            pcall(function()
                ECS.world:add(char, comps.Sack)
                ECS.world:set(char, comps.Sack, { contents = {}, maxContents = 10 })
            end)
        end

        local fired = 0
        local t0 = os.clock()
        for id = 1, 120000 do
            if not FarmRuntime.running then break end
            if os.clock() - t0 > 0.9 then break end

            local hasStorable = false
            pcall(function() hasStorable = ECS.world:has(id, comps.Storable) end)
            if hasStorable then
                local okGet, objId = pcall(function() return ECS.world:get(id, comps.ObjectId) end)
                if okGet and type(objId) == "string" and objId:lower() == "bond" then
                    local key = tostring(id)
                    if not FarmRuntime.ecsClaimed[key] then
                        local okSr, sr = pcall(function() return ECS.replicator:get_server_entity(id) end)
                        if okSr and sr and sr ~= id then
                            pcall(function() ECS.Remotes.Store:FireServer(sr) end)
                            pcall(function() ECS.Remotes.Store:FireServer() end)
                            if ECS.Event then pcall(function() ECS.Event:FireServer(sr) end) end
                            FarmRuntime.ecsClaimed[key] = os.clock()
                            FarmRuntime.claimedBonds += 1
                            fired += 1
                        end
                    end
                end
            end
        end

        if fired > 0 then
            SyncVerifiedBonds()
            print(string.format("[DRX HUB] ECS Bond Claim +%d | Total Claimed: %d | Verified: %d",
                fired, FarmRuntime.claimedBonds, FarmRuntime.verifiedBonds))
        end
    end)
end

local function RunPhysicalSweep()
    SetNoclip(true)
    for z = 30000, -80000, -1200 do
        if not FarmRuntime.running then break end
        local char, hrp = GetChar()
        if not char or not hrp then break end
        SmoothFlyTo(Vector3.new(0, 55, z), 0.25)
        task.wait(0.5)

        for _, obj in ipairs(workspace:GetDescendants()) do
            if not FarmRuntime.running then break end
            if FarmRuntime.processed[obj] or not obj:IsA("Model") or obj == char then continue end
            if type(obj.Name) ~= "string" then continue end
            local nm = obj.Name:lower()
            local isTarget = false
            for _, kw in ipairs(TargetKeywords) do
                if nm:find(kw) then isTarget = true; break end
            end
            if isTarget then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local th = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                if hum and th and hum.Health > 0 and (th.Position - hrp.Position).Magnitude <= 250 then
                    FarmRuntime.processed[obj] = true
                    local dir = (hrp.Position - th.Position)
                    if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 5) end
                    dir = dir.Unit
                    local standPos = th.Position + dir * 4.5 + Vector3.new(0, 2.2, 0)
                    SmoothFlyTo(standPos, 0.22)
                    local tool = EquipWeapon()
                    local lockCF = CFrame.lookAt(standPos, Vector3.new(th.Position.X, standPos.Y, th.Position.Z))
                    StartLock(lockCF)
                    for _ = 1, 6 do
                        if not FarmRuntime.running or not obj.Parent or hum.Health <= 0 then break end
                        local c, r = GetChar()
                        local tp = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                        if not c or not r or not tp then break end
                        local lookCF = CFrame.lookAt(r.Position, Vector3.new(tp.Position.X, r.Position.Y, tp.Position.Z))
                        FarmRuntime.lockCF = lookCF
                        r.CFrame = lookCF
                        if tool and tool.Parent == c then pcall(function() tool:Activate() end) end
                        pcall(function() hum:TakeDamage(30) end)
                        task.wait(0.2)
                    end
                    StopLock()
                    if hum.Health <= 0 or not obj.Parent then
                        FarmRuntime.targetsKilled += 1
                        task.wait(0.25)
                        LootNearby()
                        TryOpenVault()
                    end
                end
            end
        end
        LootNearby()
        TryOpenVault()
    end
    SetNoclip(false)
end

local function RunSunShield()
    task.spawn(function()
        while FarmRuntime.running do
            local char, hrp, hum = GetChar()
            if char and hrp and hum then
                local isDay = Lighting.ClockTime >= 6 and Lighting.ClockTime <= 18
                local ratio = hum.Health / math.max(1, hum.MaxHealth)
                if isDay and ratio < 0.82 then
                    local params = RaycastParams.new()
                    params.FilterDescendantsInstances = {char}
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    local underSun = workspace:Raycast(hrp.Position, Vector3.new(0, 40, 0), params) == nil
                    if underSun then
                        UseHealItem()
                        if ratio < 0.6 then
                            local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
                            if train then
                                SmoothFlyTo(train:GetPivot().Position + Vector3.new(0, 5, 0), 0.3)
                            end
                        end
                    end
                end
            end
            task.wait(0.8)
        end
    end)
end

local function StartFarm()
    if InLobby() then
        Notify("Masih di lobi! Tekan MAIN dulu.")
        return false
    end
    if FarmRuntime.running then return true end
    FarmRuntime.running = true
    FarmRuntime.ecsClaimed = {}
    FarmRuntime.processed = setmetatable({}, {__mode = "k"})
    FarmRuntime.tracked = setmetatable({}, {__mode = "k"})
    FarmRuntime.vaultState = setmetatable({}, {__mode = "k"})
    FarmRuntime.lastScan = 0
    FarmRuntime.claimedBonds = 0
    FarmRuntime.targetsKilled = 0

    local cur = InventorySnapshot()
    FarmRuntime.sessionStartBonds = cur
    FarmRuntime.verifiedBonds = 0

    task.spawn(function()
        while FarmRuntime.running do
            if ECS.ready then
                RunECSCycle()
                SyncVerifiedBonds()
            end
            task.wait(0.6)
        end
    end)

    task.spawn(function()
        while FarmRuntime.running do
            pcall(RunPhysicalSweep)
            if not FarmRuntime.running then break end
            task.wait(1.0)
        end
    end)

    RunSunShield()
    return true
end

local function StopFarm()
    FarmRuntime.running = false
    StopMovement()
    SetNoclip(false)
end

local function RunAutoWinStep()
    if InLobby() then return false end
    SetNoclip(true)
    local char, hrp = GetChar()
    if not char or not hrp then return false end

    local finishCF = CFrame.new(0, 20, -79000)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and type(obj.Name) == "string" then
            local n = obj.Name:lower()
            if n:find("finish") or n:find("mexico") or n:find("endzone") or n:find("extraction") then
                finishCF = obj.CFrame + Vector3.new(0, 5, 0)
                break
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and type(obj.Name) == "string" then
            local n = obj.Name:lower()
            if n:find("train") or n:find("locomotive") then
                pcall(function() obj:PivotTo(finishCF) end)
                break
            end
        end
    end

    hrp.Anchored = true
    hrp.CFrame = finishCF
    task.wait(0.6)
    hrp.Anchored = false

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and type(obj.Name) == "string" then
            local n = obj.Name:lower()
            if n:find("finish") or n:find("mexico") or n:find("endzone") or n:find("extraction") then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then FirePrompt(prompt) end
                if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
            end
        end
    end

    for _, remoteName in ipairs({"Finish", "Complete", "EndRun", "Win", "Extract", "CompleteRun"}) do
        local rem = RS:FindFirstChild(remoteName, true)
        if rem and rem:IsA("RemoteEvent") then
            pcall(function() rem:FireServer() end)
        elseif rem and rem:IsA("RemoteFunction") then
            pcall(function() rem:InvokeServer() end)
        end
    end

    return true
end

local function StartAutoWin()
    if InLobby() then
        Notify("Masih di lobi! Tekan MAIN dulu.")
        return false
    end
    if WinRuntime.running then return true end
    WinRuntime.running = true
    WinRuntime.thread = task.spawn(function()
        while WinRuntime.running do
            local ok, err = pcall(RunAutoWinStep)
            if not ok then print("[DRX HUB][AutoWin]", err) end
            task.wait(1.8)
        end
    end)
    return true
end

local function StopAutoWin()
    WinRuntime.running = false
    if WinRuntime.thread then
        pcall(task.cancel, WinRuntime.thread)
        WinRuntime.thread = nil
    end
end

local function RunCoinCycle()
    if InLobby() then return end
    local char, hrp = GetChar()
    if not char or not hrp then return end

    if ECS.ready then
        pcall(function()
            local comps = ECS.comps
            local eChar = ECS.world:get_resource(comps.ClientStateResource)
            if eChar then
                if not ECS.world:has(eChar, comps.Sack) then
                    ECS.world:add(eChar, comps.Sack)
                    ECS.world:set(eChar, comps.Sack, { contents = {}, maxContents = 50 })
                else
                    local sack = ECS.world:get(eChar, comps.Sack)
                    if type(sack) == "table" then
                        sack.maxContents = 50
                        sack.contents = sack.contents or {}
                        for i = 1, 10 do
                            sack.contents["dupe_" .. i .. "_" .. os.clock()] = {
                                ObjectId = "goldbar",
                                Amount = 999
                            }
                        end
                    end
                end
            end
        end)
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not CoinRuntime.running then break end
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
            if nm:find("sell") or nm:find("shop") or nm:find("peddler") or nm:find("trader") or nm:find("gold") or nm:find("bank") then
                local pos = GetObjPos(obj)
                if pos and (pos - hrp.Position).Magnitude <= 300 then
                    SmoothFlyTo(pos + Vector3.new(0, 3, 0), 0.2)
                    task.wait(0.1)
                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then FirePrompt(prompt) end
                    if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
                    if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
                    if InteractRemote then pcall(function() InteractRemote:FireServer(obj) end) end
                end
            end
        end
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not CoinRuntime.running then break end
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
            if nm:find("gold") or nm:find("coin") or nm:find("cash") or nm:find("diamond") then
                local pos = GetObjPos(obj)
                if pos and (pos - hrp.Position).Magnitude <= 200 then
                    pcall(function()
                        if obj:IsA("Model") and obj.PrimaryPart then
                            obj:PivotTo(hrp.CFrame * CFrame.new(0, 3, 0))
                        elseif obj:IsA("BasePart") then
                            obj.CFrame = hrp.CFrame * CFrame.new(0, 3, 0)
                        end
                    end)
                end
            end
        end
    end
end

local function StartCoin()
    if InLobby() then
        Notify("Masih di lobi! Tekan MAIN dulu.")
        return false
    end
    if CoinRuntime.running then return true end
    CoinRuntime.running = true
    CoinRuntime.thread = task.spawn(function()
        while CoinRuntime.running do
            local ok, err = pcall(RunCoinCycle)
            if not ok then print("[DRX HUB][Coin]", err) end
            task.wait(0.8)
        end
    end)
    return true
end

local function StopCoin()
    CoinRuntime.running = false
    if CoinRuntime.thread then
        pcall(task.cancel, CoinRuntime.thread)
        CoinRuntime.thread = nil
    end
end

local ItemKeywordMap = {
    ["coal"] = "coal",
    ["bandage"] = "bandage",
    ["snake oil"] = "snake",
    ["revolver"] = "revolver",
    ["shotgun"] = "shotgun",
    ["rifle"] = "rifle",
    ["revolver ammo"] = "revolver",
    ["shotgun shells"] = "shell",
    ["rifle ammo"] = "rifle",
    ["molotov"] = "molotov",
    ["dynamite"] = "dynamite",
    ["gold bar"] = "gold",
}

local function BringItemByName(displayName)
    if InLobby() then
        return "Masih di lobi! Tekan MAIN dulu."
    end
    local key = ItemKeywordMap[string.lower(displayName)] or string.lower(displayName)
    local char, hrp = GetChar()
    if not char or not hrp then return "Karakter belum siap." end

    local brought = 0
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(list) do
                if obj ~= char and (obj:IsA("Model") or obj:IsA("BasePart")) then
                    local nm = type(obj.Name) == "string" and obj.Name:lower() or ""
                    if nm:find(key, 1, true) then
                        local pos = GetObjPos(obj)
                        if pos and (pos - hrp.Position).Magnitude <= 500 then
                            pcall(function()
                                if obj:IsA("Model") and obj.PrimaryPart then
                                    obj:PivotTo(hrp.CFrame * CFrame.new(0, 3, -4))
                                elseif obj:IsA("BasePart") then
                                    obj.CFrame = hrp.CFrame * CFrame.new(0, 3, -4)
                                end
                            end)
                            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt then FirePrompt(prompt) end
                            if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
                            if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
                            brought += 1
                            if brought >= 8 then break end
                        end
                    end
                end
            end
        end
    end

    if ECS.ready then
        pcall(function()
            local comps = ECS.comps
            for id = 1, 50000 do
                local hasS = false
                pcall(function() hasS = ECS.world:has(id, comps.Storable) end)
                if hasS then
                    local okId, objId = pcall(function() return ECS.world:get(id, comps.ObjectId) end)
                    if okId and type(objId) == "string" and objId:lower():find(key, 1, true) then
                        local sr = ECS.replicator:get_server_entity(id)
                        if sr and sr ~= id then
                            pcall(function() ECS.Remotes.Store:FireServer(sr) end)
                            pcall(function() ECS.Remotes.Store:FireServer() end)
                            if ECS.Event then pcall(function() ECS.Event:FireServer(sr) end) end
                            brought += 1
                        end
                    end
                end
            end
        end)
    end

    if brought == 0 then
        local bp = Player:FindFirstChild("Backpack")
        if bp then
            for _, item in ipairs(bp:GetChildren()) do
                if item:IsA("Tool") and item.Name:lower():find(key, 1, true) then
                    local _, _, hum = GetChar()
                    if hum then pcall(function() hum:EquipTool(item) end) end
                    brought += 1
                end
            end
        end
    end

    if brought > 0 then
        return "Bring " .. displayName .. " x" .. brought .. " berhasil!"
    else
        return "Bring " .. displayName .. ": item tidak ditemukan."
    end
end

local function OnToggle(key, stateOn)
    if key == "Farm" then
        if stateOn then
            if not StartFarm() then ToggleState[key] = false end
        else
            StopFarm()
        end
    elseif key == "Win" then
        if stateOn then
            if not StartAutoWin() then ToggleState[key] = false end
        else
            StopAutoWin()
        end
    elseif key == "Coin" then
        if stateOn then
            if not StartCoin() then ToggleState[key] = false end
        else
            StopCoin()
        end
    end
end

Features.OnToggle = OnToggle
Features.BringItem = BringItemByName
Features.Cleanup = function()
    StopFarm()
    StopAutoWin()
    StopCoin()
end

--========================================================
-- KARTU & TOGGLE
--========================================================
local function Card(height, order)
    local c = Make("Frame", {
        Size = UDim2.new(1, 0, 0, height), BorderSizePixel = 0, LayoutOrder = order or 0
    }, PageScroll)
    Bind(c, "BackgroundColor3", "Panel")
    Corner(c)
    Stroke(c)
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
        ToggleState[key] = not ToggleState[key]
        if ToggleState[key] then Lightning() end
        Features.OnToggle(key, ToggleState[key])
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
    Corner(search, 10)
    Stroke(search)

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
            local msg = Features.BringItem(item[2])
            Notify(msg or ("Bring " .. item[2]))
        end)
        rows[c] = string.lower(item[2])
    end

    local empty = Label(PageScroll, T("NotFound"), 12, UDim2.new(), UDim2.new(1, 0, 0, 34), nil, "Muted")
    empty.LayoutOrder = 100
    empty.Visible = false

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
                Text = textOf(value) .. (value == selected and "  ✓" or ""), TextSize = 11
            })
            Bind(b, "BackgroundColor3", value == selected and "Accent" or "Panel2")
            b.Activated:Connect(function() onPick(value) end)
        end
    end

    choices(1, "Theme", ThemeOrder, CurrentTheme, function(v) return v end, function(name)
        CurrentTheme = name
        Theme = Themes[name]
        ApplyTheme()
        Lightning()
    end)

    choices(2, "Language", {"ID", "EN"}, Language,
        function(v) return v == "ID" and "Indonesia" or "English" end,
        function(code)
            Language = code
            RefreshNavigation()
            RenderPage()
        end)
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
        if object.Parent then
            object[property] = Theme[key]
        else
            table.remove(Bindings, i)
        end
    end
    RefreshNavigation()
    RenderPage()
end

for i, key in ipairs({"Information", "MainMenu", "BringItem", "Setting"}) do
    local b = Button(Sidebar, {
        Size = UDim2.new(1, -16, 0, 42), Text = T(key), TextSize = 11,
        BackgroundColor3 = Theme.Panel, LayoutOrder = i
    })
    NavButtons[key] = b
    b.Activated:Connect(function()
        CurrentPage = key
        RefreshNavigation()
        RenderPage()
    end)
end

--========================================================
-- LOGO MELAYANG (bisa digeser)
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
TweenService:Create(LogoStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine,
    Enum.EasingDirection.InOut, -1, true), {Transparency = 0.7, Thickness = 4}):Play()

local function OpenMain()
    Logo.Visible = false
    Main.Visible = true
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
    Main.Visible = false
    Logo.Visible = true
end)

Close.Activated:Connect(function()
    Features.Cleanup()
    for _, c in ipairs(Connections) do c:Disconnect() end
    Gui:Destroy()
end)

-- Cleanup / restart saat respawn
table.insert(Connections, Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if ToggleState.Farm then
        StopFarm()
        StartFarm()
    end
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
    table.insert(Connections,
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsive))
end

--========================================================
-- START (layar loading)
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

-- petir sesekali
task.spawn(function()
    while Gui.Parent do
        task.wait(math.random(6, 10))
        if Gui.Parent then Lightning() end
    end
end)

print("DRX HUB V" .. CONFIG.Version .. " loaded successfully.")
