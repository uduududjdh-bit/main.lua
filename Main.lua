local Players = game:GetService("Players") 
local RunService = game:GetService("RunService") 
local Workspace = game:GetService("Workspace") 
local CoreGui = game:GetService("CoreGui") 
local UserInputService = game:GetService("UserInputService") 

local plr = Players.LocalPlayer 
local WS = Workspace 
local Run = RunService 

-- Mobile-safe character retrieval 
local function getRoot() 
    local char = plr.Character or plr.CharacterAdded:Wait() 
    return char:WaitForChild("HumanoidRootPart", 10), char:WaitForChild("Humanoid", 10) 
end 

-- UI Container Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ExploitGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local container = Instance.new("Frame")
container.Name = "Container"
container.Size = UDim2.new(0, 300, 0, 400)
container.Position = UDim2.new(0.5, -150, 0.5, -200)
container.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
container.Parent = screenGui

-- Style Function
local function style(btn, text)
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
end

-- Buttons Setup 
local espBtn = Instance.new("TextButton", container); style(espBtn, "Player ESP: OFF") 
local flyBtn = Instance.new("TextButton", container); style(flyBtn, "Fly: OFF") 
local auraBtn = Instance.new("TextButton", container); style(auraBtn, "Kill Aura: OFF") 
local autoFarmBtn = Instance.new("TextButton", container); style(autoFarmBtn, "Auto Farm: OFF") 
local moneyBtn = Instance.new("TextButton", container); style(moneyBtn, "Inf Money Loop: OFF") 
local dodgeBtn = Instance.new("TextButton", container); style(dodgeBtn, "Auto Dodge: OFF") 
local hitboxBtn = Instance.new("TextButton", container); style(hitboxBtn, "Hitbox: Normal") 
local speedBtn = Instance.new("TextButton", container); style(speedBtn, "WalkSpeed: 16") 

local espEnabled = false; local flyEnabled = false; local auraEnabled = false; local farmEnabled = false 
local moneyEnabled = false; local dodgeEnabled = false; local hitboxMode = "Normal"; local speedState = 16 

local flyConn; local auraConn; local farmConn; local moneyConn; local dodgeConn; local speedConn 
local flySpeed = 75 

-- AUTO-DODGE (Fixed Syntax Closure) 
dodgeBtn.MouseButton1Click:Connect(function() 
    dodgeEnabled = not dodgeEnabled 
    dodgeBtn.Text = "Auto Dodge: " .. (dodgeEnabled and "ON" or "OFF") 
    dodgeBtn.BackgroundColor3 = dodgeEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(25,25,25) 
    if dodgeEnabled then 
        local lastDodge = 0 
        dodgeConn = Run.Heartbeat:Connect(function() 
            local root, hum = getRoot() 
            if not root or not hum or os.clock() - lastDodge < 0.4 then return end 
            for _, p in ipairs(Players:GetPlayers()) do 
                if p ~= plr and p.Character then 
                    local tRoot = p.Character:FindFirstChild("HumanoidRootPart") 
                    local tHum = p.Character:FindFirstChildOfClass("Humanoid") 
                    if tRoot and tHum and (tRoot.Position - root.Position).Magnitude < 15 then 
                        local animator = tHum:FindFirstChildOfClass("Animator") 
                        if animator then 
                            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do 
                                local animName = string.lower(track.Name) 
                                if track.Speed > 0 and (string.find(animName, "attack") or string.find(animName, "swing") or string.find(animName, "slash")) then 
                                    local escapeDirection = (root.Position - tRoot.Position).Unit 
                                    if escapeDirection.Magnitude == 0 then escapeDirection = Vector3.new(1,0,0) end 
                                    root.AssemblyLinearVelocity = (escapeDirection * 85) + Vector3.new(0, 15, 0) 
                                    lastDodge = os.clock() 
                                    return 
                                end 
                            end 
                        end 
                    end 
                end 
            end 
            for _, v in ipairs(WS:GetChildren()) do 
                if v:IsA("BasePart") and (v.Position - root.Position).Magnitude < 22 then 
                    if v.AssemblyLinearVelocity.Magnitude > 35 and (v.Position + v.AssemblyLinearVelocity.Unit - root.Position).Magnitude < (v.Position - root.Position).Magnitude then 
                        local dodgeDir = root.CFrame.RightVector * (math.random(0, 1) == 0 and 75 or -75) 
                        root.AssemblyLinearVelocity = dodgeDir + Vector3.new(0, 10, 0) 
                        lastDodge = os.clock() 
                        break 
                    end 
                end 
            end 
        end) 
    else 
        if dodgeConn then dodgeConn:Disconnect() end 
    end 
end) 

-- AUTO FARM ENGINE (Newly Implemented) 
autoFarmBtn.MouseButton1Click:Connect(function() 
    farmEnabled = not farmEnabled 
    autoFarmBtn.Text = "Auto Farm: " .. (farmEnabled and "ON" or "OFF") 
    autoFarmBtn.BackgroundColor3 = farmEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(25,25,25) 
    if farmEnabled then 
        farmConn = Run.Heartbeat:Connect(function() 
            local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") 
            if not root then return end 
            for _, v in ipairs(WS:GetDescendants()) do 
                if v:IsA("BasePart") and (v.Name == "Mob" or v.Name == "Enemy" or v:GetAttribute("Enemy")) then 
                    local hum = v.Parent:FindFirstChildOfClass("Humanoid") or v:FindFirstChildOfClass("Humanoid") 
                    if hum and hum.Health > 0 then 
                        root.CFrame = v.CFrame * CFrame.new(0, 0, 3) -- Teleports safely behind targets 
                        break 
                    end 
                end 
            end 
        end) 
    else 
        if farmConn then farmConn:Disconnect() end 
    end 
end) 

-- HITBOX MODIFIER (Fixed Loop) 
hitboxBtn.MouseButton1Click:Connect(function() 
    if hitboxMode == "Normal" then 
        hitboxMode = "Big" 
        hitboxBtn.Text = "Hitbox: Big (25)" 
        hitboxBtn.BackgroundColor3 = Color3.fromRGB(0,170,0) 
    else 
        hitboxMode = "Normal" 
        hitboxBtn.Text = "Hitbox: Normal" 
        hitboxBtn.BackgroundColor3 = Color3.fromRGB(25,25,25) 
    end 
    
    task.spawn(function() 
        while hitboxMode ~= "Normal" do 
            task.wait(0.5)
            for _, p in ipairs(Players:GetPlayers()) do 
                if p ~= plr and p.Character then 
                    local root = p.Character:FindFirstChild("HumanoidRootPart") 
                    if root then root.Size = Vector3.new(25, 25, 25); root.Transparency = 0.7; root.CanCollide = false end 
                end 
            end 
        end 
    end) 
end) 

-- WALKSPEED ADJUSTER (Newly Implemented) 
speedBtn.MouseButton1Click:Connect(function() 
    if speedState == 16 then speedState = 50 elseif speedState == 50 then speedState = 120 else speedState = 16 end 
    speedBtn.Text = "WalkSpeed: " .. tostring(speedState) 
    speedBtn.BackgroundColor3 = speedState ~= 16 and Color3.fromRGB(0,170,0) or Color3.fromRGB(25,25,25) 
    
    if speedConn then speedConn:Disconnect() end 
    if speedState ~= 16 then 
        speedConn = Run.Heartbeat:Connect(function() 
            local _, hum = getRoot() 
            if hum then hum.WalkSpeed = speedState end 
        end) 
    else 
        local _, hum = getRoot() 
        if hum then hum.WalkSpeed = 16 end 
    end 
end)

-- Cleanup on character death
plr.CharacterAdded:Connect(function()
    if flyConn then flyConn:Disconnect() end
    if auraConn then auraConn:Disconnect() end
    if farmConn then farmConn:Disconnect() end
    if dodgeConn then dodgeConn:Disconnect() end
    if speedConn then speedConn:Disconnect() end
    if moneyConn then moneyConn:Disconnect() end
end)
