local RunService = game:GetService("RunService")

-- WindUI loader (from example)
local cloneref = (cloneref or clonereference or function(instance) return instance end)
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))

local local RunService = game:GetService("RunService")

-- WindUI loader (from example)
local cloneref = (cloneref or clonereference or function(instance) return instance end)
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))

local WindUI

do
    local ok, result = pcall(function()
        return require("./src/Init")
    end)

    if ok then
        WindUI = result
    else
        if cloneref(game:GetService("RunService"):IsStudio()) then
            WindUI = require(cloneref(ReplicatedStorage:WaitForChild("WindUI"):WaitForChild("Init")))
        else
            WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))()
        end
    end
end

-- Colors
local Purple = Color3.fromHex("#7775F2")
local Yellow = Color3.fromHex("#ECA201")
local Green  = Color3.fromHex("#10C550")
local Grey   = Color3.fromHex("#83889E")
local Blue   = Color3.fromHex("#257AF7")
local Red    = Color3.fromHex("#EF4F1D")

-- Window
local Window = WindUI:CreateWindow({
    Title = "Evil Hub",
    Folder = "EvilHub",
    Icon = "solar:folder-2-bold-duotone",
    NewElements = true,
    HideSearchBar = false,
    OpenButton = {
        Title = "Open Evil Hub",
        CornerRadius = UDim.new(1,0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.5,
        Color = ColorSequence.new(
            Color3.fromHex("#30FF6A"),
            Color3.fromHex("#e7ff2f")
        )
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

Window:Tag({
    Title = "v" .. tostring(WindUI.Version or "3"),
    Icon = "github",
    Color = Color3.fromHex("#1c1c1c"),
    Border = true,
})

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local function getChar()
    return game.Players.LocalPlayer.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

----------------------------------------------------------------------
-- Aimbot Tab (UI only)
----------------------------------------------------------------------
local AimbotTab = Window:Tab({
    Title = "Aimbot",
    Icon = "solar:target-bold",
    IconColor = Red,
    IconShape = "Square",
    Border = true,
})

AimbotTab:Toggle({
    Title = "Enable Aimbot (UI only)",
    Callback = function(state)
        getgenv().aimbotEnabled = state
    end
})

AimbotTab:Dropdown({
    Title = "Target Part",
    Values = {"Head", "Torso", "HumanoidRootPart"},
    Value = "Head",
    Callback = function(part)
        getgenv().aimbotTargetPart = part
    end
})

AimbotTab:Slider({
    Title = "Aimbot FOV",
    Step = 1,
    Value = {
        Min = 50,
        Max = 300,
        Default = 120,
    },
    Callback = function(fov)
        getgenv().aimbotFOV = fov
    end
})

----------------------------------------------------------------------
-- Teleport Tab (dev tools)
----------------------------------------------------------------------
local TeleportTab = Window:Tab({
    Title = "Teleport",
    Icon = "solar:square-transfer-horizontal-bold",
    IconColor = Green,
    IconShape = "Square",
    Border = true,
})

local tpHistory = {}
local tpIndex = 0

local function recordTP()
    local hrp = getHRP()
    if not hrp then return end
    table.insert(tpHistory, hrp.CFrame)
    tpIndex = #tpHistory
end

TeleportTab:Button({
    Title = "Teleport: Spawn",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(0, 5, 0)
        end
    end
})

TeleportTab:Button({
    Title = "Teleport: High Ground",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(300, 80, -120)
        end
    end
})

TeleportTab:Button({
    Title = "Teleport: Shop",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(-50, 8, 200)
        end
    end
})

TeleportTab:Space()

-- Saved position
local savedPosition

TeleportTab:Button({
    Title = "Save Current Position",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            savedPosition = hrp.CFrame
        end
    end
})

TeleportTab:Button({
    Title = "Teleport to Saved Position",
    Callback = function()
        local hrp = getHRP()
        if hrp and savedPosition then
            recordTP()
            hrp.CFrame = savedPosition
        end
    end
})

TeleportTab:Space()

-- History
TeleportTab:Button({
    Title = "Teleport Back",
    Callback = function()
        local hrp = getHRP()
        if hrp and tpIndex > 1 then
            tpIndex = tpIndex - 1
            hrp.CFrame = tpHistory[tpIndex]
        end
    end
})

TeleportTab:Button({
    Title = "Teleport Forward",
    Callback = function()
        local hrp = getHRP()
        if hrp and tpIndex < #tpHistory then
            tpIndex = tpIndex + 1
            hrp.CFrame = tpHistory[tpIndex]
        end
    end
})

TeleportTab:Space()

-- Teleport to camera
TeleportTab:Button({
    Title = "Teleport to Camera",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = workspace.CurrentCamera.CFrame
        end
    end
})

-- Teleport to XYZ
TeleportTab:Input({
    Title = "Teleport to XYZ",
    Desc = "Format: x y z",
    Placeholder = "0 10 0",
    Callback = function(text)
        local x, y, z = text:match("(-?%d+)%s+(-?%d+)%s+(-?%d+)")
        local hrp = getHRP()
        if x and y and z and hrp then
            recordTP()
            hrp.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
        end
    end
})

TeleportTab:Space()

-- Teleport to NPCs
local npcFolder = workspace:FindFirstChild("NPCs")
local npcList = {}

if npcFolder then
    for _, npc in ipairs(npcFolder:GetChildren()) do
        table.insert(npcList, npc.Name)
    end
end

if #npcList == 0 then
    npcList = {"No NPCs found"}
end

TeleportTab:Dropdown({
    Title = "Teleport to NPC",
    Values = npcList,
    Value = npcList[1],
    Callback = function(selected)
        if not npcFolder then return end
        if selected == "No NPCs found" then return end
        local npc = npcFolder:FindFirstChild(selected)
        local hrp = getHRP()
        if npc and npc:FindFirstChild("HumanoidRootPart") and hrp then
            recordTP()
            hrp.CFrame = npc.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
        end
    end
})

TeleportTab:Space()

-- Map markers
local markers = {}
local markerNames = {}
local markerDropdown

markerDropdown = TeleportTab:Dropdown({
    Title = "Teleport to Marker",
    Values = {"No markers yet"},
    Value = "No markers yet",
    Callback = function(selected)
        if selected == "No markers yet" then return end
        local hrp = getHRP()
        if not hrp then return end
        for i, marker in ipairs(markers) do
            if markerNames[i] == selected then
                recordTP()
                hrp.CFrame = marker.CFrame + Vector3.new(0, 3, 0)
                break
            end
        end
    end
})

TeleportTab:Button({
    Title = "Place Marker",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end

        local marker = Instance.new("Part")
        marker.Size = Vector3.new(1,1,1)
        marker.Position = hrp.Position
        marker.Anchored = true
        marker.BrickColor = BrickColor.new("Bright yellow")
        marker.Name = "DevMarker"
        marker.Parent = workspace

        table.insert(markers, marker)
        local name = "Marker #" .. tostring(#markers)
        table.insert(markerNames, name)

        markerDropdown:Refresh(markerNames)
    end
})

----------------------------------------------------------------------
-- Player Tab
----------------------------------------------------------------------
local PlayerTab = Window:Tab({
    Title = "Player",
    Icon = "solar:home-2-bold",
    IconColor = Grey,
    IconShape = "Square",
    Border = true,
})

PlayerTab:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = {
        Min = 16,
        Max = 100,
        Default = 16,
    },
    Callback = function(value)
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            c.Humanoid.WalkSpeed = value
        end
    end
})

PlayerTab:Slider({
    Title = "JumpPower",
    Step = 1,
    Value = {
        Min = 50,
        Max = 150,
        Default = 50,
    },
    Callback = function(value)
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            c.Humanoid.JumpPower = value
        end
    end
})

PlayerTab:Button({
    Title = "Reset Character",
    Color = Red,
    Callback = function()
        local c = getChar()
        if c then c:BreakJoints() end
    end
})

----------------------------------------------------------------------
-- Crosshair Tab
----------------------------------------------------------------------
local CrosshairTab = Window:Tab({
    Title = "Crosshair",
    Icon = "solar:cursor-square-bold",
    IconColor = Blue,
    IconShape = "Square",
    Border = true,
})

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local crosshairGui = Instance.new("ScreenGui")
crosshairGui.Name = "EvilHubCrosshair"
crosshairGui.ResetOnSpawn = false
crosshairGui.Parent = playerGui

local crosshairFrame = Instance.new("Frame")
crosshairFrame.Size = UDim2.new(0, 4, 0, 4)
crosshairFrame.Position = UDim2.new(0.5, -2, 0.5, -2)
crosshairFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshairFrame.BorderSizePixel = 0
crosshairFrame.Parent = crosshairGui

local crosshairEnabled = true
local crosshairSensitivity = 50
local baseSize = 4
local cam = workspace.CurrentCamera
local lastLook = cam.CFrame.LookVector
local intensity = 0

CrosshairTab:Toggle({
    Title = "Enable Crosshair",
    Value = true,
    Callback = function(state)
        crosshairEnabled = state
        crosshairFrame.Visible = state
    end
})

CrosshairTab:Slider({
    Title = "Crosshair Size",
    Step = 1,
    Value = {
        Min = 4,
        Max = 40,
        Default = 4,
    },
    Callback = function(size)
        baseSize = size
    end
})

CrosshairTab:Slider({
    Title = "Tracking Sensitivity",
    Step = 1,
    Value = {
        Min = 10,
        Max = 200,
        Default = 50,
    },
    Callback = function(value)
        crosshairSensitivity = value
    end
})

RunService.RenderStepped:Connect(function()
    if not crosshairEnabled then return end
    local currentLook = cam.CFrame.LookVector
    local delta = (currentLook - lastLook).Magnitude
    intensity = math.clamp(intensity + delta * crosshairSensitivity, 0, 20)
    local size = baseSize + intensity
    crosshairFrame.Size = UDim2.new(0, size, 0, size)
    intensity = intensity * 0.9
    lastLook = currentLook
end)

----------------------------------------------------------------------
-- Spectate Tab
----------------------------------------------------------------------
local SpectateTab = Window:Tab({
    Title = "Spectate",
    Icon = "solar:info-square-bold",
    IconColor = Purple,
    IconShape = "Square",
    Border = true,
})

local spectatePlayers = {}
local currentSpectate = nil
local camera = workspace.CurrentCamera
local spectateDropdown

local function refreshSpectateList()
    spectatePlayers = {}
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr ~= player then
            table.insert(spectatePlayers, plr.Name)
        end
    end
    if #spectatePlayers == 0 then
        spectatePlayers = {"No players available"}
    end
    if spectateDropdown then
        spectateDropdown:Refresh(spectatePlayers)
    end
end

spectateDropdown = SpectateTab:Dropdown({
    Title = "Spectate Player",
    Values = {"No players available"},
    Value = "No players available",
    Callback = function(selected)
        if selected == "No players available" then
            currentSpectate = nil
            return
        end
        currentSpectate = game.Players:FindFirstChild(selected)
    end
})

SpectateTab:Button({
    Title = "Stop Spectating",
    Callback = function()
        currentSpectate = nil
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            camera.CameraSubject = c.Humanoid
        end
    end
})

RunService.RenderStepped:Connect(function()
    if currentSpectate and currentSpectate.Character and currentSpectate.Character:FindFirstChild("Humanoid") then
        camera.CameraSubject = currentSpectate.Character.Humanoid
    end
end)

game.Players.PlayerAdded:Connect(refreshSpectateList)
game.Players.PlayerRemoving:Connect(refreshSpectateList)
refreshSpectateList()

----------------------------------------------------------------------
-- Settings Tab
----------------------------------------------------------------------
local SettingsTab = Window:Tab({
    Title = "Settings",
    Icon = "solar:folder-with-files-bold",
    IconColor = Yellow,
    IconShape = "Square",
    Border = true,
})

SettingsTab:Dropdown({
    Title = "UI Theme",
    Values = {"Dark", "Light", "Classic"},
    Value = "Dark",
    Callback = function(theme)
        print("Theme selected:", theme)
    end
})

SettingsTab:Toggle({
    Title = "Show FPS (flag only)",
    Callback = function(state)
        getgenv().showFPS = state
    end
})

SettingsTab:Button({
    Title = "Unload Evil Hub",
    Color = Red,
    Callback = function()
        Window:Destroy()
    end
})

do
    local ok, result = pcall(function()
        return require("./src/Init")
    end)

    if ok then
        WindUI = result
    else
        if cloneref(game:GetService("RunService"):IsStudio()) then
            WindUI = require(cloneref(ReplicatedStorage:WaitForChild("WindUI"):WaitForChild("Init")))
        else
            WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
        end
    end
end

-- Colors
local Purple = Color3.fromHex("#7775F2")
local Yellow = Color3.fromHex("#ECA201")
local Green  = Color3.fromHex("#10C550")
local Grey   = Color3.fromHex("#83889E")
local Blue   = Color3.fromHex("#257AF7")
local Red    = Color3.fromHex("#EF4F1D")

-- Window
local Window = WindUI:CreateWindow({
    Title = "Evil Hub",
    Folder = "EvilHub",
    Icon = "solar:folder-2-bold-duotone",
    NewElements = true,
    HideSearchBar = false,
    OpenButton = {
        Title = "Open Evil Hub",
        CornerRadius = UDim.new(1,0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.5,
        Color = ColorSequence.new(
            Color3.fromHex("#30FF6A"),
            Color3.fromHex("#e7ff2f")
        )
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

Window:Tag({
    Title = "v" .. tostring(WindUI.Version or "3"),
    Icon = "github",
    Color = Color3.fromHex("#1c1c1c"),
    Border = true,
})

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local function getChar()
    return game.Players.LocalPlayer.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

----------------------------------------------------------------------
-- Aimbot Tab (UI only)
----------------------------------------------------------------------
local AimbotTab = Window:Tab({
    Title = "Aimbot",
    Icon = "solar:target-bold",
    IconColor = Red,
    IconShape = "Square",
    Border = true,
})

AimbotTab:Toggle({
    Title = "Enable Aimbot (UI only)",
    Callback = function(state)
        getgenv().aimbotEnabled = state
    end
})

AimbotTab:Dropdown({
    Title = "Target Part",
    Values = {"Head", "Torso", "HumanoidRootPart"},
    Value = "Head",
    Callback = function(part)
        getgenv().aimbotTargetPart = part
    end
})

AimbotTab:Slider({
    Title = "Aimbot FOV",
    Step = 1,
    Value = {
        Min = 50,
        Max = 300,
        Default = 120,
    },
    Callback = function(fov)
        getgenv().aimbotFOV = fov
    end
})

----------------------------------------------------------------------
-- Teleport Tab (dev tools)
----------------------------------------------------------------------
local TeleportTab = Window:Tab({
    Title = "Teleport",
    Icon = "solar:square-transfer-horizontal-bold",
    IconColor = Green,
    IconShape = "Square",
    Border = true,
})

local tpHistory = {}
local tpIndex = 0

local function recordTP()
    local hrp = getHRP()
    if not hrp then return end
    table.insert(tpHistory, hrp.CFrame)
    tpIndex = #tpHistory
end

TeleportTab:Button({
    Title = "Teleport: Spawn",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(0, 5, 0)
        end
    end
})

TeleportTab:Button({
    Title = "Teleport: High Ground",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(300, 80, -120)
        end
    end
})

TeleportTab:Button({
    Title = "Teleport: Shop",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = CFrame.new(-50, 8, 200)
        end
    end
})

TeleportTab:Space()

-- Saved position
local savedPosition

TeleportTab:Button({
    Title = "Save Current Position",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            savedPosition = hrp.CFrame
        end
    end
})

TeleportTab:Button({
    Title = "Teleport to Saved Position",
    Callback = function()
        local hrp = getHRP()
        if hrp and savedPosition then
            recordTP()
            hrp.CFrame = savedPosition
        end
    end
})

TeleportTab:Space()

-- History
TeleportTab:Button({
    Title = "Teleport Back",
    Callback = function()
        local hrp = getHRP()
        if hrp and tpIndex > 1 then
            tpIndex = tpIndex - 1
            hrp.CFrame = tpHistory[tpIndex]
        end
    end
})

TeleportTab:Button({
    Title = "Teleport Forward",
    Callback = function()
        local hrp = getHRP()
        if hrp and tpIndex < #tpHistory then
            tpIndex = tpIndex + 1
            hrp.CFrame = tpHistory[tpIndex]
        end
    end
})

TeleportTab:Space()

-- Teleport to camera
TeleportTab:Button({
    Title = "Teleport to Camera",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            recordTP()
            hrp.CFrame = workspace.CurrentCamera.CFrame
        end
    end
})

-- Teleport to XYZ
TeleportTab:Input({
    Title = "Teleport to XYZ",
    Desc = "Format: x y z",
    Placeholder = "0 10 0",
    Callback = function(text)
        local x, y, z = text:match("(-?%d+)%s+(-?%d+)%s+(-?%d+)")
        local hrp = getHRP()
        if x and y and z and hrp then
            recordTP()
            hrp.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
        end
    end
})

TeleportTab:Space()

-- Teleport to NPCs
local npcFolder = workspace:FindFirstChild("NPCs")
local npcList = {}

if npcFolder then
    for _, npc in ipairs(npcFolder:GetChildren()) do
        table.insert(npcList, npc.Name)
    end
end

if #npcList == 0 then
    npcList = {"No NPCs found"}
end

TeleportTab:Dropdown({
    Title = "Teleport to NPC",
    Values = npcList,
    Value = npcList[1],
    Callback = function(selected)
        if not npcFolder then return end
        if selected == "No NPCs found" then return end
        local npc = npcFolder:FindFirstChild(selected)
        local hrp = getHRP()
        if npc and npc:FindFirstChild("HumanoidRootPart") and hrp then
            recordTP()
            hrp.CFrame = npc.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
        end
    end
})

TeleportTab:Space()

-- Map markers
local markers = {}
local markerNames = {}
local markerDropdown

markerDropdown = TeleportTab:Dropdown({
    Title = "Teleport to Marker",
    Values = {"No markers yet"},
    Value = "No markers yet",
    Callback = function(selected)
        if selected == "No markers yet" then return end
        local hrp = getHRP()
        if not hrp then return end
        for i, marker in ipairs(markers) do
            if markerNames[i] == selected then
                recordTP()
                hrp.CFrame = marker.CFrame + Vector3.new(0, 3, 0)
                break
            end
        end
    end
})

TeleportTab:Button({
    Title = "Place Marker",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end

        local marker = Instance.new("Part")
        marker.Size = Vector3.new(1,1,1)
        marker.Position = hrp.Position
        marker.Anchored = true
        marker.BrickColor = BrickColor.new("Bright yellow")
        marker.Name = "DevMarker"
        marker.Parent = workspace

        table.insert(markers, marker)
        local name = "Marker #" .. tostring(#markers)
        table.insert(markerNames, name)

        markerDropdown:Refresh(markerNames)
    end
})

----------------------------------------------------------------------
-- Player Tab
----------------------------------------------------------------------
local PlayerTab = Window:Tab({
    Title = "Player",
    Icon = "solar:home-2-bold",
    IconColor = Grey,
    IconShape = "Square",
    Border = true,
})

PlayerTab:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = {
        Min = 16,
        Max = 100,
        Default = 16,
    },
    Callback = function(value)
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            c.Humanoid.WalkSpeed = value
        end
    end
})

PlayerTab:Slider({
    Title = "JumpPower",
    Step = 1,
    Value = {
        Min = 50,
        Max = 150,
        Default = 50,
    },
    Callback = function(value)
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            c.Humanoid.JumpPower = value
        end
    end
})

PlayerTab:Button({
    Title = "Reset Character",
    Color = Red,
    Callback = function()
        local c = getChar()
        if c then c:BreakJoints() end
    end
})

----------------------------------------------------------------------
-- Crosshair Tab
----------------------------------------------------------------------
local CrosshairTab = Window:Tab({
    Title = "Crosshair",
    Icon = "solar:cursor-square-bold",
    IconColor = Blue,
    IconShape = "Square",
    Border = true,
})

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local crosshairGui = Instance.new("ScreenGui")
crosshairGui.Name = "EvilHubCrosshair"
crosshairGui.ResetOnSpawn = false
crosshairGui.Parent = playerGui

local crosshairFrame = Instance.new("Frame")
crosshairFrame.Size = UDim2.new(0, 4, 0, 4)
crosshairFrame.Position = UDim2.new(0.5, -2, 0.5, -2)
crosshairFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshairFrame.BorderSizePixel = 0
crosshairFrame.Parent = crosshairGui

local crosshairEnabled = true
local crosshairSensitivity = 50
local baseSize = 4
local cam = workspace.CurrentCamera
local lastLook = cam.CFrame.LookVector
local intensity = 0

CrosshairTab:Toggle({
    Title = "Enable Crosshair",
    Value = true,
    Callback = function(state)
        crosshairEnabled = state
        crosshairFrame.Visible = state
    end
})

CrosshairTab:Slider({
    Title = "Crosshair Size",
    Step = 1,
    Value = {
        Min = 4,
        Max = 40,
        Default = 4,
    },
    Callback = function(size)
        baseSize = size
    end
})

CrosshairTab:Slider({
    Title = "Tracking Sensitivity",
    Step = 1,
    Value = {
        Min = 10,
        Max = 200,
        Default = 50,
    },
    Callback = function(value)
        crosshairSensitivity = value
    end
})

RunService.RenderStepped:Connect(function()
    if not crosshairEnabled then return end
    local currentLook = cam.CFrame.LookVector
    local delta = (currentLook - lastLook).Magnitude
    intensity = math.clamp(intensity + delta * crosshairSensitivity, 0, 20)
    local size = baseSize + intensity
    crosshairFrame.Size = UDim2.new(0, size, 0, size)
    intensity = intensity * 0.9
    lastLook = currentLook
end)

----------------------------------------------------------------------
-- Spectate Tab
----------------------------------------------------------------------
local SpectateTab = Window:Tab({
    Title = "Spectate",
    Icon = "solar:info-square-bold",
    IconColor = Purple,
    IconShape = "Square",
    Border = true,
})

local spectatePlayers = {}
local currentSpectate = nil
local camera = workspace.CurrentCamera
local spectateDropdown

local function refreshSpectateList()
    spectatePlayers = {}
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr ~= player then
            table.insert(spectatePlayers, plr.Name)
        end
    end
    if #spectatePlayers == 0 then
        spectatePlayers = {"No players available"}
    end
    if spectateDropdown then
        spectateDropdown:Refresh(spectatePlayers)
    end
end

spectateDropdown = SpectateTab:Dropdown({
    Title = "Spectate Player",
    Values = {"No players available"},
    Value = "No players available",
    Callback = function(selected)
        if selected == "No players available" then
            currentSpectate = nil
            return
        end
        currentSpectate = game.Players:FindFirstChild(selected)
    end
})

SpectateTab:Button({
    Title = "Stop Spectating",
    Callback = function()
        currentSpectate = nil
        local c = getChar()
        if c and c:FindFirstChild("Humanoid") then
            camera.CameraSubject = c.Humanoid
        end
    end
})

RunService.RenderStepped:Connect(function()
    if currentSpectate and currentSpectate.Character and currentSpectate.Character:FindFirstChild("Humanoid") then
        camera.CameraSubject = currentSpectate.Character.Humanoid
    end
end)

game.Players.PlayerAdded:Connect(refreshSpectateList)
game.Players.PlayerRemoving:Connect(refreshSpectateList)
refreshSpectateList()

----------------------------------------------------------------------
-- Settings Tab
----------------------------------------------------------------------
local SettingsTab = Window:Tab({
    Title = "Settings",
    Icon = "solar:folder-with-files-bold",
    IconColor = Yellow,
    IconShape = "Square",
    Border = true,
})

SettingsTab:Dropdown({
    Title = "UI Theme",
    Values = {"Dark", "Light", "Classic"},
    Value = "Dark",
    Callback = function(theme)
        print("Theme selected:", theme)
    end
})

SettingsTab:Toggle({
    Title = "Show FPS (flag only)",
    Callback = function(state)
        getgenv().showFPS = state
    end
})

SettingsTab:Button({
    Title = "Unload Evil Hub",
    Color = Red,
    Callback = function()
        Window:Destroy()
    end
})
