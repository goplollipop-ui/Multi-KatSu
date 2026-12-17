-- KATSKUKO x DELTA VISUAL HUB v1.0 (Full Standalone)
-- Модели: Tung Tung Sahur (6 skins), Brr Brr Patapim (6 skins), Pitbull (6 skins)
-- Delta Android | Anchored procedural rigs, 3D previews, themes, animations

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

if _G.KatsukoDeltaVis_Clean then pcall(_G.KatsukoDeltaVis_Clean) end
for _, v in ipairs(PG:GetChildren()) do
    if v.Name == "DeltaVis" then pcall(function() v:Destroy() end) end
end

-- ===================== CONFIG =====================
local CF = "DeltaVis.json"
local Cfg = {
    Theme = "Purple",
    Model = "Sahur",
    Skin = "Classic",
    Anim = "Idle",
    On = false,
    Offset = {0, 0, 0},
    RotY = 0,
    Scale = 0.75
}

local function Save()
    pcall(function()
        if writefile then writefile(CF, HttpService:JSONEncode(Cfg)) end
    end)
end

local function Load()
    pcall(function()
        if isfile and readfile and isfile(CF) then
            local d = HttpService:JSONDecode(readfile(CF))
            if type(d) == "table" then
                for k, v in pairs(d) do
                    if Cfg[k] ~= nil and type(v) == type(Cfg[k]) then
                        Cfg[k] = v
                    end
                end
            end
        end
    end)
end
Load()

-- ===================== THEMES =====================
local Th = {
    Purple = { A = Color3.fromRGB(118,65,255), A2 = Color3.fromRGB(165,115,255), B = Color3.fromRGB(11,10,17), S = Color3.fromRGB(15,14,23), C = Color3.fromRGB(21,20,33), C2 = Color3.fromRGB(29,27,45), T = Color3.new(1,1,1), Sub = Color3.fromRGB(150,147,175) },
    Blue   = { A = Color3.fromRGB(40,150,255), A2 = Color3.fromRGB(100,205,255), B = Color3.fromRGB(8,12,19),  S = Color3.fromRGB(12,18,28), C = Color3.fromRGB(18,26,39), C2 = Color3.fromRGB(26,37,54), T = Color3.new(1,1,1), Sub = Color3.fromRGB(140,160,185) },
    Red    = { A = Color3.fromRGB(235,50,75),  A2 = Color3.fromRGB(255,115,130), B = Color3.fromRGB(16,9,12),  S = Color3.fromRGB(23,13,17), C = Color3.fromRGB(33,19,24), C2 = Color3.fromRGB(47,27,34), T = Color3.new(1,1,1), Sub = Color3.fromRGB(180,145,155) },
    Green  = { A = Color3.fromRGB(30,200,110), A2 = Color3.fromRGB(95,240,160),  B = Color3.fromRGB(8,15,11),  S = Color3.fromRGB(12,22,16), C = Color3.fromRGB(18,31,23), C2 = Color3.fromRGB(26,45,33), T = Color3.new(1,1,1), Sub = Color3.fromRGB(145,175,155) },
    Gold   = { A = Color3.fromRGB(255,190,50), A2 = Color3.fromRGB(255,220,120), B = Color3.fromRGB(15,12,8),  S = Color3.fromRGB(22,18,11), C = Color3.fromRGB(32,26,16), C2 = Color3.fromRGB(45,36,23), T = Color3.new(1,1,1), Sub = Color3.fromRGB(185,165,130) },
    Mono   = { A = Color3.fromRGB(220,220,230),A2 = Color3.fromRGB(255,255,255), B = Color3.fromRGB(12,12,14), S = Color3.fromRGB(17,17,20), C = Color3.fromRGB(24,24,28), C2 = Color3.fromRGB(34,34,40), T = Color3.new(1,1,1), Sub = Color3.fromRGB(155,155,165) }
}
local ThOrder = {"Purple", "Blue", "Red", "Green", "Gold", "Mono"}

local function Cur()
    return Th[Cfg.Theme] or Th.Purple
end

local R = { Bg = {}, Side = {}, Card = {}, C2 = {}, St = {}, Acc = {}, Txt = {}, Sub = {} }

local function Tw(o, p, t)
    if o and o.Parent then
        TweenService:Create(o, TweenInfo.new(t or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play()
    end
end

local function ApplyTheme(name)
    if not Th[name] then return end
    Cfg.Theme = name
    local t = Cur()
    for _, o in ipairs(R.Bg) do if o.Parent then Tw(o, {BackgroundColor3 = t.B}) end end
    for _, o in ipairs(R.Side) do if o.Parent then Tw(o, {BackgroundColor3 = t.S}) end end
    for _, o in ipairs(R.Card) do if o.Parent then Tw(o, {BackgroundColor3 = t.C}) end end
    for _, o in ipairs(R.C2) do if o.Parent then Tw(o, {BackgroundColor3 = t.C2}) end end
    for _, o in ipairs(R.St) do if o.Parent then Tw(o, {Color = t.A}) end end
    for _, o in ipairs(R.Acc) do
        if o.Parent then
            if o:IsA("TextLabel") then Tw(o, {TextColor3 = t.A})
            elseif o:IsA("Frame") or o:IsA("TextButton") then Tw(o, {BackgroundColor3 = t.A}) end
        end
    end
    for _, o in ipairs(R.Txt) do if o.Parent then Tw(o, {TextColor3 = t.T}) end end
    for _, o in ipairs(R.Sub) do if o.Parent then Tw(o, {TextColor3 = t.Sub}) end end
    Save()
end

-- ===================== RIG BUILDER =====================
local function NP(m, n, sz, cf, col, mat, sh)
    local p = Instance.new("Part")
    p.Name = n
    p.Size = sz
    p.CFrame = cf
    p.Color = col
    p.Material = mat or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.CanCollide = false
    p.Massless = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if sh then p.Shape = sh end
    p.Parent = m
    return p
end

local function BuildRig(parent, kind, skin, s)
    s = s or 1
    local rig = { M = Instance.new("Model", parent), S = {} }
    rig.M.Name = kind

    local function A(n, sz, x, y, z, col, mat, sh)
        local rel = CFrame.new(x * s, y * s, z * s)
        local p = NP(rig.M, n, sz * s, rel, col, mat, sh)
        table.insert(rig.S, { p = p, r = rel })
        return p
    end

    if kind == "Sahur" then
        local wood = Color3.fromRGB(172, 115, 55)
        local dk = Color3.fromRGB(105, 65, 28)
        local ew = Color3.new(1, 1, 1)
        local eb = Color3.new(0, 0, 0)
        local torso = Vector3.new(1, 2.1, 0.7)
        local arm = Vector3.new(0.25, 2, 0.25)
        local leg = Vector3.new(0.28, 2.2, 0.28)

        if skin == "Muscle" then
            wood = Color3.fromRGB(188, 126, 62)
            torso = Vector3.new(1.55, 2.1, 0.95)
            arm = Vector3.new(0.62, 2.0, 0.62)
            leg = Vector3.new(0.42, 2.1, 0.42)
        elseif skin == "Angry" then
            wood = Color3.fromRGB(165, 42, 28); dk = Color3.fromRGB(95, 15, 10)
            ew = Color3.fromRGB(255, 50, 40); eb = Color3.fromRGB(90, 0, 0)
        elseif skin == "Cursed" then
            wood = Color3.fromRGB(72, 74, 82); dk = Color3.fromRGB(32, 34, 40)
        elseif skin == "Glitch" then
            wood = Color3.fromRGB(25, 25, 35); dk = Color3.fromRGB(235, 235, 245)
            ew = Color3.fromRGB(0, 255, 255); eb = Color3.fromRGB(255, 0, 180)
        elseif skin == "Golden" then
            wood = Color3.fromRGB(255, 196, 45); dk = Color3.fromRGB(185, 130, 20)
        end

        local mat = (skin == "Golden") and Enum.Material.Metal or (skin == "Glitch" and Enum.Material.Neon or Enum.Material.SmoothPlastic)

        A("Torso", torso, 0, 0, 0, wood, mat)
        A("Head", Vector3.new(1.2, 1.7, 0.9), 0, 1.9, 0, wood, mat)
        A("EyeL", Vector3.new(0.38, 0.4, 0.25), -0.3, 2.2, -0.45, ew, nil, Enum.PartType.Ball)
        A("EyeR", Vector3.new(0.38, 0.4, 0.25), 0.3, 2.2, -0.45, ew, nil, Enum.PartType.Ball)
        A("PupL", Vector3.new(0.16, 0.16, 0.16), -0.3, 2.2, -0.6, eb, nil, Enum.PartType.Ball)
        A("PupR", Vector3.new(0.16, 0.16, 0.16), 0.3, 2.2, -0.6, eb, nil, Enum.PartType.Ball)
        A("Mouth", Vector3.new(0.55, 0.08, 0.1), 0, 1.7, -0.46, dk, mat)
        A("ArmL", arm, -0.68, 0.6, 0, wood, mat)
        A("ArmR", arm, 0.68, 0.6, 0, wood, mat)
        A("LegL", leg, -0.26, -1.9, 0, wood, mat)
        A("LegR", leg, 0.26, -1.9, 0, wood, mat)
        A("FootL", Vector3.new(0.4, 0.2, 0.7), -0.26, -3, -0.15, wood, mat)
        A("FootR", Vector3.new(0.4, 0.2, 0.7), 0.26, -3, -0.15, wood, mat)
        A("Bat", Vector3.new(0.22, 2.1, 0.22), 0.75, 0.1, -0.5, (skin == "Golden") and Color3.fromRGB(255, 205, 60) or Color3.fromRGB(160, 105, 50), (skin == "Golden") and Enum.Material.Metal or Enum.Material.Wood)

    elseif kind == "Patapim" then
        local moss = Color3.fromRGB(72, 125, 42)
        if skin == "Autumn" then moss = Color3.fromRGB(185, 95, 30)
        elseif skin == "Golden" then moss = Color3.fromRGB(255, 195, 45)
        elseif skin == "Cursed" then moss = Color3.fromRGB(55, 45, 75)
        elseif skin == "Glitch" then moss = Color3.fromRGB(20, 25, 35)
        elseif skin == "Frost" then moss = Color3.fromRGB(165, 215, 245) end

        local bark = (skin == "Golden") and Color3.fromRGB(200, 145, 30) or Color3.fromRGB(130, 95, 62)
        local skinC = Color3.fromRGB(165, 130, 92)
        local matM = (skin == "Golden") and Enum.Material.Metal or Enum.Material.Grass

        A("Torso", Vector3.new(2.2, 2.4, 1.5), 0, 0, 0, moss, matM)
        A("Head", Vector3.new(1.2, 1.4, 1), 0, 1.3, -0.2, bark, Enum.Material.Wood)
        A("Nose", Vector3.new(0.42, 1.7, 0.42), 0, 0.7, -0.95, skinC)
        A("EyeL", Vector3.new(0.2, 0.22, 0.15), -0.32, 1.55, -0.7, Color3.new(1, 1, 1))
        A("EyeR", Vector3.new(0.2, 0.22, 0.15), 0.32, 1.55, -0.7, Color3.new(1, 1, 1))
        A("ArmL", Vector3.new(0.8, 2.6, 0.8), -1.2, 0.7, 0, moss, matM)
        A("ArmR", Vector3.new(0.8, 2.6, 0.8), 1.2, 0.7, 0, moss, matM)
        A("LegL", Vector3.new(0.9, 2.1, 0.9), -0.55, -1.9, 0, bark, Enum.Material.Wood)
        A("LegR", Vector3.new(0.9, 2.1, 0.9), 0.55, -1.9, 0, bark, Enum.Material.Wood)
        A("FootL", Vector3.new(1, 0.4, 1.5), -0.55, -3.1, -0.3, bark, Enum.Material.Wood)
        A("FootR", Vector3.new(1, 0.4, 1.5), 0.55, -3.1, -0.3, bark, Enum.Material.Wood)

    else -- Pitbull
        local fur = Color3.fromRGB(140, 82, 40)
        local dkFur = Color3.fromRGB(92, 52, 22)
        local light = Color3.fromRGB(172, 112, 62)
        if skin == "Shadow" then fur = Color3.fromRGB(45, 42, 55); dkFur = Color3.fromRGB(22, 20, 30); light = Color3.fromRGB(70, 65, 85)
        elseif skin == "Golden" then fur = Color3.fromRGB(255, 195, 45); dkFur = Color3.fromRGB(190, 135, 25); light = Color3.fromRGB(255, 220, 90)
        elseif skin == "Hell" then fur = Color3.fromRGB(175, 35, 25); dkFur = Color3.fromRGB(95, 12, 10); light = Color3.fromRGB(225, 70, 45)
        elseif skin == "Glitch" then fur = Color3.fromRGB(20, 22, 32); dkFur = Color3.fromRGB(235, 235, 245); light = Color3.fromRGB(0, 240, 255)
        elseif skin == "Frost" then fur = Color3.fromRGB(165, 210, 240); dkFur = Color3.fromRGB(110, 155, 190); light = Color3.fromRGB(220, 240, 255) end

        local mat = (skin == "Golden") and Enum.Material.Metal or (skin == "Glitch" and Enum.Material.Neon or Enum.Material.SmoothPlastic)

        A("Body", Vector3.new(1.3, 1.2, 2), 0, 0, 0, fur, mat)
        A("Chest", Vector3.new(1.4, 1.3, 1), 0, 0.05, -0.6, fur, mat)
        A("Head", Vector3.new(1.1, 1, 1), 0, 1, -1.4, fur, mat)
        A("Snout", Vector3.new(0.7, 0.5, 0.7), 0, 0.85, -2.1, light, mat)
        A("Nose", Vector3.new(0.3, 0.2, 0.2), 0, 0.95, -2.45, Color3.fromRGB(20, 20, 20))
        A("Tongue", Vector3.new(0.24, 0.08, 0.5), 0, 0.55, -2.3, Color3.fromRGB(255, 115, 135))
        A("EarL", Vector3.new(0.3, 0.4, 0.15), -0.45, 1.6, -1.3, dkFur, mat)
        A("EarR", Vector3.new(0.3, 0.4, 0.15), 0.45, 1.6, -1.3, dkFur, mat)
        A("Collar", Vector3.new(1.1, 0.2, 1), 0, 0.5, -1.2, Color3.fromRGB(32, 32, 40))
        A("LegFL", Vector3.new(0.38, 1.4, 0.38), -0.45, -0.7, -0.7, fur, mat)
        A("LegFR", Vector3.new(0.38, 1.4, 0.38), 0.45, -0.7, -0.7, fur, mat)
        A("LegBL", Vector3.new(0.45, 1.4, 0.45), -0.45, -0.7, 0.7, fur, mat)
        A("LegBR", Vector3.new(0.45, 1.4, 0.45), 0.45, -0.7, 0.7, fur, mat)
        A("Tail", Vector3.new(0.22, 0.22, 0.8), 0, 0.4, 1.3, dkFur, mat)
    end

    rig.Foot = 3.2 * s
    rig.Height = 7.2 * s
    return rig
end

local function UpdateRig(rig, cf, anim, t)
    if not rig or not rig.M.Parent then return end
    local y, rx, rz = 0, 0, 0

    if anim == "Idle" then
        y = math.sin(t * 2.2) * 0.05
    elseif anim == "Walk" then
        y = math.abs(math.sin(t * 4.5)) * 0.12
        rx = math.rad(6)
        rz = math.sin(t * 4.5) * 0.05
    elseif anim == "Run" then
        y = math.abs(math.sin(t * 8)) * 0.18
        rx = math.rad(12)
        rz = math.sin(t * 8) * 0.08
    elseif anim == "Dance" then
        y = math.abs(math.sin(t * 5)) * 0.22
        rz = math.sin(t * 5) * 0.28
    elseif anim == "Jump" then
        y = math.abs(math.sin(t * 4)) * 0.95
    elseif anim == "Sit" then
        y = -rig.Foot * 0.45
        rx = math.rad(-8)
    end

    local root = cf * CFrame.new(0, y, 0) * CFrame.Angles(rx, 0, rz)
    for _, it in ipairs(rig.S) do
        it.p.CFrame = root * it.r
    end
end

-- ===================== BUILD UI =====================
local Gui = Instance.new("ScreenGui")
Gui.Name = "DeltaVis"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
Gui.Parent = PG

local Sc = Instance.new("UIScale", Gui)
local function UpSc()
    local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    Sc.Scale = math.clamp(math.min(v.X / 1320, v.Y / 760), 0.3, 1.1)
end
UpSc()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpSc)
end

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.fromOffset(1280, 720)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.BackgroundColor3 = Cur().B
Main.BackgroundTransparency = 0.02
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)
table.insert(R.Bg, Main)

-- Sidebar
local Side = Instance.new("Frame", Main)
Side.Size = UDim2.new(0, 206, 1, -24)
Side.Position = UDim2.fromOffset(12, 12)
Side.BackgroundColor3 = Cur().S
Side.BorderSizePixel = 0
Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 16)
table.insert(R.Side, Side)

local LT = Instance.new("TextLabel", Side)
LT.Size = UDim2.new(1, -24, 0, 40)
LT.Position = UDim2.fromOffset(12, 14)
LT.BackgroundTransparency = 1
LT.Text = "▲ Delta"
LT.TextColor3 = Cur().A
LT.Font = Enum.Font.GothamBlack
LT.TextSize = 26
LT.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Acc, LT)

local LSub = Instance.new("TextLabel", Side)
LSub.Size = UDim2.new(1, -24, 0, 14)
LSub.Position = UDim2.fromOffset(14, 50)
LSub.BackgroundTransparency = 1
LSub.Text = "Better. Stronger. Yours."
LSub.TextColor3 = Cur().Sub
LSub.Font = Enum.Font.Gotham
LSub.TextSize = 9
LSub.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Sub, LSub)

local SL = Instance.new("Frame", Side)
SL.Size = UDim2.new(1, -16, 0, 260)
SL.Position = UDim2.fromOffset(8, 78)
SL.BackgroundTransparency = 1
local SLL = Instance.new("UIListLayout", SL)
SLL.Padding = UDim.new(0, 6)

local VPanel = Instance.new("Frame", Main)
VPanel.Size = UDim2.new(0, 392, 1, -92)
VPanel.Position = UDim2.fromOffset(232, 74)
VPanel.BackgroundColor3 = Cur().S
VPanel.BackgroundTransparency = 0.12
Instance.new("UICorner", VPanel).CornerRadius = UDim.new(0, 16)
table.insert(R.Side, VPanel)

local TPanel = Instance.new("Frame", Main)
TPanel.Size = UDim2.new(0, 392, 1, -92)
TPanel.Position = UDim2.fromOffset(232, 74)
TPanel.BackgroundColor3 = Cur().S
TPanel.BackgroundTransparency = 0.12
TPanel.Visible = false
Instance.new("UICorner", TPanel).CornerRadius = UDim.new(0, 16)
table.insert(R.Side, TPanel)

local HomePanel = Instance.new("Frame", Main)
HomePanel.Size = UDim2.new(0, 392, 1, -92)
HomePanel.Position = UDim2.fromOffset(232, 74)
HomePanel.BackgroundColor3 = Cur().S
HomePanel.BackgroundTransparency = 0.12
HomePanel.Visible = false
Instance.new("UICorner", HomePanel).CornerRadius = UDim.new(0, 16)
table.insert(R.Side, HomePanel)

local HInfo = Instance.new("TextLabel", HomePanel)
HInfo.Size = UDim2.new(1, -24, 1, -24)
HInfo.Position = UDim2.fromOffset(12, 12)
HInfo.BackgroundTransparency = 1
HInfo.Text = "KATSKUKO x DELTA VISUAL HUB\n\n• 3 процедурные 3D-модели\n• По 6 скинов на каждую\n• 6 анимаций (Idle, Walk, Run, Dance, Sit, Jump)\n• 3D-превью и замена персонажа\n• 6 тем оформления\n\nВыбери модель во вкладке Visual."
HInfo.TextColor3 = Cur().Sub
HInfo.Font = Enum.Font.Gotham
HInfo.TextSize = 12
HInfo.TextWrapped = true
HInfo.TextYAlignment = Enum.TextYAlignment.Top
HInfo.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Sub, HInfo)

local SideBtns = {}
local function Sel(n)
    for k, b in pairs(SideBtns) do
        Tw(b, {
            BackgroundColor3 = k == n and Cur().A or Cur().C,
            BackgroundTransparency = k == n and 0.05 or 0.45
        }, 0.15)
    end
    VPanel.Visible = (n == "Visual")
    TPanel.Visible = (n == "Theme")
    HomePanel.Visible = (n == "Home")
end

for i, n in ipairs({"Home", "Visual", "Theme"}) do
    local b = Instance.new("TextButton", SL)
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Cur().C
    b.BackgroundTransparency = 0.45
    b.Text = "   " .. n
    b.TextColor3 = Cur().T
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = false
    b.LayoutOrder = i
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    table.insert(R.Card, b)
    SideBtns[n] = b
    b.MouseButton1Click:Connect(function() Sel(n) end)
end

-- Top pills
local TopVisual = Instance.new("TextButton", Main)
TopVisual.Size = UDim2.fromOffset(190, 44)
TopVisual.Position = UDim2.fromOffset(232, 16)
TopVisual.BackgroundColor3 = Cur().A
TopVisual.Text = "   👁   Visual"
TopVisual.TextColor3 = Color3.new(1, 1, 1)
TopVisual.Font = Enum.Font.GothamBold
TopVisual.TextSize = 14
TopVisual.AutoButtonColor = false
Instance.new("UICorner", TopVisual).CornerRadius = UDim.new(0, 12)
table.insert(R.Acc, TopVisual)
TopVisual.MouseButton1Click:Connect(function() Sel("Visual") end)

local TopTheme = Instance.new("TextButton", Main)
TopTheme.Size = UDim2.fromOffset(190, 44)
TopTheme.Position = UDim2.fromOffset(436, 16)
TopTheme.BackgroundColor3 = Cur().C
TopTheme.Text = "   🎨   Theme"
TopTheme.TextColor3 = Cur().T
TopTheme.Font = Enum.Font.GothamBold
TopTheme.TextSize = 14
TopTheme.AutoButtonColor = false
Instance.new("UICorner", TopTheme).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, TopTheme)
TopTheme.MouseButton1Click:Connect(function() Sel("Theme") end)

local CloseBtn = Instance.new("TextButton", Main)
CloseBtn.Size = UDim2.fromOffset(46, 44)
CloseBtn.Position = UDim2.new(1, -64, 0, 16)
CloseBtn.BackgroundColor3 = Cur().C
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Cur().T
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.AutoButtonColor = false
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, CloseBtn)
CloseBtn.MouseButton1Click:Connect(function() Gui.Enabled = false end)

-- Theme buttons
for i, tn in ipairs(ThOrder) do
    local b = Instance.new("TextButton", TPanel)
    b.Size = UDim2.new(1, -24, 0, 48)
    b.Position = UDim2.fromOffset(12, 12 + (i - 1) * 54)
    b.BackgroundColor3 = Cur().C
    b.Text = "   🎨   " .. tn
    b.TextColor3 = Cur().T
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    table.insert(R.Card, b)
    b.MouseButton1Click:Connect(function() ApplyTheme(tn) end)
end

-- Visual Scroll
local VScroll = Instance.new("ScrollingFrame", VPanel)
VScroll.Size = UDim2.new(1, -16, 1, -16)
VScroll.Position = UDim2.fromOffset(8, 8)
VScroll.BackgroundTransparency = 1
VScroll.BorderSizePixel = 0
VScroll.ScrollBarThickness = 2
VScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
VScroll.CanvasSize = UDim2.fromOffset(0, 0)
local VL = Instance.new("UIListLayout", VScroll)
VL.Padding = UDim.new(0, 10)
VL.SortOrder = Enum.SortOrder.LayoutOrder

local function MiniVP(parent, kind, skin)
    local vp = Instance.new("ViewportFrame", parent)
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(190, 185, 215)
    vp.LightColor = Color3.new(1, 1, 1)
    vp.LightDirection = Vector3.new(-0.4, -1, -0.6)
    local wm = Instance.new("WorldModel", vp)
    local rig = BuildRig(wm, kind, skin, 0.1)
    UpdateRig(rig, CFrame.new(0, rig.Foot, 0), "Idle", 0)
    local cam = Instance.new("Camera", vp)
    cam.FieldOfView = 40
    cam.CFrame = CFrame.new(-5, 4, -9, 0, 3, 0)
    vp.CurrentCamera = cam
    return vp
end

-- Models Card
local ModelsCard = Instance.new("Frame", VScroll)
ModelsCard.Size = UDim2.new(1, -4, 0, 164)
ModelsCard.BackgroundColor3 = Cur().C
ModelsCard.BackgroundTransparency = 0.15
ModelsCard.LayoutOrder = 1
Instance.new("UICorner", ModelsCard).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, ModelsCard)

local MTitle = Instance.new("TextLabel", ModelsCard)
MTitle.Size = UDim2.new(1, -16, 0, 20)
MTitle.Position = UDim2.fromOffset(14, 8)
MTitle.BackgroundTransparency = 1
MTitle.Text = "👕  Models"
MTitle.TextColor3 = Cur().T
MTitle.Font = Enum.Font.GothamBold
MTitle.TextSize = 14
MTitle.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, MTitle)

local MRow = Instance.new("Frame", ModelsCard)
MRow.Size = UDim2.new(1, -20, 0, 108)
MRow.Position = UDim2.fromOffset(10, 46)
MRow.BackgroundTransparency = 1
local MRL = Instance.new("UIListLayout", MRow)
MRL.FillDirection = Enum.FillDirection.Horizontal
MRL.Padding = UDim.new(0, 8)

local ModelNames = {"Sahur", "Patapim", "Pitbull"}
local MCards = {}
local RefModels, RefSkins, RefStage, RefInGame

RefModels = function()
    for _, c in pairs(MCards) do if c.Parent then c:Destroy() end end
    table.clear(MCards)
    for _, n in ipairs(ModelNames) do
        local sel = (Cfg.Model == n)
        local c = Instance.new("TextButton", MRow)
        c.Size = UDim2.fromOffset(114, 104)
        c.BackgroundColor3 = Cur().C2
        c.BackgroundTransparency = sel and 0.02 or 0.4
        c.Text = ""
        c.AutoButtonColor = false
        Instance.new("UICorner", c).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke", c)
        st.Color = Cur().A
        st.Thickness = sel and 2 or 0
        st.Transparency = sel and 0 or 1
        table.insert(R.St, st)

        local vp = MiniVP(c, n, "Classic")
        vp.Size = UDim2.new(1, -8, 0, 74)
        vp.Position = UDim2.fromOffset(4, 4)

        local lbl = Instance.new("TextLabel", c)
        lbl.Size = UDim2.new(1, -8, 0, 22)
        lbl.Position = UDim2.new(0, 4, 1, -24)
        lbl.BackgroundTransparency = 1
        lbl.Text = n
        lbl.TextColor3 = Cur().T
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        table.insert(R.Txt, lbl)

        c.MouseButton1Click:Connect(function()
            Cfg.Model = n
            Cfg.Skin = "Classic"
            Save()
            RefModels()
            RefSkins()
            RefStage()
            RefInGame()
        end)
        MCards[n] = c
    end
end

-- Skins Card
local SkinList = {
    Sahur = {"Classic", "Muscle", "Angry", "Cursed", "Glitch", "Golden"},
    Patapim = {"Classic", "Autumn", "Cursed", "Golden", "Glitch", "Frost"},
    Pitbull = {"Classic", "Shadow", "Golden", "Hell", "Glitch", "Frost"}
}

local SkinsCard = Instance.new("Frame", VScroll)
SkinsCard.Size = UDim2.new(1, -4, 0, 250)
SkinsCard.BackgroundColor3 = Cur().C
SkinsCard.BackgroundTransparency = 0.15
SkinsCard.LayoutOrder = 2
Instance.new("UICorner", SkinsCard).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, SkinsCard)

local STitle = Instance.new("TextLabel", SkinsCard)
STitle.Size = UDim2.new(1, -16, 0, 20)
STitle.Position = UDim2.fromOffset(14, 8)
STitle.BackgroundTransparency = 1
STitle.Text = "🧥  Skins"
STitle.TextColor3 = Cur().T
STitle.Font = Enum.Font.GothamBold
STitle.TextSize = 14
STitle.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, STitle)

local SGrid = Instance.new("Frame", SkinsCard)
SGrid.Size = UDim2.new(1, -18, 0, 194)
SGrid.Position = UDim2.fromOffset(9, 46)
SGrid.BackgroundTransparency = 1
local SGL = Instance.new("UIGridLayout", SGrid)
SGL.CellSize = UDim2.new(0.315, 0, 0, 92)
SGL.CellPadding = UDim2.fromOffset(6, 6)

local SCards = {}
RefSkins = function()
    for _, c in pairs(SCards) do if c.Parent then c:Destroy() end end
    table.clear(SCards)
    local list = SkinList[Cfg.Model] or {"Classic"}
    for _, sn in ipairs(list) do
        local sel = ((Cfg.Skin or "Classic") == sn)
        local c = Instance.new("TextButton", SGrid)
        c.BackgroundColor3 = Cur().C2
        c.BackgroundTransparency = sel and 0.02 or 0.4
        c.Text = ""
        c.AutoButtonColor = false
        Instance.new("UICorner", c).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke", c)
        st.Color = Cur().A
        st.Thickness = sel and 2 or 0
        st.Transparency = sel and 0 or 1
        table.insert(R.St, st)

        local vp = MiniVP(c, Cfg.Model, sn)
        vp.Size = UDim2.new(1, -6, 0, 64)
        vp.Position = UDim2.fromOffset(3, 3)

        local lbl = Instance.new("TextLabel", c)
        lbl.Size = UDim2.new(1, -4, 0, 20)
        lbl.Position = UDim2.new(0, 2, 1, -21)
        lbl.BackgroundTransparency = 1
        lbl.Text = sn
        lbl.TextColor3 = Cur().T
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
        table.insert(R.Txt, lbl)

        c.MouseButton1Click:Connect(function()
            Cfg.Skin = sn
            Save()
            RefSkins()
            RefStage()
            RefInGame()
        end)
        SCards[sn] = c
    end
end

-- Animations Card
local AnimList = {"Idle", "Walk", "Run", "Dance", "Sit", "Jump"}
local AnimCard = Instance.new("Frame", VScroll)
AnimCard.Size = UDim2.new(1, -4, 0, 152)
AnimCard.BackgroundColor3 = Cur().C
AnimCard.BackgroundTransparency = 0.15
AnimCard.LayoutOrder = 3
Instance.new("UICorner", AnimCard).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, AnimCard)

local ATitle = Instance.new("TextLabel", AnimCard)
ATitle.Size = UDim2.new(1, -16, 0, 20)
ATitle.Position = UDim2.fromOffset(14, 8)
ATitle.BackgroundTransparency = 1
ATitle.Text = "▶  Animations"
ATitle.TextColor3 = Cur().T
ATitle.Font = Enum.Font.GothamBold
ATitle.TextSize = 14
ATitle.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, ATitle)

local AGrid = Instance.new("Frame", AnimCard)
AGrid.Size = UDim2.new(1, -18, 0, 80)
AGrid.Position = UDim2.fromOffset(9, 46)
AGrid.BackgroundTransparency = 1
local AGL = Instance.new("UIGridLayout", AGrid)
AGL.CellSize = UDim2.new(0.315, 0, 0, 32)
AGL.CellPadding = UDim2.fromOffset(6, 6)

local AnimBtns = {}
for i, aName in ipairs(AnimList) do
    local sel = (Cfg.Anim == aName)
    local b = Instance.new("TextButton", AGrid)
    b.BackgroundColor3 = sel and Cur().A or Cur().C2
    b.BackgroundTransparency = sel and 0.05 or 0.4
    b.Text = aName
    b.TextColor3 = Cur().T
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.AutoButtonColor = false
    b.LayoutOrder = i
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    table.insert(R.C2, b)
    b.MouseButton1Click:Connect(function()
        Cfg.Anim = aName
        Save()
        for n, btn in pairs(AnimBtns) do
            Tw(btn, {
                BackgroundColor3 = n == aName and Cur().A or Cur().C2,
                BackgroundTransparency = n == aName and 0.05 or 0.4
            }, 0.12)
        end
    end)
    AnimBtns[aName] = b
end

-- Enable Model Row
local EnRow = Instance.new("Frame", VScroll)
EnRow.Size = UDim2.new(1, -4, 0, 64)
EnRow.BackgroundColor3 = Cur().C
EnRow.BackgroundTransparency = 0.15
EnRow.LayoutOrder = 4
Instance.new("UICorner", EnRow).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, EnRow)

local EnT = Instance.new("TextLabel", EnRow)
EnT.Size = UDim2.new(1, -80, 0, 18)
EnT.Position = UDim2.fromOffset(14, 10)
EnT.BackgroundTransparency = 1
EnT.Text = "Enable Model"
EnT.TextColor3 = Cur().T
EnT.Font = Enum.Font.GothamBold
EnT.TextSize = 13
EnT.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, EnT)

local EnS = Instance.new("TextLabel", EnRow)
EnS.Size = UDim2.new(1, -80, 0, 14)
EnS.Position = UDim2.fromOffset(14, 30)
EnS.BackgroundTransparency = 1
EnS.Text = "Show selected model in game"
EnS.TextColor3 = Cur().Sub
EnS.Font = Enum.Font.Gotham
EnS.TextSize = 10
EnS.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Sub, EnS)

local EnTog = Instance.new("TextButton", EnRow)
EnTog.Size = UDim2.fromOffset(48, 24)
EnTog.Position = UDim2.new(1, -60, 0.5, -12)
EnTog.BackgroundColor3 = Cfg.On and Cur().A or Color3.fromRGB(45, 44, 65)
EnTog.Text = ""
EnTog.AutoButtonColor = false
Instance.new("UICorner", EnTog).CornerRadius = UDim.new(1, 0)

local EnKnob = Instance.new("Frame", EnTog)
EnKnob.Size = UDim2.fromOffset(18, 18)
EnKnob.Position = Cfg.On and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)
EnKnob.BackgroundColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", EnKnob).CornerRadius = UDim.new(1, 0)

-- Position Row
local PosRow = Instance.new("Frame", VScroll)
PosRow.Size = UDim2.new(1, -4, 0, 64)
PosRow.BackgroundColor3 = Cur().C
PosRow.BackgroundTransparency = 0.15
PosRow.LayoutOrder = 5
Instance.new("UICorner", PosRow).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, PosRow)

local PosT = Instance.new("TextLabel", PosRow)
PosT.Size = UDim2.new(1, -120, 0, 18)
PosT.Position = UDim2.fromOffset(14, 10)
PosT.BackgroundTransparency = 1
PosT.Text = "✥  Position"
PosT.TextColor3 = Cur().T
PosT.Font = Enum.Font.GothamBold
PosT.TextSize = 13
PosT.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, PosT)

local PosS = Instance.new("TextLabel", PosRow)
PosS.Size = UDim2.new(1, -120, 0, 14)
PosS.Position = UDim2.fromOffset(14, 30)
PosS.BackgroundTransparency = 1
PosS.Text = "Adjust model position and scale"
PosS.TextColor3 = Cur().Sub
PosS.Font = Enum.Font.Gotham
PosS.TextSize = 10
PosS.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Sub, PosS)

local PosBtn = Instance.new("TextButton", PosRow)
PosBtn.Size = UDim2.fromOffset(100, 28)
PosBtn.Position = UDim2.new(1, -110, 0.5, -14)
PosBtn.BackgroundColor3 = Cur().C2
PosBtn.Text = "Configure >"
PosBtn.TextColor3 = Cur().T
PosBtn.Font = Enum.Font.GothamBold
PosBtn.TextSize = 10
PosBtn.AutoButtonColor = false
Instance.new("UICorner", PosBtn).CornerRadius = UDim.new(0, 8)
table.insert(R.C2, PosBtn)

local PosPanel = Instance.new("Frame", VScroll)
PosPanel.Size = UDim2.new(1, -4, 0, 0)
PosPanel.BackgroundColor3 = Cur().C
PosPanel.BackgroundTransparency = 0.15
PosPanel.LayoutOrder = 6
PosPanel.ClipsDescendants = true
Instance.new("UICorner", PosPanel).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, PosPanel)

local PosOpen = false
local function AddPosSlider(label, min, max, val, y, cb)
    local l = Instance.new("TextLabel", PosPanel)
    l.Size = UDim2.new(1, -20, 0, 15)
    l.Position = UDim2.fromOffset(12, y)
    l.BackgroundTransparency = 1
    l.Text = label .. ": " .. string.format("%.2f", val)
    l.TextColor3 = Cur().T
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(R.Txt, l)

    local bar = Instance.new("Frame", PosPanel)
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.fromOffset(12, y + 18)
    bar.BackgroundColor3 = Color3.fromRGB(40, 39, 58)
    bar.BorderSizePixel = 0
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bar)
    local a = math.clamp((val - min) / (max - min), 0, 1)
    fill.Size = UDim2.new(a, 0, 1, 0)
    fill.BackgroundColor3 = Cur().A
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    table.insert(R.Acc, fill)

    local drag = false
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local al = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local v = min + (max - min) * al
            fill.Size = UDim2.new(al, 0, 1, 0)
            l.Text = label .. ": " .. string.format("%.2f", v)
            cb(v)
            Save()
        end
    end)
end

AddPosSlider("Offset X", -4, 4, Cfg.Offset[1], 8, function(v) Cfg.Offset[1] = v end)
AddPosSlider("Offset Y", -5, 3, Cfg.Offset[2], 40, function(v) Cfg.Offset[2] = v end)
AddPosSlider("Offset Z", -4, 4, Cfg.Offset[3], 72, function(v) Cfg.Offset[3] = v end)
AddPosSlider("Rotation Y", -180, 180, Cfg.RotY, 104, function(v) Cfg.RotY = v end)
AddPosSlider("Scale", 0.25, 1.5, Cfg.Scale, 136, function(v)
    Cfg.Scale = v
    RefInGame()
end)

PosBtn.MouseButton1Click:Connect(function()
    PosOpen = not PosOpen
    Tw(PosPanel, { Size = PosOpen and UDim2.new(1, -4, 0, 170) or UDim2.new(1, -4, 0, 0) }, 0.18)
    PosBtn.Text = PosOpen and "Close v" or "Configure >"
end)

-- ===================== RIGHT 3D STAGE =====================
local Stage = Instance.new("Frame", Main)
Stage.Size = UDim2.new(1, -644, 1, -32)
Stage.Position = UDim2.fromOffset(634, 16)
Stage.BackgroundColor3 = Color3.fromRGB(11, 10, 18)
Stage.BackgroundTransparency = 0.05
Stage.BorderSizePixel = 0
Stage.ClipsDescendants = true
Instance.new("UICorner", Stage).CornerRadius = UDim.new(0, 16)

local SVP = Instance.new("ViewportFrame", Stage)
SVP.Size = UDim2.fromScale(1, 1)
SVP.BackgroundTransparency = 1
SVP.Ambient = Color3.fromRGB(185, 180, 210)
SVP.LightColor = Color3.new(1, 1, 1)
SVP.LightDirection = Vector3.new(-0.45, -1, -0.55)
local SCam = Instance.new("Camera", SVP)
SCam.FieldOfView = 42
SVP.CurrentCamera = SCam
local SWM = Instance.new("WorldModel", SVP)

-- Background blocks
for i = 1, 6 do
    local b = Instance.new("Part", SWM)
    b.Anchored = true
    b.CanCollide = false
    b.Material = Enum.Material.SmoothPlastic
    b.Color = Color3.fromRGB(30, 27, 52)
    b.Size = Vector3.new(3 + (i % 2), 5 + (i % 3) * 1.5, 3 + (i % 2))
    b.CFrame = CFrame.new(math.sin(i) * 6, 2.5, 4 + (i % 4) * 1.5) * CFrame.Angles(0, i * 0.4, 0)
end

local Ped = Instance.new("Part", SWM)
Ped.Shape = Enum.PartType.Cylinder
Ped.Size = Vector3.new(0.35, 11, 11)
Ped.Anchored = true
Ped.CanCollide = false
Ped.Material = Enum.Material.Neon
Ped.Color = Cur().A
Ped.Transparency = 0.22
Ped.CFrame = CFrame.new(0, -0.2, 0) * CFrame.Angles(0, 0, math.rad(90))

local Ped2 = Instance.new("Part", SWM)
Ped2.Shape = Enum.PartType.Cylinder
Ped2.Size = Vector3.new(0.42, 10, 10)
Ped2.Anchored = true
Ped2.CanCollide = false
Ped2.Material = Enum.Material.SmoothPlastic
Ped2.Color = Color3.fromRGB(22, 18, 40)
Ped2.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90))

local stageRig = nil
local camA = -25
local camZ = 14

RefStage = function()
    if stageRig then stageRig.M:Destroy() end
    stageRig = BuildRig(SWM, Cfg.Model, Cfg.Skin or "Classic", 1)
    camZ = math.clamp(stageRig.Height * 1.8, 9, 22)
end

-- Camera controls
local function StageCtrl(txt, y, cb)
    local b = Instance.new("TextButton", Stage)
    b.Size = UDim2.fromOffset(38, 38)
    b.Position = UDim2.new(1, -50, 0.5, y)
    b.BackgroundColor3 = Cur().C
    b.BackgroundTransparency = 0.2
    b.Text = txt
    b.TextColor3 = Cur().T
    b.Font = Enum.Font.GothamBold
    b.TextSize = 18
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    table.insert(R.Card, b)
    b.MouseButton1Click:Connect(cb)
end
StageCtrl("↻", -96, function() camA += 45 end)
StageCtrl("+", -52, function() camZ = math.max(6, camZ - 1.8) end)
StageCtrl("−", -8, function() camZ = math.min(26, camZ + 1.8) end)
StageCtrl("⛶", 36, function() camA = -25; camZ = stageRig and math.clamp(stageRig.Height * 1.8, 9, 22) or 14 end)

-- Bottom model selector
local BottomBar = Instance.new("Frame", Stage)
BottomBar.Size = UDim2.fromOffset(280, 42)
BottomBar.Position = UDim2.new(0.5, -140, 1, -56)
BottomBar.BackgroundTransparency = 1

local PrevBtn = Instance.new("TextButton", BottomBar)
PrevBtn.Size = UDim2.fromOffset(38, 38)
PrevBtn.Position = UDim2.fromOffset(0, 2)
PrevBtn.BackgroundColor3 = Cur().C
PrevBtn.Text = "‹"
PrevBtn.TextColor3 = Cur().T
PrevBtn.Font = Enum.Font.GothamBold
PrevBtn.TextSize = 22
Instance.new("UICorner", PrevBtn).CornerRadius = UDim.new(0, 10)
table.insert(R.Card, PrevBtn)

local ModelNameLbl = Instance.new("TextLabel", BottomBar)
ModelNameLbl.Size = UDim2.fromOffset(194, 38)
ModelNameLbl.Position = UDim2.fromOffset(44, 2)
ModelNameLbl.BackgroundColor3 = Cur().C
ModelNameLbl.Text = Cfg.Model
ModelNameLbl.TextColor3 = Cur().T
ModelNameLbl.Font = Enum.Font.GothamBold
ModelNameLbl.TextSize = 13
Instance.new("UICorner", ModelNameLbl).CornerRadius = UDim.new(0, 10)
table.insert(R.Card, ModelNameLbl)
table.insert(R.Txt, ModelNameLbl)

local NextBtn = Instance.new("TextButton", BottomBar)
NextBtn.Size = UDim2.fromOffset(38, 38)
NextBtn.Position = UDim2.fromOffset(242, 2)
NextBtn.BackgroundColor3 = Cur().C
NextBtn.Text = "›"
NextBtn.TextColor3 = Cur().T
NextBtn.Font = Enum.Font.GothamBold
NextBtn.TextSize = 22
Instance.new("UICorner", NextBtn).CornerRadius = UDim.new(0, 10)
table.insert(R.Card, NextBtn)

local function CycleModel(dir)
    local idx = 1
    for i, n in ipairs(ModelNames) do if n == Cfg.Model then idx = i break end end
    idx = ((idx - 1 + dir) % #ModelNames) + 1
    Cfg.Model = ModelNames[idx]
    Cfg.Skin = "Classic"
    ModelNameLbl.Text = Cfg.Model
    Save()
    RefModels()
    RefSkins()
    RefStage()
    RefInGame()
end
PrevBtn.MouseButton1Click:Connect(function() CycleModel(-1) end)
NextBtn.MouseButton1Click:Connect(function() CycleModel(1) end)

-- ===================== IN-GAME RIG =====================
local inRig = nil

RefInGame = function()
    if inRig then inRig.M:Destroy(); inRig = nil end
    if not Cfg.On then
        local c = LP.Character
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
            end
            local hum = c:FindFirstChildOfClass("Humanoid")
            if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end
        end
        return
    end
    inRig = BuildRig(workspace, Cfg.Model, Cfg.Skin or "Classic", Cfg.Scale)
end

EnTog.MouseButton1Click:Connect(function()
    Cfg.On = not Cfg.On
    Save()
    Tw(EnTog, { BackgroundColor3 = Cfg.On and Cur().A or Color3.fromRGB(45, 44, 65) }, 0.14)
    Tw(EnKnob, { Position = Cfg.On and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3) }, 0.14)
    RefInGame()
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Cfg.On then RefInGame() end
end)

-- ===================== MAIN RENDER LOOP =====================
local t0 = os.clock()
RunService.RenderStepped:Connect(function()
    local t = os.clock() - t0
    local rad = math.rad(camA + t * 12)

    if stageRig and stageRig.M.Parent then
        local tg = Vector3.new(0, stageRig.Height * 0.45, 0)
        SCam.CFrame = CFrame.new(math.sin(rad) * camZ, tg.Y + camZ * 0.2, math.cos(rad) * camZ, tg)
        UpdateRig(stageRig, CFrame.new(0, stageRig.Foot, 0), Cfg.Anim or "Idle", t)
    end

    if Cfg.On and inRig and inRig.M.Parent then
        local c = LP.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if hrp then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
            end
            if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end

            local baseCF = hrp.CFrame
                * CFrame.new(Cfg.Offset[1], Cfg.Offset[2] - 2, Cfg.Offset[3])
                * CFrame.Angles(0, math.rad(Cfg.RotY), 0)

            local anim = Cfg.Anim or "Idle"
            if anim == "Idle" and hum and hum.MoveDirection.Magnitude > 0.1 then
                anim = "Walk"
            end
            UpdateRig(inRig, baseCF, anim, t)
        end
    end
end)

-- ===================== DRAG =====================
local drag, dragIn, dragStart, startPos
Side.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        dragIn = i
        dragStart = i.Position
        startPos = Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if drag and (i == dragIn or i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - dragStart
        local sc = Sc.Scale > 0 and Sc.Scale or 1
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / sc, startPos.Y.Scale, startPos.Y.Offset + d.Y / sc)
    end
end)
UserInputService.InputEnded:Connect(function()
    drag = false
    dragIn = nil
end)

-- ===================== INIT =====================
ApplyTheme(Cfg.Theme)
RefModels()
RefSkins()
RefStage()
Sel("Visual")
if Cfg.On then task.delay(1, RefInGame) end

_G.KatsukoDeltaVis_Clean = function()
    if inRig then inRig.M:Destroy() end
    pcall(function() Gui:Destroy() end)
end