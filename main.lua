--[[
  TPWALK SCRIPT – SOLARA EXECUTOR COMPATIBLE
  FUNC: Teleports character forward each frame while toggled.
  UI: Window with toggle button and speed input field.
  ТОЛЬКО TPWALK - ПРОСТАЯ ВЕРСИЯ
  ПОДДЕРЖКА ТЕЛЕФОНА
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- STATE
local isToggled = false
local walkSpeed = 0.15
local tpwalkConn = nil

-- ============================================================
-- 1. СОЗДАНИЕ UI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TPWalkGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 300, 0, 120)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -60)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(70, 70, 80)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- ЗАГОЛОВОК
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "TPWALK v2.0"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.SourceSansBold
title.Parent = mainFrame

-- КНОПКА ЗАКРЫТИЯ
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 0)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = mainFrame

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    if tpwalkConn then
        tpwalkConn:Disconnect()
        tpwalkConn = nil
    end
end)

-- ============================================================
-- КНОПКА ВКЛ/ВЫКЛ
-- ============================================================
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 120, 0, 35)
toggleBtn.Position = UDim2.new(0, 15, 0, 40)
toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.Parent = mainFrame

-- ============================================================
-- ПОЛЕ ВВОДА СКОРОСТИ
-- ============================================================
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 50, 0, 35)
speedLabel.Position = UDim2.new(0, 150, 0, 40)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "SPD:"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.SourceSans
speedLabel.Parent = mainFrame

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(0, 70, 0, 35)
speedInput.Position = UDim2.new(0, 200, 0, 40)
speedInput.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
speedInput.Text = "15"
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.TextScaled = true
speedInput.Font = Enum.Font.SourceSans
speedInput.PlaceholderText = "speed"
speedInput.ClearTextOnFocus = false
speedInput.Parent = mainFrame

-- ============================================================
-- СТАТУС
-- ============================================================
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 25)
statusLabel.Position = UDim2.new(0, 0, 1, -25)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "СТАТУС: ВЫКЛ"
statusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.SourceSans
statusLabel.Parent = mainFrame

-- ============================================================
-- ФУНКЦИЯ ДВИЖЕНИЯ
-- ============================================================
local function moveForward()
    if not isToggled then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end
    if hum.Health <= 0 then return end
    
    local dir = hum.MoveDirection
    if dir.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame + (dir * walkSpeed)
    end
end

-- ============================================================
-- ОБРАБОТЧИКИ КНОПОК
-- ============================================================

-- Toggle button
toggleBtn.MouseButton1Click:Connect(function()
    isToggled = not isToggled
    if isToggled then
        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
        toggleBtn.Text = "ON"
        statusLabel.Text = "СТАТУС: ВКЛ"
        if not tpwalkConn then
            tpwalkConn = RunService.RenderStepped:Connect(moveForward)
        end
    else
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        toggleBtn.Text = "OFF"
        statusLabel.Text = "СТАТУС: ВЫКЛ"
        if tpwalkConn then
            tpwalkConn:Disconnect()
            tpwalkConn = nil
        end
    end
end)

-- Speed input
speedInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local val = tonumber(speedInput.Text)
        if val and val > 0 then
            walkSpeed = val / 100
            statusLabel.Text = "СКОРОСТЬ: " .. val .. "%"
        else
            speedInput.Text = tostring(walkSpeed * 100)
            statusLabel.Text = "ОШИБКА: неверное число"
        end
    end
end)

-- ============================================================
-- ВОССТАНОВЛЕНИЕ ПРИ РЕСПАВНЕ
-- ============================================================
player.CharacterAdded:Connect(function()
    wait(0.5)
    if isToggled then
        if tpwalkConn then
            tpwalkConn:Disconnect()
            tpwalkConn = nil
        end
        tpwalkConn = RunService.RenderStepped:Connect(moveForward)
        statusLabel.Text = "СТАТУС: ВКЛ (возрожден)"
    end
end)

-- ============================================================
-- СТАРТОВЫЙ СТАТУС
-- ============================================================
statusLabel.Text = "ГОТОВ | СКОРОСТЬ: " .. tostring(walkSpeed * 100) .. "%"
print("[TPWALK] Загружен! Кнопка для вкл/выкл.")

-- ============================================================
-- КОНЕЦ
-- ============================================================
