--[[
    DEAD RAILS - AUTO FARM BOND & KEY (SMOOTH VISUAL FINAL)
    Fokus: Ambil Bond + Kode/Kunci, Gerakan Halus, Tidak Freeze, Combat Terlihat
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek Lobi
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoBond] Masih di lobi! Tekan MAIN dulu.")
    return
end

-- ===================== KONFIGURASI =====================
local Config = {
    SweepStartZ = 30000,
    SweepEndZ = -80000,
    SweepStep = 1500,
    SweepWait = 0.55,
    SweepY = 55,

    FlyDurationBase = 0.22, -- durasi terbang halus per jarak
    FlyMaxTime = 0.45,

    ScanRadius = 220,
    AttackSwings = 7,
    AttackInterval = 0.22,
    AssistDamage = 28, -- damage bantuan kecil supaya perang terlihat, bukan one-shot

    TargetKeywords = {
        "banker", "captain", "prescott", "werewolf",
        "outlaw", "sheriff", "general", "boss", "zombie"
    },

    LootKeywords = {
        "bond", "code", "combo", "key", "vault",
        "safe", "depot", "chest", "note", "password", "goldbar"
    },

    WeaponPriority = {
        "vampire knife", "pisau vampir", "vampire",
        "katana", "machete", "tomahawk", "sekop", "shovel", "knife"
    },

    HealKeywords = {"snake oil", "snake", "blood", "medkit", "bandage", "potion"},

    DayStart = 6,
    DayEnd = 18,
    ShieldHP = 0.85,
    CriticalHP = 0.6,

    ExtractZ = -79000,
}

-- ===================== REMOTES =====================
local PickupRemote = ReplicatedStorage:FindFirstChild("Pickup", true)
local ActivateRemote
pcall(function()
    ActivateRemote = ReplicatedStorage:WaitForChild("Shared", 4)
        :WaitForChild("Network", 4)
        :WaitForChild("RemotePromise", 4)
        :WaitForChild("Remotes", 4)
        :WaitForChild("C_ActivateObject", 4)
end)
local InteractRemote = ReplicatedStorage:FindFirstChild("Interact", true)
    or ReplicatedStorage:FindFirstChild("C_Interact", true)

-- ===================== STATE =====================
local running = false
local sweeping = false
local validBonds = 0
local validKeys = 0
local killedTargets = 0
local processed = setmetatable({}, {__mode = "k"})
local logs = {"Siap. Klik MULAI."}

local uiRefs = {}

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

local function stopMovement(char, hrp, hum)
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

-- ===================== GERAKAN HALUS =====================
local function smoothFlyTo(targetPos, durationOverride)
    local char, hrp, hum = getChar()
    if not char or not hrp then return false end

    stopMovement(char, hrp, hum)
    setNoclip(true)

    local startPos = hrp.Position
    local dist = (targetPos - startPos).Magnitude
    if dist < 1 then return true end

    local duration = durationOverride or math.clamp(dist / 4500, 0.12, Config.FlyMaxTime)
    local look = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local targetCF = CFrame.new(targetPos) * (look - look.Position)

    local startTime = os.clock()
    while os.clock() - startTime < duration do
        if not running and not sweeping then break end
        local c, r, h = getChar()
        if not c or not r then break end

        local alpha = math.clamp((os.clock() - startTime) / duration, 0, 1)
        -- easing out quad
        local eased = 1 - (1 - alpha) * (1 - alpha)
        r.CFrame = r.CFrame:Lerp(targetCF, math.clamp(eased * 0.45 + 0.12, 0, 1))
        task.wait(RunService.Heartbeat:Wait())
    end

    local c, r, h = getChar()
    if r then
        r.CFrame = targetCF
        stopMovement(c, r, h)
    end
    return true
end

-- ===================== EQUIP SENJATA =====================
local function equipWeapon()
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

    -- fallback tool apa saja
    for _, cont in ipairs(containers) do
        if cont then
            for _, item in ipairs(cont:GetChildren()) do
                if item:IsA("Tool") then
                    if item.Parent ~= char then
                        pcall(function() hum:EquipTool(item) end)
                        task.wait(0.1)
                    end
                    return item
                end
            end
        end
    end
    return nil
end

-- ===================== HEAL SNAKE OIL =====================
local function useHealItem()
    local char, _, hum = getChar()
    if not char or not hum then return false end
    for _, cont in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
        if cont then
            for _, item in ipairs(cont:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = item.Name:lower()
                    for _, kw in ipairs(Config.HealKeywords) do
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

-- ===================== ESP =====================
local function addHighlight(obj, color)
    if not uiRefs.espToggle or not uiRefs.espToggle.Value then return end
    if obj:FindFirstChild("AutoBondESP") then return end
    local part = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    if not part then return end
    local hl = Instance.new("Highlight")
    hl.Name = "AutoBondESP"
    hl.Adornee = obj
    hl.FillColor = color or Color3.fromRGB(255, 215, 0)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.6
    hl.Parent = obj
end

-- ===================== AMBIL BOND / KODE / KUNCI =====================
local function isLootObject(obj)
    local nm = obj.Name:lower()
    for _, kw in ipairs(Config.LootKeywords) do
        if nm:find(kw) then return true, kw end
    end
    -- cek prompt action text juga
    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        local act = (prompt.ActionText or ""):lower()
        local objText = (prompt.ObjectText or ""):lower()
        if act:find("pick") or act:find("ambil") or act:find("collect") or act:find("open") or act:find("buka")
           or objText:find("bond") or objText:find("key") or objText:find("code") then
            return true, "prompt"
        end
    end
    return false, nil
end

local function tryPickupObject(obj)
    local char, hrp = getChar()
    if not char or not hrp then return false end

    local pos
    if obj:IsA("Model") then
        local ok, pivot = pcall(function() return obj:GetPivot().Position end)
        pos = ok and pivot or (obj.PrimaryPart and obj.PrimaryPart.Position)
    elseif obj:IsA("BasePart") then
        pos = obj.Position
    end
    if not pos then return false end

    -- Hampiri objek secara halus (berhenti 2.5 stud di atasnya)
    smoothFlyTo(pos + Vector3.new(0, 2.5, 0), 0.22)
    task.wait(0.12)

    -- Jalur 1: ProximityPrompt
    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        pcall(function() fireproximityprompt(prompt, 1) end)
    end

    -- Jalur 2: Pickup Remote (kode lama kamu)
    if PickupRemote then
        pcall(function() PickupRemote:FireServer(obj) end)
        if obj.Parent then pcall(function() PickupRemote:FireServer(obj.Parent) end) end
    end

    -- Jalur 3: C_ActivateObject
    if ActivateRemote then
        pcall(function() ActivateRemote:FireServer(obj) end)
    end

    -- Jalur 4: Interact
    if InteractRemote then
        pcall(function() InteractRemote:FireServer(obj) end)
    end

    task.wait(0.18)

    -- Cek apakah objek hilang / prompt mati
    local gone = (obj.Parent == nil) or (not obj:IsDescendantOf(workspace))
    local promptGone = prompt and (prompt.Enabled == false or prompt.Parent == nil)
    return gone or promptGone
end

local function lootNearby()
    if uiRefs.lootToggle and not uiRefs.lootToggle.Value then return end
    local char, hrp = getChar()
    if not char or not hrp then return end

    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    local candidates = {}
    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            if processed[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local ok, kw = isLootObject(obj)
            if ok then
                local pos
                if obj:IsA("Model") then
                    local s, p = pcall(function() return obj:GetPivot().Position end)
                    pos = s and p or (obj.PrimaryPart and obj.PrimaryPart.Position)
                else
                    pos = obj.Position
                end
                if pos then
                    local dist = (pos - hrp.Position).Magnitude
                    if dist <= Config.ScanRadius then
                        table.insert(candidates, {obj = obj, pos = pos, dist = dist, kw = kw})
                        addHighlight(obj, kw == "bond" and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(0, 200, 255))
                    end
                end
            end
        end
    end

    table.sort(candidates, function(a, b) return a.dist < b.dist end)

    for _, data in ipairs(candidates) do
        if not running then break end
        local obj = data.obj
        if processed[obj] then continue end
        processed[obj] = true

        local isBond = data.kw == "bond" or obj.Name:lower():find("bond")
        log((isBond and "💎 " or "🔑 ") .. "Ambil: " .. obj.Name)

        local ok = tryPickupObject(obj)
        if ok then
            if isBond then
                validBonds = validBonds + 1
                log("✅ BOND MASUK! Total: " .. validBonds)
            else
                validKeys = validKeys + 1
                log("✅ Dapat Kode/Kunci: " .. obj.Name .. " (" .. validKeys .. ")")
            end
        else
            -- retry sekali lagi jika masih ada
            if obj.Parent and obj:IsDescendantOf(workspace) then
                task.wait(0.15)
                if tryPickupObject(obj) then
                    if isBond then
                        validBonds = validBonds + 1
                        log("✅ BOND MASUK (retry)! Total: " .. validBonds)
                    else
                        validKeys = validKeys + 1
                        log("✅ Dapat Kode/Kunci (retry): " .. obj.Name)
                    end
                else
                    log("⚠️ Gagal ambil: " .. obj.Name)
                end
            end
        end
        task.wait(0.1)
    end
end

-- ===================== SERANG TARGET =====================
local function isTargetModel(model)
    local nm = model.Name:lower()
    for _, kw in ipairs(Config.TargetKeywords) do
        if nm:find(kw) then return true end
    end
    return false
end

local function huntNearbyTargets()
    if uiRefs.huntToggle and not uiRefs.huntToggle.Value then return end
    local char, hrp = getChar()
    if not char or not hrp then return end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not running then break end
        if processed[obj] then continue end
        if not obj:IsA("Model") or obj == char then continue end
        if not isTargetModel(obj) then continue end

        local hum = obj:FindFirstChildOfClass("Humanoid")
        local th = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
        if not hum or not th or hum.Health <= 0 then continue end

        local dist = (th.Position - hrp.Position).Magnitude
        if dist > Config.ScanRadius then continue end

        processed[obj] = true
        addHighlight(obj, Color3.fromRGB(255, 60, 60))
        log("🎯 Lawan: " .. obj.Name)

        -- Posisi berdiri di depan target
        local dir = (hrp.Position - th.Position)
        if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 5) end
        dir = dir.Unit
        local standPos = th.Position + dir * 4.2 + Vector3.new(0, 2.2, 0)
        smoothFlyTo(standPos, 0.25)
        task.wait(0.1)

        local tool = equipWeapon()
        if tool then log("🗡️ Senjata: " .. tool.Name) end

        -- Ayun senjata berkala (biar animasi + suara perang kelihatan)
        for i = 1, Config.AttackSwings do
            if not running or not obj.Parent or hum.Health <= 0 then break end
            local c, r = getChar()
            local tPart = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            if not c or not r or not tPart then break end

            -- Menghadap target
            r.CFrame = CFrame.lookAt(
                r.Position,
                Vector3.new(tPart.Position.X, r.Position.Y, tPart.Position.Z)
            )

            if tool and tool.Parent == c then
                pcall(function() tool:Activate() end)
            else
                tool = equipWeapon()
                if tool then pcall(function() tool:Activate() end) end
            end

            -- Damage bantuan kecil supaya pertarungan tidak terlalu lama tapi tetap terlihat
            pcall(function() hum:TakeDamage(Config.AssistDamage) end)
            task.wait(Config.AttackInterval)
        end

        if hum.Health <= 0 or not obj.Parent then
            killedTargets = killedTargets + 1
            log("💀 Target selesai: " .. obj.Name .. " (" .. killedTargets .. ")")
        end

        task.wait(0.2)
        -- Langsung ambil drop kode/kunci/bond di sekitar target
        lootNearby()
    end
end

-- ===================== SUN SHIELD VAMPIR =====================
local function isUnderSun()
    local char, hrp = getChar()
    if not char or not hrp then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Exclude
    return workspace:Raycast(hrp.Position, Vector3.new(0, 40, 0), params) == nil
end

task.spawn(function()
    while true do
        if running and uiRefs.shieldToggle and uiRefs.shieldToggle.Value then
            local char, hrp, hum = getChar()
            if char and hum then
                local isDay = Lighting.ClockTime >= Config.DayStart and Lighting.ClockTime <= Config.DayEnd
                local ratio = hum.Health / math.max(1, hum.MaxHealth)
                if isDay and isUnderSun() and ratio < Config.ShieldHP then
                    if useHealItem() then log("🧪 Minum Snake Oil") end
                    if ratio < Config.CriticalHP then
                        local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
                        if train then
                            smoothFlyTo(train:GetPivot().Position + Vector3.new(0, 5, 0), 0.3)
                            log("🛡️ Berteduh di kereta")
                        else
                            for _, b in ipairs(workspace:GetDescendants()) do
                                if b:IsA("Model") and (b.Name:lower():find("house") or b.Name:lower():find("building")) then
                                    smoothFlyTo(b:GetPivot().Position, 0.3)
                                    log("🛡️ Berteduh di bangunan")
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

-- ===================== SWEEP GLOBAL =====================
local function startCycle()
    if sweeping then return end
    sweeping = true
    setNoclip(true)

    for z = Config.SweepStartZ, Config.SweepEndZ, -Config.SweepStep do
        if not running then break end
        local char, hrp = getChar()
        if not char or not hrp then break end

        -- Pindah titik streaming dengan halus (bukan anchor mendadak)
        smoothFlyTo(Vector3.new(0, Config.SweepY, z), 0.3)
        task.wait(Config.SweepWait)

        -- 1. Serang target (Banker/Captain/Werewolf/Outlaw)
        huntNearbyTargets()

        -- 2. Ambil Bond + Kode/Kunci
        lootNearby()

        local pct = math.clamp(math.floor(((Config.SweepStartZ - z) / (Config.SweepStartZ - Config.SweepEndZ)) * 100), 0, 100)
        log("🔍 " .. pct .. "% | Z=" .. z .. " | Bond:" .. validBonds .. " | Key:" .. validKeys)
    end

    setNoclip(false)
    sweeping = false
end

-- ===================== EXTRACT & HOP =====================
local function instantExtract()
    running = false
    sweeping = false
    setNoclip(true)
    log("⚡ Extract Now...")

    local char, hrp = getChar()
    if char and hrp then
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

        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") then
                local n = obj.Name:lower()
                if n:find("train") or n:find("locomotive") then
                    pcall(function() obj:PivotTo(finishCF) end)
                    break
                end
            end
        end

        smoothFlyTo(finishCF.Position, 0.4)
        task.wait(0.5)

        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if n:find("finish") or n:find("mexico") or n:find("endzone") then
                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                end
            end
        end
        log("🏁 Sampai finish. Tunggu layar selesai agar Bond tersimpan.")
    end
end

local function serverHop()
    running = false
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

-- ===================== UI MODERN =====================
local old = CoreGui:FindFirstChild("AutoBondModernUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoBondModernUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 310)
main.Position = UDim2.new(0.5, -180, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(80, 100, 180)
stroke.Thickness = 1.5

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundTransparency = 1
header.Parent = main

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "AUTO BOND - SMOOTH VISUAL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left

local minBtn = Instance.new("TextButton", header)
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -64, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
minBtn.Text = "–"
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -32, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Draggable
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local counter = Instance.new("TextLabel", main)
counter.Size = UDim2.new(1, -20, 0, 24)
counter.Position = UDim2.new(0, 10, 0, 40)
counter.BackgroundTransparency = 1
counter.Text = "Bond Valid: 0 | Key/Code: 0 | Target: 0"
counter.TextColor3 = Color3.fromRGB(255, 215, 0)
counter.TextSize = 12
counter.Font = Enum.Font.GothamBold

local logBox = Instance.new("TextLabel", main)
logBox.Size = UDim2.new(1, -20, 0, 70)
logBox.Position = UDim2.new(0, 10, 0, 66)
logBox.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
logBox.TextColor3 = Color3.fromRGB(210, 210, 210)
logBox.TextSize = 11
logBox.Font = Enum.Font.Gotham
logBox.TextWrapped = true
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.Text = "Siap. Klik MULAI."
logBox.Parent = main
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 6)

-- Toggles
local function makeToggle(parent, y, text, default, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0, 160, 0, 26)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
    btn.Text = (default and "ON  " or "OFF ") .. text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local state = {Value = default}
    btn.MouseButton1Click:Connect(function()
        state.Value = not state.Value
        btn.BackgroundColor3 = state.Value and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
        btn.Text = (state.Value and "ON  " or "OFF ") .. text
        if callback then callback(state.Value) end
    end)
    return state, btn
end

uiRefs.huntToggle = makeToggle(main, 144, "Auto Hunt Target", true)
uiRefs.lootToggle = makeToggle(main, 174, "Auto Loot Bond/Key", true)
uiRefs.shieldToggle = makeToggle(main, 144, "Vampire Sun Shield", true)
uiRefs.shieldToggle = uiRefs.shieldToggle
-- Posisi toggle kanan
uiRefs.shieldState, uiRefs.shieldBtn = makeToggle(main, 144, "Sun Shield", true)
uiRefs.shieldBtn.Position = UDim2.new(0, 185, 0, 144)
uiRefs.espState, uiRefs.espBtn = makeToggle(main, 174, "ESP Highlight", true)
uiRefs.espBtn.Position = UDim2.new(0, 185, 0, 174)

-- Fix shield reference ke state yang benar
uiRefs.shieldToggle = uiRefs.shieldState
uiRefs.espToggle = uiRefs.espState

local startBtn = Instance.new("TextButton", main)
startBtn.Size = UDim2.new(0, 165, 0, 38)
startBtn.Position = UDim2.new(0, 10, 0, 208)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
startBtn.Text = "▶ MULAI"
startBtn.TextColor3 = Color3.new(1,1,1)
startBtn.TextSize = 14
startBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 6)

local stopBtn = Instance.new("TextButton", main)
stopBtn.Size = UDim2.new(0, 165, 0, 38)
stopBtn.Position = UDim2.new(0, 185, 0, 208)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
stopBtn.Text = "⏹ STOP"
stopBtn.TextColor3 = Color3.new(1,1,1)
stopBtn.TextSize = 14
stopBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)

local extractBtn = Instance.new("TextButton", main)
extractBtn.Size = UDim2.new(0, 165, 0, 32)
extractBtn.Position = UDim2.new(0, 10, 0, 252)
extractBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
extractBtn.Text = "⚡ EXTRACT NOW"
extractBtn.TextColor3 = Color3.new(1,1,1)
extractBtn.TextSize = 12
extractBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", extractBtn).CornerRadius = UDim.new(0, 6)

local hopBtn = Instance.new("TextButton", main)
hopBtn.Size = UDim2.new(0, 165, 0, 32)
hopBtn.Position = UDim2.new(0, 185, 0, 252)
hopBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
hopBtn.Text = "🌐 SERVER HOP"
hopBtn.TextColor3 = Color3.new(1,1,1)
hopBtn.TextSize = 12
hopBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", hopBtn).CornerRadius = UDim.new(0, 6)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = minimized and UDim2.new(0, 360, 0, 36) or UDim2.new(0, 360, 0, 310)
    for _, ch in ipairs(main:GetChildren()) do
        if ch ~= header then ch.Visible = not minimized end
    end
    if minimized then counter.Visible = false end
end)

closeBtn.MouseButton1Click:Connect(function()
    running = false
    sweeping = false
    gui:Destroy()
end)

-- Update UI loop
task.spawn(function()
    while gui.Parent do
        counter.Text = "Bond Valid: " .. validBonds .. " | Key/Code: " .. validKeys .. " | Target: " .. killedTargets
        logBox.Text = table.concat(logs, "\n")
        task.wait(0.2)
    end
end)

startBtn.MouseButton1Click:Connect(function()
    if running then return end
    running = true
    validBonds = 0
    validKeys = 0
    killedTargets = 0
    processed = setmetatable({}, {__mode = "k"})
    startBtn.Visible = false
    log("🚀 Mulai farm Bond + Kode/Kunci...")

    task.spawn(function()
        while running do
            startCycle()
            if not running then break end
            log("🔄 Sweep selesai, ulangi...")
            task.wait(1.2)
            processed = setmetatable({}, {__mode = "k"})
        end
        startBtn.Visible = true
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    running = false
    sweeping = false
    setNoclip(false)
    local c, r, h = getChar()
    stopMovement(c, r, h)
    startBtn.Visible = true
    log("⏹ Berhenti. Tekan EXTRACT NOW agar Bond tersimpan.")
end)

extractBtn.MouseButton1Click:Connect(function()
    instantExtract()
end)

hopBtn.MouseButton1Click:Connect(function()
    serverHop()
end)

log("UI siap! Tekan MULAI. Fokus: ambil Bond & Kode/Kunci secara fisik.")
