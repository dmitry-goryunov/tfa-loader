-- Throw Food For Animals | Matcha Pro panel
-- Starts all requested automation modules. Run the loader again to unload.

local incomingSettings = type(_G.TFA_CONFIG) == "table" and _G.TFA_CONFIG or {}

if _G.TFA_PANEL_RUNNING then
    if type(_G.TFA_PANEL_SET) == "function" then
        _G.TFA_PANEL_SET(incomingSettings)
        print("[TFA] Settings applied to the active panel.")
    else
        _G.TFA_PANEL_STOP = true
        print("[TFA] Stopping existing panel; run the loader once more to start the update.")
    end
    return
end

_G.TFA_PANEL_RUNNING = true
_G.TFA_PANEL_STOP = false
local sessionId = (tonumber(_G.TFA_PANEL_GENERATION) or 0) + 1
_G.TFA_PANEL_GENERATION = sessionId

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mouse = player:GetMouse()
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local starter = workspace:WaitForChild("StarterArea")
local crossLine = starter:WaitForChild("CrossLine")

local state = {
    running = true, panel = true, farm = incomingSettings.farm ~= false,
    equip = incomingSettings.equip == true,
    upgrades = incomingSettings.upgrades == true,
    pullUpX2 = incomingSettings.pullUpX2 == true,
    skipAfterThrow = incomingSettings.skipAfterThrow == true,
    lastAction = "Use a config loader to choose modules",
}
_G.TFA_PANEL_STATE = state

local function onOff(value) return value and "ON" or "OFF" end

local drawings = {}
local function makeText(y, size)
    local text = Drawing.new("Text")
    text.Position = Vector2.new(24, y)
    text.Size = size or 15
    text.Font = 2
    text.Outline = true
    text.ZIndex = 3
    text.Color = Color3.fromRGB(235, 238, 250)
    text.Visible = true
    table.insert(drawings, text)
    return text
end

local panel = Drawing.new("Square")
panel.Position = Vector2.new(14, 128)
panel.Size = Vector2.new(420, 226)
panel.Filled = true
panel.Color = Color3.fromRGB(20, 23, 34)
panel.Transparency = 0.12
panel.Thickness = 1
panel.Visible = true
table.insert(drawings, panel)

local border = Drawing.new("Square")
border.Position = Vector2.new(14, 128)
border.Size = Vector2.new(420, 226)
border.Filled = false
border.Color = Color3.fromRGB(150, 100, 255)
border.Transparency = 0
border.Thickness = 2
border.Visible = true
table.insert(drawings, border)

local accent = Drawing.new("Square")
accent.Position = Vector2.new(14, 128)
accent.Size = Vector2.new(6, 226)
accent.Filled = true
accent.Color = Color3.fromRGB(150, 100, 255)
accent.Transparency = 0
accent.Visible = true
table.insert(drawings, accent)

local header = Drawing.new("Square")
header.Position = Vector2.new(20, 132)
header.Size = Vector2.new(410, 38)
header.Filled = true
header.Color = Color3.fromRGB(48, 31, 75)
header.Transparency = 0.05
header.ZIndex = 1
header.Visible = true
table.insert(drawings, header)

local title = makeText(140, 17)
title.Text = "TFA  /  AUTOMATION COMMAND CENTER"
title.Color = Color3.fromRGB(213, 184, 255)
local subtitle = makeText(158, 11)
subtitle.Text = "● ENGINE ONLINE   •   INDEPENDENT WORKERS"
subtitle.Color = Color3.fromRGB(139, 255, 191)
local row1 = makeText(184)
local row2 = makeText(208)
local row3 = makeText(232)
local row4 = makeText(256)
local row5 = makeText(280)
local row6 = makeText(311, 13)
local row7 = makeText(332, 13)
local buttonRows = {
    { field = "farm", y = 176 },
    { field = "equip", y = 200 },
    { field = "upgrades", y = 224 },
    { field = "pullUpX2", y = 248 },
    { field = "skipAfterThrow", y = 272 },
}
for _, button in ipairs(buttonRows) do
    local background = Drawing.new("Square")
    background.Position = Vector2.new(22, button.y)
    background.Size = Vector2.new(382, 21)
    background.Filled = true
    background.Transparency = 0.20
    background.Thickness = 1
    background.ZIndex = 1
    background.Visible = true
    button.background = background
    table.insert(drawings, background)
end

local function refreshPanel()
    for _, draw in ipairs(drawings) do
        draw.Visible = state.panel
    end
    if not state.panel then return end
    row1.Text = "●  FARM / PEAK METER                 [" .. onOff(state.farm) .. "]"
    row2.Text = "●  EQUIP BEST ANIMALS                [" .. onOff(state.equip) .. "]"
    row3.Text = "●  STAND + FENCE UPGRADES            [" .. onOff(state.upgrades) .. "]"
    row4.Text = "●  LIVE PULL-UP x2 CLAIM             [" .. onOff(state.pullUpX2) .. "]"
    row5.Text = "●  NEXT-THROW QUEUE                  [" .. onOff(state.skipAfterThrow) .. "]"
    row1.Color = state.farm and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 130, 130)
    row2.Color = state.equip and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 130, 130)
    row3.Color = state.upgrades and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 130, 130)
    row4.Color = state.pullUpX2 and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 130, 130)
    row5.Color = state.skipAfterThrow and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 130, 130)
    for _, button in ipairs(buttonRows) do
        button.background.Color = state[button.field]
            and Color3.fromRGB(35, 85, 64)
            or Color3.fromRGB(70, 35, 45)
    end
    row6.Text = "CONTROL: _G.TFA_TOGGLE(\"farm\")  •  OVERLAY IS STATUS-ONLY"
    row7.Text = "LIVE  ›  " .. state.lastAction
end

local function applySettings(settings)
    if type(settings) ~= "table" then return end
    for _, field in ipairs({ "farm", "equip", "upgrades", "pullUpX2", "skipAfterThrow" }) do
        if type(settings[field]) == "boolean" then
            state[field] = settings[field]
        end
    end
    state.lastAction = "Module settings applied"
    refreshPanel()
end
_G.TFA_PANEL_SET = applySettings

-- Matcha's Drawing overlay cannot receive physical clicks, so these are the
-- reliable one-line controls to run in Matcha's executor console.
_G.TFA_TOGGLE = function(field)
    if type(field) ~= "string" or type(state[field]) ~= "boolean" then
        warn("[TFA] Unknown module: " .. tostring(field))
        return
    end
    state[field] = not state[field]
    state.lastAction = field .. " " .. onOff(state[field])
    refreshPanel()
end

_G.TFA_PRESET = function(name)
    local presets = {
        all = { farm = true, equip = true, upgrades = true, pullUpX2 = true, skipAfterThrow = true },
        farm = { farm = true, equip = false, upgrades = false, pullUpX2 = false, skipAfterThrow = false },
        off = { farm = false, equip = false, upgrades = false, pullUpX2 = false, skipAfterThrow = false },
    }
    local preset = presets[string.lower(tostring(name))]
    if not preset then
        warn("[TFA] Presets: all, farm, off")
        return
    end
    applySettings(preset)
    state.lastAction = "Preset " .. string.lower(tostring(name)) .. " applied"
    refreshPanel()
end

local mouseWasDown = false
local function processPointer()
    local down = ismouse1pressed()
    if down and not mouseWasDown then
        local x, y = mouse.X, mouse.Y
        if x >= 22 and x <= 404 then
            for _, button in ipairs(buttonRows) do
                if y >= button.y and y <= button.y + 21 then
                    state[button.field] = not state[button.field]
                    state.lastAction = button.field .. " " .. onOff(state[button.field])
                    break
                end
            end
        end
    end
    mouseWasDown = down
end

local function invoke(name)
    local remote = remotes:FindFirstChild(name)
    if not remote then return false, "remote missing" end
    local ok, response = pcall(function() return remote:InvokeServer() end)
    if not ok then return false, "invoke failed" end
    if type(response) == "table" and response.Ok == false then
        return false, tostring(response.Reason or "not available")
    end
    return true, response
end

local meter = { marker = nil, holder = nil, lastY = nil, moving = false, clicked = false, clickAt = 0, lastScan = 0 }
local function resetMeter()
    meter.marker, meter.holder, meter.lastY = nil, nil, nil
    meter.moving, meter.clicked, meter.clickAt, meter.lastScan = false, false, 0, 0
end

local function findMeterMarker(sequence)
    for _, obj in ipairs(sequence:GetDescendants()) do
        if obj.ClassName == "Frame" then
            local hasText = false
            for _, child in ipairs(obj:GetChildren()) do
                if child.ClassName == "TextLabel" then
                    hasText = true
                    break
                end
            end
            local holder = obj.Parent
            if hasText and holder and holder.ClassName == "Frame" then
                local size, holderSize = obj.AbsoluteSize, holder.AbsoluteSize
                if size and holderSize
                    and holderSize.X > 0 and holderSize.Y > 0
                    and size.X >= holderSize.X * 1.15
                    and size.Y <= holderSize.Y * 0.18 then
                    return obj, holder
                end
            end
        end
    end
end

local function peakMeter(now, sequence)
    if not sequence then resetMeter() return end
    if (not meter.marker or not meter.marker.Parent) and now - meter.lastScan >= 0.12 then
        meter.lastScan = now
        meter.marker, meter.holder = findMeterMarker(sequence)
    end
    if meter.marker and meter.holder and meter.marker.Parent and not meter.clicked then
        local markerPosition = meter.marker.AbsolutePosition
        local holderPosition = meter.holder.AbsolutePosition
        local holderSize = meter.holder.AbsoluteSize
        if not (markerPosition and holderPosition and holderSize) then return end
        local y = markerPosition.Y
        local holderY, holderHeight = holderPosition.Y, holderSize.Y
        if meter.lastY and math.abs(y - meter.lastY) > 1 then meter.moving = true end
        meter.lastY = y
        -- The game awards its best rating at 92%+. This taps in that confirmed zone.
        if meter.moving and holderHeight > 0 and y <= holderY + holderHeight * 0.075 then
            mouse1click()
            meter.clicked = true
            meter.clickAt = now
            state.lastAction = "Peak throw tapped"
        end
    end
end

local nextTeleport = 0
local function teleportToLaunch(now, sequence)
    if sequence or now < nextTeleport then return end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local pos, size = starter.Position, starter.Size
    local minZ = pos.Z - size.Z * 0.5 + 0.75
    local maxZ = pos.Z + size.Z * 0.5 - 0.75
    local launchZ = math.clamp(crossLine.Position.Z - 1, minZ, maxZ)
    local launchY = pos.Y + size.Y * 0.5 - 1
    -- A single throttled move; the game's own controller initiates the throw.
    root.CFrame = CFrame.new(pos.X, launchY, launchZ)
    nextTeleport = now + 2.5
    state.lastAction = "Teleported to launch area"
end

local nextEquip, nextUpgrade, nextX2, nextX2Scan = 0, 0, 0, 0
local function clickPullUpX2(now)
    if now < nextX2 or now < nextX2Scan then return end
    nextX2Scan = now + 0.05
    local trainingGui = playerGui:FindFirstChild("TrainingGui")
    local templates = trainingGui and trainingGui:FindFirstChild("Templates")
    -- The live x2 is cloned outside Holder; the template is not clickable.
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj.Name == "TapBonus"
            and (obj.ClassName == "ImageButton" or obj.ClassName == "TextButton")
            and not (templates and obj:IsDescendantOf(templates)) then
            local position, size = obj.AbsolutePosition, obj.AbsoluteSize
            if size.X > 4 and size.Y > 4 then
                pcall(function() setrobloxinput(true) end)
                mousemoveabs(math.floor(position.X + size.X * 0.5), math.floor(position.Y + size.Y * 0.5))
                mouse1press()
                task.wait(0.04)
                mouse1release()
                nextX2 = now + 0.4
                state.x2Claims = (state.x2Claims or 0) + 1
                state.lastAction = "Claimed live pull-up x2 #" .. state.x2Claims
                return
            end
        end
    end
end

-- The meter must be sampled on rendered frames; a slow loop can miss its 92% window.
local meterConnection = RunService.RenderStepped:Connect(function()
    if not state.running or not state.farm then return end
    local ok, err = pcall(function()
        peakMeter(tick(), playerGui:FindFirstChild("ThrowSequence"))
    end)
    if not ok then
        state.lastAction = "Meter retry: " .. tostring(err)
        resetMeter()
    end
end)

local nextAdvance = 0
local function advanceThrow(now, sequence)
    if not state.skipAfterThrow or not sequence or not meter.clicked then return end
    -- Advance only after the peak tap, so it never steals the meter click.
    if now >= meter.clickAt + 1.25 and now >= nextAdvance then
        mouse1click()
        nextAdvance = now + 0.75
        state.lastAction = "Advancing post-throw sequence"
    end
end

-- Keep each gameplay action independent. A slow server response from one
-- module must never freeze farming, meter timing, or the x2 clicker.
task.spawn(function()
    while state.running and not _G.TFA_PANEL_STOP do
        local now = tick()
        state.farmWorkerAt = now
        if state.farm then
            local ok, err = pcall(function()
                local sequence = playerGui:FindFirstChild("ThrowSequence")
                teleportToLaunch(now, sequence)
                advanceThrow(now, sequence)
            end)
            if not ok then state.lastAction = "Farm worker retry: " .. tostring(err) end
        end
        task.wait(0.2)
    end
end)

task.spawn(function()
    while state.running and not _G.TFA_PANEL_STOP do
        local now = tick()
        state.x2WorkerAt = now
        if state.pullUpX2 then
            local ok, err = pcall(clickPullUpX2, now)
            if not ok then state.lastAction = "x2 worker retry: " .. tostring(err) end
        end
        task.wait(0.05)
    end
end)

task.spawn(function()
    while state.running and not _G.TFA_PANEL_STOP do
        local now = tick()
        state.equipWorkerAt = now
        if state.equip and now >= nextEquip then
            local ok, result = invoke("Plot_EquipBest")
            nextEquip = now + 8
            state.lastAction = ok and "Equip best confirmed" or ("Equip best: " .. result)
        end
        task.wait(0.4)
    end
end)

task.spawn(function()
    while state.running and not _G.TFA_PANEL_STOP do
        local now = tick()
        state.upgradeWorkerAt = now
        if state.upgrades and now >= nextUpgrade then
            local standOK, standResult = invoke("Stand_Upgrade")
            task.wait(0.2)
            local fenceOK, fenceResult = invoke("Plot_UpgradeFence")
            nextUpgrade = now + 15
            state.lastAction = (standOK or fenceOK) and "Upgrade request sent"
                or ("Upgrades: " .. tostring(standResult or fenceResult))
        end
        task.wait(0.4)
    end
end)

-- Matcha exposes InputBegan.KeyCode as a numeric enum value, not an EnumItem.
local KEY = {
    F1 = Enum.KeyCode.F1.Value,
    F2 = Enum.KeyCode.F2.Value,
    F3 = Enum.KeyCode.F3.Value,
    F4 = Enum.KeyCode.F4.Value,
    F5 = Enum.KeyCode.F5.Value,
    End = Enum.KeyCode.End.Value,
}

local lastKeyPress = {}
local function handleKey(key)
    local now = tick()
    if now - (lastKeyPress[key] or 0) < 0.25 then
        return
    end
    lastKeyPress[key] = now

    if key == KEY.F1 then
        state.farm = not state.farm
        state.lastAction = "Throw farm " .. onOff(state.farm)
    elseif key == KEY.F2 then
        state.equip = not state.equip
        state.lastAction = "Equip best " .. onOff(state.equip)
    elseif key == KEY.F3 then
        state.upgrades = not state.upgrades
        state.lastAction = "Auto upgrades " .. onOff(state.upgrades)
    elseif key == KEY.F4 then
        state.pullUpX2 = not state.pullUpX2
        state.lastAction = "Pull-up x2 " .. onOff(state.pullUpX2)
    elseif key == KEY.F5 then
        state.panel = not state.panel
    elseif key == KEY.End then
        _G.TFA_PANEL_STOP = true
    end
end

local inputConnection
inputConnection = UserInputService.InputBegan:Connect(function(input)
    handleKey(input.KeyCode)
end)

local hotkeys = {
    KEY.F1, KEY.F2, KEY.F3, KEY.F4, KEY.F5, KEY.End,
}
local heldKeys = {}
local function pollHotkeys()
    for _, key in ipairs(hotkeys) do
        local isDown = UserInputService:IsKeyDown(key)
        if isDown and not heldKeys[key] then
            handleKey(key)
        end
        heldKeys[key] = isDown
    end
end

refreshPanel()
task.spawn(function()
    local lastPanelRefresh = 0
    while state.running and not _G.TFA_PANEL_STOP do
        local now = tick()
        processPointer()
        local sequence = playerGui:FindFirstChild("ThrowSequence")
        if state.farm then
            local ok, err = pcall(function()
                teleportToLaunch(now, sequence)
                peakMeter(now, sequence)
                advanceThrow(now, sequence)
            end)
            if not ok then
                state.lastAction = "Farm retry: " .. tostring(err)
                resetMeter()
            end
        else
            resetMeter()
        end
        if now - lastPanelRefresh >= 0.15 then
            refreshPanel()
            lastPanelRefresh = now
        end
        task.wait(0.035)
    end
    state.running = false
    if inputConnection then inputConnection:Disconnect() end
    if meterConnection then meterConnection:Disconnect() end
    for _, draw in ipairs(drawings) do draw:Remove() end
    if _G.TFA_PANEL_GENERATION == sessionId then
        _G.TFA_PANEL_RUNNING = false
        _G.TFA_PANEL_STOP = false
        _G.TFA_PANEL_SET = nil
        _G.TFA_TOGGLE = nil
        _G.TFA_PRESET = nil
        _G.TFA_PANEL_STATE = nil
    end
    print("[TFA] Panel unloaded.")
end)

