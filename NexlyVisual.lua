-- ============================================================
--  NYXEL  v1.0  //  Visual Suite
--  PART 1/6
-- ============================================================
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local HttpService      = game:GetService("HttpService")
local LP               = Players.LocalPlayer

for _, n in ipairs({"NyxelUI","NyxelCircle"}) do
    local e = LP.PlayerGui:FindFirstChild(n)
    if e then e:Destroy() end
end
local oldBlur = Lighting:FindFirstChild("NyxelBlur")
if oldBlur then oldBlur:Destroy() end

local Themes = {
    {name="Midnight", bg=Color3.fromRGB(15,15,28), panel=Color3.fromRGB(22,22,40), card=Color3.fromRGB(30,30,52), stroke=Color3.fromRGB(60,60,95),  text=Color3.fromRGB(242,242,252), sub=Color3.fromRGB(155,155,195), a1=Color3.fromRGB(90,130,255),  a2=Color3.fromRGB(170,80,230),  p=Color3.fromRGB(130,170,255), shape="dot",    move="float"},
    {name="Crimson",  bg=Color3.fromRGB(20,8,8),   panel=Color3.fromRGB(32,12,12), card=Color3.fromRGB(48,20,20), stroke=Color3.fromRGB(95,40,40),  text=Color3.fromRGB(252,232,232), sub=Color3.fromRGB(185,120,120), a1=Color3.fromRGB(220,60,60),   a2=Color3.fromRGB(255,140,60),  p=Color3.fromRGB(255,110,80),  shape="dot",    move="rise"},
    {name="Aurora",   bg=Color3.fromRGB(8,20,18),  panel=Color3.fromRGB(12,32,28), card=Color3.fromRGB(18,48,42), stroke=Color3.fromRGB(40,95,80),  text=Color3.fromRGB(230,252,248), sub=Color3.fromRGB(130,185,175), a1=Color3.fromRGB(60,220,160),  a2=Color3.fromRGB(90,160,255),  p=Color3.fromRGB(90,255,190),  shape="spark",  move="float"},
    {name="Ocean",    bg=Color3.fromRGB(8,16,28),  panel=Color3.fromRGB(12,24,42), card=Color3.fromRGB(20,38,58), stroke=Color3.fromRGB(40,80,115), text=Color3.fromRGB(230,242,255), sub=Color3.fromRGB(130,165,200), a1=Color3.fromRGB(60,150,255),  a2=Color3.fromRGB(80,220,255),  p=Color3.fromRGB(120,200,255), shape="bubble", move="rise"},
    {name="Sunset",   bg=Color3.fromRGB(25,12,25), panel=Color3.fromRGB(40,18,38), card=Color3.fromRGB(58,28,52), stroke=Color3.fromRGB(110,55,95), text=Color3.fromRGB(255,242,238), sub=Color3.fromRGB(200,150,170), a1=Color3.fromRGB(255,110,140), a2=Color3.fromRGB(255,180,90),  p=Color3.fromRGB(255,160,190), shape="petal",  move="float"},
    {name="Emerald",  bg=Color3.fromRGB(8,20,12),  panel=Color3.fromRGB(12,32,20), card=Color3.fromRGB(20,48,30), stroke=Color3.fromRGB(40,95,55),  text=Color3.fromRGB(232,255,240), sub=Color3.fromRGB(130,185,150), a1=Color3.fromRGB(60,220,120),  a2=Color3.fromRGB(180,255,120), p=Color3.fromRGB(120,255,160), shape="dot",    move="float"},
    {name="Royal",    bg=Color3.fromRGB(18,10,28), panel=Color3.fromRGB(28,18,42), card=Color3.fromRGB(42,26,62), stroke=Color3.fromRGB(80,55,115), text=Color3.fromRGB(245,238,255), sub=Color3.fromRGB(170,150,200), a1=Color3.fromRGB(150,90,255),  a2=Color3.fromRGB(255,200,80),  p=Color3.fromRGB(190,140,255), shape="diamond",move="float"},
    {name="Mono",     bg=Color3.fromRGB(12,12,12), panel=Color3.fromRGB(20,20,20), card=Color3.fromRGB(32,32,32), stroke=Color3.fromRGB(80,80,80),  text=Color3.fromRGB(245,245,245), sub=Color3.fromRGB(160,160,160), a1=Color3.fromRGB(200,200,200), a2=Color3.fromRGB(120,120,120), p=Color3.fromRGB(200,200,200), shape="dot",    move="float"},
    {name="Neon",     bg=Color3.fromRGB(12,8,24),  panel=Color3.fromRGB(20,14,38), card=Color3.fromRGB(30,22,58), stroke=Color3.fromRGB(90,60,160), text=Color3.fromRGB(240,238,255), sub=Color3.fromRGB(170,150,210), a1=Color3.fromRGB(255,50,200),  a2=Color3.fromRGB(80,220,255),  p=Color3.fromRGB(255,90,220),  shape="square", move="float"},
    {name="Rose",     bg=Color3.fromRGB(24,12,18), panel=Color3.fromRGB(38,20,28), card=Color3.fromRGB(56,30,42), stroke=Color3.fromRGB(110,60,80), text=Color3.fromRGB(255,240,246), sub=Color3.fromRGB(200,150,170), a1=Color3.fromRGB(255,120,170), a2=Color3.fromRGB(255,190,200), p=Color3.fromRGB(255,150,190), shape="petal",  move="float"},
    {name="Amber",    bg=Color3.fromRGB(22,14,8),  panel=Color3.fromRGB(36,22,12), card=Color3.fromRGB(52,32,18), stroke=Color3.fromRGB(110,75,40), text=Color3.fromRGB(255,245,225), sub=Color3.fromRGB(200,170,130), a1=Color3.fromRGB(255,170,60),  a2=Color3.fromRGB(255,90,40),   p=Color3.fromRGB(255,190,90),  shape="dot",    move="rise"},
    {name="Ice",      bg=Color3.fromRGB(14,20,26), panel=Color3.fromRGB(22,32,42), card=Color3.fromRGB(34,48,62), stroke=Color3.fromRGB(80,120,150),text=Color3.fromRGB(240,250,255), sub=Color3.fromRGB(160,190,215), a1=Color3.fromRGB(150,220,255), a2=Color3.fromRGB(200,240,255), p=Color3.fromRGB(220,245,255), shape="snow",   move="fall"},
    {name="Void",     bg=Color3.fromRGB(6,4,12),   panel=Color3.fromRGB(12,8,22),  card=Color3.fromRGB(20,14,34), stroke=Color3.fromRGB(55,40,85),  text=Color3.fromRGB(232,220,255), sub=Color3.fromRGB(145,120,180), a1=Color3.fromRGB(120,60,220),  a2=Color3.fromRGB(200,60,255),  p=Color3.fromRGB(150,90,255),  shape="dot",    move="float"},
}

local CurrentTheme = Themes[1]
local Config = {Theme="Midnight", Particles=true, Animations=true, Toggles={}}

local function saveConfig()
    if writefile then
        pcall(function() writefile("nyxel_config.json", HttpService:JSONEncode(Config)) end)
    end
end
local function loadConfig()
    if isfile and readfile and isfile("nyxel_config.json") then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile("nyxel_config.json")) end)
        if ok and type(data) == "table" then
            for k,v in pairs(data) do Config[k] = v end
            return true
        end
    end
    return false
end
loadConfig()
for _, t in ipairs(Themes) do
    if t.name == Config.Theme then CurrentTheme = t break end
end

local blur = Instance.new("BlurEffect")
blur.Name = "NyxelBlur"
blur.Size = 0
blur.Parent = Lighting

local ui = Instance.new("ScreenGui")
ui.Name = "NyxelUI"
ui.ResetOnSpawn = false
ui.IgnoreGuiInset = true
ui.DisplayOrder = 50
ui.Parent = LP.PlayerGui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1,0,1,0)
overlay.BackgroundColor3 = Color3.fromRGB(0,0,0)
overlay.BackgroundTransparency = 1
overlay.BorderSizePixel = 0
overlay.Parent = ui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 620, 0, 420)
main.Position = UDim2.new(0.5, -310, 0.5, -210)
main.BackgroundColor3 = CurrentTheme.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = overlay
local mainCorner = Instance.new("UICorner"); mainCorner.CornerRadius = UDim.new(0, 14); mainCorner.Parent = main
local mainStroke = Instance.new("UIStroke"); mainStroke.Color = CurrentTheme.stroke; mainStroke.Thickness = 1; mainStroke.Parent = main
local uiScale = Instance.new("UIScale"); uiScale.Scale = 1; uiScale.Parent = main
-- ============================================================
--  PART 2/6  —  SIDEBAR + PAGES
-- ============================================================
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 160, 1, 0)
sidebar.BackgroundColor3 = CurrentTheme.panel
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 5
sidebar.Parent = main
local sideCorner = Instance.new("UICorner"); sideCorner.CornerRadius = UDim.new(0, 14); sideCorner.Parent = sidebar

local sideFix = Instance.new("Frame")
sideFix.Size = UDim2.new(0, 20, 1, 0)
sideFix.Position = UDim2.new(1, -20, 0, 0)
sideFix.BackgroundColor3 = CurrentTheme.panel
sideFix.BorderSizePixel = 0
sideFix.ZIndex = 5
sideFix.Parent = sidebar

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, -24, 0, 44)
logo.Position = UDim2.new(0, 14, 0, 10)
logo.BackgroundTransparency = 1
logo.Text = "NYXEL"
logo.TextColor3 = CurrentTheme.text
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 18
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.ZIndex = 6
logo.Parent = sidebar

local tabsFrame = Instance.new("Frame")
tabsFrame.Size = UDim2.new(1, -20, 0, 200)
tabsFrame.Position = UDim2.new(0, 10, 0, 60)
tabsFrame.BackgroundTransparency = 1
tabsFrame.ZIndex = 6
tabsFrame.Parent = sidebar

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.Padding = UDim.new(0, 6)
tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabsLayout.Parent = tabsFrame

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 30)
footer.Position = UDim2.new(0, 14, 1, -38)
footer.BackgroundTransparency = 1
footer.Text = "© Nyxel Studio  v1.0"
footer.TextColor3 = CurrentTheme.sub
footer.Font = Enum.Font.Gotham
footer.TextSize = 11
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.ZIndex = 6
footer.Parent = sidebar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0, 12)
closeBtn.BackgroundColor3 = CurrentTheme.card
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = CurrentTheme.text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 20
closeBtn.Parent = main
local cbCorner = Instance.new("UICorner"); cbCorner.CornerRadius = UDim.new(0,8); cbCorner.Parent = closeBtn

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -180, 1, -30)
content.Position = UDim2.new(0, 170, 0, 16)
content.BackgroundTransparency = 1
content.ZIndex = 6
content.Parent = main

local pages = {}
local function createPage(name)
    local p = Instance.new("ScrollingFrame")
    p.Name = name
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 4
    p.ScrollBarImageColor3 = CurrentTheme.a1
    p.CanvasSize = UDim2.new(0,0,0,0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false
    p.ZIndex = 6
    p.Parent = content
    pages[name] = p
    return p
end

local visualsPage  = createPage("Visual")
local themesPage   = createPage("Theme")
local settingsPage = createPage("Settings")
-- ============================================================
--  PART 3/6  —  PARTICLES
-- ============================================================
local particleLayer = Instance.new("Frame")
particleLayer.Size = UDim2.new(1,0,1,0)
particleLayer.BackgroundTransparency = 1
particleLayer.ClipsDescendants = true
particleLayer.ZIndex = 1
particleLayer.Parent = main

local activeParticles = {}
local function clearParticles()
    for _, p in ipairs(activeParticles) do
        if p and p.Parent then p:Destroy() end
    end
    activeParticles = {}
end

local function spawnParticle(theme)
    local p = Instance.new("Frame")
    local size = 4
    p.BorderSizePixel = 0
    p.BackgroundColor3 = theme.p
    p.BackgroundTransparency = 0.3
    p.ZIndex = 1
    p.Parent = particleLayer

    if theme.shape == "bubble" then
        size = math.random(8,14)
        p.Size = UDim2.new(0, size, 0, size)
        p.BackgroundTransparency = 0.75
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1,0); c.Parent = p
        local s = Instance.new("UIStroke"); s.Color = theme.p; s.Thickness = 1; s.Transparency = 0.4; s.Parent = p
    elseif theme.shape == "diamond" then
        size = math.random(4,8)
        p.Size = UDim2.new(0, size, 0, size)
        p.Rotation = 45
    elseif theme.shape == "square" then
        size = math.random(4,8)
        p.Size = UDim2.new(0, size, 0, size)
    elseif theme.shape == "petal" then
        size = math.random(4,7)
        p.Size = UDim2.new(0, size*1.4, 0, size)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1,0); c.Parent = p
    elseif theme.shape == "spark" then
        size = math.random(4,6)
        p.Size = UDim2.new(0, size, 0, size)
        p.Rotation = 45
    else
        size = math.random(3,7)
        p.Size = UDim2.new(0, size, 0, size)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1,0); c.Parent = p
    end

    p.Position = UDim2.new(math.random(), 0, math.random(), 0)

    task.spawn(function()
        local move = theme.move
        while p.Parent do
            local dur = 2.5 + math.random()*3
            local targetX, targetY
            if move == "rise" then
                targetX = p.Position.X.Scale + (math.random()-0.5)*0.06
                targetY = p.Position.Y.Scale - 0.18
                if targetY < -0.1 then targetY = 1.05; targetX = math.random() end
            elseif move == "fall" then
                targetX = p.Position.X.Scale + (math.random()-0.5)*0.06
                targetY = p.Position.Y.Scale + 0.18
                if targetY > 1.1 then targetY = -0.1; targetX = math.random() end
            else
                targetX = math.random()
                targetY = math.random()
            end
            TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(targetX, 0, targetY, 0),
                BackgroundTransparency = 0.35 + math.random()*0.35,
            }):Play()
            task.wait(dur + 0.1)
        end
    end)
    return p
end

local function buildParticles()
    clearParticles()
    if not Config.Particles then return end
    for i = 1, 20 do
        local p = spawnParticle(CurrentTheme)
        table.insert(activeParticles, p)
        task.wait(0.03)
    end
end
-- ============================================================
--  PART 4/6  —  VISUAL PAGE
-- ============================================================
local visualsGrid = Instance.new("UIGridLayout")
visualsGrid.CellSize = UDim2.new(0.5, -6, 0, 78)
visualsGrid.CellPadding = UDim2.new(0, 10, 0, 10)
visualsGrid.SortOrder = Enum.SortOrder.LayoutOrder
visualsGrid.Parent = visualsPage

local visualDefs = {
    {"ESP",        "Подсветка игроков сквозь стены"},
    {"Chams",      "Изменение материалов персонажей"},
    {"Tracers",    "Линии к целям"},
    {"Boxes",      "2D-боксы вокруг игроков"},
    {"Skeleton",   "Скелет персонажа"},
    {"Names",      "Имена над головой"},
    {"Health Bars","Полоски здоровья"},
    {"Distance",   "Расстояние до цели"},
    {"Team Check", "Игнорировать союзников"},
    {"FOV Circle", "Круг обзора"},
    {"Crosshair",  "Кастомный прицел"},
    {"Rainbow",    "Радужная подсветка"},
}

local visualCards = {}
local function makeVisualCard(i, def)
    local card = Instance.new("Frame")
    card.BackgroundColor3 = CurrentTheme.card
    card.BorderSizePixel = 0
    card.LayoutOrder = i
    card.ZIndex = 7
    card.Parent = visualsPage
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0,10); cc.Parent = card

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 0, 22)
    title.Position = UDim2.new(0, 12, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = def[1]
    title.TextColor3 = CurrentTheme.text
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 8
    title.Parent = card

    local desc = Instance.new("TextLabel")
    desc.Size = UDim2.new(1, -24, 0, 32)
    desc.Position = UDim2.new(0, 12, 0, 34)
    desc.BackgroundTransparency = 1
    desc.Text = def[2]
    desc.TextColor3 = CurrentTheme.sub
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 10
    desc.TextWrapped = true
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextYAlignment = Enum.TextYAlignment.Top
    desc.ZIndex = 8
    desc.Parent = card

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 36, 0, 20)
    toggle.Position = UDim2.new(1, -48, 0, 12)
    toggle.BackgroundColor3 = Color3.fromRGB(60,60,75)
    toggle.BorderSizePixel = 0
    toggle.Text = ""
    toggle.AutoButtonColor = false
    toggle.ZIndex = 9
    toggle.Parent = card
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1,0); tc.Parent = toggle

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(240,240,250)
    knob.BorderSizePixel = 0
    knob.ZIndex = 10
    knob.Parent = toggle
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1,0); kc.Parent = knob

    local key = def[1]
    local isOn = Config.Toggles[key] == true
    local function refresh()
        if isOn then
            toggle.BackgroundColor3 = CurrentTheme.a1
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(1, -18, 0.5, -8)}):Play()
        else
            toggle.BackgroundColor3 = Color3.fromRGB(60,60,75)
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0, 2, 0.5, -8)}):Play()
        end
        Config.Toggles[key] = isOn
    end
    refresh()

    toggle.MouseButton1Click:Connect(function()
        isOn = not isOn
        refresh()
    end)

    table.insert(visualCards, {card=card, toggle=toggle, knob=knob, key=key, title=title, desc=desc})
end

for i, def in ipairs(visualDefs) do
    makeVisualCard(i, def)
end
-- ============================================================
--  PART 5/6  —  THEME + SETTINGS PAGES
-- ============================================================
local themesGrid = Instance.new("UIGridLayout")
themesGrid.CellSize = UDim2.new(0.5, -6, 0, 74)
themesGrid.CellPadding = UDim2.new(0, 10, 0, 10)
themesGrid.SortOrder = Enum.SortOrder.LayoutOrder
themesGrid.Parent = themesPage

local themeBtns = {}
for i, t in ipairs(Themes) do
    local btn = Instance.new("TextButton")
    btn.BackgroundColor3 = t.card
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.LayoutOrder = i
    btn.ZIndex = 7
    btn.Parent = themesPage
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,10); bc.Parent = btn

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.a1),
        ColorSequenceKeypoint.new(1, t.a2),
    })
    grad.Rotation = 20
    grad.Transparency = NumberSequence.new(0.4)
    grad.Parent = btn

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -20, 0, 24)
    nameLbl.Position = UDim2.new(0, 12, 0, 10)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = t.name
    nameLbl.TextColor3 = t.text
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 14
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.ZIndex = 8
    nameLbl.Parent = btn

    local pal = Instance.new("Frame")
    pal.Size = UDim2.new(0, 80, 0, 10)
    pal.Position = UDim2.new(0, 12, 1, -22)
    pal.BackgroundColor3 = t.a1
    pal.BorderSizePixel = 0
    pal.ZIndex = 8
    pal.Parent = btn
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(1,0); pc.Parent = pal
    local pg = Instance.new("UIGradient")
    pg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.a1),
        ColorSequenceKeypoint.new(1, t.a2),
    })
    pg.Parent = pal

    table.insert(themeBtns, {btn=btn, theme=t, grad=grad, nameLbl=nameLbl, pal=pal, pg=pg})
end

local settingsLayout = Instance.new("UIListLayout")
settingsLayout.Padding = UDim.new(0, 10)
settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
settingsLayout.Parent = settingsPage

local function makeSettingToggle(title, key, default)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 46)
    row.BackgroundColor3 = CurrentTheme.card
    row.BorderSizePixel = 0
    row.ZIndex = 7
    row.Parent = settingsPage
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0,10); rc.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = CurrentTheme.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 8
    lbl.Parent = row

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 44, 0, 22)
    toggle.Position = UDim2.new(1, -58, 0.5, -11)
    toggle.BackgroundColor3 = Color3.fromRGB(60,60,75)
    toggle.BorderSizePixel = 0
    toggle.Text = ""
    toggle.AutoButtonColor = false
    toggle.ZIndex = 9
    toggle.Parent = row
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1,0); tc.Parent = toggle

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(240,240,250)
    knob.BorderSizePixel = 0
    knob.ZIndex = 10
    knob.Parent = toggle
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1,0); kc.Parent = knob

    local state = Config[key]
    if state == nil then state = default; Config[key] = state end
    local function refresh()
        if state then
            toggle.BackgroundColor3 = CurrentTheme.a1
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(1, -20, 0.5, -9)}):Play()
        else
            toggle.BackgroundColor3 = Color3.fromRGB(60,60,75)
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0, 2, 0.5, -9)}):Play()
        end
        Config[key] = state
    end
    refresh()
    toggle.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        if key == "Particles" then
            if state then buildParticles() else clearParticles() end
        end
    end)
    return row
end

local function makeSettingButton(title, callback, accent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 44)
    btn.BackgroundColor3 = accent or CurrentTheme.card
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 7
    btn.Parent = settingsPage
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,10); bc.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = CurrentTheme.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 8
    lbl.Parent = btn

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = CurrentTheme.a1}):Play()
        task.delay(0.12, function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = accent or CurrentTheme.card}):Play()
        end)
        if callback then callback() end
    end)
    return btn
end

makeSettingToggle("Частицы в интерфейсе", "Particles", true)
makeSettingToggle("Анимации открытия/закрытия", "Animations", true)
makeSettingButton("Сохранить конфиг", function() saveConfig() end)
makeSettingButton("Загрузить конфиг", function()
    if loadConfig() then
        for _, t in ipairs(Themes) do
            if t.name == Config.Theme then CurrentTheme = t break end
        end
        if _G.NyxelApplyTheme then _G.NyxelApplyTheme(CurrentTheme) end
    end
end)
makeSettingButton("Сбросить конфиг", function()
    Config = {Theme="Midnight", Particles=true, Animations=true, Toggles={}}
    saveConfig()
end)
-- ============================================================
--  PART 6/6  —  TABS + APPLY + DRAG + CIRCLE + INIT
-- ============================================================
local tabDefs = {
    {"Visual", visualsPage},
    {"Theme", themesPage},
    {"Settings", settingsPage},
}
local tabButtons = {}
local currentTab = nil

local function setTab(name)
    for tn, page in pairs(pages) do
        page.Visible = (tn == name)
    end
    for n, btn in pairs(tabButtons) do
        if n == name then
            btn.BackgroundColor3 = CurrentTheme.a1
            local existing = btn:FindFirstChildOfClass("UIGradient")
            if existing then
                existing.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, CurrentTheme.a1),
                    ColorSequenceKeypoint.new(1, CurrentTheme.a2),
                })
            else
                local g = Instance.new("UIGradient")
                g.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, CurrentTheme.a1),
                    ColorSequenceKeypoint.new(1, CurrentTheme.a2),
                })
                g.Rotation = 20
                g.Parent = btn
            end
        else
            btn.BackgroundColor3 = CurrentTheme.card
            local g = btn:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
        end
    end
    currentTab = name
end

for i, def in ipairs(tabDefs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = CurrentTheme.card
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.LayoutOrder = i
    btn.ZIndex = 7
    btn.Parent = tabsFrame
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -22, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = def[1]
    lbl.TextColor3 = CurrentTheme.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 8
    lbl.Parent = btn

    btn.MouseButton1Click:Connect(function() setTab(def[1]) end)
    tabButtons[def[1]] = btn
end
setTab("Visual")

local function applyThemeToUI(t)
    TweenService:Create(main, TweenInfo.new(0.3), {BackgroundColor3 = t.bg}):Play()
    TweenService:Create(sidebar, TweenInfo.new(0.3), {BackgroundColor3 = t.panel}):Play()
    TweenService:Create(sideFix, TweenInfo.new(0.3), {BackgroundColor3 = t.panel}):Play()
    TweenService:Create(mainStroke, TweenInfo.new(0.3), {Color = t.stroke}):Play()
    TweenService:Create(logo, TweenInfo.new(0.3), {TextColor3 = t.text}):Play()
    TweenService:Create(footer, TweenInfo.new(0.3), {TextColor3 = t.sub}):Play()
    TweenService:Create(closeBtn, TweenInfo.new(0.3), {BackgroundColor3 = t.card, TextColor3 = t.text}):Play()

    for _, c in ipairs(visualCards) do
        TweenService:Create(c.card, TweenInfo.new(0.3), {BackgroundColor3 = t.card}):Play()
        TweenService:Create(c.title, TweenInfo.new(0.3), {TextColor3 = t.text}):Play()
        TweenService:Create(c.desc, TweenInfo.new(0.3), {TextColor3 = t.sub}):Play()
    end

    for _, btn in pairs(tabButtons) do
        local g = btn:FindFirstChildOfClass("UIGradient")
        if g then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, t.a1),
                ColorSequenceKeypoint.new(1, t.a2),
            })
        else
            TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = t.card}):Play()
        end
    end
    if currentTab and tabButtons[currentTab] then
        tabButtons[currentTab].BackgroundColor3 = t.a1
    end

    for _, d in ipairs(settingsPage:GetDescendants()) do
        if d:IsA("Frame") and d ~= settingsPage then
            TweenService:Create(d, TweenInfo.new(0.3), {BackgroundColor3 = t.card}):Play()
        elseif d:IsA("TextLabel") then
            TweenService:Create(d, TweenInfo.new(0.3), {TextColor3 = t.text}):Play()
        end
    end

    buildParticles()
end

_G.NyxelApplyTheme = function(t)
    CurrentTheme = t
    Config.Theme = t.name
    applyThemeToUI(t)
end

for _, item in ipairs(themeBtns) do
    item.btn.MouseButton1Click:Connect(function()
        _G.NyxelApplyTheme(item.theme)
    end)
end

local function makeDraggable(frame, handle)
    handle = handle or frame
    handle.Active = true
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local dragArea = Instance.new("Frame")
dragArea.Size = UDim2.new(1, -180, 0, 46)
dragArea.Position = UDim2.new(0, 0, 0, 0)
dragArea.BackgroundTransparency = 1
dragArea.ZIndex = 4
dragArea.Parent = main
makeDraggable(main, dragArea)

local circle = Instance.new("TextButton")
circle.Name = "NyxelCircle"
circle.Size = UDim2.new(0, 58, 0, 58)
circle.Position = UDim2.new(0.5, -29, 0.5, -29)
circle.BackgroundColor3 = CurrentTheme.a1
circle.BorderSizePixel = 0
circle.Text = "N"
circle.TextColor3 = Color3.fromRGB(255,255,255)
circle.Font = Enum.Font.GothamBlack
circle.TextSize = 22
circle.AutoButtonColor = false
circle.Visible = false
circle.ZIndex = 60
circle.Parent = ui
local circCorner = Instance.new("UICorner"); circCorner.CornerRadius = UDim.new(1,0); circCorner.Parent = circle
local circGrad = Instance.new("UIGradient")
circGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, CurrentTheme.a1),
    ColorSequenceKeypoint.new(1, CurrentTheme.a2),
})
circGrad.Parent = circle
makeDraggable(circle, circle)

local animSpeed = 0.28
local function openGUI()
    overlay.Visible = true
    main.Visible = true
    TweenService:Create(overlay, TweenInfo.new(animSpeed), {BackgroundTransparency = 0.45}):Play()
    TweenService:Create(blur, TweenInfo.new(animSpeed), {Size = 18}):Play()
    if Config.Animations then
        uiScale.Scale = 0.85
        TweenService:Create(uiScale, TweenInfo.new(animSpeed, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    else
        uiScale.Scale = 1
    end
end

local function closeGUI()
    TweenService:Create(overlay, TweenInfo.new(animSpeed), {BackgroundTransparency = 1}):Play()
    TweenService:Create(blur, TweenInfo.new(animSpeed), {Size = 0}):Play()
    if Config.Animations then
        TweenService:Create(uiScale, TweenInfo.new(animSpeed, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0.85}):Play()
    end
    task.delay(animSpeed + 0.02, function()
        overlay.Visible = false
        main.Visible = false
    end)
end

local function minimizeToCircle()
    closeGUI()
    task.delay(animSpeed + 0.05, function()
        circle.Visible = true
        circle.Size = UDim2.new(0, 0, 0, 0)
        TweenService:Create(circle, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 58, 0, 58)
        }):Play()
    end)
end

circle.MouseButton1Click:Connect(function()
    if not circle.Visible then return end
    circle.Visible = false
    openGUI()
end)

closeBtn.MouseButton1Click:Connect(minimizeToCircle)

applyThemeToUI(CurrentTheme)
overlay.BackgroundTransparency = 1
uiScale.Scale = 0.85
task.wait(0.05)
openGUI()

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if overlay.Visible then
            minimizeToCircle()
        else
            circle.Visible = false
            openGUI()
        end
    end
end)

print("[Nyxel] Loaded. RightShift — toggle.")