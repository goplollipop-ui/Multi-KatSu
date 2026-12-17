-- KAT.SUKO v1.0 | Client-side visual GUI prototype
-- Intended for Roblox Studio LocalScript testing.
-- A universal executor script cannot guarantee compatibility with every experience.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Player = Players.LocalPlayer

local Themes = {
    Purple={Main=Color3.fromRGB(17,15,25),Panel=Color3.fromRGB(30,26,43),Accent=Color3.fromRGB(132,75,255),Text=Color3.fromRGB(245,242,255)},
    Ocean={Main=Color3.fromRGB(12,20,29),Panel=Color3.fromRGB(24,40,55),Accent=Color3.fromRGB(45,155,230),Text=Color3.fromRGB(240,248,255)},
    Dark={Main=Color3.fromRGB(12,12,14),Panel=Color3.fromRGB(29,29,32),Accent=Color3.fromRGB(155,155,165),Text=Color3.fromRGB(245,245,245)},
    Emerald={Main=Color3.fromRGB(12,25,20),Panel=Color3.fromRGB(25,45,36),Accent=Color3.fromRGB(45,190,120),Text=Color3.fromRGB(240,255,245)},
    Crimson={Main=Color3.fromRGB(28,13,19),Panel=Color3.fromRGB(47,23,31),Accent=Color3.fromRGB(220,65,95),Text=Color3.fromRGB(255,240,245)},
    Glass={Main=Color3.fromRGB(35,35,55),Panel=Color3.fromRGB(65,65,90),Accent=Color3.fromRGB(160,135,255),Text=Color3.fromRGB(255,255,255)}
}

local Settings={Theme="Purple",Scale=1,Glass=false,Animation="Auto",Selected=nil}
local CurrentModel, Blur
local HiddenParts={}
local Parts={}
local phase=0

local GUI=Instance.new("ScreenGui")
GUI.Name="KATSUko_GUI"
GUI.ResetOnSpawn=false
GUI.DisplayOrder=999
-- In a LocalScript, PlayerGui is the supported parent.
GUI.Parent=Player:WaitForChild("PlayerGui")

local Main=Instance.new("Frame")
Main.Size=UDim2.fromOffset(590,410)
Main.Position=UDim2.new(.5,-295,.5,-205)
Main.BackgroundColor3=Themes.Purple.Main
Main.BorderSizePixel=0
Main.Active=true
Main.Draggable=true
Main.Parent=GUI

local function round(obj,r)
    local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 9) c.Parent=obj
end
round(Main,14)
local Stroke=Instance.new("UIStroke") Stroke.Color=Themes.Purple.Accent Stroke.Thickness=1.4 Stroke.Parent=Main

local Side=Instance.new("Frame")
Side.Size=UDim2.new(0,135,1,-12) Side.Position=UDim2.fromOffset(6,6)
Side.BackgroundColor3=Themes.Purple.Panel Side.BorderSizePixel=0 Side.Parent=Main round(Side,11)

local Content=Instance.new("Frame")
Content.Position=UDim2.fromOffset(150,12) Content.Size=UDim2.new(1,-162,1,-24)
Content.BackgroundTransparency=1 Content.Parent=Main

local function text(parent,str,pos,size,fontSize)
    local t=Instance.new("TextLabel")
    t.BackgroundTransparency=1 t.Position=pos t.Size=size t.Text=str
    t.TextColor3=Themes.Purple.Text t.Font=Enum.Font.GothamMedium
    t.TextSize=fontSize or 13 t.TextXAlignment=Enum.TextXAlignment.Left t.Parent=parent
    return t
end
text(Side,"KAT.SUKO",UDim2.fromOffset(10,8),UDim2.new(1,-15,0,35),21).Font=Enum.Font.GothamBold
text(Side,"VISUAL SYSTEM  /  1.0",UDim2.fromOffset(10,43),UDim2.new(1,-15,0,20),9)

local pages={}
local function page(name)
    local p=Instance.new("Frame") p.Name=name p.Size=UDim2.fromScale(1,1)
    p.BackgroundTransparency=1 p.Visible=false p.Parent=Content pages[name]=p return p
end
local Visual=page("Visual")
local Theme=page("Theme")
Visual.Visible=true

local themeObjects={}
local function button(parent,str,pos,size,fn)
    local b=Instance.new("TextButton")
    b.Position=pos b.Size=size b.BackgroundColor3=Themes.Purple.Panel
    b.TextColor3=Themes.Purple.Text b.Text=str b.TextSize=12
    b.Font=Enum.Font.GothamMedium b.BorderSizePixel=0 b.Parent=parent round(b,8)
    table.insert(themeObjects,{object=b,kind="button"})
    b.MouseButton1Click:Connect(fn)
    return b
end
local function heading(parent,str,pos,size)
    local t=text(parent,str,pos,size,13)
    table.insert(themeObjects,{object=t,kind="text"})
    return t
end

button(Side,"VISUAL",UDim2.fromOffset(10,85),UDim2.new(1,-20,0,37),function()
    Visual.Visible=true Theme.Visible=false
end)
button(Side,"THEME",UDim2.fromOffset(10,130),UDim2.new(1,-20,0,37),function()
    Visual.Visible=false Theme.Visible=true
end)
button(Side,"HIDE MENU",UDim2.fromOffset(10,340),UDim2.new(1,-20,0,32),function()
    GUI.Enabled=false
end)

local function applyTheme(name)
    local th=Themes[name] if not th then return end
    Settings.Theme=name Main.BackgroundColor3=th.Main Side.BackgroundColor3=th.Panel Stroke.Color=th.Accent
    for _,entry in ipairs(themeObjects) do
        local obj=entry.object
        if obj and obj.Parent then
            if entry.kind=="button" then obj.BackgroundColor3=th.Panel obj.TextColor3=th.Text
            else obj.TextColor3=th.Text end
        end
    end
end

local function restoreCharacter()
    for obj,old in pairs(HiddenParts) do
        if obj and obj.Parent then pcall(function() obj.LocalTransparencyModifier=old end) end
    end
    table.clear(HiddenParts)
end
local function hideCharacter()
    restoreCharacter()
    local char=Player.Character if not char then return end
    for _,obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            HiddenParts[obj]=obj.LocalTransparencyModifier
            obj.LocalTransparencyModifier=1
        end
    end
end

local function addPart(model,name,size,offset,color,shape,role,material)
    local p=Instance.new("Part") p.Name=name p.Size=size p.Anchored=true
    p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.Material=material or Enum.Material.SmoothPlastic p.Color=color
    p.Shape=shape or Enum.PartType.Block p.Parent=model
    table.insert(Parts,{part=p,size=size,offset=offset,role=role or "body"})
    return p
end

local function buildModel(name)
    if CurrentModel then CurrentModel:Destroy() end
    table.clear(Parts)
    local model=Instance.new("Model") model.Name="KAT.SUKO_"..name
    local root=Instance.new("Part") root.Name="VisualRoot" root.Size=Vector3.new(.1,.1,.1)
    root.Transparency=1 root.Anchored=true root.CanCollide=false root.Parent=model model.PrimaryPart=root
    if name=="Tung Tung Sahur" then
        local wood=Color3.fromRGB(143,91,49) local dark=Color3.fromRGB(75,43,26)
        addPart(model,"WoodenBody",Vector3.new(1.5,3.5,1.3),Vector3.new(0,.6,0),wood,Enum.PartType.Cylinder,"body",Enum.Material.Wood)
        addPart(model,"LeftArm",Vector3.new(1.2,.35,.35),Vector3.new(-1.15,.4,0),wood,nil,"arm",Enum.Material.Wood)
        addPart(model,"RightArm",Vector3.new(1.2,.35,.35),Vector3.new(1.15,.4,0),wood,nil,"arm",Enum.Material.Wood)
        addPart(model,"LeftLeg",Vector3.new(.4,1.2,.4),Vector3.new(-.45,-1.7,0),dark,nil,"leg")
        addPart(model,"RightLeg",Vector3.new(.4,1.2,.4),Vector3.new(.45,-1.7,0),dark,nil,"leg")
        for _,x in ipairs({-.3,.3}) do addPart(model,"Eye",Vector3.new(.22,.22,.12),Vector3.new(x,1.5,-.65),Color3.new(.02,.02,.02),Enum.PartType.Ball) end
        addPart(model,"Mouth",Vector3.new(.55,.1,.1),Vector3.new(0,.95,-.69),Color3.fromRGB(30,15,10))
        addPart(model,"Bat",Vector3.new(.25,2.1,.25),Vector3.new(1.65,.6,-.2),Color3.fromRGB(110,65,35),Enum.PartType.Cylinder)
    elseif name=="Brr Brr Patapim" then
        local green=Color3.fromRGB(88,135,64) local brown=Color3.fromRGB(106,70,43)
        addPart(model,"Trunk",Vector3.new(1.3,2.7,1.2),Vector3.new(0,0,0),brown,Enum.PartType.Cylinder,"body",Enum.Material.Wood)
        addPart(model,"Head",Vector3.new(1.5,1.4,1.3),Vector3.new(0,1.65,0),green,Enum.PartType.Ball,"body",Enum.Material.Grass)
        for _,x in ipairs({-.65,.65}) do addPart(model,"Branch",Vector3.new(.25,1.5,.25),Vector3.new(x,1.7,0),brown,Enum.PartType.Cylinder,"arm",Enum.Material.Wood) end
        for _,x in ipairs({-.5,0,.5}) do addPart(model,"Leaf",Vector3.new(.75,.6,.65),Vector3.new(x,2.25,0),green,Enum.PartType.Ball,"body",Enum.Material.Grass) end
        for _,x in ipairs({-.3,.3}) do addPart(model,"Eye",Vector3.new(.17,.17,.12),Vector3.new(x,1.7,-.63),Color3.new(0,0,0),Enum.PartType.Ball) end
        addPart(model,"LeftLeg",Vector3.new(.42,1.1,.42),Vector3.new(-.4,-1.35,0),brown,nil,"leg")
        addPart(model,"RightLeg",Vector3.new(.42,1.1,.42),Vector3.new(.4,-1.35,0),brown,nil,"leg")
    elseif name=="Pitbull" then
        local fur=Color3.fromRGB(155,155,155) local dark=Color3.fromRGB(65,65,65)
        addPart(model,"Body",Vector3.new(2.2,1.2,1),Vector3.new(0,-.1,0),fur,Enum.PartType.Ball)
        addPart(model,"Head",Vector3.new(1.15,1.1,1),Vector3.new(0,.65,-.8),fur,Enum.PartType.Ball)
        addPart(model,"Muzzle",Vector3.new(.65,.45,.55),Vector3.new(0,.35,-1.35),Color3.fromRGB(190,185,180),Enum.PartType.Ball)
        addPart(model,"Nose",Vector3.new(.22,.2,.15),Vector3.new(0,.45,-1.6),dark,Enum.PartType.Ball)
        for _,x in ipairs({-.37,.37}) do
            addPart(model,"Ear",Vector3.new(.35,.55,.3),Vector3.new(x,1.15,-.65),dark,Enum.PartType.Ball)
            addPart(model,"Eye",Vector3.new(.13,.13,.1),Vector3.new(x*.7,.8,-1.23),Color3.new(0,0,0),Enum.PartType.Ball)
        end
        for _,x in ipairs({-.7,.7}) do for _,z in ipairs({-.45,.45}) do
            addPart(model,"Leg",Vector3.new(.36,.95,.36),Vector3.new(x,-.95,z),fur,nil,"leg")
        end end
        addPart(model,"Tail",Vector3.new(.25,.9,.25),Vector3.new(.95,.4,.65),dark,Enum.PartType.Cylinder,"tail")
    end
    model.Parent=workspace CurrentModel=model
end

heading(Visual,"CHARACTER SKINS",UDim2.fromOffset(8,5),UDim2.fromOffset(300,25))
local function equip(name)
    if not Player.Character then return end
    buildModel(name) Settings.Selected=name hideCharacter()
end
button(Visual,"TUNG TUNG SAHUR",UDim2.fromOffset(8,40),UDim2.fromOffset(190,38),function() equip("Tung Tung Sahur") end)
button(Visual,"BRR BRR PATAPIM",UDim2.fromOffset(208,40),UDim2.fromOffset(190,38),function() equip("Brr Brr Patapim") end)
button(Visual,"PITBULL",UDim2.fromOffset(8,88),UDim2.fromOffset(190,38),function() equip("Pitbull") end)
button(Visual,"DEFAULT SKIN",UDim2.fromOffset(208,88),UDim2.fromOffset(190,38),function()
    if CurrentModel then CurrentModel:Destroy() CurrentModel=nil end
    Settings.Selected=nil restoreCharacter()
end)
heading(Visual,"MODEL SIZE",UDim2.fromOffset(8,150),UDim2.fromOffset(150,25))
local SizeLabel=heading(Visual,"1.0x",UDim2.fromOffset(260,150),UDim2.fromOffset(100,25))
local function scale(delta)
    Settings.Scale=math.clamp(Settings.Scale+delta,.5,2.5)
    SizeLabel.Text=string.format("%.1fx",Settings.Scale)
end
button(Visual,"-",UDim2.fromOffset(8,180),UDim2.fromOffset(65,34),function() scale(-.1) end)
button(Visual,"+",UDim2.fromOffset(83,180),UDim2.fromOffset(65,34),function() scale(.1) end)
heading(Visual,"ANIMATIONS",UDim2.fromOffset(8,235),UDim2.fromOffset(200,25))
for i,name in ipairs({"Auto","Idle","Walk","Run","Dance"}) do
    local x=8+((i-1)%3)*130 local y=266+math.floor((i-1)/3)*43
    button(Visual,name,UDim2.fromOffset(x,y),UDim2.fromOffset(118,34),function() Settings.Animation=name end)
end

heading(Theme,"CUSTOMIZE INTERFACE",UDim2.fromOffset(8,5),UDim2.fromOffset(300,25))
for i,name in ipairs({"Purple","Ocean","Dark","Emerald","Crimson","Glass"}) do
    local x=8+((i-1)%2)*195 local y=45+math.floor((i-1)/2)*48
    button(Theme,name,UDim2.fromOffset(x,y),UDim2.fromOffset(180,38),function() applyTheme(name) end)
end
local glassButton
 glassButton=button(Theme,"GLASS EFFECT: OFF",UDim2.fromOffset(8,205),UDim2.fromOffset(180,38),function()
    Settings.Glass=not Settings.Glass
    glassButton.Text=Settings.Glass and "GLASS EFFECT: ON" or "GLASS EFFECT: OFF"
    Main.BackgroundTransparency=Settings.Glass and .2 or 0
    if Settings.Glass then
        if not Blur then Blur=Instance.new("BlurEffect") Blur.Name="KatSukoBlur" Blur.Size=5 Blur.Parent=Lighting end
    elseif Blur then Blur:Destroy() Blur=nil end
end)
heading(Theme,"MENU OPACITY",UDim2.fromOffset(8,260),UDim2.fromOffset(200,25))
local opacity=.2
button(Theme,"LESS",UDim2.fromOffset(8,290),UDim2.fromOffset(85,35),function() opacity=math.clamp(opacity-.05,0,.65) Main.BackgroundTransparency=opacity end)
button(Theme,"MORE",UDim2.fromOffset(105,290),UDim2.fromOffset(85,35),function() opacity=math.clamp(opacity+.05,0,.65) Main.BackgroundTransparency=opacity end)

RunService.RenderStepped:Connect(function(dt)
    phase+=dt
    if not CurrentModel or not CurrentModel.Parent then return end
    local char=Player.Character local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local hum=char:FindFirstChildOfClass("Humanoid")
    local moving=hum and hum.MoveDirection.Magnitude>.05
    local mode=Settings.Animation
    if mode=="Auto" then mode=moving and "Walk" or "Idle" end
    local swing,bob,yaw=0,0,0
    if mode=="Idle" then bob=math.sin(phase*2)*.07
    elseif mode=="Walk" or mode=="Run" then
        local f=mode=="Run" and 13 or 7 swing=math.sin(phase*f)*.55 bob=math.abs(math.sin(phase*f))*.13
    elseif mode=="Dance" then swing=math.sin(phase*5)*.7 bob=math.abs(math.sin(phase*5))*.2 yaw=math.sin(phase*2)*.25 end
    local base=root.CFrame*CFrame.new(0,bob,0)*CFrame.Angles(0,yaw,0)
    for _,info in ipairs(Parts) do
        local p=info.part
        if p and p.Parent then
            p.Size=info.size*Settings.Scale
            local joint=CFrame.new()
            if info.role=="arm" then joint=CFrame.Angles(swing,0,0)
            elseif info.role=="leg" then joint=CFrame.Angles(-swing,0,0)
            elseif info.role=="tail" then joint=CFrame.Angles(0,0,math.sin(phase*8)*.3) end
            p.CFrame=base*CFrame.new(info.offset*Settings.Scale)*joint
        end
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(1)
    if Settings.Selected then hideCharacter() end
end)
UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.RightShift then GUI.Enabled=not GUI.Enabled end
end)
applyTheme("Purple")
print("[KAT.SUKO] Visual GUI loaded. RightShift = menu toggle.")
