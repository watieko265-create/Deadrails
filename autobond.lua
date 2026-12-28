--[[
    AUTO FARM BOND - MULTI-BYPASS VERSION
    Jalur 1: ECS Store Remote (paling dalam, berdasarkan BERPA HUB)
    Jalur 2: C_ActivateObject Remote (berdasarkan jolgue02928/Bounds)
    Jalur 3: ProximityPrompt (fallback)
    Anti-Detect: Y-axis lock + tween alternatif + retry loop
]]

-- ===================== KONFIGURASI =====================
getgenv().BondBypassConfig = {
    TweenDuration = 0.25,      -- Durasi tween antar Bond (detik)
    CollectTimeout = 1.5,      -- Batas waktu retry per Bond (detik)
    RetryInterval = 0.12,      -- Jeda antar retry remote (detik)
    EnableNoclip = true,       -- Tembus dinding
    EnableYLock = true,        -- Kunci Y agar tidak jatuh
    UseTween = true,           -- true = tween halus, false = PivotTo instan
}

-- ===================== SERVICE =====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek lobby
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoFarmBond] Masih di lobi, tekan MAIN dulu!")
    return
end

-- ===================== REMOTE SETUP (MULTI-JALUR) =====================

-- Jalur 1: ECS Store Remote (BERPA HUB method)
local ECS_Store, ECS_Event
pcall(function()
    local world = require(ReplicatedStorage.Shared.Universe.ECS.world)
    local comps = require(ReplicatedStorage.Shared.Universe.ECS.components)
    local replicator = require(ReplicatedStorage.Client.Universe.Replication.clientReplicator)
    local Remotes = require(ReplicatedStorage.Shared.Universe.Remotes)
    local Event = ReplicatedStorage.Shared.Universe.Network.RemoteEvent.Actionable

    ECS_Store = {
        world = world,
        comps = comps,
        replicator = replicator,
        Remotes = Remotes,
    }
    ECS_Event = Event
end)

-- Jalur 2: C_ActivateObject Remote
local ActivateRemote
pcall(function()
    ActivateRemote = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("Network", 5)
        :WaitForChild("RemotePromise", 5)
        :WaitForChild("Remotes", 5)
        :WaitForChild("C_ActivateObject", 5)
end)

-- Fallback: C_ActivateObject versi langsung (jika RemotePromise berbeda)
local ActivateRemoteFallback
pcall(function()
    ActivateRemoteFallback = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("C_ActivateObject", 5)
end)

-- ===================== UI =====================
local oldUI = CoreGui:FindFirstChild("AutoFarmBondUI")
if oldUI then oldUI:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmBondUI"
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
titleLabel.Text = "AUTO FARM BOND - MULTI BYPASS"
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

-- ===================== STATE =====================
local isFarming = false
local bondsCollected = 0
local bondsFound = 0
local lockedY = 0
local triedBonds = {}

-- ===================== NOCLIP + Y-LOCK =====================
local function setNoclip(state)
    if not getgenv().BondBypassConfig.EnableNoclip then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

-- Y-lock loop (mencegah karakter jatuh saat tween)
task.spawn(function()
    while true do
        if getgenv().BondBypassConfig.EnableYLock then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local root = char.HumanoidRootPart
                if lockedY == 0 then lockedY = root.Position.Y end
                root.Velocity = Vector3.new(root.Velocity.X, 0, root.Velocity.Z)
                root.CFrame = CFrame.new(root.Position.X, lockedY, root.Position.Z)
            end
        end
        task.wait(0.1)
    end
end)

-- ===================== TELEPORT =====================
local function teleportTo(targetCFrame)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
    local root = char.HumanoidRootPart

    if getgenv().BondBypassConfig.UseTween then
        local tweenInfo = TweenInfo.new(
            getgenv().BondBypassConfig.TweenDuration,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.Out
        )
        local tween = TweenService:Create(root, tweenInfo, {CFrame = targetCFrame})
        tween:Play()
        tween.Completed:Wait()
        return true
    else
        char:PivotTo(targetCFrame)
        return true
    end
end

-- ===================== SCAN BONDS =====================
local function findAllBonds()
    local bonds = {}
    local seen = {}

    -- Scan RuntimeItems (lokasi utama Bond)
    local runtimeItems = workspace:FindFirstChild("RuntimeItems")
    if runtimeItems then
        for _, obj in ipairs(runtimeItems:GetDescendants()) do
            if obj.Name:lower() == "bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
                if not seen[obj] then
                    table.insert(bonds, obj)
                    seen[obj] = true
                end
            end
        end
    end

    -- Scan workspace (Bond di luar RuntimeItems)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name:lower() == "bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
            if not seen[obj] then
                table.insert(bonds, obj)
                seen[obj] = true
            end
        end
    end

    return bonds
end

-- ===================== MULTI-BYPASS COLLECT =====================
local function tryCollectBond(bond)
    local startTime = os.clock()
    local timeout = getgenv().BondBypassConfig.CollectTimeout
    local interval = getgenv().BondBypassConfig.RetryInterval

    while bond:IsDescendantOf(workspace) and (os.clock() - startTime) < timeout do
        -- Jalur 1: ECS Store Remote
        if ECS_Store and ECS_Event then
            pcall(function()
                local world, comps, replicator, Remotes = ECS_Store.world, ECS_Store.comps, ECS_Store.replicator, ECS_Store.Remotes
                -- Cari entity ID yang Storable & ObjectId == "bond"
                for id = 1, 100000 do
                    if world:has(id, comps.Storable) and world:get(id, comps.ObjectId) == "bond" then
                        local sr = replicator:get_server_entity(id)
                        if sr and sr ~= id then
                            Remotes.Store:FireServer(sr)
                            Remotes.Store:FireServer()
                            ECS_Event:FireServer(sr)
                        end
                    end
                end
            end)
        end

        -- Jalur 2: C_ActivateObject Remote
        if ActivateRemote then
            pcall(function() ActivateRemote:FireServer(bond) end)
        end
        if ActivateRemoteFallback then
            pcall(function() ActivateRemoteFallback:FireServer(bond) end)
        end

        -- Jalur 3: ProximityPrompt (fallback terakhir)
        local prompt = bond:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            pcall(function() fireproximityprompt(prompt) end)
        end

        task.wait(interval)
    end

    return not bond:IsDescendantOf(workspace)
end

-- ===================== MAIN FARM LOOP =====================
local function farmBonds()
    if isFarming then return end
    isFarming = true
    bondsCollected = 0
    bondsFound = 0
    triedBonds = {}

    statusLabel.Text = "🔍 Memindai Bond..."
    startButton.Visible = false

    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        statusLabel.Text = "❌ Karakter tidak ditemukan!"
        isFarming = false
        startButton.Visible = true
        return
    end

    lockedY = char.HumanoidRootPart.Position.Y
    setNoclip(true)

    local bonds = findAllBonds()
    bondsFound = #bonds

    if bondsFound == 0 then
        statusLabel.Text = "⚠️ Tidak ada Bond di server ini."
        setNoclip(false)
        isFarming = false
        startButton.Visible = true
        return
    end

    statusLabel.Text = "📦 Ditemukan " .. bondsFound .. " Bond. Memulai..."

    for i, bond in ipairs(bonds) do
        if not isFarming then break end
        if triedBonds[bond] then continue end
        triedBonds[bond] = true

        local targetCFrame
        if bond:IsA("Model") then
            targetCFrame = bond:GetPivot()
        elseif bond:IsA("BasePart") then
            targetCFrame = bond.CFrame
        end

        if targetCFrame then
            statusLabel.Text = "⚡ " .. i .. "/" .. bondsFound .. " | Didapat: " .. bondsCollected

            teleportTo(targetCFrame + Vector3.new(0, 3, 0))
            task.wait(0.1)

            local success = tryCollectBond(bond)
            if success then
                bondsCollected = bondsCollected + 1
            end
        end

        task.wait(0.08)
    end

    setNoclip(false)
    isFarming = false
    statusLabel.Text = "✅ Selesai! Ditemukan: " .. bondsFound .. " | Berhasil: " .. bondsCollected
    startButton.Text = "🔄 Ulangi Farm"
    startButton.Visible = true
end

-- ===================== TOMBOL =====================
startButton.MouseButton1Click:Connect(function()
    if isFarming then return end
    farmBonds()
end)

print("[AutoFarmBond] Multi-Bypass siap. Jalur ECS:", ECS_Store ~= nil, "| ActivateRemote:", ActivateRemote ~= nil)
