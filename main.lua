-- Клиентский скрипт (LocalScript)
-- Поместите в StarterPlayer > StarterPlayerScripts или StarterGui

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Состояния функций
local flyEnabled = false
local speedEnabled = false
local espEnabled = false
local noclipEnabled = false

local flySpeed = 50
local walkSpeed = 100

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Главный фрейм (сворачиваемое меню)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Скругление углов
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🎮 Меню Функций"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Кнопка сворачивания
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 30, 0, 30)
toggleButton.Position = UDim2.new(1, -35, 0, 5)
toggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
toggleButton.Text = "−"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextSize = 20
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = titleBar

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 5)
toggleCorner.Parent = toggleButton

-- Контейнер для кнопок
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 1, -60)
contentFrame.Position = UDim2.new(0, 10, 0, 50)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = contentFrame

-- Функция создания кнопки
local function createButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 45)
    button.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 16
    button.Font = Enum.Font.Gotham
    button.Parent = contentFrame
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 8)
    buttonCorner.Parent = button
    
    button.MouseButton1Click:Connect(callback)
    
    -- Анимация при наведении
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(70, 70, 85)
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    end)
    
    return button
end

-- Функция сворачивания/разворачивания
local isCollapsed = false
toggleButton.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed
    if isCollapsed then
        mainFrame:TweenSize(UDim2.new(0, 300, 0, 40), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        toggleButton.Text = "+"
        contentFrame.Visible = false
    else
        mainFrame:TweenSize(UDim2.new(0, 300, 0, 400), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        toggleButton.Text = "−"
        contentFrame.Visible = true
    end
end)

-- === ФУНКЦИЯ: ПОЛЕТ ===
local flyButton = createButton("✈️ Полёт: ВЫКЛ", function()
    flyEnabled = not flyEnabled
    flyButton.Text = flyEnabled and "✈️ Полёт: ВКЛ" or "✈️ Полёт: ВЫКЛ"
    flyButton.BackgroundColor3 = flyEnabled and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 65)
end)

local flyConnection
RunService.Heartbeat:Connect(function()
    if flyEnabled and character and rootPart then
        local bodyVelocity = rootPart:FindFirstChild("FlyVelocity") or Instance.new("BodyVelocity")
        bodyVelocity.Name = "FlyVelocity"
        bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = rootPart
        
        local camera = Workspace.CurrentCamera
        local direction = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction = direction + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction = direction - Vector3.new(0, 1, 0)
        end
        
        bodyVelocity.Velocity = direction * flySpeed
    else
        local bodyVelocity = rootPart:FindFirstChild("FlyVelocity")
        if bodyVelocity then
            bodyVelocity:Destroy()
        end
    end
end)

-- === ФУНКЦИЯ: БЫСТРЫЙ БЕГ ===
local speedButton = createButton("🏃 Скорость: ВЫКЛ", function()
    speedEnabled = not speedEnabled
    speedButton.Text = speedEnabled and "🏃 Скорость: ВКЛ" or "🏃 Скорость: ВЫКЛ"
    speedButton.BackgroundColor3 = speedEnabled and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 65)
    
    if humanoid then
        humanoid.WalkSpeed = speedEnabled and walkSpeed or 16
    end
end)

-- === ФУНКЦИЯ: ESP (видеть всех игроков) ===
local espObjects = {}

local function createESP(targetPlayer)
    if targetPlayer == player then return end
    
    local targetChar = targetPlayer.Character
    if not targetChar then return end
    
    local rootPart = targetChar:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    -- Создаём Highlight
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 50, 50)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Parent = targetChar
    
    -- Создаём BillboardGui с именем
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = rootPart
    billboard.Size = UDim2.new(0, 100, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = rootPart
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = targetPlayer.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.Parent = billboard
    
    espObjects[targetPlayer.UserId] = {highlight, billboard}
end

local function removeESP(targetPlayer)
    local objects = espObjects[targetPlayer.UserId]
    if objects then
        for _, obj in pairs(objects) do
            if obj then obj:Destroy() end
        end
        espObjects[targetPlayer.UserId] = nil
    end
end

local espButton = createButton("👁️ ESP: ВЫКЛ", function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "👁️ ESP: ВКЛ" or "👁️ ESP: ВЫКЛ"
    espButton.BackgroundColor3 = espEnabled and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 65)
    
    if espEnabled then
        for _, targetPlayer in pairs(Players:GetPlayers()) do
            createESP(targetPlayer)
        end
    else
        for _, targetPlayer in pairs(Players:GetPlayers()) do
            removeESP(targetPlayer)
        end
    end
end)

-- Обновление ESP при входе новых игроков
Players.PlayerAdded:Connect(function(targetPlayer)
    targetPlayer.CharacterAdded:Connect(function()
        wait(0.5)
        if espEnabled then
            createESP(targetPlayer)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(targetPlayer)
    removeESP(targetPlayer)
end)

-- === ФУНКЦИЯ: NOCLIP ===
local noclipButton = createButton("👻 Noclip: ВЫКЛ", function()
    noclipEnabled = not noclipEnabled
    noclipButton.Text = noclipEnabled and "👻 Noclip: ВКЛ" or "👻 Noclip: ВЫКЛ"
    noclipButton.BackgroundColor3 = noclipEnabled and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 65)
end)

RunService.Stepped:Connect(function()
    if noclipEnabled and character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- === ФУНКЦИЯ: БЕСКОНЕЧНЫЙ ПРЫЖОК ===
local infJumpEnabled = false
local infJumpButton = createButton("⬆️ Беск. Прыжок: ВЫКЛ", function()
    infJumpEnabled = not infJumpEnabled
    infJumpButton.Text = infJumpEnabled and "⬆️ Беск. Прыжок: ВКЛ" or "⬆️ Беск. Прыжок: ВЫКЛ"
    infJumpButton.BackgroundColor3 = infJumpEnabled and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 65)
end)

UserInputService.JumpRequest:Connect(function()
    if infJumpEnabled and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- === ФУНКЦИЯ: ТЕЛЕПОРТ К ИГРОКУ ===
local teleportButton = createButton("📍 Телепорт к игроку", function()
    local targetName = game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Введите имя игрока";
        Text = "Используйте чат для ввода";
        Duration = 5;
    })
    
    -- Простая версия: телепорт к случайному игроку
    local players = Players:GetPlayers()
    for _, targetPlayer in pairs(players) do
        if targetPlayer ~= player and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            rootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame
            break
        end
    end
end)

-- Обновление ссылок при возрождении персонажа
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    -- Сброс состояний
    flyEnabled = false
    speedEnabled = false
    noclipEnabled = false
    
    -- Обновление кнопок
    flyButton.Text = "✈️ Полёт: ВЫКЛ"
    flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    speedButton.Text = "🏃 Скорость: ВЫКЛ"
    speedButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    noclipButton.Text = "👻 Noclip: ВЫКЛ"
    noclipButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    infJumpButton.Text = "⬆️ Беск. Прыжок: ВЫКЛ"
    infJumpButton.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
end)

print("✅ Меню функций загружено!")
