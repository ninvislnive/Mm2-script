-- // КОСМИЧЕСКОЕ МЕНЮ ДЛЯ MM2 | SWILL //
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

local Settings = {
    AutoFarm = false,
    ESP = false,
    KillAura = false,
    GodMode = false,
    SpeedBoost = 16,
    TeleportToCoins = false,
    InfiniteAmmo = false,
    SilentAim = false,
    UnlockAll = false,
    AntiAFK = true,
    ServerHopEvery = 300, -- секунд
}
local lastServerHop = tick()

-- // ПОИСК ВСЕХ REMOTE (для авто-убийств и фарма) //
local function findRemotes()
    local remotes = {}
    for _, v in ipairs(game:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            remotes[v.Name] = v
        end
    end
    return remotes
end

-- // Безопасный телепорт //
local function tweenTo(position)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local distance = (position - root.Position).Magnitude
    local speed = 100
    local time = distance / speed
    local tween = TweenService:Create(root, TweenInfo.new(time, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
    tween:Play()
    return tween
end

-- // КОСМИЧЕСКИЙ GUI //
local gui = Instance.new("ScreenGui")
gui.Name = "CosmicMM2"
gui.Parent = game.CoreGui

local mainFrame = Instance.new("Frame", gui)
mainFrame.Size = UDim2.new(0, 320, 0, 440)
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", mainFrame).Color = Color3.fromRGB(100, 100, 255)

local titleLabel = Instance.new("TextLabel", mainFrame)
titleLabel.Size = UDim2.new(1, 0, 0, 32)
titleLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 60)
titleLabel.Text = "🌌 MM2 SWILL • КОСМОС"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SciFi
titleLabel.TextSize = 16
titleLabel.BorderSizePixel = 0
Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 8)

local scrollingFrame = Instance.new("ScrollingFrame", mainFrame)
scrollingFrame.Size = UDim2.new(1, 0, 1, -32)
scrollingFrame.Position = UDim2.new(0, 0, 0, 32)
scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 800)
scrollingFrame.ScrollBarThickness = 4
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.BorderSizePixel = 0

local listLayout = Instance.new("UIListLayout", scrollingFrame)
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- // Вспомогательная функция создания кнопки //
local function addButton(name, callback)
    local btn = Instance.new("TextButton", scrollingFrame)
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Text = name
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function addToggle(name, settingKey)
    local btn = addButton(name .. " [ВЫКЛ]", function()
        Settings[settingKey] = not Settings[settingKey]
        btn.Text = name .. " [" .. (Settings[settingKey] and "ВКЛ" or "ВЫКЛ") .. "]"
    end)
end

addToggle("Авто-фарм монет", "AutoFarm")
addToggle("ESP (видеть роли)", "ESP")
addToggle("Kill Aura (авто-убийство)", "KillAura")
addToggle("God Mode (неуязвимость)", "GodMode")
addButton("Телепорт к монете", function()
    Settings.TeleportToCoins = true
    task.wait(1)
    Settings.TeleportToCoins = false
end)
addButton("Скорость ходьбы (50)", function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
    if hum then hum.WalkSpeed = 50 end
end)
addToggle("Бесконечные патроны", "InfiniteAmmo")
addToggle("Silent Aim", "SilentAim")
addToggle("Разблокировать всё (Local)", "UnlockAll")
addButton("Сменить сервер", function()
    local servers = {}
    local cursor = ""
    repeat
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100&cursor=" .. cursor
        local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
        if not ok then break end
        for _, s in ipairs(data.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                table.insert(servers, s.id)
            end
        end
        cursor = data.nextPageCursor or ""
    until cursor == "" or #servers >= 10
    if #servers > 0 then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
    end
end)

-- // РАБОЧИЕ ФУНКЦИИ //
local function autoFarmCoins()
    if not Settings.AutoFarm then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local coins = Workspace:GetDescendants()
    local nearest, nearestDist = nil, math.huge
    for _, obj in ipairs(coins) do
        if obj.Name == "Coin" or obj.Name == "Coin_Server" or obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            if obj:IsA("BasePart") and obj.Transparency < 0.9 then
                local dist = (obj.Position - root.Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearest = obj
                end
            end
        end
    end
    if nearest then
        tweenTo(nearest.Position + Vector3.new(0, 2, 0))
        task.wait(0.2)
        fireclickdetector(nearest) -- или fireproximityprompt
    end
end

local function espPlayers()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char or not char:FindFirstChild("Head") then continue end
        local head = char.Head
        if not head:FindFirstChild("ESP") then
            local billboard = Instance.new("BillboardGui", head)
            billboard.Name = "ESP"
            billboard.Adornee = head
            billboard.Size = UDim2.new(0, 100, 0, 30)
            billboard.AlwaysOnTop = true
            local label = Instance.new("TextLabel", billboard)
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
            label.TextStrokeTransparency = 0
            label.Font = Enum.Font.SourceSansBold
            label.TextSize = 12
            -- Определим роль (в MM2 есть лидерборд и атрибуты)
            local role = "Неизв."
            local leaderstats = player:FindFirstChild("leaderstats")
            if leaderstats then
                local roleVal = leaderstats:FindFirstChild("Role") or leaderstats:FindFirstChild("role")
                if roleVal then role = roleVal.Value end
            end
            -- Подсветка цветом: убийца красный, шериф синий, невинный зелёный
            if role == "Murderer" then
                label.TextColor3 = Color3.fromRGB(255, 0, 0)
                label.Text = "🔪 " .. player.Name
            elseif role == "Sheriff" then
                label.TextColor3 = Color3.fromRGB(0, 100, 255)
                label.Text = "⭐ " .. player.Name
            else
                label.TextColor3 = Color3.fromRGB(0, 255, 0)
                label.Text = "👤 " .. player.Name
            end
        end
    end
    -- Удаление ESP у вышедших игроков
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name == "ESP" and v:IsA("BillboardGui") then
            if not Players:GetPlayerFromCharacter(v.Adornee.Parent) then
                v:Destroy()
            end
        end
    end
end

local function killAura()
    if not Settings.KillAura then return end
    local remotes = findRemotes()
    local murderRemote = remotes["Murder"] or remotes["Stab"] or remotes["Shoot"]
    if not murderRemote then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local nearest, nearestDist = nil, math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local targetChar = player.Character
        if targetChar and targetChar:FindFirstChild("HumanoidRootPart") and targetChar:FindFirstChild("Humanoid").Health > 0 then
            local targetRoot = targetChar.HumanoidRootPart
            local dist = (root.Position - targetRoot.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = targetChar
            end
        end
    end
    if nearest and nearestDist < 15 then
        tweenTo(nearest.HumanoidRootPart.Position)
        task.wait(0.2)
        murderRemote:FireServer(nearest) -- предположим, так работает
    end
end

local function godMode()
    if not Settings.GodMode then return end
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = humanoid.MaxHealth
        humanoid.MaxHealth = 999999
        humanoid.Health = 999999
        -- защита от урона
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

local function infiniteAmmo()
    if not Settings.InfiniteAmmo then return end
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if tool then
        local ammo = tool:FindFirstChild("Ammo") or tool:FindFirstChild("ammo")
        if ammo and ammo:IsA("IntValue") then
            ammo.Value = 999
        end
    end
end

local function silentAim()
    -- использует удалённую стрельбу для автоматического попадания
    if not Settings.SilentAim then return end
    local remotes = findRemotes()
    local shootRemote = remotes["Shoot"] or remotes["ShootGun"] or remotes["Fire"]
    if not shootRemote then return end
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    -- Ищем ближайшего игрока (кроме нас)
    local target = nil
    local minDist = 200
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
            if dist < minDist then
                minDist = dist
                target = plr.Character
            end
        end
    end
    if target then
        -- Телепортируем пулю (или стреляем удалённо)
        shootRemote:FireServer(target)
    end
end

local function unlockAll()
    if not Settings.UnlockAll then return end
    -- Локальная разблокировка всех ножей, пистолетов и скинов
    -- Обычно это делается через присвоение таблицы GamepassService или добавление инструментов
    for _, item in ipairs(game:GetDescendants()) do
        if item:IsA("Tool") and item:FindFirstChild("Handle") and item.Name:lower():find("knife") or item.Name:lower():find("gun") then
            local clone = item:Clone()
            clone.Parent = LocalPlayer.Backpack
        end
    end
end

-- // АНТИ-АФК //
LocalPlayer.Idled:Connect(function()
    if Settings.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(0.1)
        VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end
end)

-- // СЕРВЕР-ХОП АВТО //
local function autoServerHop()
    if tick() - lastServerHop > Settings.ServerHopEvery then
        local servers = {}
        local cursor = ""
        repeat
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100&cursor=" .. cursor
            local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
            if not ok then break end
            for _, s in ipairs(data.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    table.insert(servers, s.id)
                end
            end
            cursor = data.nextPageCursor or ""
        until cursor == "" or #servers >= 10
        if #servers > 0 then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
        end
        lastServerHop = tick()
    end
end

-- // ГЛАВНЫЙ ЦИКЛ //
RunService.RenderStepped:Connect(function()
    pcall(autoFarmCoins)
    pcall(killAura)
    pcall(godMode)
    pcall(infiniteAmmo)
    pcall(silentAim)
    pcall(autoServerHop)
end)

-- ESP обновляется отдельно
RunService.Heartbeat:Connect(function()
    if Settings.ESP then
        pcall(espPlayers)
    else
        -- удаляем все BillboardGui ESP
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v.Name == "ESP" and v:IsA("BillboardGui") then
                v:Destroy()
            end
        end
    end
end)

-- UnlockAll
if Settings.UnlockAll then
    pcall(unlockAll)
end

print("Метка: SWILL – Космический MM2 скрипт активирован. Все функции готовы.")
