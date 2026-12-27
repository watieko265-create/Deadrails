local Players = game:GetService("Players")
local player = Players.LocalPlayer
local running, count = true, 0

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 200, 0, 40)
btn.Position = UDim2.new(0.5, -100, 0.05, 0)
btn.TextSize = 18

local function update()
    btn.Text = (running and "ON" or "OFF") .. " | Bond: " .. count
end
btn.Activated:Connect(function()
    running = not running
    update()
end)
update()

while gui.Parent do
    if running then
        for _, p in ipairs(workspace:GetDescendants()) do
            if not running then break end
            if p:IsA("ProximityPrompt") and p.Parent and p.Parent.Name == "Bond" then
                local bond = p.Parent
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    pcall(function()
                        char:PivotTo(bond:GetPivot())
                        task.wait(0.15)
                        fireproximityprompt(p)
                        task.wait(0.15)
                        if not bond:IsDescendantOf(workspace) then
                            count += 1
                            update()
                        end
                    end)
                end
            end
        end
    end
    task.wait(0.3)
end
