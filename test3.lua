local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Удаляем старый GUI, если он запущен
if game:GetService("CoreGui"):FindFirstChild("MobileESP_Aim_Gui") then
    game:GetService("CoreGui").MobileESP_Aim_Gui:Destroy()
end

-- Создание главного интерфейса
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileESP_Aim_Gui"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.Position = UDim2.new(0.1, 0, 0.3, 0)
MainFrame.Size = UDim2.new(0, 160, 0, 170)
MainFrame.Active = true
MainFrame.Draggable = true -- Перетаскивание пальцем по экрану

local UICorner_Frame = Instance.new("UICorner")
UICorner_Frame.CornerRadius = UDim.new(0, 10)
UICorner_Frame.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(255, 255, 255)
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

-- Кнопка Свернуть/Развернуть (прикреплена к меню сверху справа)
local CollapseButton = Instance.new("TextButton")
CollapseButton.Name = "CollapseButton"
CollapseButton.Parent = ScreenGui
CollapseButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
CollapseButton.Size = UDim2.new(0, 30, 0, 30)
CollapseButton.Font = Enum.Font.SourceSansBold
CollapseButton.Text = "-"
CollapseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CollapseButton.TextSize = 20
Instance.new("UICorner", CollapseButton).CornerRadius = UDim.new(0, 6)

local StrokeBtn = Instance.new("UIStroke")
StrokeBtn.Color = Color3.fromRGB(150, 150, 150)
StrokeBtn.Thickness = 1
StrokeBtn.Parent = CollapseButton

-- Кнопка ESP
local ToggleESP = Instance.new("TextButton")
ToggleESP.Parent = MainFrame
ToggleESP.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleESP.Position = UDim2.new(0.08, 0, 0.1, 0)
ToggleESP.Size = UDim2.new(0.84, 0, 0, 40)
ToggleESP.Font = Enum.Font.SourceSansBold
ToggleESP.Text = "ESP: OFF"
ToggleESP.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleESP.TextSize = 16
Instance.new("UICorner", ToggleESP)

-- Кнопка Аимбота
local ToggleAimbot = Instance.new("TextButton")
ToggleAimbot.Parent = MainFrame
ToggleAimbot.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleAimbot.Position = UDim2.new(0.08, 0, 0.42, 0)
ToggleAimbot.Size = UDim2.new(0.84, 0, 0, 40)
ToggleAimbot.Font = Enum.Font.SourceSansBold
ToggleAimbot.Text = "AIMBOT: OFF"
ToggleAimbot.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleAimbot.TextSize = 16
Instance.new("UICorner", ToggleAimbot)

-- Текст значения FOV круга
local SliderTitle = Instance.new("TextLabel")
SliderTitle.Parent = MainFrame
SliderTitle.Position = UDim2.new(0.08, 0, 0.68, 0)
SliderTitle.Size = UDim2.new(0.84, 0, 0, 15)
SliderTitle.Font = Enum.Font.SourceSansBold
SliderTitle.Text = "FOV: 100"
SliderTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
SliderTitle.TextSize = 13
SliderTitle.BackgroundTransparency = 1

-- Ползунок FOV
local FOVSlider = Instance.new("Frame")
FOVSlider.Parent = MainFrame
FOVSlider.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
FOVSlider.Position = UDim2.new(0.08, 0, 0.82, 0)
FOVSlider.Size = UDim2.new(0.84, 0, 0, 15)
Instance.new("UICorner", FOVSlider)

local SliderButton = Instance.new("TextButton")
SliderButton.Parent = FOVSlider
SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderButton.Size = UDim2.new(0.25, 0, 1, 0)
SliderButton.Text = ""
Instance.new("UICorner", SliderButton)

-- Настройки функций
local espEnabled = false
local aimbotEnabled = false
local fovRadius = 100

-- Создание и настройка видимого круга FOV
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 255, 255) -- Белый цвет круга
FOVCircle.Filled = false
FOVCircle.Transparency = 0.7
FOVCircle.Radius = fovRadius
FOVCircle.Visible = false

-- Привязка кнопки закрытия к позиции меню
RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Camera.ViewportSize / 2
    if MainFrame.Visible then
        CollapseButton.Position = UDim2.new(0, MainFrame.AbsolutePosition.X + MainFrame.AbsoluteSize.X - 35, 0, MainFrame.AbsolutePosition.Y - 35)
    end
end)

-- Логика кнопки Свернуть / Развернуть
local isCollapsed = false
CollapseButton.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed
    if isCollapsed then
        MainFrame.Visible = false
        CollapseButton.Text = "+"
        -- Если меню скрыто, оставляем кнопку в удобном месте экрана (слева сверху)
        CollapseButton.Position = UDim2.new(0.05, 0, 0.2, 0)
    else
        MainFrame.Visible = true
        CollapseButton.Text = "-"
    end
end)

-- Управление ползунком FOV на сенсорном экране
local dragging = false
SliderButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local relativeX = math.clamp((input.Position.X - FOVSlider.AbsolutePosition.X) / FOVSlider.AbsoluteSize.X, 0, 1)
        SliderButton.Position = UDim2.new(relativeX - (SliderButton.Size.X.Scale/2), 0, 0, 0)
        fovRadius = math.floor(relativeX * 250) + 40
        FOVCircle.Radius = fovRadius
        SliderTitle.Text = "FOV: " .. tostring(fovRadius)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Функция проверки препятствий (не целиться через стены)
local function isVisible(targetPart)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return false end
    
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    raycastParams.IgnoreWater = true
    
    local raycastResult = workspace:Raycast(origin, direction, raycastParams)
    return raycastResult == nil -- Если на пути луча ничего нет, значит цель видна
end

-- Поиск игрока внутри круга FOV (с учетом стен)
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local screenCenter = Camera.ViewportSize / 2
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                local distanceToMouse = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                if distanceToMouse < shortestDistance and distanceToMouse <= fovRadius then
                    if isVisible(head) then -- Проверка на видимость из-за стены
                        shortestDistance = distanceToMouse
                        closestPlayer = player
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Работа Аимбота
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)

-- Включение/Выключение Аимбота
ToggleAimbot.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    ToggleAimbot.Text = aimbotEnabled and "AIMBOT: ON" or "AIMBOT: OFF"
    ToggleAimbot.BackgroundColor3 = aimbotEnabled and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    FOVCircle.Visible = aimbotEnabled -- Круг включается вместе с аимом
end)

-- Логика ESP с Дистанцией
local function createESP(player)
    if player == LocalPlayer then return end
    
    local function applyESP(character)
        if not character then return end
        if character:FindFirstChild("ESPHighlight") then character.ESPHighlight:Destroy() end
        if character:FindFirstChild("ESPTag") then character.ESPTag:Destroy() end
        
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESPHighlight"
        highlight.Parent = character
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Enabled = espEnabled
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESPTag"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.AlwaysOnTop = true
        billboard.Adornee = character:WaitForChild("Head", 5) or character.PrimaryPart
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.Enabled = espEnabled
        billboard.Parent = character
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 14
