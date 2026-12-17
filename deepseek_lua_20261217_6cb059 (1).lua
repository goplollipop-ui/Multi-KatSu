-- KATSKUKO x DELTA REAL MESH HUB v2.0
-- Настоящие меши из каталога Roblox (GetObjects), без кубиков

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

if _G.KatsukoMeshHub_Clean then pcall(_G.KatsukoMeshHub_Clean) end
for _, v in ipairs(PG:GetChildren()) do
    if v.Name == "KatsukoMeshHub" then pcall(function() v:Destroy() end) end
end

-- ===================== CONFIG =====================
local CF = "KatsukoMeshHub.json"
local Cfg = {
    Theme = "Purple",
    Model = "Tung Tung Sahur",
    Skin = "Classic",
    On = false,
    Offset = {0, 0, 0},
    RotY = 0,
    Scale = 1.0,
    Anim = "Idle"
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
                    if Cfg[k] ~= nil and type(v) == type(Cfg[k]) then Cfg[k] = v end
                end
            end
        end
    end)
end
Load()

-- ===================== THEMES =====================
local Th = {
    Purple = { A = Color3.fromRGB(118,65,255), B = Color3.fromRGB(11,10,17), S = Color3.fromRGB(15,14,23), C = Color3.fromRGB(21,20,33), C2 = Color3.fromRGB(29,27,45), T = Color3.new(1,1,1), Sub = Color3.fromRGB(150,147,175) },
    Blue   = { A = Color3.fromRGB(40,150,255), B = Color3.fromRGB(8,12,19),  S = Color3.fromRGB(12,18,28), C = Color3.fromRGB(18,26,39), C2 = Color3.fromRGB(26,37,54), T = Color3.new(1,1,1), Sub = Color3.fromRGB(140,160,185) },
    Red    = { A = Color3.fromRGB(235,50,75),  B = Color3.fromRGB(16,9,12),  S = Color3.fromRGB(23,13,17), C = Color3.fromRGB(33,19,24), C2 = Color3.fromRGB(47,27,34), T = Color3.new(1,1,1), Sub = Color3.fromRGB(180,145,155) },
    Green  = { A = Color3.fromRGB(30,200,110), B = Color3.fromRGB(8,15,11),  S = Color3.fromRGB(12,22,16), C = Color3.fromRGB(18,31,23), C2 = Color3.fromRGB(26,45,33), T = Color3.new(1,1,1), Sub = Color3.fromRGB(145,175,155) },
    Gold   = { A = Color3.fromRGB(255,190,50), B = Color3.fromRGB(15,12,8),  S = Color3.fromRGB(22,18,11), C = Color3.fromRGB(32,26,16), C2 = Color3.fromRGB(45,36,23), T = Color3.new(1,1,1), Sub = Color3.fromRGB(185,165,130) }
}
local ThOrder = {"Purple", "Blue", "Red", "Green", "Gold"}
local function Cur() return Th[Cfg.Theme] or Th.Purple end
local R = { Bg = {}, Side = {}, Card = {}, C2 = {}, St = {}, Acc = {}, Txt = {}, Sub = {} }
local function Tw(o, p, t)
    if o and o.Parent then TweenService:Create(o, TweenInfo.new(t or 0.16), p):Play() end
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

-- ===================== CATALOG MESH LOADER =====================
local AssetCache = {}
local function SearchCatalogId(keyword)
    if AssetCache[keyword] then return AssetCache[keyword] end
    local urls = {
        "https://catalog.roblox.com/v1/search/items/details?Category=11&Keyword=" .. HttpService:UrlEncode(keyword) .. "&Limit=10",
        "https://catalog.roblox.com/v1/search/items?category=Accessories&keyword=" .. HttpService:UrlEncode(keyword) .. "&limit=10"
    }
    for _, url in ipairs(urls) do
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and res and #res > 20 then
            local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
            if ok2 and data then
                local list = data.data or data.items or {}
                for _, item in ipairs(list) do
                    local id = item.id or item.itemId or item.assetId
                    if id then
                        AssetCache[keyword] = id
                        return id
                    end
                end
            end
        end
    end
    return nil
end

local function LoadRealAsset(keyword, skin)
    local query = keyword
    if skin and skin ~= "Classic" then
        query = keyword .. " " .. skin
    end
    local id = SearchCatalogId(query) or SearchCatalogId(keyword)
    if not id then return nil end
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if ok and objs and objs[1] then
        local obj = objs[1]
        local clone = obj:Clone()
        clone.Name = "Mesh_" .. keyword
        -- Отключаем коллизии и физику
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored = false
                d.CanCollide = false
                d.Massless = true
                if skin == "Golden" then
                    d.Color = Color3.fromRGB(255, 196, 45)
                    d.Material = Enum.Material.Metal
                elseif skin == "Angry" then
                    d.Color = Color3.fromRGB(200, 45, 35)
                    d.Material = Enum.Material.Neon
                elseif skin == "Cursed" then
                    d.Color = Color3.fromRGB(75, 78, 88)
                    d.Material = Enum.Material.Slate
                elseif skin == "Glitch" then
                    d.Color = Color3.fromRGB(30, 30, 45)
                    d.Material = Enum.Material.Neon
                end
            end
        end
        return clone
    end
    return nil
end

-- ===================== UI =====================
local Gui = Instance.new("ScreenGui")
Gui.Name = "KatsukoMeshHub"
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

-- Theme list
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

-- Viewport helper (авто-подгон камеры!)
local function BuildViewport(parent, keyword, skin)
    local vp = Instance.new("ViewportFrame", parent)
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(200, 195, 225)
    vp.LightColor = Color3.new(1, 1, 1)
    vp.LightDirection = Vector3.new(-0.5, -1, -0.5)

    local wm = Instance.new("WorldModel", vp)
    local model = LoadRealAsset(keyword, skin)
    local hasReal = false
    if model then
        model.Parent = wm
        hasReal = true
    end

    -- Если каталог не дал ассет (или оффлайн) — ставим простой силуэт-заглушку, но красивую
    if not hasReal then
        local dummy = Instance.new("Model", wm)
        local torso = Instance.new("Part", dummy)
        torso.Size = Vector3.new(1.2, 2, 0.8)
        torso.Anchored = true
        torso.CanCollide = false
        torso.Color = Color3.fromRGB(170, 115, 55)
        torso.CFrame = CFrame.new(0, 2, 0)
        local head = Instance.new("Part", dummy)
        head.Size = Vector3.new(1.4, 1.6, 1.2)
        head.Anchored = true
        head.CanCollide = false
        head.Color = torso.Color
        head.CFrame = CFrame.new(0, 4, 0)
        model = dummy
    end

    local cam = Instance.new("Camera", vp)
    cam.FieldOfView = 40
    local ok, cf, size = pcall(function()
        return model:GetBoundingBox()
    end)
    if ok and cf and size then
        local center = cf.Position
        local maxDim = math.max(size.X, size.Y, size.Z)
        local dist = math.max(maxDim * 2.2, 5)
        cam.CFrame = CFrame.new(center + Vector3.new(dist * 0.4, dist * 0.25, -dist), center)
    else
        cam.CFrame = CFrame.new(0, 3, -7, 0, 2.5, 0)
    end
    vp.CurrentCamera = cam
    return vp, model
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
MTitle.Text = "👕  Models (Real Catalog Meshes)"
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

local ModelNames = {"Tung Tung Sahur", "Brr Brr Patapim", "Pitbull"}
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

        local vp = BuildViewport(c, n, "Classic")
        vp.Size = UDim2.new(1, -8, 0, 74)
        vp.Position = UDim2.fromOffset(4, 4)

        local lbl = Instance.new("TextLabel", c)
        lbl.Size = UDim2.new(1, -8, 0, 22)
        lbl.Position = UDim2.new(0, 4, 1, -24)
        lbl.BackgroundTransparency = 1
        lbl.Text = n
        lbl.TextColor3 = Cur().T
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9
        lbl.TextWrapped = true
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
    ["Tung Tung Sahur"] = {"Classic", "Muscle", "Angry", "Cursed", "Glitch", "Golden"},
    ["Brr Brr Patapim"] = {"Classic", "Autumn", "Cursed", "Golden", "Glitch", "Frost"},
    ["Pitbull"] = {"Classic", "Shadow", "Golden", "Hell", "Glitch", "Frost"}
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

        local vp = BuildViewport(c, Cfg.Model, sn)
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

-- Enable Model Row
local EnRow = Instance.new("Frame", VScroll)
EnRow.Size = UDim2.new(1, -4, 0, 64)
EnRow.BackgroundColor3 = Cur().C
EnRow.BackgroundTransparency = 0.15
EnRow.LayoutOrder = 3
Instance.new("UICorner", EnRow).CornerRadius = UDim.new(0, 12)
table.insert(R.Card, EnRow)

local EnT = Instance.new("TextLabel", EnRow)
EnT.Size = UDim2.new(1, -80, 0, 18)
EnT.Position = UDim2.fromOffset(14, 10)
EnT.BackgroundTransparency = 1
EnT.Text = "Enable Model (Weld to Head/HRP)"
EnT.TextColor3 = Cur().T
EnT.Font = Enum.Font.GothamBold
EnT.TextSize = 12
EnT.TextXAlignment = Enum.TextXAlignment.Left
table.insert(R.Txt, EnT)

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

-- Stage (правая панель)
local Stage = Instance.new("Frame", Main)
Stage.Size = UDim2.new(1, -644, 1, -32)
Stage.Position = UDim2.fromOffset(634, 16)
Stage.BackgroundColor3 = Color3.fromRGB(11, 10, 18)
Stage.BackgroundTransparency = 0.05
Stage.ClipsDescendants = true
Instance.new("UICorner", Stage).CornerRadius = UDim.new(0, 16)

local SVP = Instance.new("ViewportFrame", Stage)
SVP.Size = UDim2.fromScale(1, 1)
SVP.BackgroundTransparency = 1
SVP.Ambient = Color3.fromRGB(190, 185, 215)
SVP.LightColor = Color3.new(1, 1, 1)
SVP.LightDirection = Vector3.new(-0.45, -1, -0.55)
local SCam = Instance.new("Camera", SVP)
SCam.FieldOfView = 42
SVP.CurrentCamera = SCam
local SWM = Instance.new("WorldModel", SVP)

local Ped = Instance.new("Part", SWM)
Ped.Shape = Enum.PartType.Cylinder
Ped.Size = Vector3.new(0.35, 11, 11)
Ped.Anchored = true
Ped.Material = Enum.Material.Neon
Ped.Color = Cur().A
Ped.Transparency = 0.25
Ped.CFrame = CFrame.new(0, -0.2, 0) * CFrame.Angles(0, 0, math.rad(90))

local stageModel = nil
local camZ = 10

RefStage = function()
    if stageModel then stageModel:Destroy() end
    local m = LoadRealAsset(Cfg.Model, Cfg.Skin)
    if not m then
        m = Instance.new("Model", SWM)
        local p = Instance.new("Part", m)
        p.Size = Vector3.new(2, 4, 2)
        p.Anchored = true
        p.Color = Color3.fromRGB(170, 115, 55)
        p.CFrame = CFrame.new(0, 2, 0)
    end
    m.Parent = SWM
    stageModel = m
    local ok, cf, size = pcall(function() return m:GetBoundingBox() end)
    if ok and cf and size then
        camZ = math.max(math.max(size.X, size.Y, size.Z) * 2.1, 7)
    else
        camZ = 10
    end
end

-- In-game model attachment (Weld, no per-frame jitter)
local inModel = nil
RefInGame = function()
    if inModel then inModel:Destroy(); inModel = nil end
    if not Cfg.On then return end
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local head = char and char:FindFirstChild("Head")
    if not hrp or not head then return end

    local m = LoadRealAsset(Cfg.Model, Cfg.Skin)
    if not m then return end
    m.Parent = char
    inModel = m

    local parts = {}
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(parts, d) end
    end
    if #parts == 0 then return end

    local primary = parts[1]
    for _, p in ipairs(parts) do
        p.Anchored = false
        p.CanCollide = false
        p.Massless = true
    end

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = primary
    weld.Parent = primary

    local mCf = CFrame.new(Cfg.Offset[1], Cfg.Offset[2] + 1.5, Cfg.Offset[3]) * CFrame.Angles(0, math.rad(Cfg.RotY), 0)
    primary.CFrame = head.CFrame * mCf
    if Cfg.Scale ~= 1 then
        m:ScaleTo(Cfg.Scale)
    end
end

EnTog.MouseButton1Click:Connect(function()
    Cfg.On = not Cfg.On
    Save()
    Tw(EnTog, {BackgroundColor3 = Cfg.On and Cur().A or Color3.fromRGB(45, 44, 65)}, 0.14)
    Tw(EnKnob, {Position = Cfg.On and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)}, 0.14)
    RefInGame()
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Cfg.On then RefInGame() end
end)

-- Camera loop
local camA = -25
RunService.RenderStepped:Connect(function(dt)
    local t = os.clock()
    local rad = math.rad(camA + t * 10)
    local targetY = 2.5
    if stageModel then
        local ok, cf, size = pcall(function() return stageModel:GetBoundingBox() end)
        if ok and cf then targetY = cf.Position.Y end
    end
    SCam.CFrame = CFrame.new(math.sin(rad) * camZ, targetY + camZ * 0.25, math.cos(rad) * camZ, 0, targetY, 0)
end)

-- Close / init
ApplyTheme(Cfg.Theme)
Sel("Visual")
RefModels()
RefSkins()
RefStage()
if Cfg.On then task.delay(1, RefInGame) end

_G.KatsukoMeshHub_Clean = function()
    if inModel then inModel:Destroy() end
    if stageModel then stageModel:Destroy() end
    pcall(function() Gui:Destroy() end)
end