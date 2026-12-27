local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
if not game:IsLoaded() then game.Loaded:Wait() end
local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart", 30)
task.wait(3)

local q = queue_on_teleport or queueonteleport
local URL = "https://raw.githubusercontent.com/watieko265-create/Deadrails/refs/heads/main/autobond.lua"

local zones = workspace:FindFirstChild("TeleportZones")
if zones then
    if q then q('loadstring(game:HttpGet("'..URL..'"))()') end
    local create = RS:FindFirstChild("CreatePartyClient", true)
    if not create then warn("CreatePartyClient tidak ada, buat party manual") return end
    for _, z in ipairs(zones:GetChildren()) do
        local label = z:FindFirstChild("StateLabel", true)
        local box = z:FindFirstChild("ZoneContainer")
        if label and box and (label.Text:find("Waiting") or label.Text:find("Menunggu")) then
            print("Masuk zona lobi")
            root.CFrame = box.CFrame
            task.wait(1.5)
            create:FireServer({maxPlayers = 1})
            return
        end
    end
    warn("Tidak ada zona kosong, jalankan lagi")
    return
end

local remote = RS:FindFirstChild("C_ActivateObject", true)
if not remote then
    for _, r in ipairs(RS:GetDescendants()) do
        if r:IsA("RemoteEvent") then print("REMOTE:", r:GetFullName()) end
    end
    warn("Remote ambil Bond tidak ditemukan")
    return
end

local count, tried = 0, {}
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false
local label = Instance.new("TextLabel", gui)
label.Size = UDim2.new(0, 260, 0, 40)
label.Position = UDim2.new(0.5, -130, 0.15, 0)
label.TextSize = 18

for z = 30000, -49900, -1000 do
    label.Text = "Bond: " .. count .. " | " .. math.floor((30000 - z) / 799) .. "%"
    root.Anchored = true
    root.CFrame = CFrame.new(0, 60, z)
    task.wait(1)
    local items = workspace:FindFirstChild("RuntimeItems")
    for _, b in ipairs(items and items:GetChildren() or {}) do
        if b.Name == "Bond" and not tried[b] then
            tried[b] = true
            root.CFrame = b:GetPivot() + Vector3.new(0, 4, 0)
            task.wait(0.5)
            local start = os.clock()
            while b.Parent and os.clock() - start < 1.5 do
                remote:FireServer(b)
                task.wait(0.1)
            end
            if not b.Parent then count += 1 end
        end
    end
end
root.Anchored = false
label.Text = "Selesai | Bond: " .. count
