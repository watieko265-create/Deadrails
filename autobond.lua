local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
local remote = RS:WaitForChild("Shared"):WaitForChild("Network")
    :WaitForChild("RemotePromise"):WaitForChild("Remotes"):WaitForChild("C_ActivateObject")

local running, count, tried = true, 0, {}

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 260, 0, 40)
btn.Position = UDim2.new(0.5, -130, 0.15, 0)
btn.TextSize = 18
local info = "Mulai"
local function update()
    btn.Text = (running and "ON" or "OFF") .. " | Bond: " .. count .. " | " .. info
end
btn.Activated:Connect(function() running = not running update() end)

local function wait_on()
    while not running do root.Anchored = false task.wait(0.2) end
    root.Anchored = true
end

local function collect()
    local items = workspace:FindFirstChild("RuntimeItems")
    if not items then return end
    for _, b in ipairs(items:GetChildren()) do
        if b.Name == "Bond" and not tried[b] then
            wait_on()
            tried[b] = true
            root.CFrame = b:GetPivot() + Vector3.new(0, 4, 0)
            local start = os.clock()
            while b.Parent and os.clock() - start < 1.5 do
                remote:FireServer(b)
                task.wait(0.1)
            end
            if not b.Parent then count += 1 update() end
        end
    end
end

for z = 30000, -49900, -1000 do
    wait_on()
    info = math.floor((30000 - z) / 799) .. "%"
    update()
    local pos = Vector3.new(0, 60, z)
    root.CFrame = CFrame.new(pos)
    pcall(function() player:RequestStreamAroundAsync(pos) end)
    task.wait(1)
    collect()
end

root.Anchored = false
info = "Selesai"
update()
