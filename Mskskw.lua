--[[
    Delta Roblox Cheat Script
    Features:
    - Aimbot: Press Right Shift to lock onto the nearest player's head.
    - Wallhack (ESP): Toggle on/off via GUI button – shows boxes and nametags through walls.

    How to use:
    1. Execute this script in Delta.
    2. A small GUI appears in the top-left corner.
    3. Click "ESP" to toggle wallhack.
    4. Click "Aimbot (Hold)" to toggle aimbot mode; then press Right Shift to snap to the nearest enemy.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Settings
local AIMBOT_KEY = Enum.KeyCode.RightShift
local espEnabled = false
local aimbotEnabled = false

-- ESP storage
local espObjects = {}          -- player -> {box, name, connection}
local espDrawingObjects = {}   -- list of Drawing objects for cleanup

-- ======================== Aimbot ========================

-- Finds the closest player to the mouse cursor
local function getNearestPlayer()
    local mousePos = UserInputService:GetMouseLocation()
    local nearest = nil
    local minDist = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local headPos = player.Character.Head.Position
            local screenPos, onScreen = Camera:WorldToScreenPoint(headPos)
            if onScreen then
                local dist = (Vector2.new(mousePos.X, mousePos.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                if dist < minDist then
                    minDist = dist
                    nearest = player
                end
            end
        end
    end
    return nearest
end

-- Moves the camera to aim at the player's head
local function aimAtPlayer(player)
    if player and player.Character and player.Character:FindFirstChild("Head") then
        local headPos = player.Character.Head.Position
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, headPos)
    end
end

-- ======================== Wallhack (ESP) ========================

-- Creates ESP for a single player (box + nametag)
local function createESP(player)
    if not player.Character then return end
    local character = player.Character

    -- Box
    local box = Drawing.new("Box")
    box.Visible = false
    box.Color = Color3.new(1, 0, 0)
    box.Thickness = 2
    box.Filled = false
    table.insert(espDrawingObjects, box)

    -- Nametag
    local nameTag = Drawing.new("Text")
    nameTag.Visible = false
    nameTag.Color = Color3.new(1, 1, 1)
    nameTag.Size = 16
    nameTag.Center = true
    nameTag.Outline = true
    table.insert(espDrawingObjects, nameTag)

    local espData = { box = box, name = nameTag }
    espObjects[player] = espData

    -- Update loop for this player
    local connection
    connection = RunService.RenderStepped:Connect(function()
        if not espEnabled then
            box.Visible = false
            nameTag.Visible = false
            return
        end

        if not player.Character or not player.Character:FindFirstChild("Head") then
            box.Visible = false
            nameTag.Visible = false
            return
        end

        local head = player.Character.Head
        local root = player.Character:FindFirstChild("HumanoidRootPart") or head
        local pos = root.Position
        local size = root.Size

        -- Compute the 3D corners of the character
        local top = pos + Vector3.new(0, size.Y/2 + 1, 0)
        local bottom = pos - Vector3.new(0, size.Y/2 + 1, 0)
        local left = pos - Vector3.new(size.X/2 + 1, 0, 0)
        local right = pos + Vector3.new(size.X/2 + 1, 0, 0)

        -- Convert to screen space
        local topScreen, onScreen = Camera:WorldToScreenPoint(top)
        if not onScreen then
            box.Visible = false
            nameTag.Visible = false
            return
        end
        local bottomScreen = Camera:WorldToScreenPoint(bottom)
        local leftScreen = Camera:WorldToScreenPoint(left)
        local rightScreen = Camera:WorldToScreenPoint(right)

        local width = (rightScreen.X - leftScreen.X)
        local height = (bottomScreen.Y - topScreen.Y)

        -- Update box
        box.Position = Vector2.new(leftScreen.X, topScreen.Y)
        box.Size = Vector2.new(width, height)
        box.Visible = true

        -- Update nametag
        local headScreen = Camera:WorldToScreenPoint(head.Position)
        nameTag.Position = Vector2.new(headScreen.X, headScreen.Y - 20)
        nameTag.Text = player.Name
        nameTag.Visible = true
    end)

    espData.connection = connection
end

-- Initialise ESP for existing players and new ones
local function setupESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            createESP(player)
        end
    end

    Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then
            createESP(player)
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        if espObjects[player] then
            if espObjects[player].box then espObjects[player].box:Remove() end
            if espObjects[player].name then espObjects[player].name:Remove() end
            if espObjects[player].connection then espObjects[player].connection:Disconnect() end
            espObjects[player] = nil
        end
    end)
end

-- Toggle ESP on/off
local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        print("ESP Enabled")
    else
        print("ESP Disabled")
    end

    -- Show/hide all existing ESP objects
    for player, data in pairs(espObjects) do
        if data.box then data.box.Visible = espEnabled end
        if data.name then data.name.Visible = espEnabled end
    end
end

-- ======================== GUI Menu ========================

local function createMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 110)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = screenGui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 25)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Delta Cheat"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Parent = frame

    -- ESP toggle button
    local espButton = Instance.new("TextButton")
    espButton.Size = UDim2.new(0, 80, 0, 30)
    espButton.Position = UDim2.new(0, 10, 0, 30)
    espButton.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    espButton.Text = "ESP"
    espButton.TextColor3 = Color3.new(1, 1, 1)
    espButton.Parent = frame
    espButton.MouseButton1Click:Connect(toggleESP)

    -- Aimbot toggle button (enables/disables the keybind)
    local aimbotButton = Instance.new("TextButton")
    aimbotButton.Size = UDim2.new(0, 80, 0, 30)
    aimbotButton.Position = UDim2.new(0, 100, 0, 30)
    aimbotButton.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    aimbotButton.Text = "Aimbot: OFF"
    aimbotButton.TextColor3 = Color3.new(1, 1, 1)
    aimbotButton.Parent = frame

    local aimbotActive = false
    aimbotButton.MouseButton1Click:Connect(function()
        aimbotActive = not aimbotActive
        aimbotEnabled = aimbotActive
        aimbotButton.Text = aimbotActive and "Aimbot: ON" or "Aimbot: OFF"
        print("Aimbot mode: " .. tostring(aimbotActive))
    end)

    -- Keybind: Right Shift to aim
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == AIMBOT_KEY and aimbotEnabled then
            local target = getNearestPlayer()
            if target then
                aimAtPlayer(target)
            end
        end
    end)
end

-- ======================== Initialisation ========================

setupESP()
createMenu()

-- Cleanup on teleport/exit
LocalPlayer.OnTeleport:Connect(function()
    for _, obj in pairs(espDrawingObjects) do
        pcall(function() obj:Remove() end)
    end
    for player, data in pairs(espObjects) do
        if data.connection then data.connection:Disconnect() end
    end
end)

print("Delta Cheat loaded successfully!")
