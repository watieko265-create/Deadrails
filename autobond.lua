--[[
    DEAD RAILS - AUTO FARM BOND (VISUAL HUNTER + AUTO EQUIP + INSTANT EXTRACT)
    Fitur:
    - Global Z-Sweep (streaming seluruh map 0 -> 80km)
    - Fly & Visual Teleport ke Target
    - Auto Equip Pisau Vampir (prioritas) / senjata lain
    - Auto Attack + Physical Loot (ProximityPrompt)
    - Penghitung Bond Valid (verifikasi objek hilang)
    - Vampire Sun Shield + Auto Snake Oil
    - Instant Extract (Teleport Train + Character ke Finish)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek apakah masih di lobi
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoBondFinal] Masih di lobi! Tekan MAIN dulu sebelum execute.")
    return
end

-- ===================== KONFIGURASI =====================
local Config = {
    -- Sweep Global
    ZStart = 30000,
    ZEnd = -80000,
    SweepStep = 1800,
    SweepWait = 0.65,

    -- Fly / Visual
    FlyDuration = 0.25,        -- Lama terbang ke target (detik)
    OffsetDistance = 4.5,      -- Jarak berhenti dari target
    OffsetHeight = 3,

    -- Combat
    MaxAttackTries = 18,
    AttackInterval = 0.16,
    FallbackDamage = 90,

    -- Target Entity
    TargetKeywords = {
        "captain", "prescott", "banker", "werewolf",
        "outlaw", "sheriff", "general", "boss"
    },

    -- Senjata Prioritas
    WeaponPriority = {
        "pisau vampir", "vampire knife", "vampire",
        "katana", "machete", "tomahawk", "sekop", "shovel", "knife"
    },

    -- Vampir Safety
    DayStart = 6,
    DayEnd = 18,
    ShieldHealthPercent = 0.82,
    CriticalHealthPercent = 0.65,

    -- Extract
    ExtractZ = -80000,
}

-- ===================== STATE =====================
local isRunning = false
local isSweeping = false
local isFlying = false
local validBonds = 0
local processed = setmetatable({}, {__mode = "k"})
local statusLog = {"Siap digunakan."}

-- ===================== UTILITY =====================
local function log(msg)
    print("[AutoBond]", msg)
    table.insert(statusLog, 1, msg)
    if #statusLog > 4 then table.remove(statusLog) end
end

local function getHRP()
    local char = LocalPlayer.Character
    if char then
        return char:FindFirstChild("HumanoidRootPart"), char
    end
    return nil, nil
end

local function setNoclip(state)
    local _, char = getHRP()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = not state
        end
    end
end

-- ===================== FLY / VISUAL TP =====================
local function flyToPosition(targetPos, duration)
    local hrp, char = getHRP()
    if not hrp or not char then return false end

    setNoclip(true)
    isFlying = true

    local startCF = hrp.CFrame
    local lookCF = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local endCF = CFrame.new(targetPos) * (lookCF - lookCF.Position)

    local info = TweenInfo.new(duration or Config.FlyDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(hrp, info, {CFrame = endCF})
    tween:Play()
    tween.Completed:Wait()

    isFlying = false
    return true
end

-- ===================== AUTO EQUIP SENJATA =====================
local function equipBestWeapon()
    local _, char = getHRP()
    if not char then return nil end

    -- 1. Cek yang sedang dipegang dulu
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        local nm = equipped.Name:lower()
        if nm:find("pisau vampir") or nm:find("vampire") then
            return equipped
        end
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end

    -- Kumpulkan semua tool dari Character & Backpack
    local allTools = {}
    for _, container in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    table.insert(allTools, item)
                end
            end
        end
    end

    -- 2. Cari sesuai prioritas (Pisau Vampir paling atas)
    for _, keyword in ipairs(Config.WeaponPriority) do
        for _, tool in ipairs(allTools) do
            if tool.Name:lower():find(keyword) then
                if tool.Parent ~= char then
                    pcall(function() hum:EquipTool(tool) end)
                    task.wait(0.12)
                end
                if tool.Parent == char then
                    return tool
                end
            end
        end
    end

    -- 3. Fallback: equip tool apa saja
    if #allTools > 0 then
        local t = allTools[1]
        if t.Parent ~= char then
            pcall(function() hum:EquipTool(t) end)
            task.wait(0.12)
        end
        return t
    end

    return nil
end

-- ===================== AUTO SNAKE OIL / HEAL =====================
local function tryUseHealItem()
    local _, char = getHRP()
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end

    local healKeywords = {"snake oil", "snake", "blood", "medkit", "bandage", "potion"}
    for _, container in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = item.Name:lower()
                    for _, kw in ipairs(healKeywords) do
                        if nm:find(kw) then
                            if item.Parent ~= char then
                                pcall(function() hum:EquipTool(item) end)
                                task.wait(0.12)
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

-- ===================== SUN SHIELD VAMPIR =====================
local function sunShieldLoop()
    task.spawn(function()
        while true do
            if isRunning then
                local hrp, char = getHRP()
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local clock = Lighting.ClockTime
                        local isDay = (clock >= Config.DayStart and clock <= Config.DayEnd)
                        local hpRatio = hum.Health / math.max(1, hum.MaxHealth)

                        if isDay and hpRatio < Config.ShieldHealthPercent then
                            -- Pakai Snake Oil dulu jika ada
                            if tryUseHealItem() then
                                log("🧪 Pakai Snake Oil!")
                            end

                            -- Jika masih kritis, cari kereta / rumah teduh
                            if hpRatio < Config.CriticalHealthPercent then
                                local cover = workspace:FindFirstChild("Train")
                                    or workspace:FindFirstChild("Locomotive")
                                if cover then
                                    local cframe = cover:GetPivot()
                                    pcall(function() char:PivotTo(cframe) end)
                                    log("🏠 Berteduh di kereta (Vampir Safety)")
                                else
                                    for _, obj in ipairs(workspace:GetDescendants()) do
                                        if obj:IsA("Model") and (obj.Name:lower():find("house") or obj.Name:lower():find("building")) then
                                            pcall(function() char:PivotTo(obj:GetPivot()) end)
                                            log("🏠 Berteduh di bangunan")
                                            break
                                        end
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
end

-- ===================== LOOT FISIK (PROMPT) =====================
local function lootNearbyPhysicalItems(radius)
    local hrp, char = getHRP()
    if not hrp or not char then return end

    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if processed[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local nm = obj.Name:lower()
            local isBond = (nm == "bond" or nm:find("bond"))
            local isKeyOrCode = nm:find("code") or nm:find("key") or nm:find("combo") or nm:find("vault") or nm:find("chest")

            if isBond or isKeyOrCode then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                local objPos = (obj:IsA("Model") and obj:GetPivot().Position or obj.Position)

                if (objPos - hrp.Position).Magnitude <= (radius or 120) then
                    processed[obj] = true
                    log(isBond and "💎 Mendekati Bond..." or "🔑 Mendekati kode/kunci...")

                    -- Terbang visual ke objek
                    flyToPosition(objPos + Vector3.new(0, 3, 0), 0.2)
                    task.wait(0.12)

                    if prompt then
                        pcall(function() fireproximityprompt(prompt) end)
                        task.wait(0.2)
                    end

                    -- Verifikasi apakah objek hilang / terambil (server sinkron)
                    if isBond then
                        task.wait(0.25)
                        if not obj:IsDescendantOf(workspace) or obj.Parent == nil then
                            validBonds = validBonds + 1
                            log("✅ BOND VALID MASUK! (" .. validBonds .. ")")
                        else
                            log("⚠️ Bond terkunci / belum diambil server")
                        end
                    end
                end
            end
        end
    end
end

-- ===================== HUNT TARGET (BUNUH & LOOT) =====================
local function huntTargetEntity(model)
    local hrp, char = getHRP()
    if not hrp or not char then return end
    local targetHRP = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not targetHRP or not hum or hum.Health <= 0 then return end

    processed[model] = true
    log("🎯 Target: " .. model.Name)

    -- Terbang mendekati target (di depan & sedikit tinggi)
    local dir = (hrp.Position - targetHRP.Position)
    if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 5) end
    dir = dir.Unit

    local stopPos = targetHRP.Position + dir * Config.OffsetDistance + Vector3.new(0, Config.OffsetHeight, 0)
    flyToPosition(stopPos, Config.FlyDuration)
    task.wait(0.1)

    -- Equip senjata (Pisau Vampir diprioritaskan)
    local tool = equipBestWeapon()
    if tool then
        log("🗡️ Pakai senjata: " .. tool.Name)
    else
        log("👊 Tidak ada senjata, pakai damage fallback")
    end

    -- Serang berulang sambil menghadap target
    for i = 1, Config.MaxAttackTries do
        if not model.Parent or hum.Health <= 0 then break end
        local tHRP = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        if not tHRP then break end

        local myHRP = getHRP()
        if not myHRP then break end

        -- Menghadap target
        local lookCF = CFrame.lookAt(myHRP.Position, Vector3.new(tHRP.Position.X, myHRP.Position.Y, tHRP.Position.Z))
        myHRP.CFrame = lookCF

        -- Aktifkan senjata fisik (Pisau Vampir / lainnya)
        if tool and tool.Parent == LocalPlayer.Character then
            pcall(function() tool:Activate() end)
        else
            tool = equipBestWeapon()
            if tool then pcall(function() tool:Activate() end) end
        end

        -- Damage bantuan agar tidak terlalu lama
        pcall(function() hum:TakeDamage(Config.FallbackDamage) end)

        task.wait(Config.AttackInterval)
    end

    log("💀 Target selesai: " .. model.Name)
    task.wait(0.25)

    -- Ambil kode/kunci/Bond di sekitar target
    lootNearbyPhysicalItems(150)
end

-- ===================== GLOBAL SWEEP + HUNTER LOOP =====================
local function globalSweepAndHunt()
    if isSweeping then return end
    isSweeping = true
    setNoclip(true)

    local hrp, char = getHRP()
    if not hrp or not char then
        isSweeping = false
        return
    end

    for z = Config.ZStart, Config.ZEnd, -Config.SweepStep do
        if not isRunning then break end

        -- 1. Paksa streaming map dengan terbang cepat ke titik Z
        local sweepCF = CFrame.new(0, 45, z)
        pcall(function() char:PivotTo(sweepCF) end)
        task.wait(Config.SweepWait)

        -- 2. Scan target NPC (Captain, Banker, Werewolf, Outlaw)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if not isRunning then break end
            if obj:IsA("Model") and obj ~= char and obj:FindFirstChildOfClass("Humanoid") then
                if not processed[obj] then
                    local nm = obj.Name:lower()
                    for _, kw in ipairs(Config.TargetKeywords) do
                        if nm:find(kw) then
                            huntTargetEntity(obj)
                            break
                        end
                    end
                end
            end
        end

        -- 3. Scan & ambil Bond / kode / kunci fisik di sekitar titik Z
        lootNearbyPhysicalItems(180)

        -- Update status UI
        local pct = math.clamp(math.floor(((Config.ZStart - z) / (Config.ZStart - Config.ZEnd)) * 100), 0, 100)
        log("🔍 Sweep " .. pct .. "% | Z=" .. z .. " | Bond Valid: " .. validBonds)
    end

    setNoclip(false)
    isSweeping = false
end

-- ===================== INSTANT EXTRACTION =====================
local function instantExtract()
    isRunning = false
    isSweeping = false
    setNoclip(false)

    log("⚡ Memulai Instant Extraction...")

    local hrp, char = getHRP()
    if char then
        -- Cari zona finish / Mexico / Border jika ada di workspace
        local finishCF = CFrame.new(0, 20, Config.ExtractZ)
        for _, obj in ipairs(workspace:GetDescendants()) do
            local n = obj.Name:lower()
            if obj:IsA("BasePart") and (n:find("finish") or n:find("mexico") or n:find("endzone") or n:find("extraction")) then
                finishCF = obj.CFrame + Vector3.new(0, 5, 0)
                break
            end
        end

        -- Pindahkan kereta ke titik akhir agar run selesai
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") then
                local n = obj.Name:lower()
                if n == "train" or n:find("locomotive") or n:find("kereta") then
                    pcall(function()
                        local old = obj:GetPivot()
                        obj:PivotTo(finishCF)
                    end)
                    break
                end
            end
        end

        -- Pindahkan karakter ke garis finish
        pcall(function() char:PivotTo(finishCF) end)
        task.wait(0.5)

        -- Coba trigger prompt finish jika ada
        for _, obj in ipairs(workspace:GetDescendants()) do
            local n = obj.Name:lower()
            if obj:IsA("BasePart") and (n:find("finish") or n:find("mexico") or n:find("endzone")) then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then pcall(function() fireproximityprompt(prompt) end) end
            end
        end

        log("🏁 Diekstrak! Tunggu layar hasil/lobi agar Bond tersimpan.")
    end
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
local oldUI = CoreGui:FindFirstChild("AutoBondFinalVisualUI")
if oldUI then oldUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoBondFinalVisualUI"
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

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 34)
title.Position = UDim2.new(0, 0, 0, 4)
title.BackgroundTransparency = 1
title.Text = "AUTO FARM BOND - VISUAL FINAL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.Parent = frame

local bondCounter = Instance.new("TextLabel")
bondCounter.Size = UDim2.new(1, -20, 0, 24)
bondCounter.Position = UDim2.new(0, 10, 0, 36)
bondCounter.BackgroundTransparency = 1
bondCounter.Text = "Bond Valid Masuk: 0"
bondCounter.TextColor3 = Color3.fromRGB(255, 215, 0)
bondCounter.TextSize = 13
bondCounter.Font = Enum.Font.GothamBold
bondCounter.Parent = frame

local statusBox = Instance.new("TextLabel")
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

local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0, 330, 0, 38)
startBtn.Position = UDim2.new(0.5, -165, 0, 136)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
startBtn.Text = "▶  MULAI HUNT & SWEEP"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 14
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = frame
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0, 158, 0, 36)
stopBtn.Position = UDim2.new(0, 15, 0, 182)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
stopBtn.Text = "⏹ STOP"
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.TextSize = 13
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = frame
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)

local extractBtn = Instance.new("TextButton")
extractBtn.Size = UDim2.new(0, 158, 0, 36)
extractBtn.Position = UDim2.new(0, 185, 0, 182)
extractBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
extractBtn.Text = "⚡ EXTRACT NOW"
extractBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
extractBtn.TextSize = 13
extractBtn.Font = Enum.Font.GothamBold
extractBtn.Parent = frame
Instance.new("UICorner", extractBtn).CornerRadius = UDim.new(0, 6)

local hopBtn = Instance.new("TextButton")
hopBtn.Size = UDim2.new(0, 330, 0, 26)
hopBtn.Position = UDim2.new(0.5, -165, 0, 222)
hopBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 100)
hopBtn.Text = "🌐 SERVER HOP"
hopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hopBtn.TextSize = 11
hopBtn.Font = Enum.Font.GothamBold
hopBtn.Parent = frame
Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 5)

-- Update UI loop
task.spawn(function()
    while true do
        bondCounter.Text = "Bond Valid Masuk: " .. validBonds
        statusBox.Text = table.concat(statusLog, "\n")
        task.wait(0.2)
    end
end)

-- ===================== BUTTON HANDLERS =====================
startBtn.MouseButton1Click:Connect(function()
    if isRunning then return end
    isRunning = true
    validBonds = 0
    processed = setmetatable({}, {__mode = "k"})
    startBtn.Visible = false
    log("🚀 Memulai Global Sweep & Visual Hunt...")

    task.spawn(function()
        while isRunning do
            globalSweepAndHunt()
            if not isRunning then break end
            log("🔄 Sweep selesai, mengulang dari awal...")
            task.wait(2)
            processed = setmetatable({}, {__mode = "k"})
        end
        startBtn.Visible = true
        startBtn.Text = "▶  MULAI HUNT & SWEEP"
        log("⏹ Farming dihentikan. Bond Valid: " .. validBonds)
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    isRunning = false
    isSweeping = false
    isFlying = false
    setNoclip(false)
    startBtn.Visible = true
    log("⏹ STOP ditekan.")
end)

extractBtn.MouseButton1Click:Connect(function()
    instantExtract()
    extractBtn.Text = "⏳ EXTRACTED"
    task.wait(2)
    extractBtn.Text = "⚡ EXTRACT NOW"
end)

hopBtn.MouseButton1Click:Connect(function()
    serverHop()
end)

-- Jalankan Sun Shield di background
sunShieldLoop()

log("Script siap! Pastikan sudah tekan MAIN di dalam game.")
