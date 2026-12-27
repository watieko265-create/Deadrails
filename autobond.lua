local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
if workspace:FindFirstChild("TeleportZones") or workspace:FindFirstChild("BondProductOptions") then
    warn("Masih di lobi, tekan MAIN dulu") return
end
local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
local remote = RS:FindFirstChild("Pickup", true)

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false
local label = Instance.new("TextLabel", gui)
label.Size = UDim2.new(0, 280, 0, 40)
label.Position = UDim2.new(0.5, -140, 0.15, 0)
label.TextSize = 18

local count, found, tried = 0, 0, {}
for z = 30000, -49900, -1000 do
    label.Text = "Ketemu " .. found .. " | Ambil " .. count .. " | " .. math.floor((30000 - z) / 799) .. "%"
    root.Anchored = true
    root.CFrame = CFrame.new(0, 60, z)
    task.wait(1)
    for _, b in ipairs(workspace:GetDescendants()) do
        if b.Name == "Bond" and (b:IsA("Model") or b:IsA("BasePart")) and not tried[b] then
            tried[b] = true
            found += 1
            print("BOND:", b:GetFullName())
            root.CFrame = b:GetPivot() + Vector3.new(0, 4, 0)
            task.wait(0.5)
            if remote then remote:FireServer(b) end
            local p = b:FindFirstChildWhichIsA("ProximityPrompt", true)
            if p then fireproximityprompt(p) end
            task.wait(0.5)
            if not b:IsDescendantOf(workspace) then count += 1 end
        end
    end
end
root.Anchored = false
label.Text = "Selesai | Ketemu " .. found .. " | Ambil " .. count
