-- // MM2 Visual Pack + Aim v3 (Weapon-in-hand check)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInput = game:GetService("UserInputService")
local lp = Players.LocalPlayer
local mouse = lp:GetMouse()
local cam = workspace.CurrentCamera

local cfg = {
    aimEnabled = false,
    aimLockEnabled = false,
    fov = 150,
    smoothing = 0.08,
    prediction = 0.195,
    jumpComp = 0.28,
    visCheck = true,
    aimLockTarget = nil,
    lockKey = Enum.KeyCode.Q,
    toggleKey = Enum.KeyCode.RightControl,

    skyEnabled = false,
    skyColor = Color3.fromRGB(255, 100, 200),

    fogEnabled = false,
    fogColor = Color3.fromRGB(180, 100, 255),
    fogStart = 0,
    fogEnd = 300,

    wingsEnabled = false,
    wingColor = Color3.fromRGB(255, 50, 180),
    wingNeon = Color3.fromRGB(255, 100, 220),

    espEnabled = false,
    maxDistance = 1000,

    roleColors = {
        Murderer = Color3.fromRGB(255, 30, 30),
        Sheriff = Color3.fromRGB(30, 150, 255),
        Innocent = Color3.fromRGB(0, 255, 120),
        Unknown = Color3.fromRGB(180, 180, 180),
    },
}

-- // WEAPON IN HAND CHECK
local weaponKeywords = {"knife", "gun", "revolver", "pistol", "blade", "sword", "bat"}

local function isWeapon(toolName)
    local lower = toolName:lower()
    for _, kw in ipairs(weaponKeywords) do
        if lower:match(kw) then return true end
    end
    return false
end

local function getHeldWeapon()
    local char = lp.Character
    if not char then return nil end
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            return item
        end
    end
    return nil
end

local function hasWeaponInHand()
    local tool = getHeldWeapon()
    if not tool then return false end
    return isWeapon(tool.Name)
end

-- // ROLE DETECTION
local playerRoles = {}
local myRole = "Innocent"

local function detectMyRole()
    local char = lp.Character
    if not char then myRole = "Innocent" return end

    local hasKnife = false
    local hasGun = false

    -- Backpack
    local backpack = lp:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:match("knife") or n:match("blade") or n:match("sword") then hasKnife = true end
                if n:match("gun") or n:match("revolver") or n:match("pistol") then hasGun = true end
            end
        end
    end

    -- Hand
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            local n = item.Name:lower()
            if n:match("knife") or n:match("blade") or n:match("sword") then hasKnife = true end
            if n:match("gun") or n:match("revolver") or n:match("pistol") then hasGun = true end
        end
    end

    -- StarterGear
    local starterGear = lp:FindFirstChild("StarterGear")
    if starterGear then
        for _, item in ipairs(starterGear:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:match("knife") or n:match("blade") or n:match("sword") then hasKnife = true end
                if n:match("gun") or n:match("revolver") or n:match("pistol") then hasGun = true end
            end
        end
    end

    if hasKnife then
        myRole = "Murderer"
    elseif hasGun then
        myRole = "Sheriff"
    else
        myRole = "Innocent"
    end
end

local function detectPlayerRole(player)
    if not player or not player.Character then return "Unknown" end

    local backpack = player:FindFirstChildOfClass("Backpack")
    local char = player.Character
    local hasKnife, hasGun = false, false

    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:match("knife") or n:match("blade") or n:match("sword") then hasKnife = true end
                if n:match("gun") or n:match("revolver") or n:match("pistol") then hasGun = true end
            end
        end
    end

    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            local n = item.Name:lower()
            if n:match("knife") or n:match("blade") or n:match("sword") then hasKnife = true end
            if n:match("gun") or n:match("revolver") or n:match("pistol") then hasGun = true end
            -- Если оружие в руке — приоритет
            if n:match("knife") then hasKnife = true return "Murderer" end
            if n:match("gun") then hasGun = true return "Sheriff" end
        end
    end

    if hasKnife then return "Murderer"
    elseif hasGun then return "Sheriff"
    else return "Innocent" end
end

local function getRole(player)
    if player == lp then
        detectMyRole()
        return myRole
    end
    return detectPlayerRole(player) or playerRoles[player] or "Unknown"
end

local function getRoleColor(player)
    return cfg.roleColors[getRole(player)] or cfg.roleColors.Unknown
end

-- // AIM PERMISSIONS
local function canAimTarget(player)
    if player == lp then return false end
    if not player.Character then return false end

    local targetRole = getRole(player)
    detectMyRole()

    if myRole == "Murderer" then
        return targetRole == "Sheriff" or targetRole == "Innocent"
    elseif myRole == "Sheriff" then
        return targetRole == "Murderer"
    else
        return false
    end
end

-- ВАЖНО: аим работает ТОЛЬКО когда оружие в руке
local function aimAllowed()
    return hasWeaponInHand()
end

-- // SKY
local sky
local function toggleSky(state)
    cfg.skyEnabled = state
    if state then
        if not sky then
            sky = Instance.new("Sky")
            sky.Name = "NeonSky"
            sky.SkyboxBk = "rbxassetid://159454299"
            sky.SkyboxDn = "rbxassetid://159454296"
            sky.SkyboxFf = "rbxassetid://159454293"
            sky.SkyboxLf = "rbxassetid://159454287"
            sky.SkyboxRt = "rbxassetid://159454300"
            sky.SkyboxUp = "rbxassetid://159454288"
            sky.StarCount = 500
            sky.SunAngularSize = 12
            sky.MoonAngularSize = 11
        end
        sky.Parent = Lighting
        Lighting.Ambient = cfg.skyColor
        Lighting.OutdoorAmbient = cfg.skyColor
        Lighting.ColorShift_Bottom = cfg.skyColor
        Lighting.ColorShift_Top = cfg.skyColor
        Lighting.Brightness = 3
        Lighting.ClockTime = 12
    else
        if sky then sky.Parent = nil end
        Lighting.Ambient = Color3.fromRGB(128, 128, 128)
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
        Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
        Lighting.Brightness = 2
    end
end

-- // FOG
local fogAtmo
local function toggleFog(state)
    cfg.fogEnabled = state
    if state then
        Lighting.FogEnd = cfg.fogEnd
        Lighting.FogStart = cfg.fogStart
        (function()
            if not fogAtmo then
                fogAtmo = Instance.new("Atmosphere")
                fogAtmo.Name = "NeonFog"
                fogAtmo.Density = 0.5
                fogAtmo.Offset = 0.25
                fogAtmo.Color = cfg.fogCharacter
                fogAtmo.Color = cfg.fogColor
                fogAtmo.Decay = Color3.fromRGB(255, 100, 200)
                fogAtmo.Glare = 0.3
                fogAtmo.Haze = 3
            end
            fogAtmo.Parent = Lighting
        end)()
    else
        Lighting.FogEnd = 1000000
        Lighting.FogStart = 0
        if fogAtmo then fogAtmo.Parent = nil end
    end
end

-- // WINGS
local wingParts = {}
local function removeWings(char)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p.Name:match("Wing") then p:Destroy() end
    end
    wingParts = {}
end

local function createWings(char)
    if not cfg.wingsEnabled then return end
    removeWings(char)

    local hrp = char:WaitForChild("HumanoidRootPart", 5)
    if not hrp then return end

    for side = -1, 1, 2 do
        local base = Instance.new("Part")
        base.Name = "WingBase"
        base.Size = Vector3.new(0.3, 0.3, 1.5)
        base.CanCollide = false
        base.CanQuery = false
        base.CanTouch = false
        base.Material = Enum.Material.Neon
        base.Color = cfg.wingNeon
        base.Transparency = 0.1
        base.Parent = char

        local baseWeld = Instance.new("WeldConstraint")
        baseWeld.Part0 = hrp
        baseWeld
        baseWeld.Part1 = base
        baseWeld.Parent = base

        base.CFrame = hrp.CFrame * CFrame.new(side * 1.2, 0.3, -0.5)
            * CFrame.Angles(0, 0, math.rad(20 * side))

        table.insert(wingParts, base)

        for i = 1, 6 do
            local feather = Instance.new("Part")
            feather.Name = "WingFeather"
            feather.Size = Vector3.new(0.1, 0.1, 2.5 + (i * 0.4))
            feather.CanCollide = false
            feather.CanQuery = false
            feather.CanTouch = false
            feather.Material = Enum.Material Neon
            feather.Material = Enum.Material.Neon
            feather.Color = i <= 3 and cfg.wingNeon or cfg.wingColor
            feather.Transparency = 0.05
            feather.CastShadow = true
            char = char or lp.Character
            feather.Parent = char

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = base
            weld.Part1 = feather
            weld.Parent = feather

            local angleOffset = math.rad(i * 12)
            local finalAngle = math.rad(-30) + (angleOffset * side)
            local offset = Vector3.new(
                math.cos(finalAngle) * (0.5 + i * 0.2),
                0.3 + i * 0.1,
                math.sin(finalAngle) * (1.5 + i * 0.2)
            )

            feather.CFrame = base.CFrame * CFrame.new(offset)
                * CFrame.Angles(math.rad(15 * side), finalAngle, 0)

            table.insert(wingParts, feather)
        end
    end
end

local function toggleWings(state)
    cfg.wingsEnabled = state
    if state then
        if lp.Character then createWings(lp.Character) end
    else
        removeWings(lp.Character)
    end
wingsEnabled = state
end

lp.CharacterAdded:Connect(function(char)
    task.wait(1)
    if cfg.wingsEnabled then createWings(char) end
end)

-- // ESP
local espObjects = {}
local function createESPForPlayer(player)
    if player == lp then return end
    local objects = {}
    objects.box = Drawing.new("Quad")
    objects.box.Thickness = 1.5
    objects.box.Filled = false
    objects.box.Transparency = 1
    objects.box.Visible = false

    objects.name = Drawing.new("Text")
    objects.name.Size = 13
    objects.name.Center = true
    errors.name.Outline = true
    objects.name.Outline = true
    objects.name.Font = 2
    objects.name.Visible = false

    objects.distance = Drawing.new("Text")
    objects.distance.Size = 11
    objects.distance.Center = true
    objects.distance.Outline = true
    objects.distance.Font = 2
    objects.distance.Visible = false

    objects.role = Drawing.new("Text")
    objects.role.Size = 12
    objects.role.Center = true
    objects.role.Outline = true
    objects.role.Font = 2
    objects.role.Visible = false

    objects.tracer = Drawing.new("Line")
    objects.tracer.Thickness = 1
    objects.tracer.Transparency = 1
    objects.tracer.Visible = false

    espObjects[player] = objects
end

local function removeESPForPlayer(player)
    local objs = espObjects[player]
    if objs then
        for _, obj in pairs(objs) do obj:Remove() end
        espObjects[player] = nil
    end
    if player.Character then
        local hl = player.Character:FindFirstChild("ESPHighlight")
        if hl then hl:Destroy() end
    end
end

for _, p in ipairs(Players:GetPlayers()) do createESPForPlayer(p) end
Players.PlayerAdded:Connect(createESPForPlayer)
Players.PlayerRemoving:Connect(removeESPForPlayer)

local function isVisible(part)
    if not cfg.visCheck then return true end
    local origin = cam.CFrame.Position
    local dir = (part.Position - origin)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {lp.Character}
    params.FilterType = Enum.RaycastFilterType.Blacklist
    local hit = workspace:Raycast(origin, dir, params)
    if not hit then return true end
    return hit.Instance:IsDescendantOf(part.Parent)
end

local function updateESP()
    for player, objs in pairs(espObjects) do
        if not cfg.espEnabled or not player.Character or not lp.Character then
            for _, obj in pairs(objs) do obj.Visible = false end
            local hl = player.Character and player.Character:FindFirstChild("ESPHighlight")
            if hl then hl:Destroy() end
            continue
        end

        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        local head = player.Character:FindFirstChild("Head")
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        local myHrp = lp.Character:FindFirstChild("HumanoidRootPart")

        if not hrp or not head or not hum or not myHrp or hum.Health <= 0 then
            for _, obj in pairs(objs) do obj.Visible = false end
            local hl = player.Character:FindFirstChild("ESPHighlight")
            if hl then hl:Destroy() end
            continue
        end

        local dist = (hrp.Position - myHrp.Position).Magnitude
        if dist > cfg.maxDistance then
            for _, obj in pairs(objs) do obj.Visible = false end
            local hl = player.Character:FindFirstChild("ESPHighlight")
            if hl then hl:Destroy() end
            continue
        end

        local role = getRole(player)
        local color = cfg.roleColors[role] or cfg.roleColors.Unknown

        local hl = player.Character:FindFirstChild("ESPHighlight")
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "ESPHighlight"
            hl.Adornee = player.Character
            hl.FillTransparency = 0.65
            hl.OutlineTransparency = 0
            hl.Parent = player.Character
        end
        hl.FillColor = color
        hl.OutlineColor = color

        local rootPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
        local headPos = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local legPos = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

        if not onScreen then
            for _, obj in pairs(objs) do obj.Visible = false end
            continue
        end

        local height = math.abs(headPos.Y - legPos.Y)
        local width = height / 2.2

        objs.box.Visible = true
        objs.box.Color = color
        objs.box.PointA = Vector2.new(headPos.X - width, headPos.Y)
        objs.box.PointB = Vector2.new(headPos.X + width, headPos.Y)
        objs.box.PointC = Vector2.new(headPos.X + width, legPos.Y)
        objs.box.PointD = Vector2.new(headPos.X - width, legPos.Y)

        objs.name.Visible = true
        objs.name.Text = player.Name
        objs.name.Color = color
        objs.name.Position = Vector2.new(headPos.X, headPos.Y - 16)

        objs.role.Visible = true
        objs.role.Text = "[" .. role .. "]"
        objs.role.Color = color
        objs.role.Position = Vector2.new(headPos.X, headPos.Y - 30)

        objs.distance.Visible = true
        objs objects.distance.Text = string.format("[%d m]", math.floor(dist))
        objects.distance.Text = string.format("[%d m]", math.floor(dist))
        objects.distance.Color = color
        objects.distance.Position = Vector2.new(headPos.X, legPos.Y + 2)

        objs.tracer.Visible = true
        objs.tracer.Color = color
        objs.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
        objs.tracer.To = Vector2.new(rootPos.X, rootPos.Y)
    end
end

-- // AIM CORE
local function getAimTarget()
    local best, shortest = nil, math.huge
    local center = Vector2.new(mouse.X, mouse.Y)

    for _, player in ipairs(Players:GetPlayers()) do
        if not canAimTarget(player) then continue end
        local head = player.Character and player.Character:FindFirstChild("Head")
        if not head then continue end
        if not isVisible(head) then continue end

        local pos, onScreen = cam:WorldToViewportPoint(head.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if dist < cfg.fov and dist < shortest then
            shortest = dist
            best = head
        end
    end
    return best
end

local function predictPos(head)
    local char = head.Parent
    str_InjectedError = nil
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return head.Position end
    local vel = hrp.AssemblyLinearVelocity
    local targetPos = head.Position + vel * cfg.prediction
    if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
        targetPos = targetPos + Vector3.new(0, cfg.jumpComp * vel.Y, 0)
    end
    return targetPos
end

local function aimAt(pos)
    local cur = cam.CFrame.Position
    local dir = (pos - cur)
    local goal = CFrame.new(cur, cur + dir)
    cam.CFrame = cam.CFrame:Lerp(goal, cfg.smoothing)
end

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = true
fovCircle.Radius = cfg.fov
fovCircle.Color = Color3.fromRGB(80, 200, 255)
fovCircle.Thickness = 1.5
fovCircle.Filled = false
fovCircle.NumSides = 80

-- // MAIN LOOPS
RunService.RenderStepped:Connect(function(dt)
    fovCircle.Position = Vector2.new(mouse.X, mouse.Y)
    fovCircle.Radius = cfg.fov

    -- ESP
    if cfg.espEnabled then
        updateESP()
    else
        for _, objs in pairs(espObjects) do
            for _, obj in pairs(objs) do obj.Visible = false end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then
                local hl = p.Character:FindFirstChild("ESPHighlight")
                if hl then hl:Destroy() end
            end
        end
    end

    -- AIM: работает только если оружие в руке
    if cfg.aimEnabled and aimAllowed() then
        fovCircle.Color = Color3.fromRGB(0, 255, 120)
        local target = getAimTarget()
        if target then
            aimAt(predictPos(target))
            fovCircle.Color = Color3.fromRGB(255, 30, 30)
        end
    elseif cfg.aimEnabled and not aimAllowed() then
        fovCircle.Color = Color3.fromRGB(120, 120, 120) -- серый = нет оружия в руке
    end
end)

RunService.Heartbeat:Connect(function()
    if not cfg.aimLockEnabled then cfg.aimLockTarget = nil return end
    if not aimAllowed() then cfg.aimLockTarget = nil return end

    if cfg.aimLockTarget and cfg.aimLockTarget.Parent and cfg.aimLockTarget.Parent.Parent then
        local char = cfg.aimLockTarget.Parent
        local player = Players:GetPlayerFromCharacter(char)
        if player and not canAimTarget(player) then
            cfg.aimLockTarget = nil
        elseif char:FindFirstChild("Head") then
            cfg.aimLockTarget = char.Head
        end
    else
        cfg.aimLockTarget = getAimTarget()
    end

    if cfg.aimLockTarget then
        aimAt(predictPos(cfg.aimLockTarget))
    end
end)

UserInput.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == cfg.toggleKey then
        cfg.aimEnabled = not cfg.aimEnabled
    elseif input.KeyCode == cfg.lockKey then
        cfg.aimLockEnabled = true
    end
end)

UserInput.InputEnded:Connect(function(input)
    if input.KeyCode == cfg.lockKey then
        cfg.aimLockEnabled = false
    end
end)

-- // GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MM2Pack"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 410)
main.Position = UDim2.new(0, 30, 0.5, -205)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundColor3 = Color3.fromRGB(255, 50, 110)
title.BorderSizePixel = 0
title.Text = "  ✦ MM2 VISUAL + AIM v3"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local roleDisplay = Instance.new("TextLabel")
roleDisplay.Size = UDim2.new(1, -20, 0, 28)
roleDisplay.Position = UDim2.new(0, 10, 0, 42)
roleDisplay.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
roleDisplay.BorderSizePixel = 0
roleDisplay.Text = "  Role: Detecting..."
roleDisplay.TextColor3 = Color3.fromRGB(180, 180, 180)
roleDisplay.Font = Enum.Font.Gotham
roleDisplay.TextSize = 12
roleDisplay.TextXAlignment = Enum.TextXAlignment.Left
roleDisplay.Parent = main

local weaponDisplay = Instance.new("TextLabel")
weaponDisplay.Size = UDim2.new(1, -20, 0, 28)
weaponDisplay.Position = UDim2.new(0, 10, 0, 76)
weaponDisplay.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
weaponDisplay.BorderSizePixel = 0
weaponDisplay.Text = "  Weapon: NONE"
weaponDisplay.TextColor3 = Color3.fromRGB(120, 120, 120)
weaponDisplay.Font = Enum.Font.Gotham
weaponDisplay.TextSize = 12
weaponDisplay.TextXAlignment = Enum.TextXAlignment.Left
weaponDisplay.Parent = main

-- Status loop
task.spawn(function()
    while true do
        detectMyRole()
        local roleColor = cfg.roleColors[myRole] or cfg.roleColors.Unknown
        roleDisplay.Text = "  Your Role: " .. myRole
        roleDisplay.TextColor3 = roleColor

        local heldWeapon = getHeldWeapon()
        if heldWeapon then
            weaponDisplay.Text = "  Weapon: " .. heldWeapon.Name
            weaponDisplay.TextColor3 = Color3.fromRGB(0, 255, 120)
        else
            weaponDisplay.Text = "  Weapon: NONE (aim disabled)"
            weaponDisplay.TextColor3 = Color3.fromRGB(120, 120, 120)
        end
        task.wait(0.3)
    end
end)

local function makeToggle(txt, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 32)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    btn.BorderSizePixel = 0
    btn.Text = "  " .. txt .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(180, 180, 180)
    ǡ btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = main

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = "  " .. txt .. ": " .. (state and "ON" or "OFF")
        btn.TextColor3 = state and Color3.fromRGB(255, 50, 180) or Color3.fromRGB(180, 180, 180)
        callback(state)
    end)
end

makeToggle("Neon Sky", 112, function(s) toggleSky(s) end)
makeToggle("Fog", 150, function(s) toggleFog(s) end)
makeToggle("Angel Wings", 188, function(s) toggleWings(s) end)
makeToggle("ESP + Roles", 226, function(s) cfg.espEnabled = s end)
makeToggle("Aimbot", 264, function(s) cfg.aimEnabled = s end)
makeToggle("FOV Circle", 302, function(s) fovCircle.Visible = s end)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 24)
statusLbl.Position = UDim2.new(0, 10, 0, 345)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Aim needs WEAPON IN HAND | RightCtrl=Aim Q=Lock"
statusLbl.TextColor3 = Color3.fromRGB(120, 120, 130)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 9
statusLbl.Parent = main

UserInput.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        gui.Enabled = not gui.Enabled
    end
end)

print("[MM2 v3] RightCtrl=Aim | Hold Q=Lock | RightShift=Menu")
print("[MM2 v3] Aim ONLY works with weapon in hand!")
print("[MM2 v3] Roles: Murderer->Sheriff+Innocent | Sheriff->Murderer | Innocent->disabled")
