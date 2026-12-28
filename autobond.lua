--[[
    DEAD RAILS - UNIVERSAL HUB (HYBRID AGGRESSIVE AUTO BOND)
    UI, Fly, WalkSpeed, Bring Item, Bug News, Extract, Server Hop = SAMA
    Auto Bond = ECS Aggressive + Fisik Paralel + Verifikasi Inventory
]]

-- ===================== SERVICES =====================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("[Dead Rails Hub] Masih di lobi! Tekan MAIN dulu.")
    return
end

-- ===================== CONFIG =====================
local Config = {
    -- Sweep Fisik
    SweepStartZ = 30000, SweepEndZ = -80000, SweepStep = 1200,
    SweepWait = 0.5, SweepY = 55, ScanRadius = 250,
    FlySpeed = 80, FlyMaxTime = 0.4,
    AttackSwings = 6, AttackInterval = 0.2, AssistDamage = 30,

    -- ECS Aggressive
    MaxEntityId = 100000,       -- brute-force id (komunitas)
    MaxCycleTime = 0.9,         -- batas waktu loop per siklus (anti-freeze)
    ECSCycleDelay = 0.6,        -- jeda antar siklus ECS
    SackMaxContents = 10,       -- kapasitas Sack yang dipaksa di sisi klien

    -- Safety / Retry
    ScanCooldown = 0.65, MaxRetries = 3, RetryDelay = 0.35,
    PickupVerifyDelay = 0.3,

    -- Keyword
    TargetKeywords = {"banker", "captain", "prescott", "werewolf", "outlaw", "sheriff", "general", "boss"},
    LootKeywords = {"bond", "code", "combo", "key", "vault", "safe", "depot", "chest", "note", "password"},
    WeaponPriority = {"vampire knife", "pisau vampir", "vampire", "katana", "machete", "tomahawk", "sekop", "shovel", "knife"},
    HealKeywords = {"snake oil", "snake", "blood", "medkit", "potion"},

    -- Vampir
    DayStart = 6, DayEnd = 18, ShieldHP = 0.82, CriticalHP = 0.6,

    -- Extract
    ExtractZ = -79000,
}

-- ===================== STATE =====================
local state = {
    running = false, sweeping = false,
    bond = 0,                -- verified dari Sack / atribut
    bondClaim = 0,           -- klaim ECS (optimistic)
    code = 0, target = 0,
    sessionStartBonds = 0,
    invSource = "unknown",
    processed = setmetatable({}, {__mode = "k"}),
    tracked = setmetatable({}, {__mode = "k"}),
    vaultState = setmetatable({}, {__mode = "k"}),
    ecsClaimed = {},         -- id entity yang sudah ditembak
    lastScan = 0,
    logs = {"Siap. Tekan MULAI."},
}

local uiRefs = {}
local activeConns = {}
local flyBV, flyBG, flying = nil, nil, false

-- ===================== UTIL =====================
local function trackConn(c) if c then table.insert(activeConns, c) end return c end
local function disconnectAll()
    for _, c in ipairs(activeConns) do pcall(function() c:Disconnect() end) end
    table.clear(activeConns)
end

local function log(msg)
    print("[DeadRailsHub]", msg)
    table.insert(state.logs, 1, msg)
    if #state.logs > 5 then table.remove(state.logs) end
end

local function getChar()
    local char = LocalPlayer.Character
    if char then return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid") end
    return nil, nil, nil
end

local function setNoclip(on)
    local char = getChar(); if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = not on end
    end
end

-- ===================== ECS INIT =====================
local ECS = { ready = false, world = nil, comps = nil, replicator = nil, Remotes = nil, Event = nil, err = nil }

local function initECS()
    local ok, err = pcall(function()
        local RS = ReplicatedStorage
        ECS.world      = require(RS.Shared.Universe.ECS.world)
        ECS.comps      = require(RS.Shared.Universe.ECS.components)
        ECS.replicator = require(RS.Client.Universe.Replication.clientReplicator)
        ECS.Remotes    = require(RS.Shared.Universe.Remotes)
        ECS.Event      = RS.Shared.Universe.Network.RemoteEvent.Actionable
        if type(ECS.world) ~= "table" or type(ECS.comps) ~= "table" then
            error("Modul ECS tidak valid")
        end
        if not ECS.Remotes or not ECS.Remotes.Store then
            error("Remotes.Store tidak tersedia")
        end
        ECS.ready = true
    end)
    if not ok then
        ECS.ready = false; ECS.err = tostring(err)
        warn("[DeadRailsHub][ECS] Gagal dimuat:", ECS.err)
        log("⚠️ ECS gagal dimuat — hanya jalur fisik.")
    else
        log("✅ ECS tervalidasi (aggressive mode siap).")
    end
end
initECS()

-- ===================== INVENTORY (READ-ONLY) =====================
local function readSack()
    if not ECS.ready then return nil, "ECS not ready" end
    local ok, res = pcall(function()
        local comps = ECS.comps
        if not comps.ClientStateResource or not comps.Sack then error("comp missing") end
        local char = ECS.world:get_resource(comps.ClientStateResource)
        if not char then return nil end
        if not ECS.world:has(char, comps.Sack) then return nil end
        return ECS.world:get(char, comps.Sack)
    end)
    if not ok or type(res) ~= "table" then return nil, tostring(res) end
    return res
end

local function isBondId(id)
    return type(id) == "string" and id:lower() == "bond"
end

local function countBondsInSack(sack)
    if type(sack) ~= "table" or type(sack.contents) ~= "table" then return 0 end
    local n = 0
    for _, item in pairs(sack.contents) do
        local id = nil
        if type(item) == "table" then id = item.ObjectId or item.objectId or item.id or item.name
        elseif type(item) == "string" then id = item end
        if isBondId(id) then n += 1 end
    end
    return n
end

local function countTotalItems(sack)
    if type(sack) ~= "table" or type(sack.contents) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(sack.contents) do n += 1 end
    return n
end

local function inventorySnapshot()
    local sack = readSack()
    if sack then return countBondsInSack(sack), countTotalItems(sack), "ECS.Sack" end
    local attr = LocalPlayer:GetAttribute("Bonds") or LocalPlayer:GetAttribute("Bond") or LocalPlayer:GetAttribute("bond")
    if type(attr) == "number" then return attr, attr, "Attribute" end
    return 0, 0, "unknown"
end

local function syncVerifiedBond()
    local now, _, src = inventorySnapshot()
    state.invSource = src
    if src == "unknown" then return now end
    state.bond = math.max(0, now - state.sessionStartBonds)
    return now
end

-- ===================== FLY (SAMA SEPERTI SEBELUMNYA) =====================
local function startFly()
    local char, hrp = getChar(); if not char or not hrp or flying then return end
    flying = true
    flyBV = Instance.new("BodyVelocity", hrp)
    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9); flyBV.Velocity = Vector3.zero
    flyBG = Instance.new("BodyGyro", hrp)
    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9); flyBG.P = 9e4; flyBG.D = 500
    log("✈️ Fly ON (Tekan F untuk berhenti)")
end
local function stopFly()
    if not flying and not flyBV and not flyBG then return end
    flying = false
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    log("✈️ Fly OFF")
end

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        if flying then stopFly() else startFly() end
    end
end))

trackConn(RunService.RenderStepped:Connect(function()
    if flying and flyBV and flyBG then
        local char, hrp = getChar(); if not char or not hrp then stopFly(); return end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        flyBV.Velocity = move * Config.FlySpeed
        flyBG.CFrame = Camera.CFrame
    end
end))

-- ===================== WALKSPEED =====================
local function setWalkSpeed(speed)
    local _, _, hum = getChar()
    if hum then hum.WalkSpeed = speed; log("🏃 WalkSpeed: " .. speed) end
end

-- ===================== MOVEMENT SMOOTH =====================
local function smoothFlyTo(targetPos, duration)
    local char, hrp = getChar(); if not char or not hrp then return false end
    setNoclip(true)
    local startPos = hrp.Position
    if (targetPos - startPos).Magnitude < 1 then return true end
    local dur = duration or math.clamp((targetPos - startPos).Magnitude / 4000, 0.12, Config.FlyMaxTime)
    local look = CFrame.lookAt(targetPos, targetPos + Vector3.new(0, 0, -1))
    local targetCF = CFrame.new(targetPos) * (look - look.Position)
    local t0 = os.clock()
    while os.clock() - t0 < dur do
        if not state.running and not state.sweeping then break end
        local c, r = getChar(); if not c or not r then break end
        local alpha = math.clamp((os.clock() - t0) / dur, 0, 1)
        local eased = 1 - (1 - alpha) * (1 - alpha)
        r.CFrame = r.CFrame:Lerp(targetCF, math.clamp(eased * 0.45 + 0.12, 0, 1))
        RunService.Heartbeat:Wait()
    end
    local _, r = getChar()
    if r then r.CFrame = targetCF end
    return true
end

-- ===================== WEAPON =====================
local function equipWeapon()
    local char, _, hum = getChar(); if not char or not hum then return nil end
    local eq = char:FindFirstChildOfClass("Tool")
    if eq then
        local nm = eq.Name:lower()
        for _, kw in ipairs(Config.WeaponPriority) do if nm:find(kw) then return eq end end
    end
    local containers = {char, LocalPlayer:FindFirstChild("Backpack")}
    for _, kw in ipairs(Config.WeaponPriority) do
        for _, cont in ipairs(containers) do
            if cont then
                for _, item in ipairs(cont:GetChildren()) do
                    if item:IsA("Tool") and item.Name:lower():find(kw) then
                        if item.Parent ~= char then pcall(function() hum:EquipTool(item) end); task.wait(0.1) end
                        if item.Parent == char then return item end
                    end
                end
            end
        end
    end
    return nil
end

local function useHealItem()
    local char, _, hum = getChar(); if not char or not hum then return false end
    for _, cont in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
        if cont then
            for _, item in ipairs(cont:GetChildren()) do
                if item:IsA("Tool") then
                    local nm = item.Name:lower()
                    for _, kw in ipairs(Config.HealKeywords) do
                        if nm:find(kw) then
                            if item.Parent ~= char then pcall(function() hum:EquipTool(item) end); task.wait(0.1) end
                            pcall(function() item:Activate() end); task.wait(0.1)
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

-- ===================== ECS AGGRESSIVE HARVEST =====================
local function aggressiveECSCycle()
    if not ECS.ready then return end
    local ok, err = pcall(function()
        local comps = ECS.comps
        local char = ECS.world:get_resource(comps.ClientStateResource)
        if not char then return end

        -- Pastikan Sack ada di sisi klien (aggressive)
        if not ECS.world:has(char, comps.Sack) then
            pcall(function()
                ECS.world:add(char, comps.Sack)
                ECS.world:set(char, comps.Sack, { contents = {}, maxContents = Config.SackMaxContents })
            end)
        end

        -- Enumerasi entity Bond
        local fired = 0
        local t0 = os.clock()
        for id = 1, Config.MaxEntityId do
            if not state.running then break end
            if os.clock() - t0 > Config.MaxCycleTime then break end

            local hasStorable = false
            pcall(function() hasStorable = ECS.world:has(id, comps.Storable) end)
            if hasStorable then
                local okGet, objId = pcall(function() return ECS.world:get(id, comps.ObjectId) end)
                if okGet and isBondId(objId) then
                    local key = tostring(id)
                    if not state.ecsClaimed[key] then
                        local okSr, sr = pcall(function() return ECS.replicator:get_server_entity(id) end)
                        if okSr and sr and sr ~= id then
                            pcall(function() ECS.Remotes.Store:FireServer(sr) end)
                            pcall(function() ECS.Remotes.Store:FireServer() end)
                            if ECS.Event then pcall(function() ECS.Event:FireServer(sr) end) end
                            state.ecsClaimed[key] = os.clock()
                            state.bondClaim += 1
                            fired += 1
                        end
                    end
                end
            end
        end

        if fired > 0 then
            log("💥 ECS tembak " .. fired .. " entity | Klaim: " .. state.bondClaim)
        end
    end)
    if not ok then
        warn("[DeadRailsHub][ECS][cycle]", err)
    end
end

-- ===================== PHYSICAL LOOT =====================
local function getObjectPos(obj)
    if obj:IsA("Model") then
        local ok, p = pcall(function() return obj:GetPivot().Position end)
        if ok then return p end
        return obj.PrimaryPart and obj.PrimaryPart.Position or nil
    elseif obj:IsA("BasePart") then return obj.Position end
    return nil
end

local function isLootObject(obj)
    if type(obj.Name) ~= "string" then return false, nil end
    local nm = obj.Name:lower()
    for _, kw in ipairs(Config.LootKeywords) do if nm:find(kw) then return true, kw end end
    return false, nil
end

local function getRec(obj)
    local r = state.tracked[obj]
    if not r then
        r = { status = "pending", attempts = 0, maxAttempts = Config.MaxRetries, kind = nil }
        state.tracked[obj] = r
    end
    return r
end

local function firePrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return false, "prompt off" end
    local ok, err = pcall(function() fireproximityprompt(prompt, 1) end)
    if not ok then warn("[Hub][Prompt]", err) end
    pcall(function()
        if prompt.InputHoldBegin and prompt.InputHoldEnd then
            prompt:InputHoldBegin(); task.wait(0.05); prompt:InputHoldEnd()
        end
    end)
    return true, nil
end

local function tryInteractLoot(obj, kw)
    local char, hrp = getChar(); if not char or not hrp then return false end
    local rec = getRec(obj)
    if rec.status == "done" or rec.status == "failed" then return rec.status == "done" end
    if rec.attempts >= rec.maxAttempts then rec.status = "failed"; state.processed[obj] = true; return false end

    rec.kind = kw; rec.attempts += 1
    local pos = getObjectPos(obj)
    if not pos then rec.status = "failed"; state.processed[obj] = true; return false end

    local beforeBonds, beforeTotal = inventorySnapshot()
    smoothFlyTo(pos + Vector3.new(0, 2.5, 0), 0.22)
    task.wait(0.12)

    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt then
        if rec.attempts >= rec.maxAttempts then rec.status = "failed"; state.processed[obj] = true end
        return false
    end

    local fired = firePrompt(prompt)
    if not fired then
        if rec.attempts >= rec.maxAttempts then rec.status = "failed"; state.processed[obj] = true end
        return false
    end

    task.wait(Config.PickupVerifyDelay)
    local afterBonds, afterTotal = inventorySnapshot()
    local still = (obj.Parent ~= nil) and obj:IsDescendantOf(workspace)

    if kw == "bond" or (type(obj.Name) == "string" and obj.Name:lower():find("bond")) then
        if afterBonds > beforeBonds then
            rec.status = "done"; state.processed[obj] = true
            syncVerifiedBond()
            log("✅ BOND TERKONFIRMASI (+" .. (afterBonds - beforeBonds) .. ") | Total: " .. state.bond)
            return true
        elseif not still and rec.attempts >= rec.maxAttempts then
            rec.status = "failed"; state.processed[obj] = true
            log("⚠️ Bond hilang tapi inventory tak berubah: " .. obj.Name)
        end
    else
        if afterTotal > beforeTotal then
            rec.status = "done"; state.processed[obj] = true
            state.code += 1
            log("🔑 Item terkonfirmasi: " .. obj.Name .. " (" .. state.code .. ")")
            return true
        elseif not still and rec.attempts >= rec.maxAttempts then
            rec.status = "failed"; state.processed[obj] = true
        end
    end
    return false
end

local function lootNearby()
    local now = os.clock()
    if now - state.lastScan < Config.ScanCooldown then return end
    state.lastScan = now

    local char, hrp = getChar(); if not char or not hrp then return end
    local roots = {workspace}
    local rt = workspace:FindFirstChild("RuntimeItems")
    if rt then table.insert(roots, rt) end

    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if not ok then warn("[Hub][Scan]", list); continue end
        for _, obj in ipairs(list) do
            if not state.running then break end
            if not obj or not obj.Parent or obj == char then continue end
            if state.processed[obj] then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end

            local ok2, kw = isLootObject(obj)
            if ok2 then
                local pos = getObjectPos(obj)
                if pos and (pos - hrp.Position).Magnitude <= Config.ScanRadius then
                    local rec = getRec(obj)
                    if rec.attempts < rec.maxAttempts and rec.status == "pending" then
                        tryInteractLoot(obj, kw)
                        task.wait(0.08)
                    end
                end
            end
        end
    end
end

-- Vault retry
local function tryOpenVault()
    local char, hrp = getChar(); if not char or not hrp then return end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if not state.running then break end
        if not obj or not obj.Parent or state.processed[obj] then continue end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
        if type(obj.Name) ~= "string" then continue end
        local nm = obj.Name:lower()
        if nm:find("vault") or nm:find("safe") or nm:find("deposit") then
            local pos = getObjectPos(obj)
            if not pos or (pos - hrp.Position).Magnitude > Config.ScanRadius then continue end

            local v = state.vaultState[obj]
            if not v then v = { attempts = 0, maxAttempts = Config.MaxRetries, done = false }; state.vaultState[obj] = v end
            if v.done or v.attempts >= v.maxAttempts then continue end

            v.attempts += 1
            log("🏦 Vault " .. v.attempts .. "/" .. v.maxAttempts .. ": " .. obj.Name)
            smoothFlyTo(pos + Vector3.new(0, 3, 0), 0.25); task.wait(0.2)

            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
            if not prompt then log("⏳ Prompt vault belum ada"); continue end

            local fired, err = firePrompt(prompt)
            if not fired then log("⏳ Vault gagal interaksi: " .. tostring(err)); continue end
            task.wait(Config.RetryDelay)
            lootNearby()
            v.done = true
        end
    end
end

-- ===================== SWEEP FISIK =====================
local function startCycle()
    if state.sweeping then return end
    state.sweeping = true; setNoclip(true)

    for z = Config.SweepStartZ, Config.SweepEndZ, -Config.SweepStep do
        if not state.running then break end
        local char, hrp = getChar(); if not char or not hrp then break end

        smoothFlyTo(Vector3.new(0, Config.SweepY, z), 0.25)
        task.wait(Config.SweepWait)

        -- Target NPC
        if not uiRefs.huntToggle or uiRefs.huntToggle.Value then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if not state.running then break end
                if state.processed[obj] or not obj:IsA("Model") or obj == char then continue end
                if type(obj.Name) ~= "string" then continue end

                local nm = obj.Name:lower()
                local isTarget = false
                for _, kw in ipairs(Config.TargetKeywords) do if nm:find(kw) then isTarget = true; break end end
                if not isTarget then continue end

                local hum = obj:FindFirstChildOfClass("Humanoid")
                local th = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                if not hum or not th or hum.Health <= 0 then continue end
                if (th.Position - hrp.Position).Magnitude > Config.ScanRadius then continue end

                state.processed[obj] = true
                log("🎯 Target: " .. obj.Name)

                local dir = (hrp.Position - th.Position); if dir.Magnitude < 0.5 then dir = Vector3.new(0, 0, 5) end
                dir = dir.Unit
                local standPos = th.Position + dir * 4.5 + Vector3.new(0, 2.2, 0)
                smoothFlyTo(standPos, 0.22)

                local tool = equipWeapon()
                for i = 1, Config.AttackSwings do
                    if not state.running or not obj.Parent or hum.Health <= 0 then break end
                    local c, r = getChar()
                    local tp = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                    if not c or not r or not tp then break end
                    r.CFrame = CFrame.lookAt(r.Position, Vector3.new(tp.Position.X, r.Position.Y, tp.Position.Z))
                    if tool and tool.Parent == c then pcall(function() tool:Activate() end) end
                    pcall(function() hum:TakeDamage(Config.AssistDamage) end)
                    task.wait(Config.AttackInterval)
                end

                if hum.Health <= 0 or not obj.Parent then
                    state.target += 1
                    log("💀 Selesai: " .. obj.Name)
                    task.wait(0.25); lootNearby(); tryOpenVault()
                end
            end
        end

        lootNearby()
        tryOpenVault()

        local pct = math.clamp(math.floor(((Config.SweepStartZ - z) / (Config.SweepStartZ - Config.SweepEndZ)) * 100), 0, 100)
        log("🔍 " .. pct .. "% | Z=" .. z .. " | Bond:" .. state.bond .. " | Klaim:" .. state.bondClaim)
    end

    setNoclip(false); state.sweeping = false
end

-- ===================== SUN SHIELD VAMPIR =====================
local function isUnderSun()
    local char, hrp = getChar(); if not char or not hrp then return false end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Exclude
    return workspace:Raycast(hrp.Position, Vector3.new(0, 40, 0), params) == nil
end

task.spawn(function()
    while true do
        if state.running then
            local char, hrp, hum = getChar()
            if char and hum then
                local isDay = game:GetService("Lighting").ClockTime >= Config.DayStart
                    and game:GetService("Lighting").ClockTime <= Config.DayEnd
                local ratio = hum.Health / math.max(1, hum.MaxHealth)
                if isDay and isUnderSun() and ratio < Config.ShieldHP then
                    if useHealItem() then log("🧪 Snake Oil diminum") end
                    if ratio < Config.CriticalHP then
                        local train = workspace:FindFirstChild("Train") or workspace:FindFirstChild("Locomotive")
                        if train then smoothFlyTo(train:GetPivot().Position + Vector3.new(0, 5, 0), 0.3) end
                    end
                end
            end
        end
        task.wait(0.8)
    end
end)

-- ===================== BRING ITEM / BUG NEWS =====================
local function bringAllItems()
    local char, hrp = getChar(); if not char or not hrp then return end
    local count = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            if type(obj.Name) ~= "string" then continue end
            local nm = obj.Name:lower()
            for _, kw in ipairs(Config.LootKeywords) do
                if nm:find(kw) then
                    pcall(function()
                        if obj:IsA("Model") and obj.PrimaryPart then
                            obj:PivotTo(hrp.CFrame * CFrame.new(0, 3, 0))
                        elseif obj:IsA("BasePart") then
                            obj.CFrame = hrp.CFrame * CFrame.new(0, 3, 0)
                        end
                    end)
                    count += 1; break
                end
            end
        end
    end
    log("📦 Bring Item: " .. count .. " ditarik.")
end

local function showBugNews()
    log("📰 Bug News: info update / bug terbaru.")
    log("ℹ️ Cek catatan update komunitas untuk detail.")
end

-- ===================== AUTO BOND CONTROLLER =====================
local function stopAutoBond(reason)
    if not state.running and not state.sweeping then
        stopFly(); setNoclip(false); return
    end
    log("⏹ Auto Bond stop: " .. tostring(reason))
    state.running = false; state.sweeping = false
    setNoclip(false); stopFly()
end

local function startAutoBond()
    if state.running then return end
    state.running = true
    state.bond = 0; state.bondClaim = 0; state.code = 0; state.target = 0
    state.processed = setmetatable({}, {__mode = "k"})
    state.tracked   = setmetatable({}, {__mode = "k"})
    state.vaultState = setmetatable({}, {__mode = "k"})
    state.ecsClaimed = {}
    state.lastScan = 0

    local cur, _, src = inventorySnapshot()
    state.sessionStartBonds = cur
    state.invSource = src
    log("🚀 Auto Bond AGGRESSIVE | src=" .. tostring(src) .. " | Start Bond=" .. tostring(cur))

    -- Loop ECS aggressive (jalur utama)
    task.spawn(function()
        while state.running do
            if ECS.ready then
                aggressiveECSCycle()
                syncVerifiedBond()
            end
            task.wait(Config.ECSCycleDelay)
        end
    end)

    -- Loop fisik sweep (paralel)
    task.spawn(function()
        while state.running do
            local ok, err = pcall(startCycle)
            if not ok then warn("[Hub][Cycle]", err); log("⚠️ Cycle err: " .. tostring(err)); task.wait(1) end
            if not state.running then break end
            task.wait(1.0)
        end
    end)
end

-- Cleanup respawn
trackConn(LocalPlayer.CharacterAdded:Connect(function()
    stopFly()
    if state.running then stopAutoBond("Karakter respawn") end
    task.wait(0.5); setNoclip(false)
end))

-- ===================== UI (SAMA PERSIS) =====================
local old = game:GetService("CoreGui"):FindFirstChild("DeadRailsUniversalUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DeadRailsUniversalUI"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local logoBtn = Instance.new("TextButton", gui)
logoBtn.Size = UDim2.new(0, 120, 0, 40)
logoBtn.Position = UDim2.new(0.5, -60, 0.5, -20)
logoBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
logoBtn.Text = "🛤️ DEAD RAILS"
logoBtn.TextColor3 = Color3.fromRGB(255, 200, 0)
logoBtn.TextSize = 14; logoBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", logoBtn).CornerRadius = UDim.new(0, 8)

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 380, 0, 440)
main.Position = UDim2.new(0.5, -190, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
main.Visible = false; main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(80, 100, 180); stroke.Thickness = 1.5

local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 45); header.BackgroundTransparency = 1; header.Parent = main

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -60, 0, 20); title.Position = UDim2.new(0, 12, 0, 4)
title.BackgroundTransparency = 1; title.Text = "DEAD RAILS UNIVERSAL"
title.TextColor3 = Color3.fromRGB(255, 255, 255); title.TextSize = 15
title.Font = Enum.Font.GothamBold; title.TextXAlignment = Enum.TextXAlignment.Left

local statusLabel = Instance.new("TextLabel", header)
statusLabel.Size = UDim2.new(1, -60, 0, 16); statusLabel.Position = UDim2.new(0, 12, 0, 24)
statusLabel.BackgroundTransparency = 1; statusLabel.Text = "IDLE"
statusLabel.TextColor3 = Color3.fromRGB(150, 150, 170); statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham; statusLabel.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 28, 0, 28); closeBtn.Position = UDim2.new(1, -32, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45); closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1, 1, 1); closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local counter = Instance.new("TextLabel", main)
counter.Size = UDim2.new(1, -20, 0, 24); counter.Position = UDim2.new(0, 10, 0, 50)
counter.BackgroundTransparency = 1; counter.Text = "Bond: 0 | Klaim: 0 | Code: 0 | Target: 0"
counter.TextColor3 = Color3.fromRGB(255, 215, 0); counter.TextSize = 12; counter.Font = Enum.Font.GothamBold

local logBox = Instance.new("TextLabel", main)
logBox.Size = UDim2.new(1, -20, 0, 80); logBox.Position = UDim2.new(0, 10, 0, 78)
logBox.BackgroundColor3 = Color3.fromRGB(8, 8, 14); logBox.TextColor3 = Color3.fromRGB(210, 210, 210)
logBox.TextSize = 11; logBox.Font = Enum.Font.Gotham; logBox.TextWrapped = true
logBox.TextXAlignment = Enum.TextXAlignment.Left; logBox.Text = "Siap. Tekan MULAI."
logBox.Parent = main
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 6)

local function makeButton(pos, size, text, color)
    local b = Instance.new("TextButton", main)
    b.Size = size; b.Position = pos; b.BackgroundColor3 = color
    b.Text = text; b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 12
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local startBtn = makeButton(UDim2.new(0, 10, 0, 170), UDim2.new(0, 175, 0, 36), "▶ MULAI FARM BOND", Color3.fromRGB(0, 140, 255))
local stopBtn  = makeButton(UDim2.new(0, 195, 0, 170), UDim2.new(0, 175, 0, 36), "⏹ STOP", Color3.fromRGB(180, 45, 45))
local flyBtn   = makeButton(UDim2.new(0, 10, 0, 214), UDim2.new(0, 175, 0, 32), "✈️ FLY (F)", Color3.fromRGB(60, 60, 90))
local walkBtn  = makeButton(UDim2.new(0, 195, 0, 214), UDim2.new(0, 175, 0, 32), "🏃 WalkSpeed: 16", Color3.fromRGB(60, 60, 90))
local bringBtn = makeButton(UDim2.new(0, 10, 0, 254), UDim2.new(0, 175, 0, 32), "📦 BRING ITEM", Color3.fromRGB(0, 130, 70))
local newsBtn  = makeButton(UDim2.new(0, 195, 0, 254), UDim2.new(0, 175, 0, 32), "📰 BUG NEWS", Color3.fromRGB(80, 80, 120))
local extractBtn = makeButton(UDim2.new(0, 10, 0, 296), UDim2.new(0, 360, 0, 32), "⚡ EXTRACT NOW (SIMPAN BOND)", Color3.fromRGB(255, 140, 0))
local hopBtn = makeButton(UDim2.new(0, 10, 0, 336), UDim2.new(0, 360, 0, 28), "🌐 SERVER HOP", Color3.fromRGB(80, 80, 120))

local function makeToggle(pos, text, default)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0, 175, 0, 26); b.Position = pos
    b.BackgroundColor3 = default and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
    b.Text = (default and "ON  " or "OFF ") .. text
    b.TextColor3 = Color3.new(1, 1, 1); b.TextSize = 11; b.Font = Enum.Font.GothamBold
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    local st = {Value = default}
    b.MouseButton1Click:Connect(function()
        st.Value = not st.Value
        b.BackgroundColor3 = st.Value and Color3.fromRGB(0, 130, 70) or Color3.fromRGB(55, 55, 75)
        b.Text = (st.Value and "ON  " or "OFF ") .. text
    end)
    return st
end

uiRefs.huntToggle = makeToggle(UDim2.new(0, 10, 0, 376), "Auto Hunt Target", true)
uiRefs.espToggle  = makeToggle(UDim2.new(0, 195, 0, 376), "ESP Highlight", true)

-- UI loop
task.spawn(function()
    while gui.Parent do
        counter.Text = "Bond: " .. state.bond .. " | Klaim: " .. state.bondClaim
            .. " | Code: " .. state.code .. " | Target: " .. state.target
        logBox.Text = table.concat(state.logs, "\n")
        statusLabel.Text = state.running and "RUNNING" or "IDLE"
        statusLabel.TextColor3 = state.running and Color3.fromRGB(0, 220, 130) or Color3.fromRGB(150, 150, 170)
        task.wait(0.2)
    end
end)

-- Handlers
logoBtn.MouseButton1Click:Connect(function()
    logoBtn.Visible = false; main.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    stopAutoBond("UI ditutup")
    disconnectAll()
    main.Visible = false; logoBtn.Visible = true
    log("UI ditutup. Tekan logo untuk membuka kembali.")
end)

startBtn.MouseButton1Click:Connect(function() startAutoBond() end)

stopBtn.MouseButton1Click:Connect(function()
    stopAutoBond("Tombol STOP")
    log("⏹ Berhenti. Tekan EXTRACT NOW agar Bond tersimpan.")
end)

flyBtn.MouseButton1Click:Connect(function()
    if flying then stopFly() else startFly() end
end)

walkBtn.MouseButton1Click:Connect(function()
    local speed = 16
    if walkBtn.Text:find("16") then speed = 60
    elseif walkBtn.Text:find("60") then speed = 120
    elseif walkBtn.Text:find("120") then speed = 16 end
    setWalkSpeed(speed)
    walkBtn.Text = "🏃 WalkSpeed: " .. speed
end)

bringBtn.MouseButton1Click:Connect(function() bringAllItems() end)
newsBtn.MouseButton1Click:Connect(function() showBugNews() end)

extractBtn.MouseButton1Click:Connect(function()
    stopAutoBond("Extract")
    setNoclip(true)
    log("⚡ Extract Now...")
    local char, hrp = getChar()
    if char and hrp then
        local finishCF = CFrame.new(0, 20, Config.ExtractZ)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and type(obj.Name) == "string" then
                local n = obj.Name:lower()
                if n:find("finish") or n:find("mexico") or n:find("endzone") or n:find("extraction") then
                    finishCF = obj.CFrame + Vector3.new(0, 5, 0); break
                end
            end
        end
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and type(obj.Name) == "string" then
                local n = obj.Name:lower()
                if n:find("train") or n:find("locomotive") then
                    pcall(function() obj:PivotTo(finishCF) end); break
                end
            end
        end
        smoothFlyTo(finishCF.Position, 0.4); task.wait(0.5)
        log("🏁 Sampai finish. Tunggu layar selesai agar Bond tersimpan.")
    end
end)

hopBtn.MouseButton1Click:Connect(function()
    stopAutoBond("Server Hop")
    disconnectAll()
    log("🌐 Server Hop...")
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local res = game:GetService("HttpService"):JSONDecode(game:HttpGet(url))
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                return
            end
        end
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end)
end)

log("Script siap! Klik logo 'DEAD RAILS' untuk membuka UI.")
