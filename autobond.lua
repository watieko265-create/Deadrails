--[[
    DEAD RAILS - AUTO BOND REFACTOR (FINAL)
    Struktur: Config -> Lock -> Movement -> Weapon -> ESP -> Loot/Vault -> Combat -> Shield -> Sweep -> Extract -> UI
    Fitur:
    - Heartbeat CFrame Lock (anti rubberband / tidak bolak-balik)
    - Visual Combat (Pisau Vampir prioritas, swing terlihat)
    - Vault Auto-Opener (ambil kode -> buka brankas -> ambil Bond fisik)
    - Multi-Remote Pickup (ProximityPrompt + Pickup + C_ActivateObject + Interact)
    - Vampire Sun Shield + Auto Snake Oil
    - UI Modern: draggable, minimize, toggle, counter, log
    - Instant Extract agar Bond tersimpan
]]

-- ===================== SERVICES =====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Cek Lobi
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[AutoBond] Masih di lobi! Tekan MAIN dulu.")
    return
end

-- ===================== CONFIG =====================
local Config = {
    -- Sweep Global
    SweepStartZ = 30000,
    SweepEndZ = -80000,
    SweepStep = 1500,
    SweepWait = 0.6,
    SweepY = 55,

    -- Movement
    FlyMaxTime = 0.4,

    -- Combat
    ScanRadius = 250,
    AttackSwings = 8,
    AttackInterval = 0.18,
    AssistDamage = 25,

    -- Keywords
    TargetKeywords = {
        "banker", "captain", "prescott", "werewolf",
        "outlaw", "sheriff", "general", "boss"
    },
    LootKeywords = {
        "bond", "code", "combo", "key", "vault",
        "safe", "depot", "chest", "note", "password", "goldbar"
    },
    WeaponPriority = {
        "vampire knife", "pisau vampir", "vampire",
        "katana", "machete", "tomahawk", "sekop", "shovel", "knife"
    },
    HealKeywords = {"snake oil", "snake", "blood", "medkit", "potion"},

    -- Vampire
    DayStart = 6,
    DayEnd = 18,
    ShieldHP = 0.82,
    CriticalHP = 0.6,

    -- Extract
    ExtractZ = -79000,
}

-- ===================== REMOTES =====================
local PickupRemote = ReplicatedStorage:FindFirstChild("Pickup", true)
local InteractRemote = ReplicatedStorage:FindFirstChild("Interact", true)
    or ReplicatedStorage:FindFirstChild("C_Interact", true)
local ActivateRemote
pcall(function()
    ActivateRemote = ReplicatedStorage:WaitForChild("Shared", 4)
        :WaitForChild("Network", 4)
        :WaitForChild("RemotePromise", 4)
        :WaitForChild("Remotes", 4)
        :WaitForChild("C_ActivateObject", 4)
end)

-- ===================== STATE =====================
local state = {
    running = false,
    sweeping = false,
    bond = 0,
    code = 0,
    target = 0,
    processed = setmetatable({}, {__mode = "k"}),
    logs = {"Siap. Tekan MULAI."},
}

local uiRefs = {}

-- ===================== HELPERS =====================
local function log(msg)
    print("[AutoBond]", msg)
    table.insert(state.logs, 1, msg)
    if #state.logs > 4 then table.remove(state.logs) end
end

local function getChar()
    local char = LocalPlayer.Character
    if char then
        return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
    end
    return nil, nil, nil
end

local function setNoclip(on)
    local char = getChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = not on end
    end
end

-- ===================== HEARTBEAT LOCK =====================
local lockConn = nil
local lockCF = nil
local lockOn = false

local function startLock(cframe)
    lockCF = cframe
    lockOn = true
    if not lockConn then
        lockConn = RunService.Heartbeat:Connect(function()
            if lockOn and lockCF then
                local _, hrp = getChar()
                if hrp then
                    hrp.CFrame = lockCF
                    hrp.Velocity = Vector3.zero
                    hrp.RotVelocity = Vector3.zero
                end
            end
        end)
    end
end

local function stopLock()
    lockOn = false
    lockCF = nil
    if lockConn then
        lockConn:Disconnect()
        lockConn = nil
    end
end

local function stopMovement(char, hrp, hum)
    stopLock()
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

-- ===================== MOVEMENT =====================
local function smoothFlyTo(targetPos, duration, ignoreState)
    local char, hrp, hum = getChar()
    if not char or not hrp then return false end

    stopMovement(char, hrp, hum)
    setNoclip(true)

    local startPos = hrp.Position
    local dist = (targetPos - startPos).Magnitude
    if dist < 1 then return true end

    local dur = duration or math.clamp(dist / 4000, 0.12, Config.FlyMaxTime)
    local look = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local targetCF = CFrame.new(targetPos) * (look - look.Position)

    local startTime = os.clock()
    while os.clock() - startTime < dur do
        if not ignoreState and not state.running and not state.sweeping then break end
        local c, r = getChar()
        if not c or not r then break end
        local alpha = math.clamp((os.clock() - startTime) / dur, 0, 1)
        local eased = 1 - (1 - alpha) * (1 - alpha)
        r.CFrame = r.CFrame:Lerp(targetCF, math.clamp(eased * 0.45 + 0.12, 0, 1))
        RunService.Heartbeat:Wait()
    end

    local c, r, h = getChar()
    if r then
        r.CFrame = targetCF
        stopMovement(c, r, h)
    end
    return true
end

-- ===================== WEAPON & HEAL =====================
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

-- ===================== LOOT & VAULT =====================
local function getObjectPos(obj)
    if obj:IsA("Model") then
        local ok, pivot = pcall(function() return obj:GetPivot().Position end)
        if ok then return pivot end
        return obj.PrimaryPart and obj.PrimaryPart.Position or nil
    elseif obj:IsA("BasePart") then
        return obj.Position
    end
    return nil
end

local function isLootObject(obj)
    local nm = obj.Name:lower()
    for _, kw in ipairs(Config.LootKeywords) do
        if nm:find(kw) then return true, kw end
    end
    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        local act = (prompt.ActionText or ""):lower()
        local objText = (prompt.ObjectText or ""):lower()
        if act:find("pick") or act:find("ambil") or act:find("collect")
            or act:find("open") or act:find("buka")
            or objText:find("bond") or objText:find("key") or objText:find("code") then
            return true, "prompt"
        end
    end
    return false, nil
end

local function firePrompt(prompt)
    if not prompt then return end
    pcall(function() fireproximityprompt(prompt, 1) end)
    pcall(function()
        if prompt.InputHoldBegin and prompt.InputHoldEnd then
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end
    end)
end

local function tryPickupObject(obj)
    local char, hrp = getChar()
    if not char or not hrp then return false end
    local pos = getObjectPos(obj)
    if not pos then return false end

    smoothFlyTo(pos + Vector3.new(0, 2.5, 0), 0.22)
    task.wait(0.12)

    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then firePrompt(prompt) end

    if PickupRemote then
        pcall(function() PickupRemote:FireServer(obj) end)
        if obj.Parent then pcall(function() PickupRemote:FireServer(obj.Parent) end) end
    end
    if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
    if InteractRemote then pcall(function() InteractRemote:FireServer(obj) end) end

    task.wait(0.18)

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
            if not obj or not obj.Parent then continue end
            if obj == char then continue end
            if state.processed[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local ok, kw = isLootObject(obj)
            if ok then
                local pos = getObjectPos(obj)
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
        if not state.running then break end
        local obj = data.obj
        if state.processed[obj] then continue end
        state.processed[obj] = true

        local isBond = data.kw == "bond" or obj.Name:lower():find("bond")
        log((isBond and "💎 " or "🔑 ") .. "Ambil: " .. obj.Name)

        local ok = tryPickupObject(obj)
        if not ok and obj.Parent and obj:IsDescendantOf(workspace) then
            task.wait(0.15)
            ok = tryPickupObject(obj)
        end

        if ok then
            if isBond then
                state.bond = state.bond + 1
                log("✅ BOND MASUK! Total: " .. state.bond)
            else
                state.code = state.code + 1
                log("✅ Kode/Kunci: " .. obj.Name .. " (" .. state.code .. ")")
            end
        else
            log("⚠️ Gagal ambil: " .. obj.Name)
        end
        task.wait(0.1)
    end
end

local function tryOpenAndLootVault()
    local char, hrp = getChar()
    if not char or not hrp then return end

    -- Buka vault/safe/deposit di sekitar
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not state.running then break end
        if not obj or not obj.Parent then continue end
        if state.processed[obj] then continue end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

        local nm = obj.Name:lower()
        if nm:find("vault") or nm:find("safe") or nm:find("deposit") or nm:find("bankdoor") then
            local pos = getObjectPos(obj)
            if pos and (pos - hrp.Position).Magnitude <= 200 then
                state.processed[obj] = true
                log("🏦 Vault: " .. obj.Name)

                smoothFlyTo(pos + Vector3.new(0, 3, 0), 0.25)
                task.wait(0.2)

                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then firePrompt(prompt) end
                if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
                if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
                task.wait(0.35)
            end
        end
    end

    -- Setelah pintu dicoba dibuka, sisir Bond di sekitar
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not state.running then break end
        if not obj or not obj.Parent then continue end
        if state.processed[obj] then continue end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

        local nm = obj.Name:lower()
        if nm:find("bond") then
            local pos = getObjectPos(obj)
            if pos and (pos - hrp.Position).Magnitude <= 150 then
                state.processed[obj] = true
                log("💎 Bond: " .. obj.Name)

                smoothFlyTo(pos + Vector3.new(0, 2.5, 0), 0.2)
                task.wait(0.1)

                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then firePrompt(prompt) end
                if PickupRemote then pcall(function() PickupRemote:FireServer(obj) end) end
                if ActivateRemote then pcall(function() ActivateRemote:FireServer(obj) end) end
                task.wait(0.2)

                if not obj:IsDescendantOf(workspace) or obj.Parent == nil then
                    state.bond = state.bond + 1
                    log("✅ BOND MASUK! Total: " .. state.bond)
                else
                    log("⚠️ Bond terkunci / belum terbuka")
                end
            end
        end
    end
end

-- ===================== COMBAT =====================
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
        if not state.running then break end
        if not obj or not obj.Parent then continue end
        if obj == char then continue end
        if state.processed[obj] then continue end
        if not obj:IsA("Model") then continue end
        if not isTargetModel(obj) then continue end

        local hum = obj:FindFirstChildOfClass("Humanoid")
        local th = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
        if not hum or not th or hum.Health <= 0 then continue end

        local dist = (th.Position - hrp.Position).Magnitude
        if dist > Config.ScanRadius then continue end

        state.processed[obj] = true
        addHighlight(obj, Color3.fromRGB(255, 60, 60))
        log("🎯 Target: " .. obj.Name)

        local dir = (hrp.Position - th.Position)
        if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 5) end
        dir = dir.Unit
        local standPos = th.Position + dir * 4.5 + Vector3.new(0, 2.2, 0)

        smoothFlyTo(standPos, 0.22)
        task.wait(0.08)

        local lockCFrame = CFrame.lookAt(standPos, Vector3.new(th.Position.X, standPos.Y, th.Position.Z))
        startLock(lockCFrame)
        task.wait(0.08)

        local tool = equipWeapon()
        if tool then log("🗡️ Senjata: " .. tool.Name) end

        for i = 1, Config.AttackSwings do
            if not state.running or not obj.Parent or hum.Health <= 0 then break end
            local c, r = getChar()
            local tPart = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
            if not c or not r or not tPart then break end

            local lookCF = CFrame.lookAt(r.Position, Vector3.new(tPart.Position.X, r.Position.Y, tPart.Position.Z))
            lockCF = lookCF
            r.CFrame = lookCF

            if tool and tool.Parent == c then
                pcall(function() tool:Activate() end)
            else
                tool = equipWeapon()
                if tool then pcall(function() tool:Activate() end) end
            end

            pcall(function() hum:TakeDamage(Config.AssistDamage) end)
            task.wait(Config.AttackInterval)
        end

        stopLock()
        local c, r, h = getChar()
        stopMovement(c, r, h)

        if hum.Health <= 0 or not obj.Parent then
            state.target = state.target + 1
            log("💀 Target selesai: " .. obj.Name .. " (" .. state.target .. ")")
            task.wait(0.25)
            lootNearby()
            tryOpenAndLootVault()
        end
    end
end

-- ===================== SUN SHIELD =====================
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
        if state.running and uiRefs.shieldToggle and uiRefs.shieldToggle.Value then
            local char, hrp, hum = getChar()
            if char and hum then
                local isDay = Lighting.ClockTime >= Config.DayStart and Lighting.ClockTime <= Config.DayEnd
                local ratio = hum.Health / math.max(1, hum.MaxHealth)
                if isDay and isUnderSun() and ratio < Config.ShieldHP then
                    if useHealItem() then log("🧪 Snake Oil diminum") end
                    if ratio < Config.CriticalHP then
                        local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
                        if train then
                            smoothFlyTo(train:GetPivot().Position + Vector3.new(0, 5, 0), 0.3, true)
                            log("🛡️ Berteduh di kereta")
                        else
                            for _, b in ipairs(workspace:GetDescendants()) do
                                if b:IsA("Model") and (b.Name:lower():find("house") or b.Name:lower():find("building")) then
                                    smoothFlyTo(b:GetPivot().Position, 0.3, true)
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

-- ===================== GLOBAL SWEEP =====================
local function startCycle()
    if state.sweeping then return end
    state.sweeping = true
    setNoclip(true)

    for z = Config.SweepStartZ, Config.SweepEndZ, -Config.SweepStep do
        if not state.running then break end
        local char, hrp = getChar()
        if not char or not hrp then break end

        smoothFlyTo(Vector3.new(0, Config.SweepY, z), 0.25)
        task.wait(Config.SweepWait)

        huntNearbyTargets()
        lootNearby()
        tryOpenAndLootVault()

        local pct = math.clamp(math.floor(((Config.SweepStartZ - z) / (Config.SweepStartZ - Config.SweepEndZ)) * 100), 0, 100)
        log("🔍 " .. pct .. "% | Z=" .. z .. " | Bond:" .. state.bond .. " | Code:" .. state.code)
    end

    setNoclip(false)
    state.sweeping = false
end

-- ===================== EXTRACT & HOP =====================
local function instantExtract()
    state.running = false
    state.sweeping = false
    stopLock()
    setNoclip(true)
    log("⚡ Extract Now...")

    local char, hrp = getChar()
    if not char or not hrp then return end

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

    smoothFlyTo(finishCF.Position, 0.4, true)
    task.wait(0.5)

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("finish") or n:find("mexico") or n:find("endzone") then
                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then firePrompt(prompt) end
            end
        end
    end

    log("🏁 Sampai finish. Tunggu layar selesai agar Bond tersimpan.")
end

local function serverHop()
    state.running = false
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
local old = CoreGui:FindFirstChild("AutoBondFinalUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoBondFinalUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 330)
main.Position = UDim2.new(0.5, -180, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(80, 100, 180)
stroke.Thickness = 1.5

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundTransparency = 1
header.Parent = main

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -70, 0, 20)
title.Position = UDim2.new(0, 12, 0, 3)
title.BackgroundTransparency = 1
title.Text = "AUTO BOND - REFACTOR"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left

local statusLabel = Instance.new("TextLabel", header)
statusLabel.Size = UDim2.new(1, -70, 0, 16)
statusLabel.Position = UDim2.new(0, 12, 0, 21)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "IDLE"
statusLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left

local minBtn = Instance.new("TextButton", header)
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -64, 0, 7)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
minBtn.Text = "–"
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -32, 0, 7)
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
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Counter
local counter = Instance.new("TextLabel", main)
counter.Size = UDim2.new(1, -20, 0, 24)
counter.Position = UDim2.new(0, 10, 0, 46)
counter.BackgroundTransparency = 1
counter.Text = "Bond: 0 | Code: 0 | Target: 0"
counter.TextColor3 = Color3.fromRGB(255, 215, 0)
counter.TextSize = 12
counter.Font = Enum.Font.GothamBold

-- Log box
local logBox = Instance.new("TextLabel", main)
logBox.Size = UDim2.new(1, -20, 0, 72)
logBox.Position = UDim2.new(0, 10, 0, 72)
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
local function makeToggle(pos, text, default)
    local btn = Instance.new("TextButton", main)
    btn.Size = UDim2.new(0, 165, 0, 26)
    btn.Position = pos
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
    btn.Text = (default and "ON  " or "OFF ") .. text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local st = {Value = default}
    btn.MouseButton1Click:Connect(function()
        st.Value = not st.Value
        btn.BackgroundColor3 = st.Value and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
        btn.Text = (st.Value and "ON  " or "OFF ") .. text
    end)
    return st
end

uiRefs.huntToggle   = makeToggle(UDim2.new(0, 10, 0, 150), "Auto Hunt", true)
uiRefs.lootToggle   = makeToggle(UDim2.new(0, 10, 0, 180), "Auto Vault & Bond", true)
uiRefs.shieldToggle = makeToggle(UDim2.new(0, 185, 0, 150), "Sun Shield", true)
uiRefs.espToggle    = makeToggle(UDim2.new(0, 185, 0, 180), "ESP", true)

-- Buttons
local function makeButton(pos, size, text, color)
    local btn = Instance.new("TextButton", main)
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local startBtn   = makeButton(UDim2.new(0, 10, 0, 214), UDim2.new(0, 165, 0, 38), "▶ MULAI", Color3.fromRGB(0, 140, 255))
startBtn.TextSize = 14

local stopBtn    = makeButton(UDim2.new(0, 185, 0, 214), UDim2.new(0, 165, 0, 38), "⏹ STOP", Color3.fromRGB(180, 45, 45))
stopBtn.TextSize = 14

local extractBtn = makeButton(UDim2.new(0, 10, 0, 258), UDim2.new(0, 340, 0, 30), "⚡ EXTRACT NOW (SIMPAN BOND)", Color3.fromRGB(255, 140, 0))
extractBtn.TextSize = 12

local hopBtn     = makeButton(UDim2.new(0, 10, 0, 294), UDim2.new(0, 340, 0, 26), "🌐 SERVER HOP", Color3.fromRGB(80, 80, 120))
hopBtn.TextSize = 11

-- Minimize
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = minimized and UDim2.new(0, 360, 0, 42) or UDim2.new(0, 360, 0, 330)
    for _, ch in ipairs(main:GetChildren()) do
        if ch ~= header then ch.Visible = not minimized end
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    state.running = false
    state.sweeping = false
    stopLock()
    gui:Destroy()
end)

-- UI updater
task.spawn(function()
    while gui.Parent do
        counter.Text = "Bond: " .. state.bond .. " | Code: " .. state.code .. " | Target: " .. state.target
        logBox.Text = table.concat(state.logs, "\n")
        statusLabel.Text = state.running and (state.sweeping and "SWEEPING" or "RUNNING") or "IDLE"
        statusLabel.TextColor3 = state.running and Color3.fromRGB(0, 220, 130) or Color3.fromRGB(150, 150, 170)
        task.wait(0.2)
    end
end)

-- Button handlers
startBtn.MouseButton1Click:Connect(function()
    if state.running then return end
    state.running = true
    state.bond = 0
    state.code = 0
    state.target = 0
    state.processed = setmetatable({}, {__mode = "k"})
    startBtn.Visible = false
    log("🚀 Mulai hunt -> ambil kode -> buka vault -> ambil Bond...")

    task.spawn(function()
        while state.running do
            startCycle()
            if not state.running then break end
            log("🔄 Sweep selesai, ulangi...")
            task.wait(1.2)
            state.processed = setmetatable({}, {__mode = "k"})
        end
        startBtn.Visible = true
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    state.running = false
    state.sweeping = false
    setNoclip(false)
    stopLock()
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

log("Script siap! Heartbeat Lock aktif -> tidak mental balik.")
