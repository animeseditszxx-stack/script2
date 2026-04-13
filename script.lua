--[[
    Arsenal Script By Toddyx
]]

-- Serviços
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Cam = game.Workspace.CurrentCamera
local localPlayer = Players.LocalPlayer

-- FOV Ring V1
local FOVring = Drawing.new("Circle")
FOVring.Visible = false
FOVring.Thickness = 2
FOVring.Color = Color3.fromRGB(255, 0, 0)
FOVring.Filled = false
FOVring.Radius = 100
FOVring.Position = Cam.ViewportSize / 2

-- FOV Ring V2
local FOVring2 = Drawing.new("Circle")
FOVring2.Visible = false
FOVring2.Thickness = 2
FOVring2.Color = Color3.fromRGB(0, 255, 0)
FOVring2.Filled = false
FOVring2.Radius = 100
FOVring2.Position = Cam.ViewportSize / 2

RunService:BindToRenderStep("FOVUpdate", 1, function()
    FOVring.Position = Cam.ViewportSize / 2
    FOVring2.Position = Cam.ViewportSize / 2
end)

-- Crosshair
local crosshairLines = {}
local crosshairEnabled = false
local crosshairColor = Color3.fromRGB(255, 255, 255)
local crosshairSize = 10
local crosshairThickness = 2
local crosshairGap = 5

local function updateCrosshair()
    for _, l in pairs(crosshairLines) do l:Remove() end
    crosshairLines = {}
    if not crosshairEnabled then return end
    local cx = Cam.ViewportSize.X / 2
    local cy = Cam.ViewportSize.Y / 2
    local lines = {
        {Vector2.new(cx - crosshairSize - crosshairGap, cy), Vector2.new(cx - crosshairGap, cy)},
        {Vector2.new(cx + crosshairGap, cy), Vector2.new(cx + crosshairSize + crosshairGap, cy)},
        {Vector2.new(cx, cy - crosshairSize - crosshairGap), Vector2.new(cx, cy - crosshairGap)},
        {Vector2.new(cx, cy + crosshairGap), Vector2.new(cx, cy + crosshairSize + crosshairGap)},
    }
    for _, l in pairs(lines) do
        local line = Drawing.new("Line")
        line.From = l[1]
        line.To = l[2]
        line.Color = crosshairColor
        line.Thickness = crosshairThickness
        line.Visible = true
        table.insert(crosshairLines, line)
    end
end

-- FPS Counter
local fpsLabel = Drawing.new("Text")
fpsLabel.Visible = false
fpsLabel.Size = 16
fpsLabel.Color = Color3.fromRGB(255, 255, 255)
fpsLabel.Outline = true
fpsLabel.Position = Vector2.new(10, 10)

-- Session Timer
local sessionStart = os.time()
local timerLabel = Drawing.new("Text")
timerLabel.Visible = false
timerLabel.Size = 16
timerLabel.Color = Color3.fromRGB(255, 255, 255)
timerLabel.Outline = true
timerLabel.Position = Vector2.new(10, 30)

-- Fullbright
local originalBrightness = Lighting.Brightness
local originalAmbient = Lighting.Ambient
local originalOutdoor = Lighting.OutdoorAmbient

local function enableFullbright()
    Lighting.Brightness = 10
    Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
end

local function disableFullbright()
    Lighting.Brightness = originalBrightness
    Lighting.Ambient = originalAmbient
    Lighting.OutdoorAmbient = originalOutdoor
end

-- Skeleton ESP
local skeletonLines = {}
local skeletonEnabled = false
local skeletonColor = Color3.fromRGB(255, 255, 255)

local BONES = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
}

local function clearSkeleton()
    for _, line in pairs(skeletonLines) do line:Remove() end
    skeletonLines = {}
end

local function isEnemy(player)
    return player.Team ~= localPlayer.Team
end

local function updateSkeleton()
    clearSkeleton()
    if not skeletonEnabled then return end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and isEnemy(player) then
            local char = player.Character
            for _, bone in pairs(BONES) do
                local p0 = char:FindFirstChild(bone[1])
                local p1 = char:FindFirstChild(bone[2])
                if p0 and p1 then
                    local pos0, vis0 = Cam:WorldToViewportPoint(p0.Position)
                    local pos1, vis1 = Cam:WorldToViewportPoint(p1.Position)
                    if vis0 and vis1 then
                        local line = Drawing.new("Line")
                        line.From = Vector2.new(pos0.X, pos0.Y)
                        line.To = Vector2.new(pos1.X, pos1.Y)
                        line.Color = skeletonColor
                        line.Thickness = 1.5
                        line.Visible = true
                        table.insert(skeletonLines, line)
                    end
                end
            end
        end
    end
end

-- Health Bar ESP
local healthBars = {}
local healthBarEnabled = false

local function clearHealthBars()
    for _, bar in pairs(healthBars) do
        if bar.bg then bar.bg:Remove() end
        if bar.fill then bar.fill:Remove() end
    end
    healthBars = {}
end

local function updateHealthBars()
    clearHealthBars()
    if not healthBarEnabled then return end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and isEnemy(player) then
            local char = player.Character
            local hum = char:FindFirstChild("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hum and hrp then
                local pos, vis = Cam:WorldToViewportPoint(hrp.Position)
                if vis then
                    local healthPct = hum.Health / hum.MaxHealth
                    local barHeight = 40
                    local barWidth = 5
                    local x = pos.X - 20
                    local y = pos.Y - barHeight / 2

                    local bg = Drawing.new("Square")
                    bg.Size = Vector2.new(barWidth, barHeight)
                    bg.Position = Vector2.new(x, y)
                    bg.Color = Color3.fromRGB(0, 0, 0)
                    bg.Filled = true
                    bg.Visible = true
                    bg.Transparency = 0.5

                    local fill = Drawing.new("Square")
                    fill.Size = Vector2.new(barWidth, barHeight * healthPct)
                    fill.Position = Vector2.new(x, y + barHeight * (1 - healthPct))
                    fill.Color = Color3.fromRGB(0, 255 * healthPct, 0)
                    fill.Filled = true
                    fill.Visible = true

                    table.insert(healthBars, {bg = bg, fill = fill})
                end
            end
        end
    end
end

-- Radar
local radarEnabled = false
local radarDots = {}
local radarSize = 150
local radarRange = 100

local function clearRadar()
    for _, dot in pairs(radarDots) do dot:Remove() end
    radarDots = {}
end

local function updateRadar()
    clearRadar()
    if not radarEnabled then return end
    local cx = Cam.ViewportSize.X - radarSize / 2 - 10
    local cy = radarSize / 2 + 10
    local bg = Drawing.new("Circle")
    bg.Position = Vector2.new(cx, cy)
    bg.Radius = radarSize / 2
    bg.Color = Color3.fromRGB(0, 0, 0)
    bg.Transparency = 0.5
    bg.Filled = true
    bg.Visible = true
    table.insert(radarDots, bg)
    local border = Drawing.new("Circle")
    border.Position = Vector2.new(cx, cy)
    border.Radius = radarSize / 2
    border.Color = Color3.fromRGB(255, 255, 255)
    border.Thickness = 1
    border.Filled = false
    border.Visible = true
    table.insert(radarDots, border)
    local myHRP = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and isEnemy(player) then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local delta = hrp.Position - myHRP.Position
                local dist = delta.Magnitude
                if dist <= radarRange then
                    local angle = math.atan2(delta.Z, delta.X)
                    local camAngle = math.atan2(Cam.CFrame.LookVector.Z, Cam.CFrame.LookVector.X)
                    local relAngle = angle - camAngle
                    local scale = (dist / radarRange) * (radarSize / 2)
                    local dotX = cx + math.cos(relAngle) * scale
                    local dotY = cy + math.sin(relAngle) * scale
                    local dot = Drawing.new("Circle")
                    dot.Position = Vector2.new(dotX, dotY)
                    dot.Radius = 4
                    dot.Color = Color3.fromRGB(255, 0, 0)
                    dot.Filled = true
                    dot.Visible = true
                    table.insert(radarDots, dot)
                end
            end
        end
    end
end

-- Noclip
local noclipEnabled = false
RunService.Stepped:Connect(function()
    if noclipEnabled and localPlayer.Character then
        for _, part in pairs(localPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- Anti Ragdoll
local antiRagdollEnabled = false
RunService.Heartbeat:Connect(function()
    if antiRagdollEnabled and localPlayer.Character then
        local hum = localPlayer.Character:FindFirstChild("Humanoid")
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        end
    end
end)

-- Dash
local dashCooldown = false
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Q and not dashCooldown then
        local char = localPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            dashCooldown = true
            hrp.Velocity = hrp.CFrame.LookVector * 100
            task.wait(0.5)
            dashCooldown = false
        end
    end
end)

-- Kill Notification
local killNotifEnabled = false

-- Hitbox com team check
local hitboxEnabled = false
local hitboxTeamCheck = true
local originalSizes = {}

local function applyHitbox()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            if hitboxTeamCheck and not isEnemy(player) then continue end
            local parts = {"RightUpperLeg", "LeftUpperLeg", "HeadHB", "HumanoidRootPart"}
            for _, partName in pairs(parts) do
                local part = player.Character:FindFirstChild(partName)
                if part then
                    if not originalSizes[player.Name] then
                        originalSizes[player.Name] = {}
                    end
                    if not originalSizes[player.Name][partName] then
                        originalSizes[player.Name][partName] = part.Size
                    end
                    part.CanCollide = false
                    part.Transparency = 0.75
                    part.Size = Vector3.new(21, 21, 21)
                end
            end
        end
    end
end

local function removeHitbox()
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and originalSizes[player.Name] then
            for partName, origSize in pairs(originalSizes[player.Name]) do
                local part = player.Character:FindFirstChild(partName)
                if part then
                    part.Size = origSize
                    part.Transparency = 0
                end
            end
        end
    end
    originalSizes = {}
end

-- RenderStepped geral
local lastTime = tick()
RunService.RenderStepped:Connect(function()
    -- FPS
    if fpsLabel.Visible then
        local now = tick()
        local fps = math.floor(1 / (now - lastTime))
        lastTime = now
        fpsLabel.Text = "FPS: " .. fps
    end
    -- Timer
    if timerLabel.Visible then
        local elapsed = os.time() - sessionStart
        local mins = math.floor(elapsed / 60)
        local secs = elapsed % 60
        timerLabel.Text = string.format("Sessão: %02d:%02d", mins, secs)
    end
    -- Crosshair
    if crosshairEnabled then updateCrosshair() end
    -- Skeleton
    if skeletonEnabled then updateSkeleton() end
    -- Health Bars
    if healthBarEnabled then updateHealthBars() end
    -- Radar
    if radarEnabled then updateRadar() end
    -- Hitbox loop
    if hitboxEnabled then applyHitbox() end
end)

-- Carregar Rayfield
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Arsenal Script By Toddyx",
    LoadingTitle = "Arsenal Script",
    LoadingSubtitle = "By Toddyx",
    Theme = "Default",
    DisableRayfieldPrompts = true,
    DisableBuildWarnings = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "ArsenalScript",
        FileName = "Config"
    },
    KeySystem = false,
})

-- ========================
-- ABA: Main
-- ========================
local MainTab = Window:CreateTab("Main", "home")
MainTab:CreateSection("Arsenal Script")
MainTab:CreateLabel("Status: Undetected")
MainTab:CreateLabel("By Toddyx")

MainTab:CreateButton({
    Name = "Discord",
    Callback = function()
        setclipboard("discord.gg/M2dHpEQy")
        Rayfield:Notify({ Title = "Discord", Content = "Link copiado!", Duration = 3 })
    end,
})

-- ========================
-- ABA: Combat
-- ========================
local CombatTab = Window:CreateTab("Combat", "sword")
CombatTab:CreateSection("Aim")

-- FOV Aimbot
local aimbotEnabled = false
local aimbotFOV = 100
local aimbotSmooth = 0.1

local function getClosestPlayerInFOV()
    local closest = nil
    local closestDist = math.huge
    local center = Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2)
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and isEnemy(player) then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local pos, vis = Cam:WorldToViewportPoint(head.Position)
                if vis then
                    local screenPos = Vector2.new(pos.X, pos.Y)
                    local dist = (screenPos - center).Magnitude
                    if dist <= aimbotFOV and dist < closestDist then
                        closestDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if aimbotEnabled and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestPlayerInFOV()
        if target and target.Character then
            local head = target.Character:FindFirstChild("Head")
            if head then
                local targetCF = CFrame.new(Cam.CFrame.Position, head.Position)
                Cam.CFrame = Cam.CFrame:Lerp(targetCF, aimbotSmooth)
            end
        end
    end
end)

CombatTab:CreateToggle({
    Name = "FOV Aimbot (Segurar Click Direito)",
    CurrentValue = false,
    Flag = "AimbotEnabled",
    Callback = function(Value)
        aimbotEnabled = Value
        Rayfield:Notify({ Title = "Aimbot", Content = Value and "Ativado! Segure click direito." or "Desativado!", Duration = 3 })
    end,
})

CombatTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {10, 300},
    Increment = 5,
    Suffix = "px",
    CurrentValue = 100,
    Flag = "AimbotFOV",
    Callback = function(Value) aimbotFOV = Value end,
})

CombatTab:CreateSlider({
    Name = "Aimbot Smooth",
    Range = {1, 10},
    Increment = 1,
    Suffix = "x",
    CurrentValue = 1,
    Flag = "AimbotSmooth",
    Callback = function(Value) aimbotSmooth = Value / 10 end,
})

CombatTab:CreateSection("Hitbox")

CombatTab:CreateToggle({
    Name = "Better Aim (Hitbox)",
    CurrentValue = false,
    Flag = "HitboxEnabled",
    Callback = function(Value)
        hitboxEnabled = Value
        if not Value then removeHitbox() end
        Rayfield:Notify({ Title = "Hitbox", Content = Value and "Ativado!" or "Desativado!", Duration = 3 })
    end,
})

CombatTab:CreateToggle({
    Name = "Team Check Hitbox",
    CurrentValue = true,
    Flag = "HitboxTeamCheck",
    Callback = function(Value)
        hitboxTeamCheck = Value
        if not Value then removeHitbox() end
    end,
})

CombatTab:CreateSection("Gun Mods")

CombatTab:CreateButton({
    Name = "Inf Ammo",
    Callback = function()
        task.spawn(function()
            while task.wait() do
                local gui = localPlayer.PlayerGui
                local guiMain = gui:FindFirstChild("GUI")
                if guiMain then
                    local client = guiMain:FindFirstChild("Client")
                    local vars = client and client:FindFirstChild("Variables")
                    if vars then
                        if vars:FindFirstChild("ammocount") then vars.ammocount.Value = 999 end
                        if vars:FindFirstChild("ammocount2") then vars.ammocount2.Value = 999 end
                    end
                end
            end
        end)
        Rayfield:Notify({ Title = "Inf Ammo", Content = "Ativado!", Duration = 3 })
    end,
})

CombatTab:CreateButton({
    Name = "Gun Mods (Fire Rate)",
    Callback = function()
        local rs = game.ReplicatedStorage
        if rs:FindFirstChild("Weapons") then
            for _, v in pairs(rs.Weapons:GetDescendants()) do
                if v.Name == "FireRate" then v.Value = 0.05 end
            end
        end
        Rayfield:Notify({ Title = "Gun Mods", Content = "Fire rate aplicado!", Duration = 3 })
    end,
})

-- ========================
-- ABA: Player
-- ========================
local PlayerTab = Window:CreateTab("Player", "user")
PlayerTab:CreateSection("Movement")

local wsValue = 16
local jpValue = 50
local flySpeed = 50
local flyEnabled = false
local flyConnection = nil
local wsEnabled = false
local jpEnabled = false

local function stopFly()
    flyEnabled = false
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
    local char = localPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if hrp then
            -- CORRIGIDO: zera velocidade ao parar
            local bv = hrp:FindFirstChild("FlyBodyVelocity")
            local bg = hrp:FindFirstChild("FlyBodyGyro")
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
        if hum then hum.PlatformStand = false end
    end
end

local function startFly()
    local char = localPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end
    hum.PlatformStand = true

    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyBodyGyro"
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.D = 100 -- CORRIGIDO: damping para parar suavemente
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp

    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyBodyVelocity"
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.P = 1000 -- CORRIGIDO: força de resposta
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = hrp

    flyEnabled = true
    flyConnection = RunService.RenderStepped:Connect(function()
        if not flyEnabled then return end
        local char2 = localPlayer.Character
        if not char2 then return end
        local hrp2 = char2:FindFirstChild("HumanoidRootPart")
        local bg2 = hrp2 and hrp2:FindFirstChild("FlyBodyGyro")
        local bv2 = hrp2 and hrp2:FindFirstChild("FlyBodyVelocity")
        if not hrp2 or not bg2 or not bv2 then return end

        local moveVec = Vector3.new(0, 0, 0)
        local camCF = Cam.CFrame

        if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec = moveVec - Vector3.new(0, 1, 0) end

        -- CORRIGIDO: para completamente quando nenhuma tecla pressionada
        if moveVec.Magnitude > 0 then
            bv2.Velocity = moveVec.Unit * flySpeed
        else
            bv2.Velocity = Vector3.new(0, 0, 0)
        end

        bg2.CFrame = CFrame.new(hrp2.Position, hrp2.Position + camCF.LookVector)
    end)
end

PlayerTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "FlyEnabled",
    Callback = function(Value)
        if Value then startFly() else stopFly() end
        Rayfield:Notify({ Title = "Fly", Content = Value and "WASD + Space/Shift" or "Desativado!", Duration = 3 })
    end,
})

PlayerTab:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 300},
    Increment = 5,
    Suffix = "Speed",
    CurrentValue = 50,
    Flag = "FlySpeed",
    Callback = function(Value) flySpeed = Value end,
})

PlayerTab:CreateToggle({
    Name = "Walk Speed",
    CurrentValue = false,
    Flag = "WSEnabled",
    Callback = function(Value)
        wsEnabled = Value
        if not Value then
            local char = localPlayer.Character
            if char and char:FindFirstChild("Humanoid") then char.Humanoid.WalkSpeed = 16 end
        end
    end,
})

PlayerTab:CreateSlider({
    Name = "Walk Speed Value",
    Range = {16, 500},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(Value) wsValue = Value end,
})

PlayerTab:CreateToggle({
    Name = "Jump Power",
    CurrentValue = false,
    Flag = "JPEnabled",
    Callback = function(Value)
        jpEnabled = Value
        if not Value then
            local char = localPlayer.Character
            if char and char:FindFirstChild("Humanoid") then char.Humanoid.JumpPower = 50 end
        end
    end,
})

PlayerTab:CreateSlider({
    Name = "Jump Power Value",
    Range = {50, 500},
    Increment = 1,
    Suffix = "Power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(Value) jpValue = Value end,
})

PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "NoclipEnabled",
    Callback = function(Value)
        noclipEnabled = Value
        Rayfield:Notify({ Title = "Noclip", Content = Value and "Ativado!" or "Desativado!", Duration = 3 })
    end,
})

PlayerTab:CreateToggle({
    Name = "Anti-Ragdoll",
    CurrentValue = false,
    Flag = "AntiRagdoll",
    Callback = function(Value)
        antiRagdollEnabled = Value
        Rayfield:Notify({ Title = "Anti-Ragdoll", Content = Value and "Ativado!" or "Desativado!", Duration = 3 })
    end,
})

PlayerTab:CreateLabel("Dash: Pressione Q para dar dash")

RunService.Heartbeat:Connect(function()
    local char = localPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then
        if wsEnabled then hum.WalkSpeed = wsValue end
        if jpEnabled then hum.JumpPower = jpValue end
    end
end)

localPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid")
    task.wait(0.5)
    if wsEnabled then hum.WalkSpeed = wsValue end
    if jpEnabled then hum.JumpPower = jpValue end
    if flyEnabled then task.wait(0.5) startFly() end
end)

-- ========================
-- ABA: Visuals
-- ========================
local VisualsTab = Window:CreateTab("Visuals", "eye")
VisualsTab:CreateSection("ESP")

local ESP = loadstring(game:HttpGet("https://kiriot22.com/releases/ESP.lua"))()
ESP:Toggle(true)
ESP.Players = false
ESP.Tracers = false
ESP.Boxes = false
ESP.Names = false
ESP.TeamColor = false
ESP.TeamMates = false

VisualsTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "ESPEnabled",
    Callback = function(Value)
        ESP.Players = Value
        ESP:Toggle(Value)
    end,
})

VisualsTab:CreateToggle({
    Name = "Boxes ESP",
    CurrentValue = false,
    Flag = "ESPBoxes",
    Callback = function(Value) ESP.Boxes = Value end,
})

VisualsTab:CreateToggle({
    Name = "Tracers ESP",
    CurrentValue = false,
    Flag = "ESPTracers",
    Callback = function(Value) ESP.Tracers = Value end,
})

VisualsTab:CreateToggle({
    Name = "Name ESP",
    CurrentValue = false,
    Flag = "ESPNames",
    Callback = function(Value) ESP.Names = Value end,
})

VisualsTab:CreateToggle({
    Name = "Skeleton ESP",
    CurrentValue = false,
    Flag = "ESPSkeleton",
    Callback = function(Value)
        skeletonEnabled = Value
        if not Value then clearSkeleton() end
    end,
})

VisualsTab:CreateToggle({
    Name = "Health Bar ESP",
    CurrentValue = false,
    Flag = "ESPHealthBar",
    Callback = function(Value)
        healthBarEnabled = Value
        if not Value then clearHealthBars() end
    end,
})

VisualsTab:CreateToggle({
    Name = "Team Check (Só Inimigos)",
    CurrentValue = true,
    Flag = "ESPTeamCheck",
    Callback = function(Value)
        ESP.TeamMates = not Value
        ESP.TeamColor = not Value
    end,
})

VisualsTab:CreateColorPicker({
    Name = "ESP Color",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "ESPColor",
    Callback = function(Value) ESP.Color = Value end,
})

VisualsTab:CreateColorPicker({
    Name = "Skeleton Color",
    Color = Color3.fromRGB(255, 255, 255),
    Flag = "SkeletonColor",
    Callback = function(Value) skeletonColor = Value end,
})

VisualsTab:CreateSection("FOV V1")

VisualsTab:CreateToggle({
    Name = "Draw FOV V1",
    CurrentValue = false,
    Flag = "DrawFOV",
    Callback = function(Value) FOVring.Visible = Value end,
})

VisualsTab:CreateToggle({
    Name = "Filled FOV V1",
    CurrentValue = false,
    Flag = "FilledFOV",
    Callback = function(Value) FOVring.Filled = Value end,
})

VisualsTab:CreateSlider({
    Name = "FOV V1 Radius",
    Range = {40, 300},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 100,
    Flag = "FOVRadius",
    Callback = function(Value) FOVring.Radius = Value end,
})

VisualsTab:CreateColorPicker({
    Name = "FOV V1 Color",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "FOVColor",
    Callback = function(Value) FOVring.Color = Value end,
})

VisualsTab:CreateSection("FOV V2")

VisualsTab:CreateToggle({
    Name = "Draw FOV V2",
    CurrentValue = false,
    Flag = "DrawFOV2",
    Callback = function(Value) FOVring2.Visible = Value end,
})

VisualsTab:CreateToggle({
    Name = "Filled FOV V2",
    CurrentValue = false,
    Flag = "FilledFOV2",
    Callback = function(Value) FOVring2.Filled = Value end,
})

VisualsTab:CreateSlider({
    Name = "FOV V2 Radius",
    Range = {40, 300},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 100,
    Flag = "FOVRadius2",
    Callback = function(Value) FOVring2.Radius = Value end,
})

VisualsTab:CreateSlider({
    Name = "FOV V2 Thickness",
    Range = {1, 10},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 2,
    Flag = "FOVThickness2",
    Callback = function(Value) FOVring2.Thickness = Value end,
})

VisualsTab:CreateColorPicker({
    Name = "FOV V2 Color",
    Color = Color3.fromRGB(0, 255, 0),
    Flag = "FOVColor2",
    Callback = function(Value) FOVring2.Color = Value end,
})

VisualsTab:CreateSection("Misc Visuals")

VisualsTab:CreateToggle({
    Name = "Crosshair",
    CurrentValue = false,
    Flag = "CrosshairEnabled",
    Callback = function(Value)
        crosshairEnabled = Value
        if not Value then
            for _, l in pairs(crosshairLines) do l:Remove() end
            crosshairLines = {}
        end
    end,
})

VisualsTab:CreateSlider({
    Name = "Crosshair Size",
    Range = {5, 50},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 10,
    Flag = "CrosshairSize",
    Callback = function(Value) crosshairSize = Value end,
})

VisualsTab:CreateSlider({
    Name = "Crosshair Gap",
    Range = {0, 20},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 5,
    Flag = "CrosshairGap",
    Callback = function(Value) crosshairGap = Value end,
})

VisualsTab:CreateColorPicker({
    Name = "Crosshair Color",
    Color = Color3.fromRGB(255, 255, 255),
    Flag = "CrosshairColor",
    Callback = function(Value) crosshairColor = Value end,
})

VisualsTab:CreateToggle({
    Name = "Radar",
    CurrentValue = false,
    Flag = "RadarEnabled",
    Callback = function(Value)
        radarEnabled = Value
        if not Value then clearRadar() end
    end,
})

VisualsTab:CreateSlider({
    Name = "Radar Range",
    Range = {50, 500},
    Increment = 10,
    Suffix = "studs",
    CurrentValue = 100,
    Flag = "RadarRange",
    Callback = function(Value) radarRange = Value end,
})

VisualsTab:CreateToggle({
    Name = "Full Bright",
    CurrentValue = false,
    Flag = "FullBright",
    Callback = function(Value)
        if Value then enableFullbright() else disableFullbright() end
    end,
})

VisualsTab:CreateToggle({
    Name = "FPS Counter",
    CurrentValue = false,
    Flag = "FPSCounter",
    Callback = function(Value) fpsLabel.Visible = Value end,
})

VisualsTab:CreateToggle({
    Name = "Session Timer",
    CurrentValue = false,
    Flag = "SessionTimer",
    Callback = function(Value) timerLabel.Visible = Value end,
})

-- ========================
-- ABA: Misc
-- ========================
local MiscTab = Window:CreateTab("Misc", "star")
MiscTab:CreateSection("Notificações")

MiscTab:CreateToggle({
    Name = "Kill Notification",
    CurrentValue = false,
    Flag = "KillNotif",
    Callback = function(Value)
        killNotifEnabled = Value
        Rayfield:Notify({ Title = "Kill Notification", Content = Value and "Ativado!" or "Desativado!", Duration = 3 })
    end,
})

-- CORRIGIDO: Temas usando ThemeObject do Rayfield
MiscTab:CreateSection("Tema")

local themes = {"Default", "Ocean", "Amethyst", "Green", "Light", "Dark"}
for _, theme in pairs(themes) do
    MiscTab:CreateButton({
        Name = "Tema: " .. theme,
        Callback = function()
            Rayfield:SetTheme(theme)
            Rayfield:Notify({ Title = "Tema", Content = theme .. " aplicado!", Duration = 3 })
        end,
    })
end

-- ========================
-- ABA: Config
-- ========================
local ConfigTab = Window:CreateTab("Config", "settings")
ConfigTab:CreateLabel("Arsenal Script By Toddyx")

ConfigTab:CreateButton({
    Name = "Destroy UI",
    Callback = function()
        stopFly()
        removeHitbox()
        clearSkeleton()
        clearHealthBars()
        clearRadar()
        disableFullbright()
        for _, l in pairs(crosshairLines) do l:Remove() end
        fpsLabel:Remove()
        timerLabel:Remove()
        FOVring:Remove()
        FOVring2:Remove()
        RunService:UnbindFromRenderStep("FOVUpdate")
        Rayfield:Destroy()
    end,
})

Rayfield:LoadConfiguration()
