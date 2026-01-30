local LP = game:GetService("Players").LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

local playerUI = {}

local bones = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LowerTorso", "RightUpperLeg"},
    {"UpperTorso", "LeftUpperArm"},
    {"UpperTorso", "RightUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"RightLowerArm", "RightHand"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"RightLowerLeg", "RightFoot"}
}

local function createPlayerUI(p)
    if p == LP then return end

    local healthBar = Drawing.new("Line")
    healthBar.Thickness = 2
    healthBar.Visible = false

    local skeleton = {}
    for _, boneNames in pairs(bones) do
        local line = Drawing.new("Line")
        line.Thickness = 1
        line.Visible = false
        skeleton[#skeleton + 1] = line
    end

    return {healthBar = healthBar, skeleton = skeleton}
end

local function updateSkeleton(ui, char, isAlly)
    if not char then return 0 end

    local skeletonColor = isAlly and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
    local visibleCount = 0

    for i, line in pairs(ui.skeleton) do
        local part1 = char:FindFirstChild(bones[i][1])
        local part2 = char:FindFirstChild(bones[i][2])

        if part1 and part2 then
            local pos1, onScreen1 = Camera:WorldToViewportPoint(part1.Position)
            local pos2, onScreen2 = Camera:WorldToViewportPoint(part2.Position)

            if onScreen1 and onScreen2 then
                line.Visible = true
                line.From = Vector2.new(pos1.X, pos1.Y)
                line.To = Vector2.new(pos2.X, pos2.Y)
                line.Color = skeletonColor
                visibleCount = visibleCount + 1
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end

    return visibleCount
end

local function updatePlayer(p)
    local ui = playerUI[p]
    if not ui then return end

    local char = p.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if char and hum and root and hum.Health > 0 then
        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)

        if onScreen then
            local isAlly = (p.Team == LP.Team)

            local h = char:FindFirstChildOfClass("Highlight") or Instance.new("Highlight", char)
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.FillTransparency = 1
            h.OutlineTransparency = 0
            h.OutlineColor = isAlly and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)

            ui.healthBar.Color = isAlly and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
            local size = 2000 / pos.Z
            local barX = pos.X + size * 0.8
            local barYTop = pos.Y + size/2

            ui.healthBar.From = Vector2.new(barX, barYTop)
            ui.healthBar.To = Vector2.new(barX, barYTop - (size * (hum.Health / hum.MaxHealth)))


            local visibleBones = updateSkeleton(ui, char, isAlly)
            ui.healthBar.Visible = (visibleBones > 0)
        else
            ui.healthBar.Visible = false
            for _, line in pairs(ui.skeleton) do
                line.Visible = false
            end
        end
    else
        ui.healthBar.Visible = false
        for _, line in pairs(ui.skeleton) do
            line.Visible = false
        end
    end
end

local function setupPlayer(p)
    playerUI[p] = createPlayerUI(p)

    RunService.RenderStepped:Connect(function()
        updatePlayer(p)
    end)

    p.CharacterAdded:Connect(function()
        updatePlayer(p)
    end)
end

for _, p in pairs(game.Players:GetPlayers()) do
    setupPlayer(p)
end

game.Players.PlayerAdded:Connect(setupPlayer)

game.Players.PlayerRemoving:Connect(function(p)
    if playerUI[p] then
        playerUI[p].healthBar:Remove()
        for _, line in pairs(playerUI[p].skeleton) do
            line:Remove()
        end
        playerUI[p] = nil
    end
end)

