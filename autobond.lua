--[[
    DEAD RAILS - AUTO FARM BOND ULTIMATE VISUAL
    - Visual Fly (Anchored, anti rubberband)
    - Kill Banker / Captain / Werewolf pakai Vampire Knife (ada animasi & suara)
    - Loot kode/kunci
    - Tembus & sisir brankas/depot untuk ambil Bond
    - Pickup Remote + ProximityPrompt + C_ActivateObject + ECS fallback
    - Vampire Sun Shield + Auto Snake Oil
    - Instant Extract agar Bond tersimpan
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoBond] Masih di lobi! Tekan MAIN dulu.")
    return
end

-- ===================== KONFIGURASI =====================
local Config = {
    ZStart = 30000,
    ZEnd = -80000,
    SweepStep = 1200,
    SweepWait = 0.75,
    SweepY = 55,

    FlyDuration = 0.22,
    StopDistance = 3.8,
    StopHeight = 2.2,

    AttackTries = 20,
    AttackInterval = 0.15,
    ExtraDamage = 55, -- damage bantuan agar tidak terlalu lama, tapi tetap terlihat berkelahi

    TargetKeywords = {
        "captain", "prescott", "banker", "werewolf", "outlaw", "sheriff", "general", "boss"
    },

    WeaponPriority = {
        "vampire knife", "pisau vampir", "vampire",
        "katana", "machete", "tomahawk", "sekop", "shovel", "knife"
    },

    HealKeywords = {"snake oil", "snake", "blood", "medkit", "bandage", "potion"},

    DayStart = 6,
    DayEnd = 18,
    ShieldPercent = 0.85,
    CriticalPercent = 0.65,

    ExtractZ = -79000,
}

-- ===================== REMOTE SETUP =====================
local PickupRemote = ReplicatedStorage:FindFirstChild("Pickup", true)

local ActivateRemote
pcall(function()
    ActivateRemote = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("Network", 5)
        :WaitForChild("RemotePromise", 5)
        :WaitForChild("Remotes", 5)
        :WaitForChild("C_ActivateObject", 5)
end)

local ECS = {}
pcall(function()
    ECS.world = require(ReplicatedStorage.Shared.Universe.ECS.world)
    ECS.comps = require(ReplicatedStorage.Shared.Universe.ECS.components)
    ECS.replicator = require(ReplicatedStorage.Client.Universe.Replication.clientReplicator)
    ECS.Remotes = require(ReplicatedStorage.Shared.Universe.Remotes)
    ECS.Event = ReplicatedStorage.Shared.Universe.Network.RemoteEvent.Actionable
end)

-- ===================== STATE =====================
local isRunning = false
local isSweeping = false
local validBonds = 0
local deadTargets = {}
local processedBonds = setmetatable({}, {__mode = "k"})
local logs = {"Siap. Klik MULAI."}

local function log(msg)
    print("[AutoBond]", msg)
    table.insert(logs, 1, msg)
    if #logs > 4 then table.remove(logs) end
end

local function getChar()
    local char = LocalPlayer.Character
    if char then
        return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
    end
    return nil, nil, nil
end

local function setNoclip(state)
    local char = getChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = not state
        end
    end
end

-- ===================== VISUAL FLY (ANTI RUBBERBAND) =====================
local function flyToPosition(targetPos, duration)
    local char, hrp, hum = getChar()
    if not char or not hrp then return false end

    setNoclip(true)
    hrp.Anchored = true
    if hum then hum.PlatformStand = true end

    local look = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local targetCF = CFrame.new(targetPos) * (look - look.Position)

    local tween = TweenService:Create(
        hrp,
        TweenInfo.new(duration or Config.FlyDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {CFrame = targetCF}
    )
    tween:Play()
    tween.Completed:Wait()

    hrp.Anchored = false
    if hum then hum.PlatformStand = false end
    task.wait(0.08)
    return true
end

-- ===================== AUTO EQUIP VAMPIRE KNIFE =====================
local function equipBestWeapon()
    local char, _, hum = getChar()
    if not char or not hum then return nil end

    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        local nm = equipped.Name:lower()
        for _, kw in ipairs(Config.WeaponPriority) do
            if nm:find(kw) then return equipped end
        end
    end

    local containers = {char, LocalPlayer:FindFirstChild("Backpack")}
    for _, kw in ipairs(Config.WeaponPriority) do
        for _, container in ipairs(containers) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") and item.Name:lower():find(kw) then
                        if item.Parent ~= char then
                            pcall(function() hum:EquipTool(item) end)
                            task.wait(0.15)
                        end
                        if item.Parent == char then return item end
                    end
                end
            end
        end
    end

    -- Fallback tool apa saja
    for _, container in ipairs(containers) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    if item.Parent ~= char then
                        pcall(function() hum:EquipTool(item) end)
                        task.wait(0.15)
                    end
                    return item
                end
            end
        end
    end
    return nil
end

-- ===================== AUTO HEAL / SNAKE OIL =====================
local function tryUseHeal()
    local char, _, hum = getChar()
    if not char or not hum then return false end

    for _, container in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = item.Name:lower()
                    for _, kw in ipairs(Config.HealKeywords) do
                        if nm:find(kw) then
                            if item.Parent ~= char then
                                pcall(function() hum:EquipTool(item) end)
                                task.wait(0.12)
                            end
                            pcall(function() item:Activate() end)
                            task.wait(0.12)
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

-- ===================== COLLECT BOND FISIK =====================
local function tryTakeBond(bond)
    local char, hrp = getChar()
    if not char or not hrp then return false end

    local pos = bond:IsA("Model") and bond:GetPivot().Position or bond.Position
    flyToPosition(pos + Vector3.new(0, 2.5, 0), 0.2)
    task.wait(0.12)

    -- 1. Pickup Remote (kunci dari kode lama kamu)
    if PickupRemote then
        pcall(function() PickupRemote:FireServer(bond) end)
    end

    -- 2. C_ActivateObject
    if ActivateRemote then
        pcall(function() ActivateRemote:FireServer(bond) end)
    end

    -- 3. ProximityPrompt fisik
    local prompt = bond:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        pcall(function() fireproximityprompt(prompt) end)
    end

    task.wait(0.22)

    -- 4. Fallback ECS Store jika masih ada
    if bond:IsDescendantOf(workspace) and ECS.world then
        pcall(function()
            for id = 1, 100000 do
                if ECS.world:has(id, ECS.comps.Storable) and ECS.world:get(id, ECS.comps.ObjectId) == "bond" then
                    local sr = ECS.replicator:get_server_entity(id)
                    if sr then
                        ECS.Remotes.Store:FireServer(sr)
                        ECS.Remotes.Store:FireServer()
                        ECS.Event:FireServer(sr)
                    end
                end
            end
        end)
        task.wait(0.2)
    end

    return not bond:IsDescendantOf(workspace) or bond.Parent == nil
end

local function scanAndCollectBonds()
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if not isRunning then return end
            if processedBonds[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local nm = obj.Name:lower()
            if nm:find("bond") then
                processedBonds[obj] = true
                log("💎 Bond ditemukan: " .. obj.Name)
                local ok = tryTakeBond(obj)
                if ok then
                    validBonds = validBonds + 1
                    log("✅ BOND MASUK! Total: " .. validBonds)
                else
                    log("⚠️ Bond gagal diambil (mungkin terkunci)")
                end
            end
        end
    end
end

-- ===================== LOOT KODE / KUNCI =====================
local function lootKeysAndCodes()
    local char, hrp = getChar()
    if not char or not hrp then return end

    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if processedBonds[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local nm = obj.Name:lower()
            if nm:find("code") or nm:find("combo") or nm:find("key") or nm:find("note") or nm:find("vault") or nm:find("depot") then
                local pos = (obj:IsA("Model") and obj:GetPivot().Position or obj.Position)
                if (pos - hrp.Position).Magnitude <= 150 then
                    processedBonds[obj] = true
                    log("🔑 Ambil kode/kunci: " .. obj.Name)
                    flyToPosition(pos + Vector3.new(0, 2.5, 0), 0.2)
                    task.wait(0.12)

                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
                    if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
                    task.wait(0.2)
                end
            end
        end
    end
end

-- ===================== HUNT TARGET (PERANG VISUAL) =====================
local function huntTarget(model)
    local char, hrp = getChar()
    if not char or not hrp then return end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local targetHRP = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not hum or not targetHRP or hum.Health <= 0 then return end

    deadTargets[model] = true
    log("🎯 Target: " .. model.Name)

    -- Terbang ke depan target, bukan ke dalam tubuhnya
    local dir = (hrp.Position - targetHRP.Position)
    if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) end
    dir = dir.Unit

    local stopPos = targetHRP.Position + dir * Config.StopDistance + Vector3.new(0, Config.StopHeight, 0)
    flyToPosition(stopPos, Config.FlyDuration)
    task.wait(0.12)

    -- Equip Vampire Knife
    local tool = equipBestWeapon()
    if tool then
        log("🗡️ Pakai: " .. tool.Name)
    else
        log("👊 Tanpa senjata, pakai damage bantuan")
    end

    -- Serang berulang sambil menghadap target (memunculkan suara & animasi)
    for i = 1, Config.AttackTries do
        if not isRunning then break end
        if not model.Parent or hum.Health <= 0 then break end

        local myChar, myHRP = getChar()
        local th = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        if not myChar or not myHRP or not th then break end

        -- Menghadap target
        myHRP.CFrame = CFrame.lookAt(
            myHRP.Position,
            Vector3.new(th.Position.X, myHRP.Position.Y, th.Position.Z)
        )

        if tool and tool.Parent == myChar then
            pcall(function() tool:Activate() end)
        else
            tool = equipBestWeapon()
            if tool then pcall(function() tool:Activate() end) end
        end

        pcall(function() hum:TakeDamage(Config.ExtraDamage) end)
        task.wait(Config.AttackInterval)
    end

    log("💀 Selesai: " .. model.Name)
    task.wait(0.25)

    -- Ambil kode/kunci yang jatuh
    lootKeysAndCodes()

    -- Setelah dapat kode/kunci, langsung sisir Bond di sekitar (termasuk dalam brankas)
    scanAndCollectBonds()
end

-- ===================== GLOBAL SWEEP =====================
local function globalSweep()
    if isSweeping then return end
    isSweeping = true
    setNoclip(true)

    for z = Config.ZStart, Config.ZEnd, -Config.SweepStep do
        if not isRunning then break end

        local char, hrp = getChar()
        if not char or not hrp then break end

        -- Teleport jauh dengan anchor sementara agar tidak rubberband
        hrp.Anchored = true
        hrp.CFrame = CFrame.new(0, Config.SweepY, z)
        task.wait(Config.SweepWait)
        hrp.Anchored = false

        -- 1. Scan NPC target
        for _, obj in ipairs(workspace:GetDescendants()) do
            if not isRunning then break end
            if obj:IsA("Model") and obj ~= char and not deadTargets[obj] then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local nm = obj.Name:lower()
                    for _, kw in ipairs(Config.TargetKeywords) do
                        if nm:find(kw) then
                            huntTarget(obj)
                            break
                        end
                    end
                end
            end
        end

        -- 2. Scan & ambil Bond
        scanAndCollectBonds()

        local pct = math.clamp(math.floor(((Config.ZStart - z) / (Config.ZStart - Config.ZEnd)) * 100), 0, 100)
        log("🔍 Sweep " .. pct .. "% | Z=" .. z .. " | Bond: " .. validBonds)
    end

    setNoclip(false)
    isSweeping = false
end

-- ===================== SUN SHIELD VAMPIR =====================
local function isExposedToSun()
    local char, hrp = getChar()
    if not char or not hrp then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Exclude
    local hit = workspace:Raycast(hrp.Position, Vector3.new(0, 35, 0), params)
    return hit == nil -- jika tidak ada atap di atas = kena matahari
end

task.spawn(function()
    while true do
        if isRunning then
            local char, hrp, hum = getChar()
            if char and hum then
                local clock = Lighting.ClockTime
                local isDay = clock >= Config.DayStart and clock <= Config.DayEnd
                local hpRatio = hum.Health / math.max(1, hum.MaxHealth)

                if isDay and isExposedToSun() and hpRatio < Config.ShieldPercent then
                    if tryUseHeal() then
                        log("🧪 Snake Oil diminum!")
                    end

                    if hpRatio < Config.CriticalPercent then
                        local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
                        if train then
                            flyToPosition(train:GetPivot().Position + Vector3.new(0, 5, 0), 0.3)
                            log("🛡️ Vampire Shield: Berteduh di kereta")
                        else
                            for _, obj in ipairs(workspace:GetDescendants()) do
                                if obj:IsA("Model") and (obj.Name:lower():find("house") or obj.Name:lower():find("building")) then
                                    flyToPosition(obj:GetPivot().Position, 0.3)
                                    log("🛡️ Vampire Shield: Berteduh di bangunan")
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.8)
    end
end)

-- ===================== INSTANT EXTRACT =====================
local function instantExtract()
    isRunning = false
    isSweeping = false
    setNoclip(true)

    local char, hrp = getChar()
    if not char or not hrp then return end

    log("⚡ Extract Now...")

    local finishCF = CFrame.new(0, 20, Config.ExtractZ)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("finish") or n:find("mexico") or n:find("endzone") or n:find("extraction") then
                finishCF = obj.CFrame + Vector3.new(0, 5, 0)
                break
            end
        end
    end

    -- Pindahkan kereta dan karakter ke finish
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") then
            local n = obj.Name:lower()
            if n:find("train") or n:find("locomotive") then
                pcall(function() obj:PivotTo(finishCF) end)
                break
            end
        end
    end

    hrp.Anchored = true
    hrp.CFrame = finishCF
    task.wait(1)
    hrp.Anchored = false

    -- Trigger prompt finish jika ada
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("finish") or n:find("mexico") or n:find("endzone") then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then pcall(function() fireproximityprompt(prompt) end) end
            end
        end
    end

    log("🏁 Sampai di finish. Tunggu layar kemenangan/lobi agar Bond tersimpan.")
end

-- ===================== SERVER HOP =====================
local function serverHop()
    isRunning = false
    log("🌐 Server Hop...")
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local res = HttpService:JSONDecode(game:HttpGet(url))
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                return
            end
        end
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end

-- ===================== UI =====================
local oldUI = CoreGui:FindFirstChild("AutoBondUltimateUI")
if oldUI then oldUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoBondUltimateUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 255)
frame.Position = UDim2.new(0.5, -180, 0.5, -128)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(90, 90, 150)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 34)
title.Position = UDim2.new(0, 0, 0, 4)
title.BackgroundTransparency = 1
title.Text = "AUTO FARM BOND - ULTIMATE VISUAL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold

local counter = Instance.new("TextLabel", frame)
counter.Size = UDim2.new(1, -20, 0, 24)
counter.Position = UDim2.new(0, 10, 0, 36)
counter.BackgroundTransparency = 1
counter.Text = "Bond Valid Masuk: 0"
counter.TextColor3 = Color3.fromRGB(255, 215, 0)
counter.TextSize = 13
counter.Font = Enum.Font.GothamBold

local statusBox = Instance.new("TextLabel", frame)
statusBox.Size = UDim2.new(1, -20, 0, 66)
statusBox.Position = UDim2.new(0, 10, 0, 62)
statusBox.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
statusBox.TextColor3 = Color3.fromRGB(200, 200, 200)
statusBox.TextSize = 11
statusBox.Font = Enum.Font.Gotham
statusBox.TextWrapped = true
statusBox.TextXAlignment = Enum.TextXAlignment.Left
statusBox.Text = "Siap. Klik MULAI."
statusBox.Parent = frame
Instance.new("UICorner", statusBox).CornerRadius = UDim.new(0, 6)

local startBtn = Instance.new("TextButton", frame)
startBtn.Size = UDim2.new(0, 330, 0, 38)
startBtn.Position = UDim2.new(0.5, -165, 0, 136)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
startBtn.Text = "▶  MULAI HUNT & SISIR BOND"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 14
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = frame
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

local stopBtn = Instance.new("TextButton", frame)
stopBtn.Size = UDim2.new(0, 158, 0, 36)
stopBtn.Position = UDim2.new(0, 15, 0, 182)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
stopBtn.Text = "⏹ STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 13
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = frame
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)

local extractBtn = Instance.new("TextButton", frame)
extractBtn.Size = UDim2.new(0, 158, 0, 36)
extractBtn.Position = UDim2.new(0, 185, 0, 182)
extractBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
extractBtn.Text = "⚡ EXTRACT NOW"
extractBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
extractBtn.TextSize = 13
extractBtn.Font = Enum.Font.GothamBold
extractBtn.Parent = frame
Instance.new("UICorner", extractBtn).CornerRadius = UDim.new(0, 6)

local hopBtn = Instance.new("TextButton", frame)
hopBtn.Size = UDim2.new(0, 330, 0, 26)
hopBtn.Position = UDim2.new(0.5, -165, 0, 222)
hopBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 100)
hopBtn.Text = "🌐 SERVER HOP"
hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hopBtn.TextSize = 11
hopBtn.Font = Enum.Font.GothamBold
hopBtn.Parent = frame
Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 5)

task.spawn(function()
    while true do
        counter.Text = "Bond Valid Masuk: " .. validBonds
        statusBox.Text = table.concat(logs, "\n")
        task.wait(0.2)
    end
end)

startBtn.MouseButton1Click:Connect(function()
    if isRunning then return end
    isRunning = true
    validBonds = 0
    deadTargets = {}
    processedBonds = setmetatable({}, {__mode = "k"})
    startBtn.Visible = false
    log("🚀 Mulai hunt target & sisir Bond...")

    task.spawn(function()
        while isRunning do
            globalSweep()
            if not isRunning then break end
            log("🔄 Sweep selesai, ulang dari awal...")
            task.wait(1.5)
            deadTargets = {}
            processedBonds = setmetatable({}, {__mode = "k"})
        end
        startBtn.Visible = true
        startBtn.Text = "▶  MULAI HUNT & SISIR BOND"
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    isRunning = false
    isSweeping = false
    setNoclip(false)
    local char, hrp = getChar()
    if hrp then hrp.Anchored = false end
    startBtn.Visible = true
    log("⏹ Berhenti. Tekan EXTRACT NOW agar Bond tersimpan.")
end)

extractBtn.MouseButton1Click:Connect(function()
    instantExtract()
end)

hopBtn.MouseButton1Click:Connect(function()
    serverHop()
end)

log("Script siap! Pastikan sudah tekan MAIN di dalam game.")
