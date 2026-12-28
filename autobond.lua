--[[
    DEAD RAILS - AUTO FARM BOND (FINAL GLOBAL SWEEP + HUNTER)
    Fitur:
    1. Global Z-Axis Sweep (0km -> 80km)
    2. Visual ESP & Auto-Hunt (Captain Prescott, Banker Zombie, Werewolf)
    3. Vampire Sun Shield & Auto-Heal
    4. ECS Bond Collector dengan Throttle (Anti-Spam)
    5. UI Lengkap: Mulai, Stop, Status, Server Hop
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek Lobby
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoBondFinal] Masih di lobi, tekan MAIN dulu!")
    return
end

-- ===================== KONFIGURASI =====================
local Config = {
    -- Global Sweep
    SweepStep = 2000,           -- Jarak lompatan Z (stud)
    SweepWait = 0.8,            -- Waktu tunggu streaming per lompatan
    ZStart = 30000,             -- Titik awal (dekat stasiun)
    ZEnd = -50000,              -- Titik akhir (sekitar 80km)

    -- Hunter
    HuntRange = 60,             -- Radius deteksi target
    KillDamage = 9999,          -- Damage per serangan
    AttackCooldown = 0.4,       -- Jeda antar serangan

    -- ECS Collector
    ECSMaxPerCycle = 3,         -- Maks Bond per siklus (anti-spam)
    ECSDelay = 0.5,             -- Jeda antar pengambilan

    -- Vampire Safety
    SunShieldThreshold = 0.75,  -- HP % untuk memicu perlindungan
    SafeYOffset = 8,            -- Ketinggian aman di bawah atap

    -- Target Keywords
    Targets = {"Captain", "Banker", "Werewolf", "Zombie", "Outlaw"},
}

-- ===================== STATE =====================
local isRunning = false
local isSweeping = false
local totalBonds = 0
local currentZ = Config.ZStart
local triedEntities = {}

-- ===================== UI =====================
local oldUI = CoreGui:FindFirstChild("AutoBondFinalUI")
if oldUI then oldUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoBondFinalUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 220)
frame.Position = UDim2.new(0.5, -180, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(100, 100, 160)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "AUTO FARM BOND - GLOBAL SWEEP"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 60)
status.Position = UDim2.new(0, 10, 0, 45)
status.BackgroundTransparency = 1
status.Text = "Siap. Klik MULAI untuk menyisir seluruh rel."
status.TextColor3 = Color3.fromRGB(200, 200, 200)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.TextWrapped = true
status.Parent = frame

local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0, 330, 0, 42)
startBtn.Position = UDim2.new(0.5, -165, 0, 115)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
startBtn.Text = "▶  MULAI GLOBAL SWEEP"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 15
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = frame
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0, 160, 0, 36)
stopBtn.Position = UDim2.new(0, 15, 0, 170)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
stopBtn.Text = "⏹ STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 13
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = frame
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)

local hopBtn = Instance.new("TextButton")
hopBtn.Size = UDim2.new(0, 160, 0, 36)
hopBtn.Position = UDim2.new(0, 185, 0, 170)
hopBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
hopBtn.Text = "🌐 SERVER HOP"
hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hopBtn.TextSize = 13
hopBtn.Font = Enum.Font.GothamBold
hopBtn.Parent = frame
Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 6)

-- ===================== NOCLIP & ESP =====================
local function setNoclip(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = not state end
    end
end

local function addESP(model)
    if model:FindFirstChild("BondESP") then return end
    local hl = Instance.new("Highlight")
    hl.Name = "BondESP"
    hl.FillColor = Color3.fromRGB(255, 215, 0)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.Parent = model
end

-- ===================== KILL & LOOT =====================
local function attackEntity(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        pcall(function()
            hum:TakeDamage(Config.KillDamage)
        end)
    end
end

local function lootDroppedItems()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) then
            local n = obj.Name:lower()
            if n:find("code") or n:find("key") or n:find("combo") then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then
                    pcall(function() fireproximityprompt(prompt) end)
                end
            end
        end
    end
end

-- ===================== VAMPIRE SUN SHIELD =====================
local function sunShield()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local clock = Lighting.ClockTime
    local isDay = (clock > 6 and clock < 18)

    if isDay and (hum.Health / hum.MaxHealth) < Config.SunShieldThreshold then
        -- Cari kereta atau bangunan teduh terdekat
        local cover = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
        if cover and cover:FindFirstChild("HumanoidRootPart") then
            char:PivotTo(cover.HumanoidRootPart.CFrame)
        else
            -- Fallback: naik ke bawah atap terdekat (bangunan)
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and obj.Name:lower():find("house") then
                    local roof = obj:FindFirstChild("Roof") or obj:FindFirstChild("Ceiling")
                    if roof then
                        char:PivotTo(roof.CFrame - Vector3.new(0, Config.SafeYOffset, 0))
                        break
                    end
                end
            end
        end

        -- Auto-heal pakai item jika ada
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, item in ipairs(backpack:GetChildren()) do
                if item.Name:lower():find("snake") or item.Name:lower():find("blood") then
                    if item:IsA("Tool") then
                        pcall(function() item:Activate() end)
                    end
                end
            end
        end
    end
end

-- ===================== ECS COLLECTOR =====================
local RS = ReplicatedStorage
local world, comps, replicator, Remotes, Event
pcall(function()
    world = require(RS.Shared.Universe.ECS.world)
    comps = require(RS.Shared.Universe.ECS.components)
    replicator = require(RS.Client.Universe.Replication.clientReplicator)
    Remotes = require(RS.Shared.Universe.Remotes)
    Event = RS.Shared.Universe.Network.RemoteEvent.Actionable
end)

local ecsCollectedThisCycle = 0

local function collectBondsECS()
    if not world or ecsCollectedThisCycle >= Config.ECSMaxPerCycle then return end
    local char = world:get_resource(comps.ClientStateResource).localCharacter
    if not char then return end

    for id = 1, 100000 do
        if ecsCollectedThisCycle >= Config.ECSMaxPerCycle then break end
        if world:has(id, comps.Storable) and world:get(id, comps.ObjectId) == "bond" then
            local sr = replicator:get_server_entity(id)
            if sr and sr ~= id then
                pcall(function()
                    Remotes.Store:FireServer(sr)
                    Remotes.Store:FireServer()
                    Event:FireServer(sr)
                end)
                ecsCollectedThisCycle = ecsCollectedThisCycle + 1
                totalBonds = totalBonds + 1
                task.wait(Config.ECSDelay)
            end
        end
    end
end

-- ===================== GLOBAL SWEEP =====================
local function globalSweep()
    if isSweeping then return end
    isSweeping = true
    setNoclip(true)

    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        isSweeping = false
        return
    end

    for z = Config.ZStart, Config.ZEnd, -Config.SweepStep do
        if not isRunning then break end

        currentZ = z
        local progress = math.floor(((Config.ZStart - z) / (Config.ZStart - Config.ZEnd)) * 100)
        status.Text = "🔍 Sweep Z: " .. z .. " (" .. progress .. "%) | Bond: " .. totalBonds

        -- Teleport karakter ke titik Z untuk memicu streaming
        pcall(function()
            char:PivotTo(CFrame.new(0, 60, z))
        end)
        task.wait(Config.SweepWait)

        -- Scan Bond fisik di area yang sudah ter-stream
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name:lower() == "bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
                if not triedEntities[obj] then
                    triedEntities[obj] = true
                    addESP(obj)

                    -- Teleport ke Bond & ambil
                    local target = obj:IsA("Model") and obj:GetPivot() or obj.CFrame
                    pcall(function() char:PivotTo(target + Vector3.new(0, 4, 0)) end)
                    task.wait(0.2)

                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end

                    if not obj:IsDescendantOf(workspace) then
                        totalBonds = totalBonds + 1
                    end
                end
            end
        end

        -- Scan & serang target NPC
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
                local nm = obj.Name:lower()
                for _, kw in ipairs(Config.Targets) do
                    if nm:find(kw:lower()) then
                        if not triedEntities[obj] then
                            triedEntities[obj] = true
                            addESP(obj)
                            attackEntity(obj)
                            task.wait(0.2)
                            lootDroppedItems()
                        end
                        break
                    end
                end
            end
        end

        -- Coba ECS collector
        collectBondsECS()
    end

    setNoclip(false)
    isSweeping = false
end

-- ===================== MAIN LOOP =====================
startBtn.MouseButton1Click:Connect(function()
    if isRunning then return end
    isRunning = true
    totalBonds = 0
    triedEntities = {}
    startBtn.Visible = false
    status.Text = "🚀 Memulai Global Sweep..."

    task.spawn(function()
        while isRunning do
            -- 1. Sweep seluruh rel
            globalSweep()

            -- 2. Setelah sweep, coba ECS collector
            status.Text = "💎 ECS Collector..."
            ecsCollectedThisCycle = 0
            collectBondsECS()

            -- 3. Cek jika Bond sudah habis
            status.Text = "✅ Siklus selesai! Total Bond: " .. totalBonds
            task.wait(3)

            if not isRunning then break end
            -- Ulangi siklus
            triedEntities = {}
            status.Text = "🔄 Mengulang siklus..."
            task.wait(2)
        end

        status.Text = "Selesai. Total Bond: " .. totalBonds
        startBtn.Visible = true
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    isRunning = false
    status.Text = "⏹ Dihentikan. Total Bond: " .. totalBonds
    setNoclip(false)
end)

hopBtn.MouseButton1Click:Connect(function()
    isRunning = false
    status.Text = "🌐 Mencari server baru..."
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
end)

-- Loop perlindungan Vampir
task.spawn(function()
    while true do
        if isRunning then pcall(sunShield) end
        task.wait(0.5)
    end
end)

print("[AutoBondFinal] Script siap! Klik MULAI untuk Global Sweep.")
