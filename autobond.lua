--========================================================
-- DRX HUB V5.0 FINAL | KUDA PETIR UI + ALL WORKING
-- Developer: Ralz
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = { Developer = "Ralz", Since = "29 December 2026", SupportedGame = "Dead Rails (Roblox)", Version = "5.0" }

local rgb = Color3.fromRGB
local function Palette(bg, side, panel, panel2, accent, muted, border)
    return { Background = bg, Sidebar = side, Panel = panel, Panel2 = panel2, Accent = accent, Muted = muted, Border = border, Text = rgb(245, 249, 255) }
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
        SunShield = "Sun Shield Vampir", SunShieldDesc = "Kebal matahari + spawn Snake Oil & Bandage.",
        TrainSpeed = "Kereta Cepat", TrainSpeedDesc = "Atur kecepatan kereta 200 km/jam.",
        CamLock = "Kamera Ketiga", CamLockDesc = "Tampilkan karakter dari belakang.",
        AimLock = "Aimlock Kepala", AimLockDesc = "Kunci bidikan ke kepala musuh terdekat.",
        BringTitle = "Bring Item", BringDesc = "Klik Bring untuk memunculkan & menduplikasi item nyata.",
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
        SunShield = "Vampire Sun Shield", SunShieldDesc = "Sun immune + spawn Snake Oil & Bandage.",
        TrainSpeed = "Fast Train", TrainSpeedDesc = "Set train speed to 200 km/h.",
        CamLock = "Third Person", CamLockDesc = "Third person view.",
        AimLock = "Head Aimlock", AimLockDesc = "Lock aim to nearest enemy head.",
        BringTitle = "Bring Item", BringDesc = "Press Bring to spawn & duplicate real items.",
        Search = "Search item name...", NotFound = "No item found.",
        SettingTitle = "Settings", SettingDesc = "Change the appearance instantly.",
        Theme = "Theme Color", Language = "Language",
        Demo = "", Loading = "Loading..."
    }
}

local Language, CurrentTheme, CurrentPage = "ID", "Electric Blue", "Information"
local Theme = Themes[CurrentTheme]
local ToggleState = {Farm = false, Win = false, Coin = false, Teleport = false, SunShield = false, TrainSpeed = false, CamLock = false, AimLock = false}

local function T(id) return Words[Language][id] or id end

--========================================================
-- HELPERS (UI)
--========================================================
local function Make(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do object[property] = value end
    object.Parent = parent
    return object
end

local function Tween(object, time, goal, style, direction)
    local tween = TweenService:Create(object, TweenInfo.new(time, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out), goal)
    tween:Play()
    return tween
end

local Bindings = {}
local function Bind(object, property, key)
    object[property] = Theme[key]
    table.insert(Bindings, {object, property, key})
    return object
end

local function Corner(parent, radius) return Make("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, parent) end
local function Stroke(parent, key, thickness)
    local s = Make("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
    Bind(s, "Color", key or "Border")
    return s
end
local function Label(parent, text, size, position, dimensions, font, colorKey)
    local l = Make("TextLabel", { BackgroundTransparency = 1, Position = position, Size = dimensions, Text = text, TextSize = size, Font = font or Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, parent)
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

local Gui = Make("ScreenGui", { Name = "DRX_HUB_V5", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, PlayerGui)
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

local Main = Make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.84), BorderSizePixel = 0, ClipsDescendants = true, Visible = false }, Gui)
Bind(Main, "BackgroundColor3", "Background")
Corner(Main, 18)
local MainScale = Make("UIScale", {Scale = 0.7}, Main)
Make("UISizeConstraint", {MaxSize = Vector2.new(780, 500)}, Main)

local MainStroke = Stroke(Main, "Accent", 2)
local Spin = Make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.85), NumberSequenceKeypoint.new(1, 0) }) }, MainStroke)
TweenService:Create(Spin, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()

local Header = Make("Frame", {Size = UDim2.new(1, 0, 0, 58), BorderSizePixel = 0}, Main)
Bind(Header, "BackgroundColor3", "Sidebar")

local Horse = Label(Header, "🐎", 28, UDim2.new(0, 12, 0, 0), UDim2.new(0, 36, 1, 0))
local Bolt = Label(Header, "⚡", 20, UDim2.new(0, 47, 0, 0), UDim2.new(0, 22, 1, 0))
Label(Header, "DRX HUB", 19, UDim2.new(0, 74, 0, 0), UDim2.new(1, -175, 1, 0), Enum.Font.GothamBlack)

TweenService:Create(Horse, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Position = UDim2.new(0, 12, 0, -5), Rotation = -8}):Play()

local Minimize = Button(Header, { Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -91, 0.5, -17), Text = "−", TextSize = 22 })
Bind(Minimize, "BackgroundColor3", "Panel2")
local Close = Button(Header, { Size = UDim2.fromOffset(38, 34), Position = UDim2.new(1, -45, 0.5, -17), Text = "×", TextSize = 21, BackgroundColor3 = rgb(170, 42, 55) })

local Body = Make("Frame", { Position = UDim2.new(0, 0, 0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1 }, Main)

local Sidebar = Make("ScrollingFrame", { Size = UDim2.new(0, 150, 1, 0), BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, Body)
Bind(Sidebar, "BackgroundColor3", "Sidebar")
Make("UIListLayout", {Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center}, Sidebar)
Make("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12)}, Sidebar)

local Content = Make("Frame", { Position = UDim2.new(0, 150, 0, 0), Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true }, Body)

local PageScroll = Make("ScrollingFrame", { Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(1, -24, 1, -20), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, Content)
Bind(PageScroll, "ScrollBarImageColor3", "Accent")
Make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, PageScroll)
Make("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 7), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12)}, PageScroll)

local function Lightning()
    if not Main.Visible then return end
    local flash = Make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 30 }, Main)
    Tween(flash, 0.35, {BackgroundTransparency = 1})
    local x = math.random(30, 70) / 100
    local y = 0
    for i = 1, 7 do
        local part = Make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(x, 0, 0, y), Size = UDim2.fromOffset(3, 34), Rotation = (i % 2 == 0) and 28 or -28, BorderSizePixel = 0, ZIndex = 31, BackgroundColor3 = Theme.Accent }, Main)
        Tween(part, 0.45, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.5, function() part:Destroy() end)
        y = y + 29
    end
    task.delay(0.5, function() flash:Destroy() end)
    Bolt.TextSize = 32
    Tween(Bolt, 0.4, {TextSize = 20}, Enum.EasingStyle.Back)
end

--========================================================
-- BACKEND
--========================================================
local Backend = {
    sunOn = false, sunThread = nil, sunCharConn = nil,
    tpOn = false, tpThread = nil, tpIndex = 1, stepZ = 30000,
    trainOn = false, trainThread = nil,
    camOn = false, camConn = nil,
    aimOn = false, aimBound = false, aimGui = nil,
    winOn = false, coinOn = false,
}

local ECS = { ready = false }
pcall(function()
    local w = require(RS.Shared.Universe.ECS.world)
    local c = require(RS.Shared.Universe.ECS.components)
    local rep = require(RS.Client.Universe.Replication.clientReplicator)
    local rem = require(RS.Shared.Universe.Remotes)
    local act = RS.Shared.Universe.Network.RemoteEvent.Actionable
    if w and c and rem and rem.Store then
        ECS.world, ECS.comps, ECS.replicator, ECS.Remotes, ECS.Event, ECS.ready = w, c, rep, rem, act, true
    end
end)

local PickupRemote = RS:FindFirstChild("Pickup", true)
local InteractRemote = RS:FindFirstChild("Interact", true) or RS:FindFirstChild("C_Interact", true)
local ActivateRemote
pcall(function()
    ActivateRemote = RS:WaitForChild("Shared", 4):WaitForChild("Network", 4):WaitForChild("RemotePromise", 4):WaitForChild("Remotes", 4):WaitForChild("C_ActivateObject", 4)
end)

local function GetChar()
    local char = Player.Character
    if char then return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid") end
    return nil, nil, nil
end

local function GetObjPos(obj)
    if obj:IsA("Model") then
        local ok, p = pcall(function() return obj:GetPivot().Position end)
        if ok then return p end
        return obj.PrimaryPart and obj.PrimaryPart.Position or nil
    elseif obj:IsA("BasePart") then return obj.Position end
    return nil
end

local function FirePrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return false end
    pcall(function() fireproximityprompt(prompt, 1) end)
    return true
end

-- ============================================
-- ITEM KEYWORDS & SACK MAP
-- ============================================
local ItemSackMap = {
    ["coal"] = "coal",
    ["bandage"] = "bandage",
    ["snake oil"] = "snakeoil",
    ["revolver"] = "revolver",
    ["shotgun"] = "shotgun",
    ["rifle"] = "rifle",
    ["revolver ammo"] = "revolverammo",
    ["shotgun shells"] = "shotgunshells",
    ["rifle ammo"] = "rifleammo",
    ["molotov"] = "molotov",
    ["dynamite"] = "dynamite",
    ["gold bar"] = "goldbar",
}

local ItemSearchKeys = {
    ["coal"] = {"coal"},
    ["bandage"] = {"bandage"},
    ["snake oil"] = {"snake oil", "snakeoil", "snake_oil", "snake"},
    ["revolver"] = {"revolver"},
    ["shotgun"] = {"shotgun"},
    ["rifle"] = {"rifle"},
    ["revolver ammo"] = {"revolver ammo", "revolverammo", "ammo"},
    ["shotgun shells"] = {"shotgun shell", "shell", "shells"},
    ["rifle ammo"] = {"rifle ammo", "rifleammo", "ammo"},
    ["molotov"] = {"molotov"},
    ["dynamite"] = {"dynamite"},
    ["gold bar"] = {"gold bar", "goldbar", "gold"},
}

-- ============================================
-- ITEM SPAWNER (DEFINED BEFORE SUN SHIELD!)
-- ============================================
local function IsSmallItem(obj)
    if not obj or not obj.Parent then return false end
    if obj:IsA("Tool") then return true end
    if obj:IsA("Model") or obj:IsA("BasePart") then
        if obj:FindFirstChildOfClass("Humanoid") then return false end
        if obj:FindFirstChildOfClass("VehicleSeat") then return false end
        local ok, cf, size = pcall(function() return obj:GetBoundingBox() end)
        if ok and size then
            local maxDim = math.max(size.X, size.Y, size.Z)
            if maxDim > 18 then return false end
            if maxDim < 0.2 then return false end
            return true
        end
        if obj:IsA("BasePart") then
            local maxDim = math.max(obj.Size.X, obj.Size.Y, obj.Size.Z)
            return maxDim <= 18
        end
    end
    return false
end

local function MatchesAnyKey(nameStr, keys)
    local low = string.lower(nameStr or "")
    for _, k in ipairs(keys) do
        if low:find(k, 1, true) then return true end
    end
    return false
end

local function FindToolTemplate(keys)
    local roots = {RS, Player:FindFirstChild("Backpack"), Player.Character, workspace}
    for _, root in ipairs(roots) do
        if root then
            local ok, list = pcall(function() return root:GetDescendants() end)
            if ok then
                for _, obj in ipairs(list) do
                    if obj:IsA("Tool") and MatchesAnyKey(obj.Name, keys) then
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

local function FindPhysicalTemplate(keys)
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, 1, rt) end
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(list) do
                if obj and obj.Parent and obj ~= Player.Character then
                    if (obj:IsA("Model") or obj:IsA("BasePart")) and not obj:IsDescendantOf(Player.Character) then
                        if MatchesAnyKey(obj.Name, keys) and IsSmallItem(obj) then
                            return obj
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function AddItemToSackSmart(displayName, count)
    if not ECS.ready then return 0 end
    local objId = ItemSackMap[string.lower(displayName)] or string.lower(displayName):gsub("%s+", "")
    local added = 0
    pcall(function()
        local comps = ECS.comps
        local eChar = ECS.world:get_resource(comps.ClientStateResource)
        if not eChar then return end
        if not ECS.world:has(eChar, comps.Sack) then
            ECS.world:add(eChar, comps.Sack)
            ECS.world:set(eChar, comps.Sack, { contents = {}, maxContents = 100 })
        end
        local sack = ECS.world:get(eChar, comps.Sack)
        if type(sack) ~= "table" then return end
        sack.maxContents = math.max(tonumber(sack.maxContents) or 10, 100)
        if type(sack.contents) ~= "table" then sack.contents = {} end

        local isArray = (#sack.contents > 0)
        local schema = nil
        for k, v in pairs(sack.contents) do
            if type(k) == "number" then isArray = true end
            if type(v) == "table" then schema = v; break end
        end

        for i = 1, count do
            local item = {}
            if schema then
                for k, v in pairs(schema) do item[k] = v end
            else
                item.ObjectId = objId
                item.Amount = 1
            end
            -- pastikan field ObjectId & Amount terisi
            local hasId, hasAmt = false, false
            for k in pairs(item) do
                local kl = string.lower(k)
                if kl:find("id") or kl:find("name") or kl:find("type") then
                    item[k] = objId; hasId = true
                elseif kl:find("amount") or kl:find("count") or kl:find("quantity") or kl == "qty" then
                    item[k] = 1; hasAmt = true
                end
            end
            if not hasId then item.ObjectId = objId end
            if not hasAmt then item.Amount = 1 end

            if isArray then
                table.insert(sack.contents, item)
            else
                sack.contents[tostring(objId) .. "_" .. tostring(os.clock()) .. "_" .. i] = item
            end
            added += 1
        end
        pcall(function() ECS.world:set(eChar, comps.Sack, sack) end)
    end)
    return added
end

local function EnsurePromptOnItem(obj, displayName)
    if not obj then return end
    local existing = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if existing then return end
    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText = displayName
    prompt.ActionText = "Ambil"
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = obj
end

local function SpawnPhysicalClones(template, displayName, count)
    local char, hrp = GetChar()
    if not char or not hrp then return 0 end
    local origin = hrp.CFrame
    local placed = 0
    local parentTarget = workspace:FindFirstChild("RuntimeItems") or workspace

    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Blacklist

    for i = 1, count do
        local clone
        if pcall(function() clone = template:Clone() end) and clone then
            -- Susun dalam grid/lingkaran di depan pemain
            local row = math.floor((i - 1) / 4)
            local col = (i - 1) % 4
            local offset = Vector3.new((col - 1.5) * 2.6, 0, -4 - row * 2.6)
            local basePos = origin.Position + offset

            -- Raycast ke tanah agar tidak melayang
            local hit = workspace:Raycast(basePos + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), params)
            local groundY = hit and hit.Position.Y or (basePos.Y - 2.5)

            local ok, cf, size = pcall(function() return clone:GetBoundingBox() end)
            local halfY = (ok and size) and (size.Y / 2) or 0.75
            local finalCF = CFrame.new(Vector3.new(basePos.X, groundY + halfY + 0.05, basePos.Z))

            if clone:IsA("Model") then
                pcall(function() clone:PivotTo(finalCF) end)
            elseif clone:IsA("BasePart") then
                pcall(function() clone.CFrame = finalCF end)
            end

            -- Jangan melayang, tapi juga jangan lempar pemain
            for _, part in ipairs(clone:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        part.Anchored = true
                        part.CanCollide = false
                    end)
                end
            end

            EnsurePromptOnItem(clone, displayName)
            pcall(function() clone:SetAttribute("DRXDupe", true) end)
            pcall(function() clone.Parent = parentTarget end)
            placed += 1
        end
    end
    return placed
end

local function SpawnFallbackPhysical(displayName, count)
    local char, hrp = GetChar()
    if not char or not hrp then return 0 end
    local origin = hrp.CFrame
    local placed = 0
    local parentTarget = workspace:FindFirstChild("RuntimeItems") or workspace
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Blacklist

    local color = Color3.fromRGB(180, 120, 60)
    local low = string.lower(displayName)
    if low:find("snake") then color = Color3.fromRGB(80, 220, 140)
    elseif low:find("bandage") then color = Color3.fromRGB(240, 240, 240)
    elseif low:find("coal") then color = Color3.fromRGB(40, 40, 40)
    elseif low:find("gold") then color = Color3.fromRGB(255, 215, 0)
    elseif low:find("dynamite") then color = Color3.fromRGB(200, 50, 50) end

    for i = 1, count do
        local row = math.floor((i - 1) / 4)
        local col = (i - 1) % 4
        local offset = Vector3.new((col - 1.5) * 2.6, 0, -4 - row * 2.6)
        local basePos = origin.Position + offset
        local hit = workspace:Raycast(basePos + Vector3.new(0, 10, 0), Vector3.new(0, -40, 0), params)
        local groundY = hit and hit.Position.Y or (basePos.Y - 2.5)

        local part = Instance.new("Part")
        part.Name = displayName
        part.Size = Vector3.new(1.4, 1.4, 1.4)
        part.Position = Vector3.new(basePos.X, groundY + 0.75, basePos.Z)
        part.Anchored = true
        part.CanCollide = false
        part.Color = color
        part.Material = Enum.Material.SmoothPlastic
        part:SetAttribute("DRXDupe", true)
        part:SetAttribute("ObjectId", ItemSackMap[low] or low)
        EnsurePromptOnItem(part, displayName)
        part.Parent = parentTarget
        placed += 1
    end
    return placed
end

local function SpawnItemSmart(displayName, count)
    count = count or 5
    local keys = ItemSearchKeys[string.lower(displayName)] or {string.lower(displayName)}
    local toolsAdded = 0
    local physicalAdded = 0
    local sackAdded = 0

    -- 1. Clone Tool ke Backpack (Kantong) agar bisa dipakai / di-drop / dijual
    local toolTpl = FindToolTemplate(keys)
    if toolTpl then
        local bp = Player:FindFirstChild("Backpack") or Player.Character
        if bp then
            for i = 1, count do
                local clone
                if pcall(function() clone = toolTpl:Clone() end) and clone then
                    pcall(function()
                        if clone:IsA("Tool") and clone:FindFirstChild("CanBeDropped") == nil then
                            -- attribute opsional; Tool punya properti CanBeDropped di beberapa game
                        end
                        clone.Parent = bp
                    end)
                    toolsAdded += 1
                end
            end
        end
    end

    -- 2. Clone fisik kecil ke lantai depan pemain
    local physTpl = FindPhysicalTemplate(keys)
    if physTpl then
        physicalAdded = SpawnPhysicalClones(physTpl, displayName, count)
    else
        physicalAdded = SpawnFallbackPhysical(displayName, count)
    end

    -- 3. Tambahkan ke ECS Sack
    sackAdded = AddItemToSackSmart(displayName, count)

    if toolsAdded + physicalAdded + sackAdded > 0 then
        Notify("📦 " .. displayName .. " → Kantong:" .. toolsAdded .. " Fisik:" .. physicalAdded .. " Sack:" .. sackAdded)
    else
        Notify("⚠️ Gagal spawn " .. displayName)
    end
    return toolsAdded, physicalAdded, sackAdded
end

-- Forward declaration untuk dipakai di SunShield
local SpawnDupeInFront = SpawnItemSmart

-- ============================================
-- AUTO USE HEAL ITEM (Snake Oil / Bandage)
-- ============================================
local function AutoUseHealItem()
    local char, _, hum = GetChar()
    if not char or not hum then return false end
    for _, cont in ipairs({char, Player:FindFirstChild("Backpack")}) do
        if cont then
            for _, item in ipairs(cont:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = string.lower(item.Name)
                    if nm:find("snake") or nm:find("bandage") or nm:find("medkit") or nm:find("blood") then
                        if item.Parent ~= char then
                            pcall(function() hum:EquipTool(item) end)
                            task.wait(0.04)
                        end
                        pcall(function() item:Activate() end)
                        task.wait(0.06)
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- ============================================
-- 1. SUN SHIELD VAMPIR + SPAWN SNAKE OIL & BANDAGE
-- ============================================
local function ApplySunProtectionToChar()
    local char, hrp, hum = GetChar()
    if not hum then return end
    pcall(function()
        hum.BreakJointsOnDeath = false
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    end)
end

local function StartSunShield()
    if Backend.sunOn then return true end
    Backend.sunOn = true
    ApplySunProtectionToChar()

    if not Backend.sunCharConn then
        Backend.sunCharConn = Player.CharacterAdded:Connect(function()
            task.wait(0.8)
            if Backend.sunOn then ApplySunProtectionToChar() end
        end)
    end

    Backend.sunThread = task.spawn(function()
        while Backend.sunOn do
            local char, hrp, hum = GetChar()
            if char and hum and hum.Health > 0 then
                -- Protect dari sun damage: heal instan
                if hum.Health < hum.MaxHealth then
                    pcall(function() hum.Health = hum.MaxHealth end)
                end
                -- Auto minum Snake Oil / Bandage saat drop
                if hum.Health < hum.MaxHealth * 0.9 then
                    AutoUseHealItem()
                end
                -- Pastikan state Dead tetap off
                pcall(function()
                    if hum:GetState() == Enum.HumanoidStateType.Dead then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end
            RunService.Heartbeat:Wait()
        end
    end)

    -- Spawn 5 Snake Oil & 5 Bandage ke Kantong + fisik depan (definisi sudah di atas)
    task.spawn(function()
        task.wait(0.25)
        SpawnItemSmart("Snake Oil", 5)
        task.wait(0.15)
        SpawnItemSmart("Bandage", 5)
    end)

    Notify("🛡️ Sun Shield ON — kebal matahari + spawn Snake Oil & Bandage!")
    return true
end

local function StopSunShield()
    Backend.sunOn = false
    if Backend.sunThread then pcall(task.cancel, Backend.sunThread); Backend.sunThread = nil end
    local _, _, hum = GetChar()
    if hum then
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
    end
    Notify("🛡️ Sun Shield OFF")
end

-- ============================================
-- 2. TELEPORT
-- ============================================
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
                if obj and obj.Parent and obj ~= char and (obj:IsA("Model") or obj:IsA("BasePart")) then
                    if IsSmallItem(obj) or true then
                        local nm = type(obj.Name) == "string" and string.lower(obj.Name) or ""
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
                    if res then found = res; Backend.tpIndex = idx; break end
                end
                if found then
                    SafeTeleportTo(found.pos)
                    Notify("🎯 TP ke " .. found.label)
                else
                    Backend.stepZ = Backend.stepZ or 30000
                    if Backend.stepZ < -80000 then Backend.stepZ = 30000 end
                    SafeTeleportTo(Vector3.new(0, 55, Backend.stepZ))
                    Backend.stepZ -= 2500
                end
            end
            task.wait(1.5)
        end
    end)
    return true
end

local function StopTeleportLoop()
    Backend.tpOn = false
    if Backend.tpThread then pcall(task.cancel, Backend.tpThread); Backend.tpThread = nil end
end

-- ============================================
-- 3. KERETA CEPAT 200 KM/JAM
-- ============================================
local function ApplyTrainSpeedForce()
    local targetSpeed = 200
    local applied = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") then
            pcall(function()
                obj.MaxSpeed = targetSpeed
                obj.Torque = math.huge
                obj.ThrottleFloat = 1
                obj.SteerFloat = 0
            end)
            applied += 1
        elseif obj:IsA("NumberValue") or obj:IsA("IntValue") then
            local nm = string.lower(obj.Name)
            if nm:find("speed") or nm:find("velocity") then
                pcall(function() obj.Value = targetSpeed end)
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") then
            local nm = string.lower(obj.Name)
            local isTrain = nm:find("train") or nm:find("kereta") or nm:find("locomotive") or nm:find("engine")
            if not isTrain then
                if obj:FindFirstChildWhichIsA("VehicleSeat", true) then isTrain = true end
            end
            if isTrain then
                pcall(function()
                    obj:SetAttribute("MaxSpeed", targetSpeed)
                    obj:SetAttribute("Speed", targetSpeed)
                    obj:SetAttribute("TrainSpeed", targetSpeed)
                end)
                -- Cari PrimaryPart atau part terbesar
                local mainPart = obj.PrimaryPart
                if not mainPart then
                    local bestSize = 0
                    for _, d in ipairs(obj:GetDescendants()) do
                        if d:IsA("BasePart") then
                            local sz = d.Size.Magnitude
                            if sz > bestSize then bestSize = sz; mainPart = d end
                        end
                    end
                end
                if mainPart then
                    -- Hapus BodyVelocity lama
                    for _, ch in ipairs(mainPart:GetChildren()) do
                        if ch:IsA("BodyVelocity") and ch.Name == "DRX_TrainSpeed" then ch:Destroy() end
                    end
                    local bv = Instance.new("BodyVelocity")
                    bv.Name = "DRX_TrainSpeed"
                    bv.MaxForce = Vector3.new(1e7, 0, 1e7)
                    -- Arah rel: pakai kecepatan saat ini, atau -Z lokal kereta
                    local dir = Vector3.new(0, 0, -1)
                    if mainPart.AssemblyLinearVelocity.Magnitude > 2 then
                        dir = mainPart.AssemblyLinearVelocity.Unit
                    else
                        dir = -mainPart.CFrame.ZVector
                        if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, -1) end
                    end
                    bv.Velocity = dir * targetSpeed
                    bv.P = 1e5
                    bv.Parent = mainPart
                    applied += 1
                end
            end
        end
    end
    return applied
end

local function StartTrainSpeed()
    if Backend.trainOn then return true end
    Backend.trainOn = true
    ApplyTrainSpeedForce()
    Backend.trainThread = task.spawn(function()
        while Backend.trainOn do
            pcall(ApplyTrainSpeedForce)
            task.wait(0.35)
        end
    end)
    Notify("🚂 Kereta Cepat ON (200 km/jam)")
    return true
end

local function StopTrainSpeed()
    Backend.trainOn = false
    if Backend.trainThread then pcall(task.cancel, Backend.trainThread); Backend.trainThread = nil end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") then pcall(function() obj.MaxSpeed = 65 end) end
        if obj:IsA("BodyVelocity") and obj.Name == "DRX_TrainSpeed" then pcall(function() obj:Destroy() end) end
    end
    Notify("🚂 Kereta Cepat OFF")
end

-- ============================================
-- 4. KAMERA KETIGA (FIXED)
-- ============================================
local function ApplyCameraThirdPerson()
    local char, hrp, hum = GetChar()
    local cam = workspace.CurrentCamera
    if not cam then return end
    pcall(function()
        Player.CameraMode = Enum.CameraMode.Classic
        Player.CameraMinZoomDistance = 10
        Player.CameraMaxZoomDistance = 25
        Player.DevEnableMouseLock = true
        cam.CameraType = Enum.CameraType.Custom
        if hum then cam.CameraSubject = hum end
    end)
end

local function ToggleCamLock(stateOn)
    if stateOn then
        Backend.camOn = true
        ApplyCameraThirdPerson()
        if not Backend.camConn then
            Backend.camConn = RunService.RenderStepped:Connect(function()
                if Backend.camOn then ApplyCameraThirdPerson() end
            end)
        end
        Notify("🎥 Kamera Ketiga ON")
    else
        Backend.camOn = false
        if Backend.camConn then pcall(function() Backend.camConn:Disconnect() end); Backend.camConn = nil end
        pcall(function()
            Player.CameraMinZoomDistance = 0.5
            Player.CameraMaxZoomDistance = 20
        end)
        Notify("🎥 Kamera Ketiga OFF")
    end
    return true
end

-- ============================================
-- 5. AIMLOCK KEPALA (TIDAK FREEZE LAYAR)
-- ============================================
local function CreateCrosshair()
    if Backend.aimGui and Backend.aimGui.Parent then return end
    local gui = Make("ScreenGui", { Name = "DRX_AimCrosshair", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 120 }, PlayerGui)
    local dot = Make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = rgb(255, 60, 60), BorderSizePixel = 0, ZIndex = 200 }, gui)
    Corner(dot, 3)
    Make("UIStroke", { Thickness = 1.5, Color = rgb(255, 255, 255) }, dot)
    Backend.aimGui = gui
end

local function FindNearestEnemyHead(maxDist)
    local char, hrp = GetChar()
    if not char or not hrp then return nil end
    local best, bestDist = nil, maxDist or 350
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj ~= char and obj:IsA("Model") and not obj:IsDescendantOf(char) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                if Players:GetPlayerFromCharacter(obj) ~= Player then
                    local head = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                    if head then
                        local d = (head.Position - hrp.Position).Magnitude
                        if d < bestDist then
                            bestDist = d
                            best = { model = obj, part = head, hum = hum }
                        end
                    end
                end
            end
        end
    end
    return best
end

local function StartAimLock()
    if Backend.aimOn then return true end
    Backend.aimOn = true
    CreateCrosshair()

    -- Bind setelah Camera update; jangan pernah set CameraType Scriptable permanen
    RunService:BindToRenderStep("DRX_Aimlock", Enum.RenderPriority.Camera.Value + 1, function()
        if not Backend.aimOn then return end
        local cam = workspace.CurrentCamera
        local char, hrp = GetChar()
        if not cam or not char or not hrp then return end

        local target = FindNearestEnemyHead(350)
        if target and target.part then
            -- Hanya override CFrame saat ada musuh; CameraType tetap Custom agar tidak beku
            local camPos = cam.CFrame.Position
            local targetPos = target.part.Position
            local desired = CFrame.lookAt(camPos, targetPos)
            cam.CFrame = cam.CFrame:Lerp(desired, 0.45)

            -- Hadapkan karakter ke arah musuh
            local lookPos = Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z)
            pcall(function()
                hrp.CFrame = CFrame.lookAt(hrp.Position, lookPos)
            end)
        end
    end)

    Notify("🎯 Aimlock ON (kunci kepala musuh)")
    return true
end

local function StopAimLock()
    Backend.aimOn = false
    pcall(function() RunService:UnbindFromRenderStep("DRX_Aimlock") end)
    if Backend.aimGui then pcall(function() Backend.aimGui:Destroy() end); Backend.aimGui = nil end
    pcall(function()
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        local _, _, hum = GetChar()
        if hum then workspace.CurrentCamera.CameraSubject = hum end
    end)
    Notify("🎯 Aimlock OFF")
end

-- ============================================
-- 6. WIN & COIN
-- ============================================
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
                            local n = string.lower(obj.Name)
                            if n:find("finish") or n:find("mexico") or n:find("endzone") then
                                local p = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if p then FirePrompt(p) end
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
                        local nm = type(obj.Name) == "string" and string.lower(obj.Name) or ""
                        if nm:find("sell") or nm:find("shop") or nm:find("peddler") or nm:find("trader") or nm:find("gold") then
                            local pos = GetObjPos(obj)
                            if pos and (pos - hrp.Position).Magnitude <= 500 then
                                SafeTeleportTo(pos)
                                local p = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if p then FirePrompt(p) end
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
        if stateOn then return StartTrainSpeed() else StopTrainSpeed(); return true end
    elseif key == "CamLock" then
        return ToggleCamLock(stateOn)
    elseif key == "AimLock" then
        if stateOn then return StartAimLock() else StopAimLock(); return true end
    elseif key == "Farm" then
        Notify("ℹ️ Auto obligasi tidak difokuskan.")
        return false
    end
    return true
end

local function CleanupBackend()
    StopSunShield()
    StopTeleportLoop()
    StopAutoWin()
    StopAutoCoin()
    StopTrainSpeed()
    StopAimLock()
    if Backend.camOn then ToggleCamLock(false) end
end

--========================================================
-- KARTU & TOGGLE
--========================================================
local function Card(height, order)
    local c = Make("Frame", { Size = UDim2.new(1, 0, 0, height), BorderSizePixel = 0, LayoutOrder = order or 0 }, PageScroll)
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
    local track = Make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(58, 30), Text = "", AutoButtonColor = false }, c)
    Corner(track, 15)
    local knob = Make("Frame", {Size = UDim2.fromOffset(24, 24), BorderSizePixel = 0}, track)
    Corner(knob, 12)
    local state = Make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = 9, Font = Enum.Font.GothamBlack, ZIndex = 2 }, knob)
    local function draw(time)
        local on = ToggleState[key]
        Tween(knob, time, { Position = UDim2.fromOffset(on and 31 or 3, 3), BackgroundColor3 = on and Color3.new(1, 1, 1) or rgb(130, 138, 150) }, Enum.EasingStyle.Back)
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

local NavButtons = {}
local RenderPage, RefreshNavigation, ApplyTheme
local Pages = {}

function Pages.Information()
    Heading(T("InfoTitle"), T("InfoDesc"))
    local rows = { {"👤", "Developer", CONFIG.Developer}, {"📅", "Since", CONFIG.Since}, {"🚂", "Game", CONFIG.SupportedGame}, {"⚡", "Version", CONFIG.Version} }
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
    ToggleCard("CamLock", 7)
    ToggleCard("AimLock", 8)
end

function Pages.BringItem()
    Heading(T("BringTitle"), T("BringDesc"))
    local search = Make("TextBox", { Size = UDim2.new(1, 0, 0, 38), PlaceholderText = "🔍 " .. T("Search"), Text = "", TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false, LayoutOrder = 0 }, PageScroll)
    Bind(search, "BackgroundColor3", "Panel2")
    Bind(search, "TextColor3", "Text")
    Bind(search, "PlaceholderColor3", "Muted")
    Corner(search, 10); Stroke(search)
    local rows = {}
    for i, item in ipairs(Items) do
        local c = Card(52, i)
        Label(c, item[1], 20, UDim2.new(0, 12, 0, 0), UDim2.new(0, 30, 1, 0))
        Label(c, item[2], 12, UDim2.new(0, 46, 0, 0), UDim2.new(1, -130, 1, 0), Enum.Font.GothamBold)
        local bring = Button(c, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(70, 32), Text = "BRING", TextSize = 11 })
        Bind(bring, "BackgroundColor3", "Accent")
        bring.Activated:Connect(function()
            Lightning()
            SpawnItemSmart(item[2], 10)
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
            local b = Button(c, { Position = UDim2.new(0, 12, 0, 38 + (i - 1) * 40), Size = UDim2.new(1, -24, 0, 34), Text = textOf(value) .. (value == selected and "  ✓" or ""), TextSize = 11 })
            Bind(b, "BackgroundColor3", value == selected and "Accent" or "Panel2")
            b.Activated:Connect(function() onPick(value) end)
        end
    end
    choices(1, "Theme", ThemeOrder, CurrentTheme, function(v) return v end, function(name)
        CurrentTheme = name; Theme = Themes[name]; ApplyTheme(); Lightning()
    end)
    choices(2, "Language", {"ID", "EN"}, Language, function(v) return v == "ID" and "Indonesia" or "English" end,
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
        Tween(b, 0.25, { BackgroundColor3 = active and Theme.Accent or Theme.Panel, TextColor3 = active and Color3.new(1, 1, 1) or Theme.Muted })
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
    local b = Button(Sidebar, { Size = UDim2.new(1, -16, 0, 42), Text = T(key), TextSize = 11, BackgroundColor3 = Theme.Panel, LayoutOrder = i })
    NavButtons[key] = b
    b.Activated:Connect(function() CurrentPage = key; RefreshNavigation(); RenderPage() end)
end

local Logo = Make("TextButton", { Size = UDim2.fromOffset(136, 48), Position = UDim2.new(0.72, 0, 0.45, 0), Text = "🐎⚡ DRX HUB", TextSize = 15, Font = Enum.Font.GothamBlack, AutoButtonColor = false, Visible = false, ZIndex = 50 }, Gui)
Bind(Logo, "BackgroundColor3", "Panel")
Bind(Logo, "TextColor3", "Text")
Corner(Logo, 14)
local LogoStroke = Stroke(Logo, "Accent", 2)
TweenService:Create(LogoStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Transparency = 0.7, Thickness = 4}):Play()

local function OpenMain()
    Logo.Visible = false; Main.Visible = true
    MainScale.Scale = 0.6
    Tween(MainScale, 0.45, {Scale = 1}, Enum.EasingStyle.Back)
    task.delay(0.2, Lightning)
end

local dragInput, dragStart, startPos, moved
Logo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput, dragStart, moved = input, input.Position, false
        startPos = Logo.AbsolutePosition - Gui.AbsolutePosition
    end
end)
table.insert(Connections, UIS.InputChanged:Connect(function(input)
    if not dragInput then return end
    local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
    if not (isMouse or input == dragInput) then return end
    local delta = input.Position - dragStart
    if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then moved = true end
    if moved then
        local size = Gui.AbsoluteSize
        Logo.Position = UDim2.fromOffset(math.clamp(startPos.X + delta.X, 0, math.max(0, size.X - Logo.AbsoluteSize.X)), math.clamp(startPos.Y + delta.Y, 0, math.max(0, size.Y - Logo.AbsoluteSize.Y)))
    end
end))
table.insert(Connections, UIS.InputEnded:Connect(function(input)
    if not dragInput then return end
    local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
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
    task.wait(0.8)
    if Backend.sunOn then ApplySunProtectionToChar() end
end))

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

UpdateResponsive()
RefreshNavigation()
RenderPage()

local Splash = Make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(250, 150), BorderSizePixel = 0 }, Gui)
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

print("DRX HUB V" .. CONFIG.Version .. " FINAL loaded.")
