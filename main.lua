-- Улучшенный клиентский скрипт для Roblox
-- Поместите в StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Безопасное получение персонажа
local function getCharacter()
    return player.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRootPart()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- Состояния функций
local states = {
    fly = false,
    speed = false,
    esp = false,
    noclip = false,
    infJump = false,
    godMode = false,
    fullbright = false,
    infStamina = false,
    clickTp = false,
    autoFarm = false,
    fov = false
}

local settings = {
    flySpeed = 50,
    walkSpeed = 100,
    jumpPower = 100,
    defaultFOV = 70,
    customFOV = 120
}

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomMenu"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Защита от удаления
pcall(function()
    screenGui.Parent = game:GetService("CoreGui")
end)
if not screenGui.Parent then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

-- Главный фрейм
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 500)
mainFrame.Position = UDim2.new(0.02, 0, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

-- Тень
local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.AnchorPoint = Vector2.new(0.5, 0.5)
shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
shadow.Size = UDim2.new(1, 30, 1, 30)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.5
shadow.ZIndex = -1
shadow.Parent = mainFrame

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

-- Фикс углов внизу заголовка
local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1, 0, 0, 12)
titleFix.Position = UDim2.new(0, 0, 1, -12)
titleFix.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
titleFix.BorderSizePixel = 0
titleFix.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -100, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🎮 MEGA MENU v2.0"
titleLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Кнопка закрытия
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 35, 0, 35)
closeButton.Position = UDim2.new(1, -40, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Text = "✕"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

-- Кнопка сворачивания
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 35, 0, 35)
toggleButton.Position = UDim2.new(1, -80, 0, 5)
toggleButton.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
toggleButton.Text = "−"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextSize = 20
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Parent = titleBar

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleButton

-- ScrollingFrame для кнопок
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -65)
scrollFrame.Position = UDim2.new(0, 10, 0, 55)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 6
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- Автоматическое изменение размера canvas
listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
end)

-- Функция создания кнопки
local buttons = {}
local function createButton(text, emoji, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 50)
    button.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    button.Text = ""
    button.AutoButtonColor = false
    button.Parent = scrollFrame
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 10)
    buttonCorner.Parent = button
    
    local emojiLabel = Instance.new("TextLabel")
    emojiLabel.Size = UDim2.new(0, 40, 1, 0)
    emojiLabel.Position = UDim2.new(0, 5, 0, 0)
    emojiLabel.BackgroundTransparency = 1
    emojiLabel.Text = emoji
    emojiLabel.TextSize = 24
    emojiLabel.Font = Enum.Font.Gotham
    emojiLabel.Parent = button
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -50, 1, 0)
    textLabel.Position = UDim2.new(0, 45, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextSize = 15
    textLabel.Font = Enum.Font.Gotham
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Parent = button
    
    button.MouseButton1Click:Connect(function()
        callback(button, textLabel)
    end)
    
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    
    button.MouseLeave:Connect(function()
        if not button:GetAttribute("Active") then
            button.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        end
    end)
    
    table.insert(buttons, button)
    return button, textLabel
end

-- Функция обновления статуса кнопки
local function updateButton(button, label, isActive, activeText, inactiveText)
    button:SetAttribute("Active", isActive)
    label.Text = isActive and activeText or inactiveText
    button.BackgroundColor3 = isActive and Color3.fromRGB(50, 150, 100) or Color3.fromRGB(45, 45, 60)
end

-- === ПОЛЁТ ===
local flyButton, flyLabel = createButton("Полёт: ВЫКЛ", "✈️", function(btn, lbl)
    states.fly = not states.fly
    updateButton(btn, lbl, states.fly, "Полёт: ВКЛ", "Полёт: ВЫКЛ")
end)

local bodyVelocity, bodyGyro
RunService.Heartbeat:Connect(function()
    if states.fly then
        local rootPart = getRootPart()
        if rootPart then
            if not bodyVelocity then
                bodyVelocity = Instance.new("BodyVelocity")
                bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
                bodyVelocity.Velocity = Vector3.new(0, 0, 0)
                bodyVelocity.Parent = rootPart
                
                bodyGyro = Instance.new("BodyGyro")
                bodyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
                bodyGyro.P = 10000
                bodyGyro.Parent = rootPart
            end
            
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
            
            bodyVelocity.Velocity = direction.Unit * settings.flySpeed
            bodyGyro.CFrame = camera.CFrame
        end
    else
        if bodyVelocity then
            bodyVelocity:Destroy()
            bodyVelocity = nil
        end
        if bodyGyro then
            bodyGyro:Destroy()
            bodyGyro = nil
        end
    end
end)

-- === БЫСТРЫЙ БЕГ ===
createButton("Скорость: ВЫКЛ", "🏃", function(btn, lbl)
    states.speed = not states.speed
    updateButton(btn, lbl, states.speed, "Скорость: ВКЛ", "Скорость: ВЫКЛ")
    
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = states.speed and settings.walkSpeed or 16
    end
end)

-- === ESP (видеть игроков) ===
local espObjects = {}

local function createESP(targetPlayer)
    if targetPlayer == player then return end
    
    local char = targetPlayer.Character
    if not char then return end
    
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 100, 100)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Parent = char
    
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = rootPart
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = rootPart
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = targetPlayer.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.Parent = billboard
    
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "0m"
    distanceLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distanceLabel.TextSize = 12
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.TextStrokeTransparency = 0.5
    distanceLabel.Parent = billboard
    
    espObjects[targetPlayer.UserId] = {highlight, billboard, distanceLabel}
    
    -- Обновление дистанции
    RunService.RenderStepped:Connect(function()
        if not states.esp or not espObjects[targetPlayer.UserId] then return end
        local myRoot = getRootPart()
        if myRoot and rootPart then
            local distance = (myRoot.Position - rootPart.Position).Magnitude
            distanceLabel.Text = math.floor(distance) .. "m"
        end
    end)
end

local function removeESP(targetPlayer)
    local objects = espObjects[targetPlayer.UserId]
    if objects then
        for _, obj in pairs(objects) do
            pcall(function() obj:Destroy() end)
        end
        espObjects[targetPlayer.UserId] = nil
    end
end

createButton("ESP: ВЫКЛ", "👁️", function(btn, lbl)
    states.esp = not states.esp
    updateButton(btn, lbl, states.esp, "ESP: ВКЛ", "ESP: ВЫКЛ")
    
    if states.esp then
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character then
                createESP(p)
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            removeESP(p)
        end
    end
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        wait(0.5)
        if states.esp then createESP(p) end
    end)
end)

-- === NOCLIP ===
createButton("Noclip: ВЫКЛ", "👻", function(btn, lbl)
    states.noclip = not states.noclip
    updateButton(btn, lbl, states.noclip, "Noclip: ВКЛ", "Noclip: ВЫКЛ")
end)

RunService.Stepped:Connect(function()
    if states.noclip then
        local char = getCharacter()
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- === БЕСКОНЕЧНЫЙ ПРЫЖОК ===
createButton("Беск. Прыжок: ВЫКЛ", "⬆️", function(btn, lbl)
    states.infJump = not states.infJump
    updateButton(btn, lbl, states.infJump, "Беск. Прыжок: ВКЛ", "Беск. Прыжок: ВЫКЛ")
end)

UserInputService.JumpRequest:Connect(function()
    if states.infJump then
        local humanoid = getHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- === GOD MODE ===
createButton("God Mode: ВЫКЛ", "🛡️", function(btn, lbl)
    states.godMode = not states.godMode
    updateButton(btn, lbl, states.godMode, "God Mode: ВКЛ", "God Mode: ВЫКЛ")
    
    local humanoid = getHumanoid()
    if humanoid and states.godMode then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
    elseif humanoid then
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
end)

-- === FULLBRIGHT ===
local originalLighting = {}
createButton("Яркость: ВЫКЛ", "💡", function(btn, lbl)
    states.fullbright = not states.fullbright
    updateButton(btn, lbl, states.fullbright, "Яркость: ВКЛ", "Яркость: ВЫКЛ")
    
    if states.fullbright then
        originalLighting.Ambient = Lighting.Ambient
        originalLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        originalLighting.Brightness = Lighting.Brightness
        originalLighting.ClockTime = Lighting.ClockTime
        
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
        
        for _, obj in pairs(Lighting:GetChildren()) do
            if obj:IsA("BlurEffect") or obj:IsA("ColorCorrectionEffect") then
                obj.Enabled = false
            end
        end
    else
        Lighting.Ambient = originalLighting.Ambient
        Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
        Lighting.Brightness = originalLighting.Brightness
        Lighting.ClockTime = originalLighting.ClockTime
    end
end)

-- === УВЕЛИЧЕННЫЙ FOV ===
local camera = Workspace.CurrentCamera
createButton("FOV 120: ВЫКЛ", "📷", function(btn, lbl)
    states.fov = not states.fov
    updateButton(btn, lbl, states.fov, "FOV 120: ВКЛ", "FOV 120: ВЫКЛ")
    
    camera.FieldOfView = states.fov and settings.customFOV or settings.defaultFOV
end)

-- === ТЕЛЕПОРТ ПО КЛИКУ ===
createButton("Клик ТП: ВЫКЛ", "🎯", function(btn, lbl)
    states.clickTp = not states.clickTp
    updateButton(btn, lbl, states.clickTp, "Клик ТП: ВКЛ", "Клик ТП: ВЫКЛ")
end)

mouse.Button1Down:Connect(function()
    if states.clickTp and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        local rootPart = getRootPart()
        if rootPart and mouse.Hit then
            rootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
        end
    end
end)

-- === УДАЛИТЬ ТУМАН ===
createButton("Удалить туман", "🌫️", function()
    Lighting.FogEnd = 100000
    for _, v in pairs(Lighting:GetDescendants()) do
        if v:IsA("Atmosphere") then
            v:Destroy()
        end
    end
end)

-- === БЕСКОНЕЧНАЯ ВЫНОСЛИВОСТЬ ===
createButton("Беск. Стамина: ВЫКЛ", "⚡", function(btn, lbl)
    states.infStamina = not states.infStamina
    updateButton(btn, lbl, states.infStamina, "Беск. Стамина: ВКЛ", "Беск. Стамина: ВЫКЛ")
end)

RunService.Heartbeat:Connect(function()
    if states.infStamina then
        local humanoid = getHumanoid()
        if humanoid then
            -- Восстановление стамины (для игр с системой выносливости)
            for _, v in pairs(getCharacter():GetDescendants()) do
                if v:IsA("NumberValue") and (v.Name:lower():find("stamina") or v.Name:lower():find("energy")) then
                    v.Value = v.Value + 10
                end
            end
        end
    end
end)

-- === ТЕЛЕПОРТ К ИГРОКУ ===
createButton("ТП к игроку", "📍", function()
    local targetPlayer = Players:GetPlayers()[math.random(2, #Players:GetPlayers())]
    if targetPlayer and targetPlayer ~= player then
        local rootPart = getRootPart()
        local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if rootPart and targetRoot then
            rootPart.CFrame = targetRoot.CFrame + Vector3.new(0, 5, 0)
        end
    end
end)

-- === УВЕЛИЧИТЬ ПРЫЖОК ===
createButton("Супер прыжок", "🦘", function()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.JumpPower = settings.jumpPower
        humanoid.UseJumpPower = true
    end
end)

-- === РАЗМОРОЗКА ПЕРСОНАЖА ===
createButton("Разморозить", "🧊", function()
    local rootPart = getRootPart()
    if rootPart then
        rootPart.Anchored = false
    end
    
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.PlatformStand = false
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end)

-- === РЕСПАВН ===
createButton("Респавн", "🔄", function()
    local char = getCharacter()
    if char then
        char:BreakJoints()
    end
end)

-- Функции сворачивания и закрытия
local isCollapsed = false
toggleButton.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed
    if isCollapsed then
        mainFrame:TweenSize(UDim2.new(0, 320, 0, 45), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        toggleButton.Text = "+"
        scrollFrame.Visible = false
    else
        mainFrame:TweenSize(UDim2.new(0, 320, 0, 500), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        toggleButton.Text = "−"
        scrollFrame.Visible = true
    end
end)

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- Обработка возрождения персонажа
player.CharacterAdded:Connect(function(char)
    wait(0.5)
    
    -- Сброс состояний, которые должны сбрасываться
    states.fly = false
    states.speed = false
    states.noclip = false
    states.godMode = false
    
    -- Обновление всех кнопок
    for _, button in pairs(buttons) do
        if button:GetAttribute("Active") then
            button:SetAttribute("Active", false)
            button.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        end
    end
    
    -- Обновление текста кнопок
    flyLabel.Text = "Полёт: ВЫКЛ"
    
    -- Пересоздание ESP если был включен
    if states.esp then
        wait(1)
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character then
                createESP(p)
            end
        end
    end
end)

-- Уведомление о загрузке
local StarterGui = game:GetService("StarterGui")
StarterGui:SetCore("SendNotification", {
    Title = "✅ Меню загружено!";
    Text = "Используй Ctrl+Click для телепорта";
    Duration = 5;
})

print("✅ MEGA MENU v2.0 успешно загружено!")
print("📌 Всего функций:", #buttons)
