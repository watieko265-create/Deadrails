local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = false, true, 999
local screen = Instance.new("TextLabel", gui)
screen.Size = UDim2.new(1, 0, 1, 0)
screen.BackgroundColor3 = Color3.new(0, 0, 0)
screen.TextColor3 = Color3.new(1, 1, 1)
screen.TextSize = 32
local stop = Instance.new("TextButton", gui)
stop.Size = UDim2.new(0, 160, 0, 44)
stop.Position = UDim2.new(0.5, -80, 0.8, 0)
stop.Text, stop.TextSize = "STOP", 22
local running = true
stop.Activated:Connect(function()
    running = false
    root.Anchored = false
    gui:Destroy()
end)

screen.Text = "Menyiapkan..."
local ok, err = pcall(function()
    local world = require(RS.Shared.Universe.ECS.world)
    local comps = require(RS.Shared.Universe.ECS.components)
    local replicator = require(RS.Client.Universe.Replication.clientReplicator)
    local Remotes = require(RS.Shared.Universe.Remotes)
    local action = RS.Shared.Universe.Network.RemoteEvent.Actionable

    local count, seen, percent = 0, {}, 0
    local function show(status)
        screen.Text = "Bond: " .. count .. "\n" .. status .. "\n" .. percent .. "%"
    end

    local function position(id)
        for _, c in pairs(comps) do
            local good, v = pcall(world.get, world, id, c)
            if good and typeof(v) == "Instance" and v:IsA("PVInstance") then return v:GetPivot() end
            if good and typeof(v) == "CFrame" then return v end
        end
    end

    local function collect()
        local char = world:get_resource(comps.ClientStateResource).localCharacter
        if not char then return end
        if not world:has(char, comps.Sack) then
            world:add(char, comps.Sack)
            world:set(char, comps.Sack, {contents = {}, maxContents = 10})
        end
        for id = 1, 100000 do
            if not running then return end
            if not seen[id] and world:has(id, comps.Storable) and world:get(id, comps.ObjectId) == "bond" then
                seen[id] = true
                show("Mengambil...")
                local cf = position(id)
                if cf then root.CFrame = cf + Vector3.new(0, 4, 0) task.wait(0.4) end
                local sr = replicator:get_server_entity(id)
                if sr and sr ~= id then
                    for _ = 1, 3 do
                        Remotes.Store:FireServer(sr)
                        Remotes.Store:FireServer()
                        action:FireServer(sr)
                        task.wait(0.2)
                    end
                    if not world:has(id, comps.ObjectId) then count += 1 end
                end
            end
        end
    end

    for z = 30000, -49900, -1000 do
        for _, x in ipairs({-600, 0, 600}) do
            if not running then return end
            percent = math.floor((30000 - z) / 799)
            show("Mencari...")
            root.Anchored = true
            root.CFrame = CFrame.new(x, 60, z)
            task.wait(0.8)
            collect()
        end
    end
    percent = 100
    show("Selesai")
end)

if running then
    root.Anchored = false
    if not ok then screen.Text = "ERROR:\n" .. tostring(err) screen.TextWrapped = true end
end
