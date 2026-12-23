-- NDS ULTIMATE | Natural Disaster Survival
-- Client-side utility GUI for Delta Executor (Android).
-- Some features are local-only and may not replicate to the game server.
-- God mode / other-player control are intentionally not implemented.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local CORE = game:GetService("CoreGui")
local GUI_NAME = "NDSUltimate"

pcall(function()
    local old = CORE:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local connections = {}
local active = {}
local lastSafeCFrame
local airPlatform

local function getCharacter()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local function disconnect(key)
    local c = connections[key]
    if c then
        pcall(function() c:Disconnect() end)
        connections[key] = nil
    end
end

local function destroyAirPlatform()
    disconnect("airwalk")
    if airPlatform then
        airPlatform:Destroy()
        airPlatform = nil
    end
end

local function setFeature(name, state)
    active[name] = state

    if name == "Infinite Jump" then
        disconnect("infiniteJump")
        if state then
            connections.infiniteJump = UIS.JumpRequest:Connect(function()
                local _, hum = getCharacter()
                if hum and hum.Health > 0 then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        end

    elseif name == "Air Walk" then
        destroyAirPlatform()
        if state then
            local p = Instance.new("Part")
            p.Name = "NDS_AirWalk_Local"
            p.Size = Vector3.new(7, 1, 7)
            p.Transparency = 1
            p.Anchored = true
            p.CanCollide = true
            p.CanTouch = false
            p.CanQuery = false
            p.Parent = workspace
            airPlatform = p

            connections.airwalk = RunService.Heartbeat:Connect(function()
                local _, hum, root = getCharacter()
                if not root or not hum or hum.Health <= 0 or not p.Parent then return end
                p.Position = root.Position - Vector3.new(0, 3.5, 0)
            end)
        end

    elseif name == "Anti Void" then
        disconnect("antiVoid")
        if state then
            connections.antiVoid = RunService.Heartbeat:Connect(function()
                local _, hum, root = getCharacter()
                if not root or not hum or hum.Health <= 0 then return end
                if root.Position.Y > -10 then
                    lastSafeCFrame = root.CFrame
                elseif root.Position.Y < -25 and lastSafeCFrame then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.CFrame = lastSafeCFrame + Vector3.new(0, 5, 0)
                end
            end)
        end

    elseif name == "Anti Fling" then
        disconnect("antiFling")
        if state then
            connections.antiFling = RunService.Heartbeat:Connect(function()
                local _, hum, root = getCharacter()
                if not root or not hum or hum.Health <= 0 then return end
                -- Local safeguard only; avoids extreme character velocities.
                if root.AssemblyLinearVelocity.Magnitude > 150 then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end

    elseif name == "Speed Boost" then
        local _, hum = getCharacter()
        if hum then hum.WalkSpeed = state and 28 or 16 end

    elseif name == "Jump Boost" then
        local _, hum = getCharacter()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = state and 75 or 50
        end

    elseif name == "Disaster Alert" then
        disconnect("disasterAlert")
        if state then
            local seen = {}
            connections.disasterAlert = RunService.Heartbeat:Connect(function()
                local pg = player:FindFirstChildOfClass("PlayerGui")
                if not pg then return end
                for _, obj in ipairs(pg:GetDescendants()) do
                    if obj:IsA("TextLabel") and obj.Visible then
                        local s = obj.Text
                        if s ~= "" and (s:lower():find("disaster") or s:lower():find("approaching")) then
                            if not seen[s] then
                                seen[s] = true
                                warn("[NDS ALERT] " .. s)
                            end
                        end
                    end
                end
            end)
        end

    elseif name == "Auto Respawn Notice" then
        disconnect("respawnNotice")
        if state then
            connections.respawnNotice = player.CharacterAdded:Connect(function()
                warn("[NDS] Character respawned.")
            end)
        end
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CORE

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(330, 410)
main.Position = UDim2.new(0.5, -165, 0.5, -205)
main.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(35, 43, 59)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "NDS ULTIMATE"
title.TextColor3 = Color3.fromRGB(245, 247, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hide = Instance.new("TextButton")
hide.Size = UDim2.fromOffset(32, 28)
hide.Position = UDim2.new(1, -72, 0, 8)
hide.Text = "—"
hide.TextColor3 = Color3.new(1,1,1)
hide.BackgroundColor3 = Color3.fromRGB(70, 80, 100)
hide.Font = Enum.Font.GothamBold
hide.TextSize = 16
hide.Parent = header
Instance.new("UICorner", hide).CornerRadius = UDim.new(0, 6)

local unload = Instance.new("TextButton")
unload.Size = UDim2.fromOffset(32, 28)
unload.Position = UDim2.new(1, -36, 0, 8)
unload.Text = "X"
unload.TextColor3 = Color3.new(1,1,1)
unload.BackgroundColor3 = Color3.fromRGB(150, 55, 60)
unload.Font = Enum.Font.GothamBold
unload.TextSize = 13
unload.Parent = header
Instance.new("UICorner", unload).CornerRadius = UDim.new(0, 6)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(46, 46)
reopen.Position = UDim2.new(0, 12, 0.5, -23)
reopen.Text = "NDS"
reopen.TextColor3 = Color3.new(1,1,1)
reopen.BackgroundColor3 = Color3.fromRGB(35, 115, 90)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 12
reopen.Visible = false
reopen.Parent = gui
Instance.new("UICorner", reopen).CornerRadius = UDim.new(1, 0)

local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -16, 0, 34)
tabs.Position = UDim2.fromOffset(8, 52)
tabs.BackgroundTransparency = 1
tabs.Parent = main

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -16, 1, -100)
content.Position = UDim2.fromOffset(8, 92)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.CanvasSize = UDim2.new()
content.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.Parent = content
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.fromOffset(0, list.AbsoluteContentSize.Y + 8)
end)

local function clearRows()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= list then child:Destroy() end
    end
end

local function addToggle(label, feature)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 40)
    b.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
    b.TextColor3 = Color3.fromRGB(240, 243, 250)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Parent = content
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

    local function refresh()
        b.Text = label .. "     [" .. (active[feature] and "ON" or "OFF") .. "]"
        b.BackgroundColor3 = active[feature]
            and Color3.fromRGB(35, 105, 78)
            or Color3.fromRGB(43, 49, 64)
    end

    b.Activated:Connect(function()
        setFeature(feature, not active[feature])
        refresh()
    end)
    refresh()
end

local function addInfo(label, description)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -4, 0, 48)
    l.BackgroundColor3 = Color3.fromRGB(35, 40, 53)
    l.TextColor3 = Color3.fromRGB(205, 212, 225)
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextWrapped = true
    l.Text = label .. "\n" .. description
    l.Parent = content
    Instance.new("UICorner", l).CornerRadius = UDim.new(0, 7)
end

local pages = {
    Player = function()
        addToggle("Air Walk", "Air Walk")
        addToggle("Infinite Jump", "Infinite Jump")
        addToggle("Anti Fling", "Anti Fling")
        addToggle("Speed Boost", "Speed Boost")
        addToggle("Jump Boost", "Jump Boost")
    end,
    Survival = function()
        addToggle("Anti Void", "Anti Void")
        addToggle("Disaster Alert", "Disaster Alert")
        addToggle("Auto Respawn Notice", "Auto Respawn Notice")
        addInfo("Survival note", "These are client-side helpers. They cannot guarantee survival against server-controlled disasters.")
    end,
    Troll = function()
        addInfo("Object interaction", "Use the game's normal prompts and interaction controls. Client-only scripts cannot force ownership of server objects.")
        addInfo("Vehicles", "Use vehicles through their built-in seats and controls. This menu does not bypass vehicle permissions.")
        addInfo("Player controls", "No remote freeze, chat control, or forced actions on other players are included.")
    end,
    Settings = function()
        addInfo("Hide GUI", "Tap the minus button. Use the floating NDS button to reopen.")
        addInfo("Unload", "Tap X to disable active features and remove the interface.")
        addInfo("Compatibility", "Some game updates or executor restrictions may prevent client-side features from working.")
    end
}

local function showPage(name)
    clearRows()
    pages[name]()
end

local tabNames = {"Player", "Survival", "Troll", "Settings"}
for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 78, 1, 0)
    b.Position = UDim2.fromOffset((i - 1) * 81, 0)
    b.BackgroundColor3 = Color3.fromRGB(45, 54, 72)
    b.Text = name
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Parent = tabs
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.Activated:Connect(function() showPage(name) end)
end

hide.Activated:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)
reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

local function cleanup()
    for key, value in pairs(connections) do
        if typeof(value) == "RBXScriptConnection" then
            pcall(function() value:Disconnect() end)
        elseif typeof(value) == "Instance" then
            pcall(function() value:Destroy() end)
        end
        connections[key] = nil
    end
    if airPlatform then airPlatform:Destroy(); airPlatform = nil end
    for feature in pairs(active) do active[feature] = false end
    if gui then gui:Destroy() end
end

unload.Activated:Connect(cleanup)

player.CharacterAdded:Connect(function()
    task.wait(1)
    local _, hum = getCharacter()
    if hum then
        if active["Speed Boost"] then hum.WalkSpeed = 28 end
        if active["Jump Boost"] then hum.UseJumpPower = true; hum.JumpPower = 75 end
    end
end)

showPage("Player")
print("[NDS ULTIMATE] Loaded.")
