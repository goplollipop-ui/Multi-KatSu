--[[
    CELESTIAL ULTIMATE v1.0
    Local cosmetic effects + mobile GUI
    Standard Roblox client APIs
]]

--// SERVICES
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--// PREVIOUS INSTANCE CLEANUP
pcall(function()
    if _G.CelestialUltimateCleanup then
        _G.CelestialUltimateCleanup()
    end
end)

local CONFIG_PATH = "CelestialUltimate_config.json"

--// THEMES
local themes = {
    Celestial = {
        bg=Color3.fromRGB(9,11,19), panel=Color3.fromRGB(15,18,30),
        card=Color3.fromRGB(21,25,40), accent=Color3.fromRGB(65,125,255),
        accent2=Color3.fromRGB(190,65,120), text=Color3.fromRGB(240,243,255),
        muted=Color3.fromRGB(135,145,170), stroke=Color3.fromRGB(48,58,85)
    },
    Midnight = {
        bg=Color3.fromRGB(5,7,13), panel=Color3.fromRGB(12,15,24),
        card=Color3.fromRGB(19,23,34), accent=Color3.fromRGB(100,110,180),
        accent2=Color3.fromRGB(65,80,130), text=Color3.fromRGB(240,240,255),
        muted=Color3.fromRGB(130,140,160), stroke=Color3.fromRGB(45,50,70)
    },
    Crimson = {
        bg=Color3.fromRGB(14,7,11), panel=Color3.fromRGB(25,12,19),
        card=Color3.fromRGB(35,17,27), accent=Color3.fromRGB(235,55,85),
        accent2=Color3.fromRGB(150,35,60), text=Color3.fromRGB(255,240,245),
        muted=Color3.fromRGB(175,130,145), stroke=Color3.fromRGB(75,35,50)
    },
    Ocean = {
        bg=Color3.fromRGB(5,12,19), panel=Color3.fromRGB(10,23,34),
        card=Color3.fromRGB(15,33,49), accent=Color3.fromRGB(40,185,235),
        accent2=Color3.fromRGB(55,110,220), text=Color3.fromRGB(235,250,255),
        muted=Color3.fromRGB(130,170,190), stroke=Color3.fromRGB(30,75,100)
    },
    Purple = {
        bg=Color3.fromRGB(12,8,20), panel=Color3.fromRGB(22,14,35),
        card=Color3.fromRGB(31,20,49), accent=Color3.fromRGB(155,85,255),
        accent2=Color3.fromRGB(220,75,210), text=Color3.fromRGB(250,240,255),
        muted=Color3.fromRGB(165,140,190), stroke=Color3.fromRGB(70,45,100)
    },
    Emerald = {
        bg=Color3.fromRGB(6,15,13), panel=Color3.fromRGB(12,27,23),
        card=Color3.fromRGB(18,39,33), accent=Color3.fromRGB(40,210,140),
        accent2=Color3.fromRGB(40,145,110), text=Color3.fromRGB(235,255,245),
        muted=Color3.fromRGB(130,175,155), stroke=Color3.fromRGB(35,85,65)
    },
    Golden = {
        bg=Color3.fromRGB(15,12,6), panel=Color3.fromRGB(28,22,11),
        card=Color3.fromRGB(39,31,16), accent=Color3.fromRGB(240,180,65),
        accent2=Color3.fromRGB(190,110,35), text=Color3.fromRGB(255,248,225),
        muted=Color3.fromRGB(180,160,120), stroke=Color3.fromRGB(95,75,40)
    },
    Arctic = {
        bg=Color3.fromRGB(9,15,22), panel=Color3.fromRGB(17,27,39),
        card=Color3.fromRGB(24,37,52), accent=Color3.fromRGB(115,220,255),
        accent2=Color3.fromRGB(90,150,245), text=Color3.fromRGB(245,253,255),
        muted=Color3.fromRGB(155,185,205), stroke=Color3.fromRGB(55,90,120)
    }
}
local currentTheme = "Celestial"
local palette = themes[currentTheme]

--// EFFECT DEFINITIONS
local trailDefs = {
    {id="t1",name="Celestial Trail",desc="Blue cosmic energy",c1=Color3.fromRGB(65,130,255),c2=Color3.fromRGB(190,80,255),width=1.8,lifetime=.65},
    {id="t2",name="Crimson Trail",desc="Red energy stream",c1=Color3.fromRGB(255,45,80),c2=Color3.fromRGB(130,15,40),width=2.1,lifetime=.8},
    {id="t3",name="Nebula Trail",desc="Purple cosmic trail",c1=Color3.fromRGB(180,60,255),c2=Color3.fromRGB(65,60,190),width=1.5,lifetime=1},
    {id="t4",name="Plasma Trail",desc="High intensity plasma",c1=Color3.fromRGB(60,255,200),c2=Color3.fromRGB(40,120,255),width=2,lifetime=.55},
    {id="t5",name="Electric Trail",desc="Electric blue stream",c1=Color3.fromRGB(80,210,255),c2=Color3.fromRGB(255,255,255),width=1.4,lifetime=.45},
    {id="t6",name="Void Trail",desc="Dark purple energy",c1=Color3.fromRGB(100,40,160),c2=Color3.fromRGB(30,15,65),width=2.2,lifetime=1.1},
    {id="t7",name="Galaxy Trail",desc="Deep space effect",c1=Color3.fromRGB(255,80,210),c2=Color3.fromRGB(60,100,255),width=1.7,lifetime=1},
    {id="t8",name="Crystal Trail",desc="Frozen crystal energy",c1=Color3.fromRGB(150,240,255),c2=Color3.fromRGB(70,150,255),width=1.5,lifetime=.9},
    {id="t9",name="Solar Trail",desc="Golden solar stream",c1=Color3.fromRGB(255,190,60),c2=Color3.fromRGB(255,75,20),width=2,lifetime=.65},
    {id="t10",name="Phantom Trail",desc="Soft spectral trail",c1=Color3.fromRGB(220,220,255),c2=Color3.fromRGB(120,100,255),width=1.4,lifetime=1.2}
}
local auraDefs = {
    {id="a1",name="Cosmic Aura",desc="Cosmic orbital energy",c1=Color3.fromRGB(80,130,255),c2=Color3.fromRGB(190,70,255),count=10,radius=1.8,size=.38},
    {id="a2",name="Crimson Aura",desc="Crimson energy field",c1=Color3.fromRGB(255,40,70),c2=Color3.fromRGB(140,15,35),count=9,radius=1.5,size=.45},
    {id="a3",name="Plasma Aura",desc="Plasma energy field",c1=Color3.fromRGB(40,255,190),c2=Color3.fromRGB(30,130,255),count=12,radius=2,size=.3},
    {id="a4",name="Void Aura",desc="Dark void particles",c1=Color3.fromRGB(125,50,200),c2=Color3.fromRGB(35,15,65),count=8,radius=1.7,size=.5},
    {id="a5",name="Electric Aura",desc="Electric orbitals",c1=Color3.fromRGB(100,210,255),c2=Color3.fromRGB(255,255,255),count=11,radius=1.6,size=.3},
    {id="a6",name="Solar Aura",desc="Solar particles",c1=Color3.fromRGB(255,190,50),c2=Color3.fromRGB(255,70,20),count=10,radius=1.7,size=.4},
    {id="a7",name="Frost Aura",desc="Cold blue particles",c1=Color3.fromRGB(160,240,255),c2=Color3.fromRGB(60,140,255),count=12,radius=1.9,size=.28},
    {id="a8",name="Galaxy Aura",desc="Galaxy orbit effect",c1=Color3.fromRGB(230,75,255),c2=Color3.fromRGB(70,80,255),count=14,radius=2.1,size=.3},
    {id="a9",name="Crystal Aura",desc="Crystal energy",c1=Color3.fromRGB(100,255,245),c2=Color3.fromRGB(160,170,255),count=8,radius=1.6,size=.48},
    {id="a10",name="Phantom Aura",desc="Spectral orbitals",c1=Color3.fromRGB(220,220,255),c2=Color3.fromRGB(110,90,210),count=10,radius=1.8,size=.35}
}
local sphereDefs = {
    {id="s1",name="Energy Sphere",desc="Dual energy spheres",c1=Color3.fromRGB(70,150,255),c2=Color3.fromRGB(150,80,255),count=7,size=.85},
    {id="s2",name="Plasma Sphere",desc="Plasma core",c1=Color3.fromRGB(40,255,190),c2=Color3.fromRGB(40,100,255),count=8,size=.8},
    {id="s3",name="Cosmic Sphere",desc="Cosmic orbital core",c1=Color3.fromRGB(170,80,255),c2=Color3.fromRGB(60,80,255),count=9,size=.95},
    {id="s4",name="Void Sphere",desc="Void energy core",c1=Color3.fromRGB(110,40,180),c2=Color3.fromRGB(30,10,55),count=7,size=1},
    {id="s5",name="Electric Sphere",desc="Electric blue core",c1=Color3.fromRGB(70,210,255),c2=Color3.fromRGB(220,255,255),count=8,size=.78},
    {id="s6",name="Solar Sphere",desc="Solar energy core",c1=Color3.fromRGB(255,180,40),c2=Color3.fromRGB(255,55,20),count=7,size=.9},
    {id="s7",name="Crystal Sphere",desc="Crystal blue core",c1=Color3.fromRGB(160,240,255),c2=Color3.fromRGB(70,160,255),count=8,size=1},
    {id="s8",name="Nebula Sphere",desc="Nebula core",c1=Color3.fromRGB(255,70,210),c2=Color3.fromRGB(80,70,255),count=9,size=.9},
    {id="s9",name="Crimson Sphere",desc="Crimson energy core",c1=Color3.fromRGB(255,40,65),c2=Color3.fromRGB(120,10,30),count=7,size=.95},
    {id="s10",name="Celestial Sphere",desc="Ultimate celestial core",c1=Color3.fromRGB(70,130,255),c2=Color3.fromRGB(255,80,180),count=10,size=1}
}
local allDefs, defById = {}, {}
for _,group in ipairs({trailDefs,auraDefs,sphereDefs}) do
    for _,def in ipairs(group) do
        table.insert(allDefs,def)
        defById[def.id]=def
    end
end

--// STATE
local activeEffects, effectSettings, runtimeEffects = {}, {}, {}
for _,def in ipairs(allDefs) do
    activeEffects[def.id]=false
    effectSettings[def.id]={size=1,speed=1,transparency=.15,rgb=nil}
end

local function getRoot()
    local char=Player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end
local function getEffectColors(id)
    local def,cfg=defById[id],effectSettings[id]
    if cfg.rgb then
        local c=Color3.fromRGB(cfg.rgb[1],cfg.rgb[2],cfg.rgb[3])
        return c,c:Lerp(def.c2,.45)
    end
    return def.c1,def.c2
end
local function destroyVisual(id)
    local runtime=runtimeEffects[id]
    if not runtime then return end
    for _,obj in ipairs(runtime.instances or {}) do pcall(function() obj:Destroy() end) end
    runtimeEffects[id]=nil
end
local function syncRuntime(id)
    local runtime,def,cfg=runtimeEffects[id],defById[id],effectSettings[id]
    if not runtime then return end
    local c1,c2=getEffectColors(id)
    if runtime.trail then
        runtime.trail.Color=ColorSequence.new(c1,c2)
        runtime.trail.WidthScale=NumberSequence.new(def.width*cfg.size)
        runtime.trail.Lifetime=math.clamp(def.lifetime/math.max(cfg.speed,.2),.15,2)
        runtime.trail.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,cfg.transparency),
            NumberSequenceKeypoint.new(1,1)
        })
    end
    for _,entry in ipairs(runtime.parts or {}) do
        local part=entry.part
        if part and part.Parent then
            part.Color=entry.alt and c2 or c1
            part.Size=entry.baseSize*cfg.size
            part.Transparency=math.clamp(cfg.transparency,0,.9)
        end
    end
end
local function createOrb(parent,color,size)
    local part=Instance.new("Part")
    part.Name="Celestial_LocalEffect"
    part.Shape=Enum.PartType.Ball
    part.Size=Vector3.new(size,size,size)
    part.Color=color
    part.Material=Enum.Material.Neon
    part.Transparency=.15
    part.Anchored=true
    part.CanCollide=false
    part.CanTouch=false
    part.CanQuery=false
    part.CastShadow=false
    part.Parent=parent or workspace
    return part
end
local function createVisual(id)
    destroyVisual(id)
    local def,root=defById[id],getRoot()
    if not def or not root then return end
    local c1,c2=getEffectColors(id)
    local runtime={instances={},parts={},time=0}
    if def.width then
        local a0=Instance.new("Attachment")
        a0.Name="Celestial_Trail_A"
        a0.Position=Vector3.new(-.65,-.25,.2)
        a0.Parent=root
        local a1=Instance.new("Attachment")
        a1.Name="Celestial_Trail_B"
        a1.Position=Vector3.new(.65,-.25,.2)
        a1.Parent=root
        local trail=Instance.new("Trail")
        trail.Name="Celestial_Trail"
        trail.Attachment0=a0
        trail.Attachment1=a1
        trail.FaceCamera=true
        trail.LightEmission=1
        trail.MinLength=.05
        trail.Enabled=true
        trail.Parent=root
        runtime.trail=trail
        table.insert(runtime.instances,a0)
        table.insert(runtime.instances,a1)
        table.insert(runtime.instances,trail)
        runtimeEffects[id]=runtime
        syncRuntime(id)
        return
    end
    for i=1,def.count do
        local mode,radius,height,partSize="orbit",def.radius or 1.7,0,def.size or .35
        if id:sub(1,1)=="s" then
            if i==1 then mode,height,partSize="top",2.8,def.size
            elseif i==2 then mode,height,partSize="bottom",-2.8,def.size*.85
            else radius,partSize=1.4,def.size*.25 end
        else
            height=math.sin(i*1.7)*.85
        end
        local part=createOrb(workspace,i%2==0 and c2 or c1,partSize)
        table.insert(runtime.instances,part)
        table.insert(runtime.parts,{
            part=part,mode=mode,angle=(math.pi*2/def.count)*i,
            radius=radius,height=height,phase=i*1.3,
            rate=.7+(i%4)*.18,wobble=.15+(i%3)*.08,
            baseSize=Vector3.new(partSize,partSize,partSize),alt=i%2==0
        })
    end
    runtimeEffects[id]=runtime
    syncRuntime(id)
end
local function setEffect(id,enabled)
    if not defById[id] then return end
    activeEffects[id]=enabled
    if enabled then createVisual(id) else destroyVisual(id) end
end

--// ANIMATION
local renderConnection=RunService.RenderStepped:Connect(function(dt)
    local root=getRoot()
    if not root then return end
    for id,runtime in pairs(runtimeEffects) do
        local def,cfg=defById[id],effectSettings[id]
        if def and runtime.parts then
            runtime.time+=dt*cfg.speed
            for _,entry in ipairs(runtime.parts) do
                local part=entry.part
                if part and part.Parent then
                    local angle=entry.angle+runtime.time*entry.rate
                    local x,y,z
                    if entry.mode=="top" or entry.mode=="bottom" then
                        local sign=entry.mode=="top" and 1 or -1
                        y=sign*2.8+math.sin(runtime.time*2+entry.phase)*.12
                        x=math.cos(runtime.time*.5)*.15
                        z=math.sin(runtime.time*.5)*.15
                    else
                        local radius=entry.radius*(1+math.sin(runtime.time*1.6+entry.phase)*.08)
                        x=math.cos(angle)*radius
                        z=math.sin(angle)*radius
                        y=entry.height+math.sin(runtime.time*1.7+entry.phase)*entry.wobble
                    end
                    part.CFrame=CFrame.new(root.Position+Vector3.new(x,y,z))
                        *CFrame.Angles(runtime.time*.4,angle,runtime.time*.3)
                end
            end
        end
    end
end)

local characterConnection=Player.CharacterAdded:Connect(function()
    task.wait(.8)
    for id in pairs(runtimeEffects) do destroyVisual(id) end
    for id,enabled in pairs(activeEffects) do
        if enabled then createVisual(id) end
    end
end)

--// GUI HELPERS
local function make(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props or {}) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local themeRefs={}
local function register(obj,role)
    table.insert(themeRefs,{object=obj,role=role})
    return obj
end
local function round(obj,r)
    make("UICorner",obj,{CornerRadius=UDim.new(0,r or 10)})
end
local function stroke(obj)
    local s=make("UIStroke",obj,{Thickness=1,Transparency=.3,Color=palette.stroke})
    register(s,"stroke")
end
local function label(parent,text,size,pos,fontSize,role)
    local obj=make("TextLabel",parent,{
        BackgroundTransparency=1,Text=text,Size=size,Position=pos,
        Font=Enum.Font.GothamMedium,TextSize=fontSize or 13,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,
        TextColor3=palette.text
    })
    register(obj,role or "text")
    return obj
end
local function button(parent,text,size,pos,role)
    local obj=make("TextButton",parent,{
        Text=text,Size=size,Position=pos,BackgroundColor3=palette.panel,
        BorderSizePixel=0,AutoButtonColor=false,
        Font=Enum.Font.GothamSemibold,TextSize=12,TextColor3=palette.text
    })
    register(obj,role or "panel")
    round(obj,8)
    return obj
end

--// GUI ROOT
local oldGui=PlayerGui:FindFirstChild("CelestialUltimate")
if oldGui then oldGui:Destroy() end
local gui=make("ScreenGui",PlayerGui,{
    Name="CelestialUltimate",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=999
})
local toggleButtons,navButtons={},{}
local activeTab="Visuals"

local main=make("Frame",gui,{
    Name="Main",Size=UDim2.new(.92,0,.8,0),Position=UDim2.fromScale(.5,.5),
    AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=palette.bg,BorderSizePixel=0
})
register(main,"background")
round(main,14)
stroke(main)
make("UISizeConstraint",main,{MinSize=Vector2.new(320,420),MaxSize=Vector2.new(960,720)})
local uiScale=make("UIScale",main,{Scale=1})

local top=make("Frame",main,{
    Size=UDim2.new(1,0,0,54),BackgroundColor3=palette.panel,
    BorderSizePixel=0,Active=true
})
register(top,"panel")
round(top,14)
local logo=label(top,"✦  CELESTIAL",UDim2.new(0,185,0,30),UDim2.new(0,17,0,8),17,"text")
logo.Font=Enum.Font.GothamBold
label(top,"ULTIMATE  /  V1.0",UDim2.new(0,130,0,18),UDim2.new(0,190,0,17),9,"muted")
local closeButton=button(top,"×",UDim2.new(0,34,0,32),UDim2.new(1,-46,0,11),"panel")
closeButton.TextSize=20

local sidebar=make("Frame",main,{
    Position=UDim2.new(0,0,0,54),Size=UDim2.new(0,125,1,-54),
    BackgroundColor3=palette.panel,BorderSizePixel=0
})
register(sidebar,"panel")
make("UIListLayout",sidebar,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
make("UIPadding",sidebar,{
    PaddingTop=UDim.new(0,18),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)
})
local content=make("Frame",main,{
    Position=UDim2.new(0,125,0,54),Size=UDim2.new(1,-125,1,-54),
    BackgroundTransparency=1,BorderSizePixel=0
})
local pageTitle=label(content,"VISUAL EFFECTS",UDim2.new(1,-30,0,25),UDim2.new(0,16,0,12),17,"text")
pageTitle.Font=Enum.Font.GothamBold
local pageDescription=label(content,"Customize your appearance",UDim2.new(1,-30,0,20),UDim2.new(0,16,0,36),11,"muted")
local body=make("ScrollingFrame",content,{
    Position=UDim2.new(0,12,0,65),Size=UDim2.new(1,-24,1,-76),
    BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
    CanvasSize=UDim2.new()
})
local bodyLayout=make("UIListLayout",body,{Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    body.CanvasSize=UDim2.new(0,0,0,bodyLayout.AbsoluteContentSize.Y+20)
end)

local openButton=button(gui,"✦",UDim2.new(0,48,0,48),UDim2.new(0,18,.5,-24),"accent")
openButton.Visible=false
openButton.TextSize=22
round(openButton,50)
closeButton.MouseButton1Click:Connect(function() main.Visible=false openButton.Visible=true end)
openButton.MouseButton1Click:Connect(function() main.Visible=true openButton.Visible=false end)

--// DRAG
local dragging,dragInput,dragStart,startPosition=false,nil,nil,nil
top.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true
        dragStart=input.Position
        startPosition=main.Position
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
        dragInput=input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and dragInput==input then
        local delta=input.Position-dragStart
        main.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)

--// THEME ENGINE
local function applyTheme()
    palette=themes[currentTheme] or themes.Celestial
    for _,entry in ipairs(themeRefs) do
        local obj=entry.object
        if obj and obj.Parent then
            pcall(function()
                local role=entry.role
                if role=="stroke" then obj.Color=palette.stroke
                elseif role=="background" then obj.BackgroundColor3=palette.bg
                elseif role=="panel" then obj.BackgroundColor3=palette.panel
                elseif role=="card" then obj.BackgroundColor3=palette.card
                elseif role=="accent" then obj.BackgroundColor3=palette.accent
                elseif role=="text" then obj.TextColor3=palette.text
                elseif role=="muted" then obj.TextColor3=palette.muted end
            end)
        end
    end
    for id,b in pairs(toggleButtons) do
        if b.Parent then b.BackgroundColor3=activeEffects[id] and palette.accent or palette.panel end
    end
    for tab,b in pairs(navButtons) do
        if b.Parent then b.BackgroundColor3=activeTab==tab and palette.accent or palette.panel end
    end
end

--// EDITOR
local editor=make("Frame",main,{
    Size=UDim2.new(.78,0,.74,0),Position=UDim2.fromScale(.5,.53),
    AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=palette.panel,
    BorderSizePixel=0,Visible=false,ZIndex=20
})
register(editor,"panel")
round(editor,13)
stroke(editor)
local editorTitle=label(editor,"EFFECT SETTINGS",UDim2.new(1,-55,0,30),UDim2.new(0,13,0,10),14,"text")
local editorClose=button(editor,"×",UDim2.new(0,30,0,30),UDim2.new(1,-40,0,8),"panel")
editorClose.ZIndex=22
local editorScroll=make("ScrollingFrame",editor,{
    Position=UDim2.new(0,12,0,48),Size=UDim2.new(1,-24,1,-60),
    BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
    CanvasSize=UDim2.new(),ZIndex=21
})
local editorLayout=make("UIListLayout",editorScroll,{Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
editorLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    editorScroll.CanvasSize=UDim2.new(0,0,0,editorLayout.AbsoluteContentSize.Y+15)
end)
editorClose.MouseButton1Click:Connect(function() editor.Visible=false end)

local activeSlider
local function makeSlider(parent,title,minValue,maxValue,startValue,step,callback)
    local row=make("Frame",parent,{Size=UDim2.new(1,-5,0,53),BackgroundTransparency=1,ZIndex=22})
    local titleLabel=label(row,title,UDim2.new(.75,0,0,19),UDim2.new(0,2,0,0),11,"text")
    titleLabel.ZIndex=23
    local valueLabel=label(row,tostring(startValue),UDim2.new(.25,-5,0,19),UDim2.new(.75,0,0,0),10,"muted")
    valueLabel.TextXAlignment=Enum.TextXAlignment.Right
    valueLabel.ZIndex=23
    local track=make("Frame",row,{
        Position=UDim2.new(0,2,0,29),Size=UDim2.new(1,-7,0,7),
        BackgroundColor3=palette.card,BorderSizePixel=0,ZIndex=23,Active=true
    })
    round(track,5)
    local alpha=(startValue-minValue)/(maxValue-minValue)
    local fill=make("Frame",track,{
        Size=UDim2.new(alpha,0,1,0),BackgroundColor3=palette.accent,
        BorderSizePixel=0,ZIndex=24
    })
    round(fill,5)
    local function setAtX(x)
        local width=math.max(track.AbsoluteSize.X,1)
        local a=math.clamp((x-track.AbsolutePosition.X)/width,0,1)
        local value=minValue+(maxValue-minValue)*a
        value=math.clamp(math.floor(value/step+.5)*step,minValue,maxValue)
        fill.Size=UDim2.new((value-minValue)/(maxValue-minValue),0,1,0)
        valueLabel.Text=tostring(value)
        callback(value)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            activeSlider=setAtX
            setAtX(input.Position.X)
        end
    end)
    return row
end
UserInputService.InputChanged:Connect(function(input)
    if activeSlider and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        activeSlider(input.Position.X)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        activeSlider=nil
    end
end)

local function openEditor(def)
    local cfg=effectSettings[def.id]
    if not cfg.rgb then
        local c=def.c1
        cfg.rgb={math.floor(c.R*255),math.floor(c.G*255),math.floor(c.B*255)}
    end
    editorTitle.Text=string.upper(def.name)
    editor.Visible=true
    for _,child in ipairs(editorScroll:GetChildren()) do
        if child~=editorLayout then child:Destroy() end
    end
    makeSlider(editorScroll,"OBJECT SIZE",.4,3,cfg.size,.1,function(v) cfg.size=v syncRuntime(def.id) end)
    makeSlider(editorScroll,"ANIMATION SPEED",.2,3,cfg.speed,.1,function(v) cfg.speed=v syncRuntime(def.id) end)
    makeSlider(editorScroll,"TRANSPARENCY",0,.85,cfg.transparency,.05,function(v) cfg.transparency=v syncRuntime(def.id) end)
    makeSlider(editorScroll,"RED",0,255,cfg.rgb[1],1,function(v) cfg.rgb[1]=v syncRuntime(def.id) end)
    makeSlider(editorScroll,"GREEN",0,255,cfg.rgb[2],1,function(v) cfg.rgb[2]=v syncRuntime(def.id) end)
    makeSlider(editorScroll,"BLUE",0,255,cfg.rgb[3],1,function(v) cfg.rgb[3]=v syncRuntime(def.id) end)
    local reset=button(editorScroll,"RESET EFFECT SETTINGS",UDim2.new(1,-5,0,37),UDim2.new(),"accent")
    reset.LayoutOrder=10
    reset.ZIndex=23
    reset.MouseButton1Click:Connect(function()
        cfg.size=1 cfg.speed=1 cfg.transparency=.15 cfg.rgb=nil
        syncRuntime(def.id)
        openEditor(def)
    end)
end

--// EFFECT CARDS
local function updateToggle(id)
    local b=toggleButtons[id]
    if not b then return end
    b.Text=activeEffects[id] and "ON" or "OFF"
    b.BackgroundColor3=activeEffects[id] and palette.accent or palette.panel
end
local function createEffectCard(parent,def)
    local card=make("Frame",parent,{BackgroundColor3=palette.card,BorderSizePixel=0})
    register(card,"card")
    round(card,10)
    stroke(card)
    local title=label(card,def.name,UDim2.new(1,-85,0,22),UDim2.new(0,11,0,7),12,"text")
    title.Font=Enum.Font.GothamBold
    label(card,def.desc,UDim2.new(1,-85,0,36),UDim2.new(0,11,0,31),10,"muted")
    local toggle=button(card,"OFF",UDim2.new(0,55,0,25),UDim2.new(1,-66,0,10),"panel")
    toggleButtons[def.id]=toggle
    updateToggle(def.id)
    toggle.MouseButton1Click:Connect(function()
        setEffect(def.id,not activeEffects[def.id])
        updateToggle(def.id)
    end)
    local edit=button(card,"EDIT",UDim2.new(0,55,0,23),UDim2.new(1,-66,0,45),"panel")
    edit.TextSize=10
    edit.MouseButton1Click:Connect(function() openEditor(def) end)
end
local function clearBody()
    for _,child in ipairs(body:GetChildren()) do
        if child~=bodyLayout then child:Destroy() end
    end
    table.clear(toggleButtons)
end
local function createSection(title,definitions,order)
    local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 900
    local columns=viewport<650 and 1 or 2
    local rows=math.ceil(#definitions/columns)
    local section=make("Frame",body,{
        LayoutOrder=order,Size=UDim2.new(1,-4,0,28+rows*96),BackgroundTransparency=1
    })
    local heading=label(section,string.upper(title),UDim2.new(1,0,0,23),UDim2.new(),11,"text")
    heading.Font=Enum.Font.GothamBold
    local holder=make("Frame",section,{
        Position=UDim2.new(0,0,0,27),Size=UDim2.new(1,0,0,rows*96),BackgroundTransparency=1
    })
    make("UIGridLayout",holder,{
        CellSize=columns==1 and UDim2.new(1,-4,0,88) or UDim2.new(.5,-6,0,88),
        CellPadding=UDim2.new(0,8,0,8),SortOrder=Enum.SortOrder.LayoutOrder
    })
    for _,def in ipairs(definitions) do createEffectCard(holder,def) end
end

--// CONFIGURATION
local memoryConfig
local function collectConfig()
    local result={theme=currentTheme,effects={}}
    for _,def in ipairs(allDefs) do
        local cfg=effectSettings[def.id]
        result.effects[def.id]={
            enabled=activeEffects[def.id],size=cfg.size,speed=cfg.speed,
            transparency=cfg.transparency,rgb=cfg.rgb
        }
    end
    return result
end
local function saveConfig()
    local data=collectConfig()
    memoryConfig=data
    return pcall(function()
        assert(type(writefile)=="function","File API unavailable")
        writefile(CONFIG_PATH,HttpService:JSONEncode(data))
    end)
end
local function loadConfig()
    local data
    local ok=pcall(function()
        if type(readfile)=="function" then
            data=HttpService:JSONDecode(readfile(CONFIG_PATH))
        else
            data=memoryConfig
        end
    end)
    if not ok or type(data)~="table" then return false end
    if themes[data.theme] then currentTheme=data.theme end
    for _,def in ipairs(allDefs) do
        local saved=data.effects and data.effects[def.id]
        if saved then
            local cfg=effectSettings[def.id]
            cfg.size=tonumber(saved.size) or 1
            cfg.speed=tonumber(saved.speed) or 1
            cfg.transparency=tonumber(saved.transparency) or .15
            cfg.rgb=type(saved.rgb)=="table" and saved.rgb or nil
            activeEffects[def.id]=saved.enabled==true
        end
    end
    for _,def in ipairs(allDefs) do
        if activeEffects[def.id] then createVisual(def.id) else destroyVisual(def.id) end
    end
    applyTheme()
    for id in pairs(toggleButtons) do updateToggle(id) end
    return true
end
local function resetAll()
    for _,def in ipairs(allDefs) do
        activeEffects[def.id]=false
        effectSettings[def.id]={size=1,speed=1,transparency=.15,rgb=nil}
        destroyVisual(def.id)
    end
    currentTheme="Celestial"
    applyTheme()
end

--// NAVIGATION
local showTab
local function createNavButton(name,index)
    local b=button(sidebar,name,UDim2.new(1,0,0,37),UDim2.new(),"panel")
    b.LayoutOrder=index
    b.TextSize=11
    navButtons[name]=b
    b.MouseButton1Click:Connect(function() showTab(name) end)
end

showTab=function(tab)
    activeTab=tab
    clearBody()
    editor.Visible=false
    pageTitle.Text=string.upper(tab)
    local descriptions={
        Visuals="30 customizable local visual effects",
        Themes="Customize the appearance of CELESTIAL",
        Configs="Save and restore your settings",
        Settings="Interface and performance settings"
    }
    pageDescription.Text=descriptions[tab] or ""
    if tab=="Visuals" then
        createSection("TRAIL EFFECTS",trailDefs,1)
        createSection("AURA EFFECTS",auraDefs,2)
        createSection("SPHERE EFFECTS",sphereDefs,3)
    elseif tab=="Themes" then
        local names={}
        for name in pairs(themes) do table.insert(names,name) end
        table.sort(names)
        for i,name in ipairs(names) do
            local theme=themes[name]
            local b=button(body,name.."   /   APPLY",UDim2.new(1,-5,0,52),UDim2.new(),"card")
            b.LayoutOrder=i
            b.TextColor3=theme.accent
            b.TextSize=13
            stroke(b)
            b.MouseButton1Click:Connect(function() currentTheme=name applyTheme() end)
        end
    elseif tab=="Configs" then
        local status=label(body,"Configuration storage",UDim2.new(1,-10,0,42),UDim2.new(),12,"muted")
        status.LayoutOrder=1
        local save=button(body,"SAVE CONFIGURATION",UDim2.new(1,-5,0,47),UDim2.new(),"accent")
        save.LayoutOrder=2
        save.MouseButton1Click:Connect(function()
            local ok=saveConfig()
            status.Text=ok and "Saved to executor storage." or "Session copy saved; file API unavailable."
        end)
        local load=button(body,"LOAD CONFIGURATION",UDim2.new(1,-5,0,47),UDim2.new(),"card")
        load.LayoutOrder=3
        load.MouseButton1Click:Connect(function()
            status.Text=loadConfig() and "Configuration loaded." or "No valid configuration found."
        end)
        local reset=button(body,"RESET EVERYTHING",UDim2.new(1,-5,0,47),UDim2.new(),"panel")
        reset.LayoutOrder=4
        reset.MouseButton1Click:Connect(function() resetAll() status.Text="All effects and settings reset." end)
    elseif tab=="Settings" then
        local heading=label(body,"INTERFACE",UDim2.new(1,-5,0,30),UDim2.new(),13,"text")
        heading.LayoutOrder=1
        local scale=makeSlider(body,"INTERFACE SCALE",.75,1.15,uiScale.Scale,.05,function(v) uiScale.Scale=v end)
        scale.LayoutOrder=2
        local info=label(body,"All effects are local cosmetic objects. They do not change server gameplay or other players.",UDim2.new(1,-5,0,65),UDim2.new(),11,"muted")
        info.LayoutOrder=3
        local hide=button(body,"HIDE INTERFACE",UDim2.new(1,-5,0,42),UDim2.new(),"card")
        hide.LayoutOrder=4
        hide.MouseButton1Click:Connect(function() main.Visible=false openButton.Visible=true end)
    end
    applyTheme()
end

createNavButton("Visuals",1)
createNavButton("Themes",2)
createNavButton("Configs",3)
createNavButton("Settings",4)

--// OPEN ANIMATION
main.Position=UDim2.fromScale(.5,.53)
main.BackgroundTransparency=.25
TweenService:Create(main,TweenInfo.new(.25,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
    Position=UDim2.fromScale(.5,.5),BackgroundTransparency=0
}):Play()

showTab("Visuals")
applyTheme()

--// CLEANUP
local cleaned=false
local function cleanup()
    if cleaned then return end
    cleaned=true
    if renderConnection then renderConnection:Disconnect() end
    if characterConnection then characterConnection:Disconnect() end
    for id in pairs(runtimeEffects) do destroyVisual(id) end
    if gui and gui.Parent then gui:Destroy() end
end
_G.CelestialUltimateCleanup=cleanup

print("[CELESTIAL] Ultimate v1.0 loaded.")
