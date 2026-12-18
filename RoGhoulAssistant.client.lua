-- Ro-Ghoul Assistant — safe Roblox Studio prototype
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- RightShift: show/hide menu. This script does not automate combat or modify public-game state.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ORANGE = Color3.fromRGB(255, 132, 0)
local BG = Color3.fromRGB(22, 22, 22)
local PANEL = Color3.fromRGB(29, 29, 29)
local ROW = Color3.fromRGB(38, 38, 38)
local MUTED = Color3.fromRGB(155, 155, 155)
local WHITE = Color3.fromRGB(238, 238, 238)
local CYAN = Color3.fromRGB(0, 190, 230)

local config = {
    menuVisible = true,
    autoStart = false,
    showTarget = true,
    showNPCHealth = true,
    showDistance = true,
    showFPS = false,
    disableCameraShake = false,
    showAnimations = true,
    notifications = true,
    selectedBoss = "Gyakusatsu",
}

local old = playerGui:FindFirstChild("RoGhoulAssistant")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RoGhoulAssistant"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(760, 540)
main.Position = UDim2.new(0.5, -380, 0.5, -270)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Visible = config.menuVisible
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 9)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(58, 58, 58)
mainStroke.Thickness = 1

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 66)
top.BackgroundColor3 = PANEL
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 8)
title.Size = UDim2.new(1, -120, 0, 27)
title.Font = Enum.Font.GothamBold
title.Text = "RO-GHOUL ASSISTANT"
title.TextColor3 = ORANGE
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(19, 36)
subtitle.Size = UDim2.new(1, -130, 0, 18)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Studio prototype  •  RightShift — show / hide"
subtitle.TextColor3 = MUTED
subtitle.TextSize = 11
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 30)
close.Position = UDim2.new(1, -46, 0, 17)
close.BackgroundColor3 = ROW
close.Text = "×"
close.TextColor3 = WHITE
close.TextSize = 23
close.Font = Enum.Font.GothamBold
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() main.Visible = false end)

-- Drag window by its header.
do
    local dragging, dragInput, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local tabBar = Instance.new("Frame")
tabBar.Position = UDim2.fromOffset(12, 76)
tabBar.Size = UDim2.new(1, -24, 0, 38)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 5)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local body = Instance.new("Frame")
body.Position = UDim2.fromOffset(12, 124)
body.Size = UDim2.new(1, -24, 1, -136)
body.BackgroundColor3 = PANEL
body.BorderSizePixel = 0
body.Parent = main
Instance.new("UICorner", body).CornerRadius = UDim.new(0, 7)

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.new(0, 14, 1, -25)
status.Size = UDim2.new(1, -28, 0, 17)
status.Font = Enum.Font.Gotham
status.Text = "Status: ready  •  Combat automation disabled"
status.TextColor3 = MUTED
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = body

local function makeLabel(parent, text, y, color, height)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(14, y)
    label.Size = UDim2.new(1, -28, 0, height or 24)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color or WHITE
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function makeToggle(parent, text, y, key, callback)
    local row = Instance.new("Frame")
    row.Position = UDim2.fromOffset(10, y)
    row.Size = UDim2.new(1, -20, 0, 38)
    row.BackgroundColor3 = ROW
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(11, 0)
    label.Size = UDim2.new(1, -65, 1, 0)
    label.Font = Enum.Font.GothamSemibold
    label.Text = text
    label.TextColor3 = WHITE
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local toggle = Instance.new("TextButton")
    toggle.AnchorPoint = Vector2.new(1, 0.5)
    toggle.Position = UDim2.new(1, -9, 0.5, 0)
    toggle.Size = UDim2.fromOffset(42, 23)
    toggle.BorderSizePixel = 0
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 10
    toggle.Parent = row
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local enabled = config[key] == true
        toggle.Text = enabled and "ON" or "OFF"
        toggle.BackgroundColor3 = enabled and ORANGE or Color3.fromRGB(65, 65, 65)
        toggle.TextColor3 = enabled and Color3.fromRGB(25, 25, 25) or WHITE
    end
    refresh()
    toggle.MouseButton1Click:Connect(function()
        config[key] = not config[key]
        refresh()
        if callback then callback(config[key]) end
    end)
    return row
end

local function makeButton(parent, text, y, callback)
    local button = Instance.new("TextButton")
    button.Position = UDim2.fromOffset(10, y)
    button.Size = UDim2.new(1, -20, 0, 34)
    button.BackgroundColor3 = ORANGE
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextColor3 = Color3.fromRGB(25, 25, 25)
    button.TextSize = 12
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function makeValue(parent, caption, value, y)
    local label = makeLabel(parent, caption, y, ORANGE, 20)
    label.Text ..= "  " .. tostring(value)
    return label
end

local pages = {}
local function newPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, -32)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = ORANGE
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = body
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.Parent = page
    pages[name] = page
    return page
end

local pageAuto = newPage("Auto Farm")
makeLabel(pageAuto, "FARMING / SAFE ASSISTANT", 0, ORANGE, 22)
makeToggle(pageAuto, "Auto Start preference (UI only)", 28, "autoStart")
makeToggle(pageAuto, "Show target information", 72, "showTarget")
makeToggle(pageAuto, "Show NPC health", 116, "showNPCHealth")
makeToggle(pageAuto, "Show distance", 160, "showDistance")
makeLabel(pageAuto, "Boss Tracker", 210, ORANGE, 22)
makeLabel(pageAuto, "Tracks a test NPC named Gyakusatsu in your own place.", 238, MUTED, 22)
local bossNameLabel = makeLabel(pageAuto, "Boss: not found", 268, WHITE, 22)
local bossHealthLabel = makeLabel(pageAuto, "Health: --", 296, WHITE, 22)
local bossHeartsLabel = makeLabel(pageAuto, "Hearts: -- / 4", 324, WHITE, 22)
local bossDistanceLabel = makeLabel(pageAuto, "Distance: --", 352, WHITE, 22)
makeLabel(pageAuto, "Combat actions are intentionally not implemented.", 386, MUTED, 24)

local pageAim = newPage("Silent Aim")
makeLabel(pageAim, "VISUAL TRACKING", 0, ORANGE, 22)
makeToggle(pageAim, "Show target information", 28, "showTarget")
makeToggle(pageAim, "Show NPC health", 72, "showNPCHealth")
makeToggle(pageAim, "Show distance", 116, "showDistance")
makeLabel(pageAim, "No aiming, targeting or hit manipulation is performed.", 166, MUTED, 38)

local pageWebhook = newPage("Webhook")
makeLabel(pageWebhook, "NOTIFICATIONS", 0, ORANGE, 22)
makeToggle(pageWebhook, "Local UI notifications", 28, "notifications")
makeLabel(pageWebhook, "External webhook delivery is not configured.", 76, MUTED, 38)

local pagePvp = newPage("PvP")
makeLabel(pagePvp, "PVP STATUS", 0, ORANGE, 22)
makeLabel(pagePvp, "This tab is informational only.", 30, MUTED, 24)
makeLabel(pagePvp, "No auto-attack, aim assist or player manipulation.", 60, MUTED, 38)

local pageMisc = newPage("Miscellaneous")
makeLabel(pageMisc, "MISCELLANEOUS", 0, ORANGE, 22)
makeToggle(pageMisc, "Show FPS counter", 28, "showFPS")
makeToggle(pageMisc, "Camera shake preference (UI only)", 72, "disableCameraShake")
makeToggle(pageMisc, "Show animations preference", 116, "showAnimations")
makeButton(pageMisc, "Refresh player stats", 166, function()
    status.Text = "Status: stats refreshed"
end)

local pageStats = newPage("Stat Tracker")
makeLabel(pageStats, "PLAYER STAT TRACKER", 0, ORANGE, 22)
local levelLabel = makeLabel(pageStats, "Level: --", 30, WHITE, 22)
local rcLabel = makeLabel(pageStats, "RC: --", 58, WHITE, 22)
local yenLabel = makeLabel(pageStats, "Yen: --", 86, WHITE, 22)
local repLabel = makeLabel(pageStats, "Reputation: --", 114, WHITE, 22)
makeLabel(pageStats, "Reads values only when matching leaderstats exist.", 154, MUTED, 38)

local pageSettings = newPage("Settings")
makeLabel(pageSettings, "SETTINGS", 0, ORANGE, 22)
makeToggle(pageSettings, "Auto-open menu on script start", 28, "menuVisible", function(value)
    main.Visible = value
end)
makeButton(pageSettings, "Reset UI preferences", 78, function()
    config.autoStart = false
    config.showTarget = true
    config.showNPCHealth = true
    config.showDistance = true
    config.showFPS = false
    config.disableCameraShake = false
    config.showAnimations = true
    status.Text = "Status: preferences reset (runtime only)"
    -- Rebuild current page to refresh visible toggle states.
    showPage("Settings")
end)
makeLabel(pageSettings, "RightShift toggles the menu. Settings reset when the script restarts.", 126, MUTED, 42)

local tabNames = {"Auto Farm", "Silent Aim", "Webhook", "PvP", "Miscellaneous", "Stat Tracker", "Settings"}
local tabButtons = {}
function showPage(name)
    for pageName, page in pairs(pages) do page.Visible = pageName == name end
    for tabName, button in pairs(tabButtons) do
        button.BackgroundColor3 = tabName == name and ORANGE or ROW
        button.TextColor3 = tabName == name and Color3.fromRGB(25, 25, 25) or WHITE
    end
end

for i, name in ipairs(tabNames) do
    local button = Instance.new("TextButton")
    button.LayoutOrder = i
    button.Size = UDim2.new(1 / #tabNames, -5, 1, 0)
    button.BackgroundColor3 = ROW
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = name
    button.TextColor3 = WHITE
    button.TextSize = 10
    button.TextWrapped = true
    button.Parent = tabBar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    tabButtons[name] = button
    button.MouseButton1Click:Connect(function() showPage(name) end)
end
showPage("Auto Farm")

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)

local function findBoss()
    local boss = workspace:FindFirstChild(config.selectedBoss, true)
    if boss and boss:IsA("Model") then return boss end
    return nil
end

local elapsed = 0
local fpsFrames, fpsElapsed, fps = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    fpsFrames += 1
    fpsElapsed += dt
    if fpsElapsed >= 1 then
        fps = fpsFrames
        fpsFrames = 0
        fpsElapsed = 0
    end
    if elapsed < 0.25 then return end
    elapsed = 0

    local boss = findBoss()
    if boss then
        bossNameLabel.Text = "Boss: " .. boss.Name
        local humanoid = boss:FindFirstChildOfClass("Humanoid")
        if humanoid then
            bossHealthLabel.Text = string.format("Health: %.0f / %.0f", humanoid.Health, humanoid.MaxHealth)
        else
            bossHealthLabel.Text = "Health: no Humanoid found"
        end
        local hearts = boss:GetAttribute("Hearts")
        if typeof(hearts) == "number" then
            bossHeartsLabel.Text = string.format("Hearts: %d / 4", math.clamp(math.floor(hearts), 0, 4))
        else
            bossHeartsLabel.Text = "Hearts: add Number attribute 'Hearts' (0–4)"
        end
        local root = boss:FindFirstChild("HumanoidRootPart") or boss.PrimaryPart
        local char = player.Character
        local playerRoot = char and char:FindFirstChild("HumanoidRootPart")
        if root and playerRoot then
            bossDistanceLabel.Text = string.format("Distance: %.1f studs", (root.Position - playerRoot.Position).Magnitude)
        else
            bossDistanceLabel.Text = "Distance: --"
        end
    else
        bossNameLabel.Text = "Boss: not found (" .. config.selectedBoss .. ")"
        bossHealthLabel.Text = "Health: --"
        bossHeartsLabel.Text = "Hearts: -- / 4"
        bossDistanceLabel.Text = "Distance: --"
    end

    local stats = player:FindFirstChild("leaderstats")
    local function statText(name)
        local value = stats and stats:FindFirstChild(name)
        return value and tostring(value.Value) or "--"
    end
    levelLabel.Text = "Level: " .. statText("Level")
    rcLabel.Text = "RC: " .. statText("RC")
    yenLabel.Text = "Yen: " .. statText("Yen")
    repLabel.Text = "Reputation: " .. statText("Reputation")
    if config.showFPS then
        status.Text = "Status: ready  •  FPS: " .. tostring(fps) .. "  •  combat automation disabled"
    else
        status.Text = "Status: ready  •  RightShift: show / hide  •  combat automation disabled"
    end
end)
