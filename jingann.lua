-- LocalScript di StarterPlayerScripts (UI + Client Logic)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Tunggu Remotes
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local retrieveData = remotes:WaitForChild("retrieveData")
local claimExclusive = remotes:WaitForChild("ClaimExclusive")

-- ========== ANTI-AFK SYSTEM (20 Menit) ==========
local VirtualUser = game:GetService("VirtualUser")

-- Prevent AFK kick dengan VirtualUser
player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
    print("[Anti-AFK] Prevented kick at " .. os.date("%X"))
end)

print("[Anti-AFK] System Active - You won't be kicked for 20+ minutes of inactivity")
-- ================================================

-- Buat UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoClaimUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0.28, 0, 0.35, 0)  -- Sedikit lebih tinggi untuk info AFK
mainFrame.Position = UDim2.new(0.36, 0, 0.32, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = mainFrame

-- Title
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0.2, 0)
title.BackgroundTransparency = 1
title.Text = "🛒 AUTO CLAIM EXCLUSIVE"
title.TextColor3 = Color3.fromRGB(255, 215, 0)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- Anti-AFK Indicator
local afkIndicator = Instance.new("TextLabel")
afkIndicator.Name = "AFKIndicator"
afkIndicator.Size = UDim2.new(0.9, 0, 0.12, 0)
afkIndicator.Position = UDim2.new(0.05, 0, 0.22, 0)
afkIndicator.BackgroundColor3 = Color3.fromRGB(40, 100, 40)
afkIndicator.Text = "🛡️ Anti-AFK: ACTIVE"
afkIndicator.TextColor3 = Color3.fromRGB(100, 255, 100)
afkIndicator.TextScaled = true
afkIndicator.Font = Enum.Font.Gotham
afkIndicator.Parent = mainFrame

local afkCorner = Instance.new("UICorner")
afkCorner.CornerRadius = UDim.new(0, 8)
afkCorner.Parent = afkIndicator

-- Toggle Button
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0.85, 0, 0.25, 0)
toggleButton.Position = UDim2.new(0.075, 0, 0.38, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
toggleButton.Text = "OFF"
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.TextScaled = true
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = mainFrame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 10)
buttonCorner.Parent = toggleButton

-- Status + Log
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(0.9, 0, 0.13, 0)
statusLabel.Position = UDim2.new(0.05, 0, 0.68, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: OFF"
statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

-- Log Label
local logLabel = Instance.new("TextLabel")
logLabel.Name = "LogLabel"
logLabel.Size = UDim2.new(0.9, 0, 0.13, 0)
logLabel.Position = UDim2.new(0.05, 0, 0.82, 0)
logLabel.BackgroundTransparency = 1
logLabel.Text = "Ready..."
logLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
logLabel.TextScaled = true
logLabel.Font = Enum.Font.Gotham
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.Parent = mainFrame

-- Variables
local isEnabled = false
local connection
local claimCount = 0

-- Auto claim function
local function autoClaim()
    pcall(function()
        retrieveData:InvokeServer()  -- Retrieve data first
        claimExclusive:FireServer()  -- Claim exclusive reward
        claimCount = claimCount + 1
        logLabel.Text = "Claim #" .. claimCount .. " - Success!"
        logLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
    end)
end

-- Animate toggle
local function animateToggle(enable)
    local targetColor = enable and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(220, 50, 50)
    local targetText = enable and "ON" or "OFF"
    local statusText = enable and "Status: ON (Auto Claim Aktif)" or "Status: OFF"
    
    local tween = TweenService:Create(toggleButton, 
        TweenInfo.new(0.4, Enum.EasingStyle.Back), 
        {BackgroundColor3 = targetColor}
    )
    
    toggleButton.Text = targetText
    statusLabel.Text = statusText
    statusLabel.TextColor3 = enable and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    
    tween:Play()
end

-- Toggle button
toggleButton.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled
    
    if isEnabled then
        -- Start auto claim setiap 2 detik
        connection = RunService.Heartbeat:Connect(function()
            if tick() % 2 < 0.05 then
                autoClaim()
            end
        end)
    else
        -- Stop
        if connection then
            connection:Disconnect()
            connection = nil
        end
        logLabel.Text = "Stopped - Total: " .. claimCount
    end
    
    animateToggle(isEnabled)
end)

-- Drag functionality
local dragging, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, 
            startPos.X.Offset + delta.X, 
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y)
    end
end)

mainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Optional: Visual feedback setiap anti-AFK trigger
spawn(function()
    local lastIdleTime = tick()
    player.Idled:Connect(function()
        lastIdleTime = tick()
        -- Flash indicator untuk show bahwa anti-AFK bekerja
        afkIndicator.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
        wait(0.3)
        afkIndicator.BackgroundColor3 = Color3.fromRGB(40, 100, 40)
    end)
end)