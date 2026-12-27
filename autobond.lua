--[[
    AUTO FARM BOND - UPGRADE VERSION (ULTRA STABLE & FAST)
    Nama Script: AutoFarmBond_Upgrade
    Compatible: Delta Executor (Android/iOS/PC)
    Fitur:
    - UI interaktif dengan tombol mulai
    - Scan seluruh Bond di workspace & RuntimeItems
    - Teleport cepat dengan PivotTo
    - Multi-metode pickup (ProximityPrompt + Remote)
    - Opsi pasca-farming: Respawn & Server Hop
]]

-- ===================== KONFIGURASI =====================
getgenv().AutoFarmBond_Config = {
    TeleportDelay = 0.1,      -- Jeda antar teleport (detik)
    CollectDelay = 0.15,      -- Jeda setelah teleport sebelum pickup
    MaxRetries = 3,           -- Maksimal percobaan ulang per Bond
    ScanDelay = 0.2,          -- Jeda antar scan loop
}

-- ===================== SERVICE & VARIABEL =====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek apakah masih di lobi
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoFarmBond] Masih di lobi, tekan MAIN dulu!")
    return
end

-- State
local isFarming = false
local bondsCollected = 0
local bondsFound = 0
local triedBonds = {}
local failedBonds = {}

-- Referensi remote (multi-metode)
local activateRemote1, activateRemote2, activateRemote3
pcall(function()
    activateRemote1 = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("Network", 5)
        :WaitForChild("RemotePromise", 5)
        :WaitForChild("Remotes", 5)
        :WaitForChild("C_ActivateObject", 5)
end)
pcall(function()
    activateRemote2 = ReplicatedStorage:WaitForChild("Packages", 5)
        :WaitForChild("ActivateObjectClient", 5)
end)
pcall(function()
    activateRemote3 = ReplicatedStorage:WaitForChild("Shared", 5)
        :WaitForChild("Universe", 5)
        :WaitForChild("Network", 5)
        :WaitForChild("RemoteEvent", 5)
        :WaitForChild("Actionable", 5)
end)

-- ===================== UI =====================
-- Hapus UI lama jika ada
local oldUI = CoreGui:FindFirstChild("AutoFarmBondUI")
if oldUI then oldUI:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmBondUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 340, 0, 200)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(80, 80, 120)
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "AUTO FARM BOND - DEAD RAILS"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 70)
statusLabel.Position = UDim2.new(0, 10, 0, 50)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Klik tombol di bawah untuk mulai farming Bond"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextWrapped = true
statusLabel.Parent = mainFrame

-- Container tombol utama
local buttonContainer = Instance.new("Frame")
buttonContainer.Size = UDim2.new(1, -20, 0, 60)
buttonContainer.Position = UDim2.new(0, 10, 0, 130)
buttonContainer.BackgroundTransparency = 1
buttonContainer.Parent = mainFrame

local startButton = Instance.new("TextButton")
startButton.Size = UDim2.new(0, 300, 0, 40)
startButton.Position = UDim2.new(0.5, -150, 0, 0)
startButton.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
startButton.Text = "▶  MULAI FARM BOND"
startButton.TextColor3 = Color3.fromRGB(255, 255, 255)
startButton.TextSize = 16
startButton.Font = Enum.Font.GothamBold
startButton.Parent = buttonContainer
Instance.new("UICorner", startButton).CornerRadius = UDim.new(0, 6)

-- ===================== FUNGSI UTAMA =====================

local function teleportTo(targetCFrame)
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        return false
    end
    local success = pcall(function()
        character:PivotTo(targetCFrame)
    end)
    return success
end

local function tryCollectBond(bond)
    local prompt = bond:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        pcall(function() fireproximityprompt(prompt) end)
    end
    if activateRemote1 then
        pcall(function() activateRemote1:FireServer(bond) end)
    end
    if activateRemote2 then
        pcall(function() activateRemote2:FireServer(bond) end)
    end
    if activateRemote3 then
        pcall(function() activateRemote3:FireServer(bond) end)
    end
end

-- Forward declaration untuk opsi pasca-farming
local showPostFarmOptions

local function farmBonds()
    if isFarming then return end
    isFarming = true
    bondsCollected = 0
    bondsFound = 0
    triedBonds = {}
    failedBonds = {}

    statusLabel.Text = "🔍 Memindai Bond di seluruh map..."
    startButton.Visible = false

    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        statusLabel.Text = "❌ Karakter tidak ditemukan!"
        isFarming = false
        startButton.Visible = true
        return
    end

    -- Scan semua Bond
    local bonds = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "Bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
            table.insert(bonds, obj)
        end
    end

    -- Juga cek RuntimeItems (jika ada)
    local runtimeItems = workspace:FindFirstChild("RuntimeItems")
    if runtimeItems then
        for _, obj in ipairs(runtimeItems:GetDescendants()) do
            if obj.Name:lower() == "bond" and (obj:IsA("Model") or obj:IsA("BasePart")) then
                local isDuplicate = false
                for _, existing in ipairs(bonds) do
                    if existing == obj then isDuplicate = true; break end
                end
                if not isDuplicate then
                    table.insert(bonds, obj)
                end
            end
        end
    end

    bondsFound = #bonds
    if bondsFound == 0 then
        statusLabel.Text = "⚠️ Tidak ada Bond ditemukan di server ini."
        isFarming = false
        showPostFarmOptions()
        return
    end

    statusLabel.Text = "📦 Ditemukan " .. bondsFound .. " Bond. Memulai pengambilan..."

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
            statusLabel.Text = "⚡ Mengambil Bond " .. i .. "/" .. bondsFound .. " (Didapat: " .. bondsCollected .. ")"

            teleportTo(targetCFrame + Vector3.new(0, 4, 0))
            task.wait(getgenv().AutoFarmBond_Config.CollectDelay)

            tryCollectBond(bond)
            task.wait(getgenv().AutoFarmBond_Config.CollectDelay)

            -- Pastikan Bond benar-benar terambil
            if not bond:IsDescendantOf(workspace) then
                bondsCollected = bondsCollected + 1
            else
                for retry = 1, getgenv().AutoFarmBond_Config.MaxRetries do
                    if not bond:IsDescendantOf(workspace) then
                        bondsCollected = bondsCollected + 1
                        break
                    end
                    teleportTo(targetCFrame + Vector3.new(0, 4, 0))
                    task.wait(getgenv().AutoFarmBond_Config.CollectDelay)
                    tryCollectBond(bond)
                    task.wait(getgenv().AutoFarmBond_Config.CollectDelay)
                end
            end
        end

        task.wait(getgenv().AutoFarmBond_Config.TeleportDelay)
    end

    isFarming = false
    statusLabel.Text = "✅ Selesai! Ditemukan: " .. bondsFound .. " | Berhasil diambil: " .. bondsCollected
    showPostFarmOptions()
end

-- ===================== OPSI PASCA-FARMING =====================

showPostFarmOptions = function()
    -- Bersihkan tombol lama
    for _, child in ipairs(buttonContainer:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local respawnBtn = Instance.new("TextButton")
    respawnBtn.Size = UDim2.new(0, 145, 0, 40)
    respawnBtn.Position = UDim2.new(0, 0, 0, 0)
    respawnBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    respawnBtn.Text = "🔄 Respawn & Cek"
    respawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    respawnBtn.TextSize = 13
    respawnBtn.Font = Enum.Font.GothamBold
    respawnBtn.Parent = buttonContainer
    Instance.new("UICorner", respawnBtn).CornerRadius = UDim.new(0, 6)

    local hopBtn = Instance.new("TextButton")
    hopBtn.Size = UDim2.new(0, 145, 0, 40)
    hopBtn.Position = UDim2.new(0, 155, 0, 0)
    hopBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    hopBtn.Text = "🌐 Server Hop"
    hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    hopBtn.TextSize = 13
    hopBtn.Font = Enum.Font.GothamBold
    hopBtn.Parent = buttonContainer
    Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 6)

    -- Opsi 1: Respawn & Cek ulang
    respawnBtn.MouseButton1Click:Connect(function()
        respawnBtn:Destroy()
        hopBtn:Destroy()
        statusLabel.Text = "🔄 Respawn karakter..."
        pcall(function()
            LocalPlayer:LoadCharacter()
        end)
        task.wait(3)
        statusLabel.Text = "🔍 Scan ulang setelah respawn..."
        task.wait(1)
        farmBonds()
    end)

    -- Opsi 2: Server Hop (cari server lain)
    hopBtn.MouseButton1Click:Connect(function()
        respawnBtn:Destroy()
        hopBtn:Destroy()
        statusLabel.Text = "🌐 Mencari server baru..."
        local success = pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            local response = HttpService:JSONDecode(game:HttpGet(url))
            for _, server in ipairs(response.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                    return
                end
            end
            -- Fallback jika tidak ada server tersedia
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
        if not success then
            statusLabel.Text = "❌ Gagal server hop. Coba lagi."
        end
    end)
end

-- ===================== TOMBOL MULAI =====================
startButton.MouseButton1Click:Connect(function()
    if isFarming then return end
    farmBonds()
end)

print("[AutoFarmBond] UI siap! Klik 'MULAI FARM BOND' untuk memulai.")
