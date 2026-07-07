--[[
  TPWALK SCRIPT – SOLARA EXECUTOR COMPATIBLE
  FUNC: Teleports character forward each frame while toggled.
  UI: Window with toggle button and speed input field.
  EXECUTOR: Solara
  ТОЛЬКО TPWALK - БЕЗ ЛИШНИХ ФУНКЦИЙ
  ПОДДЕРЖКА ТЕЛЕФОНА - ПЕРЕТАСКИВАНИЕ ОКНА ПАЛЬЦЕМ
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local primaryPart = character:WaitForChild("HumanoidRootPart")

-- STATE
local isToggled = false
local walkSpeed = 0.15  -- скорость в студиях за кадр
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
mainFrame.Size = UDim2.new(0, 320, 0, 130)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -65)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(70, 70, 80)
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

-- ЗАГОЛОВОК (ДЛЯ ПЕРЕТАСКИВАНИЯ)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
titleBar.BackgroundTransparency = 0.2
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

-- ИКОНКА ДЛЯ ПЕРЕТАСКИВАНИЯ (ТРИ ПОЛОСКИ)
local dragIcon = Instance.new("TextLabel")
dragIcon.Size = UDim2.new(0, 30, 1, 0)
dragIcon.Position = UDim2.new(0, 5, 0, 0)
dragIcon.BackgroundTransparency = 1
dragIcon.Text = "☰"
dragIcon.TextColor3 = Color3.fromRGB(200, 200, 200)
dragIcon.TextScaled = true
dragIcon.Font = Enum.Font.SourceSans
dragIcon.Parent = titleBar

-- ЗАГОЛОВОК ТЕКСТ
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 35, 0, 0)
title.BackgroundTransparency = 1
title.Text = "TPWALK v2.0"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.SourceSansBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

-- КНОПКА ЗАКРЫТИЯ (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 25, 1, 0)
closeBtn.Position = UDim2.new(1, -30, 0, 0)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = titleBar

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    if tpwalkConn then
        tpwalkConn:Disconnect()
        tpwalkConn = nil
    end
end)

-- ============================================================
-- ПЕРЕТАСКИВАНИЕ ОКНА (ДЛЯ ТЕЛЕФОНА И ПК)
-- ============================================================
local dragging = false
local dragStart = nil
local frameStart = nil

local function startDrag(input)
    dragging = true
    dragStart = input.Position
    frameStart = mainFrame.Position
end

local function updateDrag(input)
    if not dragging then return end
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(
        frameStart.X.Scale,
        frameStart.X.Offset + delta.X,
        frameStart.Y.Scale,
        frameStart.Y.Offset + delta.Y
    )
end

local function endDrag()
    dragging = false
end

-- Для ПК (мышь)
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        startDrag(input)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        updateDrag(input)
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        endDrag()
    end
end)

-- Для ТЕЛЕФОНА (тач)
titleBar.TouchBegan:Connect(function(touch)
    startDrag(touch)
end)

titleBar.TouchMoved:Connect(function(touch)
    updateDrag(touch)
end)

titleBar.TouchEnded:Connect(function()
    endDrag()
end)

-- Также перетаскивание по всему окну (для удобства)
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        -- Не перетаскиваем если клик на кнопке
        local target = input.Position
        local btnPos = toggleBtn.AbsolutePosition
        local btnSize = toggleBtn.AbsoluteSize
        local speedPos = speedInput.AbsolutePosition
        local speedSize = speedInput.AbsoluteSize
        
        if not (target.X >= btnPos.X and target.X <= btnPos.X + btnSize.X and
                target.Y >= btnPos.Y and target.Y <= btnPos.Y + btnSize.Y) and
           not (target.X >= speedPos.X and target.X <= speedPos.X + speedSize.X and
                target.Y >= speedPos.Y and target.Y <= speedPos.Y + speedSize.Y) then
            startDrag(input)
        end
    end
end)

-- Обновление перетаскивания для всего окна
local function onInputChanged(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        updateDrag(input)
    end
end

mainFrame.InputChanged:Connect(onInputChanged)

local function onInputEnded(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        endDrag()
    end
end

mainFrame.InputEnded:Connect(onInputEnded)

-- ============================================================
-- КНОПКА ВКЛ/ВЫКЛ
-- ============================================================
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 120, 0, 35)
toggleBtn.Position = UDim2.new(0, 15, 0, 45)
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
speedLabel.Position = UDim2.new(0, 150, 0, 45)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "SPD:"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.SourceSans
speedLabel.Parent = mainFrame

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(0, 70, 0, 35)
speedInput.Position = UDim2.new(0, 200, 0, 45)
speedInput.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
speedInput.Text = "15"
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.TextScaled = true
speedInput.Font = Enum.Font.SourceSans
speedInput.PlaceholderText = "скорость"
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
-- CORE MOVEMENT FUNCTION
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
-- UI EVENT HANDLERS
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

-- Также тач для телефона
toggleBtn.TouchTap:Connect(function()
    toggleBtn.MouseButton1Click:Fire()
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
-- CHARACTER RESPAWN HANDLER
-- ============================================================
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    primaryPart = character:WaitForChild("HumanoidRootPart")
    statusLabel.Text = "ПЕРСОНАЖ ВОЗРОЖДЕН"
    wait(0.5)
    if isToggled then
        statusLabel.Text = "СТАТУС: ВКЛ (возрожден)"
    else
        statusLabel.Text = "СТАТУС: ВЫКЛ"
    end
end)

-- ============================================================
-- INITIAL STATUS
-- ============================================================
statusLabel.Text = "ГОТОВ | СКОРОСТЬ: " .. tostring(walkSpeed * 100) .. "%"
print("[TPWALK] Загружен для Solara. Кнопка для вкл/выкл. Скорость в процентах.")
print("[TPWALK] Поддержка телефона: перетаскивание окна пальцем.")

-- ============================================================
-- END OF SCRIPT
-- ============================================================
