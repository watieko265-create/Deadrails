--[[
    AUTO FARM BOND - FULL CYCLE (Kill Entities -> Loot Key/Code -> Collect Bond)
    - Target: Captain Prescott, Banker Zombie, Werewolf, NPC lain
    - Metode: Kill Aura + ECS Bond Collector (BERPA HUB logic)
    - UI: Mulai, Status, Server Hop
]]

-- ===================== KONFIGURASI =====================
getgenv().BondFullConfig = {
    KillRange = 50,            -- Jangkauan kill aura (stud)
    KillInterval = 0.25,       -- Jeda antar kill attempt
    BondScanInterval = 1.0,    -- Jeda scan Bond (detik)
    AutoRestart = true,        -- Ulangi siklus otomatis
    RestartDelay = 4,          -- Jeda sebelum siklus baru
    UseNoclip = true,          -- Tembus dinding
    TargetNames = {            -- Nama NPC target (huruf kecil)
        "captain", "banker", "werewolf", "sheriff", "general", "outlaw"
    },
}

-- ===================== SERVICE =====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek lobby
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[BondFull] Masih di lobi, tekan MAIN dulu!")
    return
end

-- ===================== ECS REMOTE SETUP =====================
local ECS = {}
pcall(function()
    local world = require(ReplicatedStorage.Shared.Universe.ECS.world)
    local comps = require(ReplicatedStorage.Shared.Universe.ECS.components)
    local replicator = require(ReplicatedStorage.Client.Universe.Replication.clientReplicator)
    local Remotes = require(ReplicatedStorage.Shared.Universe.Remotes)
    local Event = ReplicatedStorage.Shared.Universe.Network.RemoteEvent.Actionable

    ECS = {
        world = world,
        comps = comps,
        replicator = replicator,
        Remotes = Remotes,
        Event = Event,
    }
end)

-- Fallback remote langsung
local ActivateRemote
pcall(function()
    ActivateRemote = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("Network", 5)
        :WaitForChild("RemotePromise", 5)
        :WaitForChild("Remotes", 5)
        :WaitForChild("C_ActivateObject", 5)
end)

-- ===================== NOCLIP =====================
local function setNoclip(state)
    if not getgenv().BondFullConfig.UseNoclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

task.spawn(function()
    while true do
        setNoclip(true)
        task.wait(0.5)
    end
end)

-- ===================== KILL AURA (SEMUA ENTITAS) =====================
local function killNearbyEntities()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local root = char.HumanoidRootPart

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") then
            local npcRoot = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            if npcRoot then
                local dist = (root.Position - npcRoot.Position).Magnitude
                if dist <= getgenv().BondFullConfig.KillRange then
                    local hum = obj:FindFirstChild("Humanoid")
                    if hum and hum.Health > 0 then
                        -- Cek apakah nama NPC termasuk target
                        local nameLower = obj.Name:lower()
                        local isTarget = false
                        for _, target in ipairs(getgenv().BondFullConfig.TargetNames) do
                            if nameLower:find(target) then
                                isTarget = true
                                break
                            end
                        end
                        -- Bunuh semua NPC dalam range (termasuk target)
                        pcall(function()
                            hum.Health = 0
                        end)
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        pcall(killNearbyEntities)
        task.wait(getgenv().BondFullConfig.KillInterval)
    end
end)

-- ===================== ECS BOND COLLECTOR =====================
local function collectBondsECS()
    if not ECS.world then return 0 end
    local collected = 0
    local startTime = os.clock()

    while os.clock() - startTime < 5 do
        for id = 1, 50000 do
            local ok, hasStorable = pcall(function()
                return ECS.world:has(id, ECS.comps.Storable)
            end)
            if ok and hasStorable then
                local ok2, objId = pcall(function()
                    return ECS.world:get(id, ECS.comps.ObjectId)
                end)
                if ok2 and objId == "bond" then
                    local sr = ECS.replicator:get_server_entity(id)
                    if sr then
                        pcall(function()
                            ECS.Remotes.Store:FireServer(sr)
                            ECS.Remotes.Store:FireServer()
                            ECS.Event:FireServer(sr)
                        end)
                        collected = collected + 1
                    end
                end
            end
        end
        task.wait(0.2)
    end
    return collected
end

-- Fallback: ProximityPrompt & ActivateRemote
local function collectBondsFallback()
    local collected = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name:lower() == "bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt then
                pcall(function() fireproximityprompt(prompt) end)
                collected = collected + 1
            end
            if ActivateRemote then
                pcall(function() ActivateRemote:FireServer(obj) end)
            end
        end
    end
    return collected
end

-- ===================== UI =====================
local oldUI = CoreGui:FindFirstChild("BondFullUI")
if oldUI then oldUI:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BondFullUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 340, 0, 190)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -95)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(80, 80, 120)
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 36)
titleLabel.Position = UDim2.new(0, 0, 0, 4)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "AUTO FARM BOND - FULL CYCLE"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 15
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 50)
statusLabel.Position = UDim2.new(0, 10, 0, 45)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Siap. Klik tombol untuk mulai."
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextSize = 12
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextWrapped = true
statusLabel.Parent = mainFrame

local startButton = Instance.new("TextButton")
startButton.Size = UDim2.new(0, 300, 0, 42)
startButton.Position = UDim2.new(0.5, -150, 0, 105)
startButton.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
startButton.Text = "▶  MULAI FARM BOND"
startButton.TextColor3 = Color3.fromRGB(255, 255, 255)
startButton.TextSize = 16
startButton.Font = Enum.Font.GothamBold
startButton.Parent = mainFrame
Instance.new("UICorner", startButton).CornerRadius = UDim.new(0, 6)

-- ===================== MAIN CYCLE =====================
local isRunning = false
local totalCollected = 0

local function showPostOptions()
    for _, child in ipairs(mainFrame:GetChildren()) do
        if child:IsA("TextButton") and child ~= startButton then
            child:Destroy()
        end
    end
    startButton.Visible = false

    local respawnBtn = Instance.new("TextButton")
    respawnBtn.Size = UDim2.new(0, 145, 0, 40)
    respawnBtn.Position = UDim2.new(0, 10, 0, 105)
    respawnBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    respawnBtn.Text = "🔄 Respawn & Cek"
    respawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    respawnBtn.TextSize = 13
    respawnBtn.Font = Enum.Font.GothamBold
    respawnBtn.Parent = mainFrame
    Instance.new("UICorner", respawnBtn).CornerRadius = UDim.new(0, 6)

    local hopBtn = Instance.new("TextButton")
    hopBtn.Size = UDim2.new(0, 145, 0, 40)
    hopBtn.Position = UDim2.new(0, 165, 0, 105)
    hopBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    hopBtn.Text = "🌐 Server Hop"
    hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    hopBtn.TextSize = 13
    hopBtn.Font = Enum.Font.GothamBold
    hopBtn.Parent = mainFrame
    Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 6)

    respawnBtn.MouseButton1Click:Connect(function()
        respawnBtn:Destroy()
        hopBtn:Destroy()
        statusLabel.Text = "🔄 Respawn karakter..."
        pcall(function() LocalPlayer:LoadCharacter() end)
        task.wait(3)
        startButton.Visible = true
        startButton.Text = "▶  MULAI FARM BOND"
    end)

    hopBtn.MouseButton1Click:Connect(function()
        respawnBtn:Destroy()
        hopBtn:Destroy()
        statusLabel.Text = "🌐 Mencari server baru..."
        pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            local response = HttpService:JSONDecode(game:HttpGet(url))
            for _, server in ipairs(response.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                    return
                end
            end
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
end

startButton.MouseButton1Click:Connect(function()
    if isRunning then return end
    isRunning = true
    startButton.Visible = false
    totalCollected = 0

    task.spawn(function()
        while isRunning do
            -- Fase 1: Kill semua entitas target (Captain, Banker, Werewolf, dll)
            statusLabel.Text = "🔪 Membunuh entitas target..."
            killNearbyEntities()
            task.wait(1.5)

            -- Fase 2: Ambil Bond via ECS
            statusLabel.Text = "💎 Mengambil Bond via ECS..."
            local gotECS = collectBondsECS()
            totalCollected = totalCollected + gotECS

            -- Fase 3: Fallback ProximityPrompt / Remote
            statusLabel.Text = "🔍 Fallback scan Bond..."
            local gotFallback = collectBondsFallback()
            totalCollected = totalCollected + gotFallback

            statusLabel.Text = "✅ Siklus selesai! Total Bond: " .. totalCollected
            task.wait(getgenv().BondFullConfig.RestartDelay)

            if not getgenv().BondFullConfig.AutoRestart then
                break
            end
        end

        isRunning = false
        statusLabel.Text = "Selesai. Total Bond: " .. totalCollected
        showPostOptions()
    end)
end)

print("[BondFull] Script aktif! Kill Aura + ECS Bond Collector berjalan.")
print("[BondFull] Target NPC:", table.concat(getgenv().BondFullConfig.TargetNames, ", "))
