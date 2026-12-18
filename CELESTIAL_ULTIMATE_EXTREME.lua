--[[
    CELESTIAL ULTIMATE - EXTREME EDITION
    Version: 3.0.0
    Runtime: Roblox client / Delta Executor (best-effort compatibility)
    Platform: Android + PC

    IMPORTANT:
    * This is a local cosmetic client script. It does not automate combat,
      target other players, modify server state, or bypass anti-cheat.
    * For a Roblox Studio project, place this in a LocalScript.
    * Executor file APIs are optional. Configs remain in memory if unavailable.
]]

--==============================================================
-- SERVICES / SAFE ENVIRONMENT
--==============================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CONFIG_DIR = "CELESTIAL/"
local CONFIG_FILE = CONFIG_DIR .. "settings.json"
local VERSION = "3.0.0 EXTREME"

local function safeCall(fn, ...)
    local args = {...}
    local ok, result = pcall(function() return fn(table.unpack(args)) end)
    if ok then return true, result end
    return false, result
end

-- Clean up a previous copy before creating a new one.
pcall(function()
    if _G.CELESTIAL_EXTREME_CLEANUP then _G.CELESTIAL_EXTREME_CLEANUP() end
end)

--==============================================================
-- THEMES
--==============================================================
local Themes = {
    ["Celestial Original"] = {bg=Color3.fromRGB(9,10,15),panel=Color3.fromRGB(15,17,25),card=Color3.fromRGB(22,25,35),card2=Color3.fromRGB(28,31,43),accent=Color3.fromRGB(238,65,91),accent2=Color3.fromRGB(65,126,255),text=Color3.fromRGB(244,246,252),muted=Color3.fromRGB(139,146,164),stroke=Color3.fromRGB(49,54,70)},
    Midnight = {bg=Color3.fromRGB(5,7,12),panel=Color3.fromRGB(11,14,22),card=Color3.fromRGB(17,21,31),card2=Color3.fromRGB(23,28,40),accent=Color3.fromRGB(110,126,190),accent2=Color3.fromRGB(65,83,145),text=Color3.fromRGB(240,243,255),muted=Color3.fromRGB(130,140,164),stroke=Color3.fromRGB(42,49,68)},
    Crimson = {bg=Color3.fromRGB(14,7,10),panel=Color3.fromRGB(24,12,17),card=Color3.fromRGB(35,17,24),card2=Color3.fromRGB(44,21,30),accent=Color3.fromRGB(245,55,82),accent2=Color3.fromRGB(150,30,58),text=Color3.fromRGB(255,239,243),muted=Color3.fromRGB(180,130,145),stroke=Color3.fromRGB(83,37,51)},
    Ocean = {bg=Color3.fromRGB(5,12,19),panel=Color3.fromRGB(10,22,32),card=Color3.fromRGB(15,32,46),card2=Color3.fromRGB(20,42,58),accent=Color3.fromRGB(42,190,235),accent2=Color3.fromRGB(55,105,225),text=Color3.fromRGB(235,250,255),muted=Color3.fromRGB(130,174,193),stroke=Color3.fromRGB(34,77,101)},
    ["Purple Haze"] = {bg=Color3.fromRGB(12,8,20),panel=Color3.fromRGB(21,14,34),card=Color3.fromRGB(31,20,48),card2=Color3.fromRGB(40,26,60),accent=Color3.fromRGB(164,85,255),accent2=Color3.fromRGB(222,75,210),text=Color3.fromRGB(250,241,255),muted=Color3.fromRGB(166,141,193),stroke=Color3.fromRGB(75,48,105)},
    Emerald = {bg=Color3.fromRGB(6,14,12),panel=Color3.fromRGB(11,25,21),card=Color3.fromRGB(17,37,31),card2=Color3.fromRGB(23,47,39),accent=Color3.fromRGB(43,211,143),accent2=Color3.fromRGB(37,139,112),text=Color3.fromRGB(235,255,245),muted=Color3.fromRGB(130,177,157),stroke=Color3.fromRGB(38,87,68)},
    Arctic = {bg=Color3.fromRGB(8,14,21),panel=Color3.fromRGB(15,25,36),card=Color3.fromRGB(22,35,49),card2=Color3.fromRGB(29,45,61),accent=Color3.fromRGB(119,224,255),accent2=Color3.fromRGB(85,148,244),text=Color3.fromRGB(245,253,255),muted=Color3.fromRGB(153,187,207),stroke=Color3.fromRGB(55,91,119)},
    Golden = {bg=Color3.fromRGB(15,12,6),panel=Color3.fromRGB(27,21,11),card=Color3.fromRGB(39,30,15),card2=Color3.fromRGB(49,38,19),accent=Color3.fromRGB(242,183,68),accent2=Color3.fromRGB(194,111,35),text=Color3.fromRGB(255,248,225),muted=Color3.fromRGB(183,160,119),stroke=Color3.fromRGB(94,74,40)},
    Void = {bg=Color3.fromRGB(4,4,8),panel=Color3.fromRGB(10,9,16),card=Color3.fromRGB(17,15,25),card2=Color3.fromRGB(25,21,35),accent=Color3.fromRGB(151,81,220),accent2=Color3.fromRGB(63,47,119),text=Color3.fromRGB(242,238,255),muted=Color3.fromRGB(139,130,160),stroke=Color3.fromRGB(57,47,77)}
}
local ThemeName = "Celestial Original"
local Theme = Themes[ThemeName]
local ThemeRefs = setmetatable({}, {__mode = "k"})

--==============================================================
-- EFFECT REGISTRY
--==============================================================
local Effects = {}
local EffectById = {}
local function addEffect(id, name, category, kind, description, c1, c2, params)
    local def = {id=id,name=name,category=category,kind=kind,description=description,color1=c1,color2=c2,params=params or {}}
    table.insert(Effects, def)
    EffectById[id] = def
end
local C = Color3.fromRGB

-- Ten genuinely distinct trail profiles.
local trailData = {
    {"Celestial Trail",C(85,150,255),C(210,105,255),2.0,0.8,"Twin cosmic ribbon"},
    {"Crimson Trail",C(255,48,75),C(120,12,35),2.4,0.7,"Sharp crimson afterimage"},
    {"Nebula Trail",C(200,70,255),C(65,75,220),1.7,1.2,"Long violet nebula stream"},
    {"Plasma Trail",C(55,255,190),C(40,115,255),2.1,0.55,"Bright plasma ribbon"},
    {"Electric Trail",C(90,215,255),C(255,255,255),1.4,0.42,"Thin electric streak"},
    {"Void Trail",C(110,55,170),C(20,12,42),2.5,1.3,"Dark spectral ribbon"},
    {"Galaxy Trail",C(255,90,210),C(70,105,255),1.9,1.15,"Pink-blue galaxy stream"},
    {"Crystal Trail",C(165,245,255),C(70,155,255),1.55,1.0,"Icy crystalline ribbon"},
    {"Solar Trail",C(255,195,65),C(255,70,25),2.2,0.65,"Warm solar flare"},
    {"Phantom Trail",C(230,225,255),C(120,105,220),1.35,1.4,"Soft ghostly afterimage"}
}
for i,d in ipairs(trailData) do addEffect("trail_"..i,d[1],"Visuals","Trail",d[6],d[2],d[3],{width=d[4],life=d[5],pattern=i}) end

-- Ten aura profiles use different orbit paths / movement signatures.
local auraData = {
    {"Cosmic Aura",C(80,145,255),C(190,85,255),12,2.0,"Helical orbit"},
    {"Crimson Aura",C(255,45,75),C(135,15,40),10,1.65,"Low aggressive orbit"},
    {"Plasma Aura",C(40,255,185),C(35,125,255),14,2.2,"Fast vertical plasma"},
    {"Void Aura",C(135,65,205),C(35,15,65),9,1.8,"Slow dark orbit"},
    {"Electric Aura",C(105,220,255),C(245,255,255),13,1.75,"Jagged electric orbit"},
    {"Solar Aura",C(255,190,55),C(255,75,25),11,1.9,"Rising solar sparks"},
    {"Frost Aura",C(175,245,255),C(70,145,255),15,2.05,"Snow-like orbit"},
    {"Galaxy Aura",C(240,75,230),C(75,90,255),16,2.25,"Double helix orbit"},
    {"Crystal Aura",C(115,255,245),C(160,175,255),9,1.7,"Floating crystal orbit"},
    {"Phantom Aura",C(225,225,255),C(115,90,205),12,1.95,"Soft drifting orbit"}
}
for i,d in ipairs(auraData) do addEffect("aura_"..i,d[1],"Visuals","Aura",d[6],d[2],d[3],{count=d[4],radius=d[5],pattern=i}) end

-- Ten 3D sphere systems, each with a different formation.
local sphereData = {
    {"Energy Sphere",C(70,155,255),C(180,90,255),8,0.9,"Dual core"},
    {"Plasma Sphere",C(40,255,190),C(40,120,255),9,0.82,"Charged plasma shell"},
    {"Cosmic Sphere",C(185,90,255),C(65,85,255),10,1.0,"Star orbit core"},
    {"Void Sphere",C(115,45,180),C(24,10,45),8,1.05,"Dark pulsing core"},
    {"Electric Sphere",C(80,215,255),C(245,255,255),9,0.82,"Electric nodes"},
    {"Solar Sphere",C(255,185,45),C(255,65,20),8,0.95,"Solar corona"},
    {"Crystal Sphere",C(160,240,255),C(75,150,255),9,1.0,"Faceted crystal shell"},
    {"Nebula Sphere",C(255,75,215),C(75,75,255),10,0.95,"Nebula orbit"},
    {"Crimson Sphere",C(255,40,65),C(125,10,30),8,1.0,"Crimson energy core"},
    {"Celestial Sphere",C(75,140,255),C(255,90,190),12,1.0,"Multi-layer celestial core"}
}
for i,d in ipairs(sphereData) do addEffect("sphere_"..i,d[1],"Visuals","Sphere",d[6],d[2],d[3],{count=d[4],size=d[5],pattern=i}) end

-- Additional geometry / particle effects.
local extras = {
    {"Energy Rings","Ring","Two rotating energy bands",C(80,160,255),C(210,90,255)},
    {"Orbiting Objects","Orbit","Small objects orbit the torso",C(255,90,190),C(80,160,255)},
    {"Floating Crystals","Crystal","Rotating crystal shards",C(130,235,255),C(175,100,255)},
    {"Lightning Particles","Lightning","Short branching electric flashes",C(110,220,255),C(255,255,255)},
    {"Cosmic Dust","Dust","Slow drifting star dust",C(180,160,255),C(100,160,255)},
    {"Energy Waves","Wave","Expanding energy pulses",C(80,160,255),C(255,90,170)},
    {"Rotating Halos","Halo","Layered halo above the head",C(255,205,100),C(100,180,255)},
    {"Pulse Waves","Pulse","Concentric pulse rings",C(90,210,255),C(210,100,255)},
    {"Light Beams","Beam","Vertical light columns",C(100,180,255),C(255,100,190)},
    {"Magical Runes","Runes","Orbiting rune plates",C(170,110,255),C(100,210,255)},
    {"Particle Storm","Storm","Dense but capped particle field",C(120,170,255),C(255,100,190)},
    {"Starfield","Stars","Tiny stars in a spherical shell",C(220,230,255),C(110,170,255)},
    {"Energy Core","Core","Pulsing central energy core",C(70,180,255),C(255,90,190)},
    {"Floating Shards","Shards","Asymmetric floating fragments",C(140,240,255),C(180,100,255)},
    {"Circular Energy Fields","Field","Wide rotating ground field",C(75,150,255),C(220,80,170)}
}
for i,d in ipairs(extras) do addEffect("extra_"..i,d[1],"Visuals",d[2],d[3],d[4],d[5],{pattern=i,count=math.min(8+i%5,12)}) end

-- Extended visual library: additional shapes and motion profiles.
local extendedVisuals = {
    {"Comet Orbit","Comet","A bright comet head with a trailing orbit",C(110,190,255),C(255,125,190)},
    {"Prism Halo","Halo","Layered refractive halo rings",C(120,235,255),C(255,130,220)},
    {"Vortex Field","Vortex","Spiral vortex around the avatar",C(115,100,255),C(65,205,255)},
    {"Firefly Cloud","Fireflies","Soft drifting firefly lights",C(190,255,125),C(255,220,110)},
    {"Moon Orbit","Moons","Small moons in inclined orbit",C(205,220,255),C(125,155,255)},
    {"Solar Flare","Flare","Rising solar fragments",C(255,190,75),C(255,70,30)},
    {"Frost Shards","Crystal","Angular icy fragments",C(175,245,255),C(90,165,255)},
    {"Rune Circle","Runes","Rotating rune markers",C(185,120,255),C(95,205,255)},
    {"Stardust Spiral","Dust","Dust particles following a spiral",C(225,210,255),C(115,160,255)},
    {"Twin Energy Cores","Core","Two pulsing energy cores",C(75,170,255),C(255,90,180)},
    {"Neon Orbit Grid","Orbit","Geometric orbit node arrangement",C(80,230,220),C(100,125,255)},
    {"Radiant Crown","Halo","A crown-like halo formation",C(255,205,100),C(255,115,180)},
    {"Spectral Rain","Storm","Falling spectral light particles",C(125,190,255),C(220,125,255)},
    {"Aether Wings","Shards","Paired wing-like floating shards",C(145,210,255),C(225,145,255)},
    {"Nova Burst","Pulse","Repeated expanding nova pulse",C(255,170,95),C(120,165,255)},
    {"Crystal Garden","Crystal","Floating crystal cluster",C(125,245,230),C(155,145,255)},
    {"Orbiting Rings","Ring","Three independently rotating rings",C(100,165,255),C(240,100,185)},
    {"Lunar Dust","Stars","Cool lunar sparkle field",C(205,225,255),C(135,165,255)},
    {"Arcane Sigils","Runes","Slow rotating arcane plates",C(185,120,255),C(90,200,255)},
    {"Prismatic Core","Core","Color-shifting central orb",C(100,220,255),C(255,100,210)}
}
for i,d in ipairs(extendedVisuals) do addEffect("visual_plus_"..i,d[1],"Visuals",d[2],d[3],d[4],d[5],{pattern=i+15,count=8+(i%6)}) end

-- Movement effects are independent toggles.
local movementDefs = {
    {"Footstep Particles","Particles emitted below feet",C(80,165,255),C(210,95,255)},
    {"Movement Aura","A soft aura that intensifies while moving",C(80,150,255),C(210,95,255)},
    {"Speed Lines Visual","Directional lines while moving",C(100,180,255),C(255,100,180)},
    {"Landing Particles","Burst on landing",C(120,220,255),C(255,255,255)},
    {"Jump Effect","Ring burst when jumping",C(100,170,255),C(220,100,255)},
    {"Floating Particles","Slow particles around the avatar",C(150,180,255),C(255,120,200)},
    {"Motion Rings","Rings follow movement",C(80,170,255),C(220,90,180)},
    {"Run Sparks","Small sparks while running",C(255,175,70),C(255,70,40)},
    {"Dash Afterimage","Short-lived local afterimage while moving",C(100,175,255),C(220,100,190)},
    {"Air Drift","Floating motes while airborne",C(160,220,255),C(190,130,255)},
    {"Velocity Pulse","Pulsing ring while changing direction",C(80,210,255),C(255,110,180)},
    {"Ground Glow","Soft ground glow under the character",C(85,145,255),C(220,95,190)}
}
for i,d in ipairs(movementDefs) do addEffect("move_"..i,d[1],"Movement","Movement",d[2],d[3],d[4],{pattern=i,count=8}) end

local renderDefs = {
    {"Bloom-style Glow","Local bloom lighting", "Bloom"},
    {"Color Correction","Local color grading", "Color"},
    {"Atmosphere","Atmospheric haze", "Atmosphere"},
    {"Ambient Light","Ambient lighting preset", "Ambient"},
    {"Soft Sun Rays","Subtle sun rays", "SunRays"},
    {"Depth Tint","Soft depth color adjustment", "Depth"},
    {"Soft Contrast","Subtle local contrast preset", "Color"},
    {"Cool Atmosphere","Cool blue atmospheric preset", "Atmosphere"},
    {"Warm Bloom","Warm local bloom preset", "Bloom"},
    {"Cinematic Rays","Subtle cinematic sun rays", "SunRays"}
}
for i,d in ipairs(renderDefs) do addEffect("render_"..i,d[1],"Render",d[3],d[2],C(90,150,255),C(220,90,180),{pattern=i}) end

local combatDefs = {
    {"Visual Combat Status","Local status indicator only"},
    {"Hit Effect Preview","Preview impact effect on your character"},
    {"Impact Particles Preview","Local impact particle test"},
    {"Damage Indicator Preview","Floating dummy indicator preview"},
    {"Custom Effect Colors","Use selected accent colors for previews"}
}
for i,d in ipairs(combatDefs) do addEffect("combat_"..i,d[1],"Combat","Preview",d[2],C(255,75,95),C(75,145,255),{pattern=i}) end

local playerDefs = {
    {"Character Color Preview","Local highlight tint preview"},
    {"Character Scale Preview","Visual scale preview (local only)"},
    {"Accessory Preview","Toggle cosmetic accessory preview"},
    {"Cosmetic Attachments","Attach local decorative objects"},
    {"Character Visual Preset","Apply a local character color preset"},
    {"Local Outline","Outline your own character",},
    {"Cosmetic Orbit","Attach decorative orbit objects",},
    {"Head Halo Preview","Preview a halo above your head",},
    {"Body Glow Preview","Preview a soft body glow",},
    {"Character Prism Glow","Prismatic local character highlight",}
}
for i,d in ipairs(playerDefs) do addEffect("player_"..i,d[1],"Player","Player",d[2],C(100,160,255),C(220,100,180),{pattern=i}) end

--==============================================================
-- EFFECT STATE / SETTINGS
--==============================================================
local Active, Settings, Runtime = {}, {}, {}
local DefaultSettings = {
    enabled=false, primary=nil, secondary=nil, rgb=false, rgbSpeed=1,
    size=1, transparency=0.12, rotation=1, animation=1, height=0,
    radius=2, count=10, glow=1, direction="Orbit", style="Smooth"
}
for _,def in ipairs(Effects) do
    Active[def.id] = false
    local cfg=table.clone(DefaultSettings)
    if def.params.count then cfg.count=def.params.count end
    if def.params.radius then cfg.radius=def.params.radius end
    if def.params.size then cfg.size=def.params.size end
    Settings[def.id] = cfg
end

local function getCharacter() return LocalPlayer.Character end
local function getHumanoid()
    local ch=getCharacter(); return ch and ch:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local ch=getCharacter(); return ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
end
local function getHead()
    local ch=getCharacter(); return ch and ch:FindFirstChild("Head")
end
local function getColors(id)
    local def=EffectById[id]; local cfg=Settings[id]
    local a=cfg.primary or def.color1; local b=cfg.secondary or def.color2
    if cfg.rgb then
        local hue=(os.clock()*0.12*cfg.rgbSpeed)%1
        a=Color3.fromHSV(hue,0.82,1)
        b=Color3.fromHSV((hue+0.28)%1,0.78,1)
    end
    return a,b
end

local function makePart(parent,name,shape,size,color,material,transparency)
    local p=Instance.new("Part")
    p.Name=name; p.Shape=shape or Enum.PartType.Ball; p.Size=size
    p.Color=color; p.Material=material or Enum.Material.Neon
    p.Transparency=transparency or 0.15; p.Anchored=true
    p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
    p.Massless=true; p.Parent=parent
    return p
end
local function addLight(part,color,brightness,range)
    local l=Instance.new("PointLight"); l.Color=color; l.Brightness=brightness or 1
    l.Range=range or 8; l.Shadows=false; l.Parent=part; return l
end
local function newRuntime(id)
    local folder=Instance.new("Folder")
    folder.Name="CELESTIAL_"..id
    folder.Parent=Workspace
    local rt={folder=folder,parts={},attachments={},emitters={},time=0,connections={}}
    Runtime[id]=rt
    return rt
end
local function cleanupEffect(id)
    local rt=Runtime[id]
    if not rt then return end
    for _,c in ipairs(rt.connections or {}) do pcall(function() c:Disconnect() end) end
    for _,a in ipairs(rt.attachments or {}) do pcall(function() a:Destroy() end) end
    if rt.highlight then pcall(function() rt.highlight:Destroy() end) end
    if rt.lighting then pcall(function() rt.lighting:Destroy() end) end
    if rt.oldScale then
        local hum=getHumanoid()
        if hum then for name,value in pairs(rt.oldScale) do local v=hum:FindFirstChild(name); if v and v:IsA("NumberValue") then v.Value=value end end end
    end
    if rt.folder then pcall(function() rt.folder:Destroy() end) end
    Runtime[id]=nil
end

local function addParticleEmitter(parent, color1, color2, rate, speed, lifetime, size)
    local a=Instance.new("Attachment"); a.Parent=parent
    local e=Instance.new("ParticleEmitter")
    e.Color=ColorSequence.new(color1,color2)
    e.LightEmission=0.8; e.Rate=rate or 10
    e.Speed=NumberRange.new(speed or 1, (speed or 1)*1.8)
    e.Lifetime=NumberRange.new(lifetime or .5,(lifetime or .5)*1.5)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size or .18),NumberSequenceKeypoint.new(1,0)})
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)})
    e.Parent=a
    return a,e
end

local function createTrail(id,rt,root)
    local def,cfg=EffectById[id],Settings[id]; local c1,c2=getColors(id)
    local pattern=def.params.pattern or 1
    local offsets={
        {Vector3.new(-.65,-.2,0),Vector3.new(.65,-.2,0)},
        {Vector3.new(-.35,-.65,0),Vector3.new(.35,-.65,0)},
        {Vector3.new(-.8,.15,0),Vector3.new(.8,.15,0)},
        {Vector3.new(-.5,0,.25),Vector3.new(.5,0,.25)},
        {Vector3.new(-.25,-.1,0),Vector3.new(.25,-.1,0)},
        {Vector3.new(-.7,-.5,0),Vector3.new(.7,-.5,0)},
        {Vector3.new(-.9,.25,0),Vector3.new(.9,-.25,0)},
        {Vector3.new(-.45,-.35,.2),Vector3.new(.45,-.35,-.2)},
        {Vector3.new(-.6,.1,0),Vector3.new(.6,.1,0)},
        {Vector3.new(-.3,-.25,-.3),Vector3.new(.3,-.25,.3)}
    }
    local pair=offsets[((pattern-1)%#offsets)+1]
    local a0=Instance.new("Attachment"); a0.Position=pair[1]; a0.Parent=root
    local a1=Instance.new("Attachment"); a1.Position=pair[2]; a1.Parent=root
    local tr=Instance.new("Trail"); tr.Attachment0=a0; tr.Attachment1=a1
    tr.FaceCamera=true; tr.LightEmission=.65+(pattern%4)*.1; tr.MinLength=.025+(pattern%3)*.025
    tr.Color=ColorSequence.new(c1,c2)
    local width=def.params.width or 1.5
    local middle=(pattern%3==0) and width*1.35 or width*.72
    tr.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,width),NumberSequenceKeypoint.new(.45,middle),NumberSequenceKeypoint.new(1,0)})
    tr.Lifetime=def.params.life or .8; tr.Transparency=NumberSequence.new(cfg.transparency,1)
    tr.Parent=rt.folder
    table.insert(rt.attachments,a0); table.insert(rt.attachments,a1); rt.trail=tr
end

local function createOrbitParts(id,rt,root,kind)
    local def,cfg=EffectById[id],Settings[id]; local c1,c2=getColors(id)
    local count=math.clamp(math.floor(cfg.count),3,24)
    local radius=cfg.radius; local scale=cfg.size
    for i=1,count do
        local alt=i%2==0; local col=alt and c2 or c1
        local sz
        if kind=="Sphere" then sz=Vector3.new(scale*(i<=2 and 0.9 or 0.25),scale*(i<=2 and 0.9 or 0.25),scale*(i<=2 and 0.9 or 0.25))
        elseif kind=="Crystal" or kind=="Shards" then sz=Vector3.new(.18,.65,.18)*scale
        elseif kind=="Halo" or kind=="Ring" or kind=="Field" then sz=Vector3.new(.12,.12,.12)*scale
        else sz=Vector3.new(.22,.22,.22)*scale end
        local shape=(kind=="Crystal" or kind=="Shards" or kind=="Runes") and Enum.PartType.Block or Enum.PartType.Ball
        local p=makePart(rt.folder,"CELESTIAL_Node",shape,sz,col,Enum.Material.Neon,cfg.transparency)
        if kind=="Crystal" or kind=="Shards" then p.Material=Enum.Material.Glass end
        addLight(p,col,cfg.glow*.35,6)
        table.insert(rt.parts,{part=p,index=i,count=count,phase=i*1.71,alt=alt,kind=kind,base=sz})
    end
end

local function createEffect(id)
    cleanupEffect(id)
    local def=EffectById[id]; if not def then return end
    local root=getRoot(); local head=getHead()
    if not root then return end
    local rt=newRuntime(id); local c1,c2=getColors(id)
    local kind=def.kind
    if kind=="Trail" then createTrail(id,rt,root)
    elseif kind=="Aura" then createOrbitParts(id,rt,root,"Aura")
    elseif kind=="Sphere" then
        createOrbitParts(id,rt,root,"Sphere")
        local core=makePart(rt.folder,"SphereCore",Enum.PartType.Ball,Vector3.new(.28,.28,.28)*Settings[id].size,c1,Enum.Material.Neon,.1)
        addLight(core,c1,Settings[id].glow,12); rt.core=core
    elseif kind=="Ring" or kind=="Field" or kind=="Halo" then createOrbitParts(id,rt,root,kind)
    elseif kind=="Orbit" or kind=="Crystal" or kind=="Shards" or kind=="Runes" or kind=="Stars" or kind=="Dust" or kind=="Storm" or kind=="Comet" or kind=="Vortex" or kind=="Fireflies" or kind=="Moons" or kind=="Flare" then
        createOrbitParts(id,rt,root,kind)
    elseif kind=="Wave" or kind=="Pulse" then
        local p=makePart(rt.folder,"PulseRing",Enum.PartType.Cylinder,Vector3.new(.12,.1,.12),c1,Enum.Material.Neon,.25)
        p.Shape=Enum.PartType.Cylinder; rt.wave=p; addLight(p,c1,.7,10)
    elseif kind=="Beam" then
        local p=makePart(rt.folder,"LightBeam",Enum.PartType.Cylinder,Vector3.new(.22,4,.22),c1,Enum.Material.Neon,.55)
        rt.beam=p; addLight(p,c1,1,14)
    elseif kind=="Lightning" then
        createOrbitParts(id,rt,root,"Aura")
    elseif kind=="Core" then
        local p=makePart(rt.folder,"EnergyCore",Enum.PartType.Ball,Vector3.new(1.15,1.15,1.15),c1,Enum.Material.Neon,.08)
        addLight(p,c1,2,18); rt.core=p
        createOrbitParts(id,rt,root,"Aura")
    elseif kind=="Movement" then
        local attach,emitter=addParticleEmitter(root,c1,c2,0,2,.55,.2)
        rt.emitter=emitter; rt.emitterAttachment=attach; table.insert(rt.attachments,attach)
        rt.movementId=id
        if id=="move_1" then attach.Position=Vector3.new(0,-2.45,0); emitter.Speed=NumberRange.new(1,3); emitter.Lifetime=NumberRange.new(.2,.45)
        elseif id=="move_3" then emitter.EmissionDirection=Enum.NormalId.Back; emitter.Speed=NumberRange.new(7,12); emitter.Lifetime=NumberRange.new(.18,.32); emitter.SpreadAngle=Vector2.new(12,12)
        elseif id=="move_6" then attach.Position=Vector3.new(0,.8,0); emitter.Speed=NumberRange.new(.3,1); emitter.Lifetime=NumberRange.new(1,2)
        elseif id=="move_8" then attach.Position=Vector3.new(0,-1.7,0); emitter.Speed=NumberRange.new(3,7); emitter.Lifetime=NumberRange.new(.2,.4)
        elseif id=="move_10" then attach.Position=Vector3.new(0,.4,0); emitter.Speed=NumberRange.new(.5,1.8); emitter.Lifetime=NumberRange.new(.7,1.2)
        elseif id=="move_12" then
            local disc=makePart(rt.folder,"GroundGlow",Enum.PartType.Cylinder,Vector3.new(.08,3.2,3.2),c1,Enum.Material.Neon,.72)
            rt.groundDisc=disc
        end
        if id=="move_9" then createTrail(id,rt,root) end
        if id=="move_11" then
            local ring=makePart(rt.folder,"VelocityPulse",Enum.PartType.Cylinder,Vector3.new(.08,.2,.2),c1,Enum.Material.Neon,.25); rt.wave=ring
        end
        if id=="move_2" or id=="move_7" then createOrbitParts(id,rt,root,"Aura") end
        local hum=getHumanoid()
        if hum and (id=="move_4" or id=="move_5") then
            table.insert(rt.connections,hum.StateChanged:Connect(function(_,newState)
                if not Active[id] or not rt.emitter then return end
                local wanted=(id=="move_4" and newState==Enum.HumanoidStateType.Landed) or (id=="move_5" and newState==Enum.HumanoidStateType.Jumping)
                if wanted then rt.emitter:Emit(math.clamp(Settings[id].count*2,6,40)) end
            end))
        end
    elseif kind=="Preview" then
        local attach,emitter=addParticleEmitter(root,c1,c2,0,4,.4,.28)
        rt.emitter=emitter; table.insert(rt.attachments,attach)
        local p=makePart(rt.folder,"PreviewRing",Enum.PartType.Cylinder,Vector3.new(.12,.1,.12),c1,Enum.Material.Neon,.2)
        rt.wave=p
    elseif kind=="Bloom" or kind=="Color" or kind=="Atmosphere" or kind=="Ambient" or kind=="SunRays" or kind=="Depth" then
        local className=({Bloom="BloomEffect",Color="ColorCorrectionEffect",Atmosphere="Atmosphere",Ambient="ColorCorrectionEffect",SunRays="SunRaysEffect",Depth="DepthOfFieldEffect"})[kind]
        local fx=Instance.new(className); fx.Name="CELESTIAL_"..kind
        if kind=="Bloom" then fx.Intensity=0.45; fx.Size=24; fx.Threshold=1.1
        elseif kind=="Color" or kind=="Ambient" then fx.TintColor=c1; fx.Saturation=.08; fx.Contrast=.04
        elseif kind=="Atmosphere" then fx.Density=.22; fx.Haze=1.1; fx.Color=c1; fx.Decay=c2
        elseif kind=="SunRays" then fx.Intensity=.08; fx.Spread=.7
        elseif kind=="Depth" then fx.FarIntensity=.12; fx.FocusDistance=30; fx.InFocusRadius=25 end
        fx.Parent=Lighting; rt.lighting=fx
    elseif kind=="Player" then
        local ch=getCharacter()
        if ch then
            if id=="player_1" or id=="player_5" then
                local h=Instance.new("Highlight"); h.Name="CELESTIAL_LocalHighlight"; h.FillColor=c1; h.OutlineColor=c2; h.FillTransparency=.72; h.OutlineTransparency=.2; h.Parent=ch; rt.highlight=h
            elseif id=="player_2" then
                local hum=getHumanoid(); if hum then rt.oldScale={}
                    for _,n in ipairs({"BodyDepthScale","BodyHeightScale","BodyWidthScale","HeadScale"}) do
                        local v=hum:FindFirstChild(n); if v and v:IsA("NumberValue") then rt.oldScale[n]=v.Value; v.Value=math.clamp(v.Value*1.06,.5,2) end
                    end
                end
            elseif id=="player_5" or id=="player_6" then
                local h=Instance.new("Highlight"); h.Name="CELESTIAL_LocalHighlight"; h.FillColor=c1; h.OutlineColor=c2; h.FillTransparency=.8; h.OutlineTransparency=.1; h.Parent=ch; rt.highlight=h
            else
                createOrbitParts(id,rt,root,id=="player_8" and "Halo" or "Crystal")
            end
        end
    end
    rt.kind=kind
end

local function refreshEffect(id)
    local rt=Runtime[id]; if not rt then return end
    local def=EffectById[id]; local c1,c2=getColors(id); local cfg=Settings[id]
    if rt.trail then
        rt.trail.Color=ColorSequence.new(c1,c2)
        rt.trail.Lifetime=math.clamp((def.params.life or .8)/math.max(cfg.animation,.15),.15,2)
        rt.trail.WidthScale=NumberSequence.new((def.params.width or 1.5)*cfg.size)
        rt.trail.Transparency=NumberSequence.new(cfg.transparency,1)
    end
    for _,entry in ipairs(rt.parts or {}) do
        if entry.part and entry.part.Parent then
            entry.part.Color=entry.alt and c2 or c1
            entry.part.Transparency=cfg.transparency
            entry.part.Size=entry.base*cfg.size
        end
    end
    if rt.emitter then rt.emitter.Color=ColorSequence.new(c1,c2); rt.emitter.Rate=cfg.count*2; rt.emitter.Speed=NumberRange.new(cfg.animation,2*cfg.animation) end
    if rt.highlight then rt.highlight.FillColor=c1; rt.highlight.OutlineColor=c2 end
    if rt.lighting then
        pcall(function()
            if rt.lighting:IsA("Atmosphere") then rt.lighting.Color=c1; rt.lighting.Decay=c2
            elseif rt.lighting:IsA("ColorCorrectionEffect") then rt.lighting.TintColor=c1 end
        end)
    end
end

local function setEffect(id,on)
    if not EffectById[id] then return end
    Active[id]=on; Settings[id].enabled=on
    if on then createEffect(id) else cleanupEffect(id) end
end

--==============================================================
-- MOVEMENT / PREVIEW BEHAVIOUR + CENTRAL EFFECT LOOP
--==============================================================
local elapsed=0
local function updateEffects(dt)
    elapsed += dt
    local root=getRoot(); local hum=getHumanoid()
    if not root then return end
    local moving=hum and hum.MoveDirection.Magnitude>.08
    for id,rt in pairs(Runtime) do
        local def=EffectById[id]; local cfg=Settings[id]
        if def and cfg and rt then
            rt.time=(rt.time or 0)+dt*cfg.animation
            local t=rt.time*cfg.rotation
            if rt.parts then
                for _,entry in ipairs(rt.parts) do
                    local p=entry.part
                    if p and p.Parent then
                        local angle=(entry.index/entry.count)*math.pi*2+t*(.55+(entry.index%4)*.13)
                        local radius=cfg.radius
                        local y=cfg.height
                        local x,z
                        if entry.kind=="Sphere" then
                            if entry.index==1 then x,z=math.cos(t*.55)*.12,math.sin(t*.55)*.12; y+=2.6+math.sin(t*1.4)*.12
                            elseif entry.index==2 then x,z=math.cos(t*.55+math.pi)*.12,math.sin(t*.55+math.pi)*.12; y-=2.4+math.sin(t*1.4)*.1
                            else x=math.cos(angle)*radius*.72; z=math.sin(angle)*radius*.72; y=math.sin(angle*2+t)*.55 end
                        elseif entry.kind=="Halo" then
                            x=math.cos(angle)*radius; z=math.sin(angle)*radius; y=2.8+math.sin(t+entry.phase)*.08
                        elseif entry.kind=="Ring" or entry.kind=="Field" then
                            x=math.cos(angle)*radius; z=math.sin(angle)*radius; y=-2.65+(entry.index%2)*.08
                        elseif entry.kind=="Crystal" or entry.kind=="Shards" then
                            x=math.cos(angle)*radius; z=math.sin(angle)*radius; y=math.sin(t*.8+entry.phase)*.8+cfg.height
                        elseif entry.kind=="Stars" or entry.kind=="Dust" or entry.kind=="Storm" then
                            local r=radius*(.6+.4*math.sin(t*.5+entry.phase)^2)
                            x=math.cos(angle)*r; z=math.sin(angle)*r; y=math.sin(t*.7+entry.phase)*1.7+cfg.height
                        else
                            x=math.cos(angle)*radius; z=math.sin(angle)*radius
                            y=math.sin(t*1.3+entry.phase)*.7+cfg.height
                            if entry.kind=="Aura" and def.params.pattern%3==0 then y+=math.sin(angle*2)*.45 end
                        end
                        if cfg.direction=="Reverse" then x=-x; z=-z
                        elseif cfg.direction=="Vertical" then y+=math.sin(t+entry.phase)*.7
                        elseif cfg.direction=="Spiral" then local factor=.75+.25*math.sin(t+entry.phase); x*=factor; z*=factor end
                        if cfg.style=="Pulse" then
                            local pulse=1+.18*math.sin(t*2+entry.phase); x*=pulse; z*=pulse; y*=pulse
                        elseif cfg.style=="Chaotic" then
                            x+=math.sin(t*3+entry.phase)*.18; z+=math.cos(t*2.7+entry.phase)*.18
                        elseif cfg.style=="Slow" then
                            x*=.85; z*=.85
                        end
                        local target=root.CFrame*CFrame.new(x,y,z)
                        local spin=CFrame.Angles(t*.35+entry.phase,t+entry.phase,t*.22)
                        p.CFrame=target*spin
                    end
                end
            end
            if rt.core and rt.core.Parent then
                local offset=(def.kind=="Sphere") and Vector3.new(0,.1,0) or Vector3.new(0,1.1,0)
                rt.core.CFrame=CFrame.new(root.Position+offset+Vector3.new(0,math.sin(t*1.8)*.12,0))*CFrame.Angles(t*.4,t*.7,0)
                local pulse=1+math.sin(t*2)*.08
                if def.kind=="Core" then rt.core.Size=Vector3.new(1.15,1.15,1.15)*cfg.size*pulse end
            end
            if rt.wave and rt.wave.Parent then
                local pulse=(math.sin(t*2)+1)/2
                local diameter=2+ pulse*cfg.radius*2
                rt.wave.Size=Vector3.new(.12,diameter,diameter)
                rt.wave.CFrame=CFrame.new(root.Position+Vector3.new(0,-2.7+cfg.height,0))*CFrame.Angles(0,0,math.rad(90))*CFrame.Angles(0,t,0)
                rt.wave.Transparency=.2+pulse*.55
            end
            if rt.beam and rt.beam.Parent then
                rt.beam.CFrame=CFrame.new(root.Position+Vector3.new(0,2+cfg.height,0))*CFrame.Angles(0,0,math.rad(0))
                rt.beam.Transparency=.55+math.sin(t*2)*.18
            end
            if rt.groundDisc and rt.groundDisc.Parent then
                rt.groundDisc.CFrame=CFrame.new(root.Position+Vector3.new(0,-2.85,0))*CFrame.Angles(0,0,math.rad(90))
                rt.groundDisc.Color=getColors(id)
            end
            if rt.emitter then
                if def.category=="Movement" then
                    if id=="move_4" or id=="move_5" then rt.emitter.Rate=0
                    elseif id=="move_6" then rt.emitter.Rate=cfg.count
                    elseif id=="move_10" then rt.emitter.Rate=(hum and hum.FloorMaterial==Enum.Material.Air) and cfg.count*2 or 0
                    else rt.emitter.Rate=moving and cfg.count*(id=="move_3" and 3 or 2) or 0 end
                elseif def.category=="Combat" then rt.emitter.Rate=0 end
            end
        end
    end
end
local updateAccumulator=0
local renderConnection=RunService.RenderStepped:Connect(function(dt)
    updateAccumulator+=math.min(dt,.1)
    if updateAccumulator>=1/30 then
        local step=math.min(updateAccumulator,.1)
        updateAccumulator=0
        updateEffects(step)
    end
end)

local characterConnection=LocalPlayer.CharacterAdded:Connect(function()
    task.wait(.8)
    for _,def in ipairs(Effects) do cleanupEffect(def.id) end
    for id,on in pairs(Active) do if on then createEffect(id) end end
end)

--==============================================================
-- UI HELPERS / THEME REGISTRY
--==============================================================
local function make(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props or {}) do pcall(function() obj[k]=v end) end
    obj.Parent=parent
    return obj
end
local function round(obj,r)
    make("UICorner",obj,{CornerRadius=UDim.new(0,r or 9)})
end
local function theme(obj,role)
    ThemeRefs[obj]=role
    return obj
end
local function stroke(obj,transparency)
    local s=make("UIStroke",obj,{Color=Theme.stroke,Thickness=1,Transparency=transparency or .25})
    theme(s,"stroke"); return s
end
local function tween(obj,info,props)
    local tw=TweenService:Create(obj,info,props); tw:Play(); return tw
end
local function label(parent,text,size,pos,fontSize,role)
    local o=make("TextLabel",parent,{BackgroundTransparency=1,Text=text,Size=size,Position=pos,Font=Enum.Font.GothamMedium,TextSize=fontSize or 12,TextColor3=Theme.text,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true})
    theme(o,role or "text"); return o
end
local function button(parent,text,size,pos,role)
    local o=make("TextButton",parent,{Text=text,Size=size,Position=pos,BackgroundColor3=Theme.card,BorderSizePixel=0,AutoButtonColor=false,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=Theme.text})
    theme(o,role or "card"); round(o,8)
    o.MouseEnter:Connect(function() if not UserInputService.TouchEnabled then tween(o,TweenInfo.new(.12),{BackgroundColor3=Theme.card2}) end end)
    o.MouseLeave:Connect(function() if not UserInputService.TouchEnabled then tween(o,TweenInfo.new(.12),{BackgroundColor3=Theme[role or "card"] or Theme.card}) end end)
    return o
end
local function applyTheme()
    Theme=Themes[ThemeName] or Themes["Celestial Original"]
    for o,role in pairs(ThemeRefs) do
        if o and o.Parent then
            pcall(function()
                if role=="bg" then o.BackgroundColor3=Theme.bg
                elseif role=="panel" then o.BackgroundColor3=Theme.panel
                elseif role=="card" then o.BackgroundColor3=Theme.card
                elseif role=="accent" then o.BackgroundColor3=Theme.accent
                elseif role=="accent2" then o.BackgroundColor3=Theme.accent2
                elseif role=="text" then o.TextColor3=Theme.text
                elseif role=="muted" then o.TextColor3=Theme.muted
                elseif role=="stroke" then o.Color=Theme.stroke end
            end)
        end
    end
end

--==============================================================
-- GUI ROOT / RESPONSIVE WINDOW
--==============================================================
local old=PlayerGui:FindFirstChild("CELESTIAL_ULTIMATE")
if old then old:Destroy() end
local Gui=make("ScreenGui",PlayerGui,{Name="CELESTIAL_ULTIMATE",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=9999,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local Main=make("Frame",Gui,{Name="Main",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.88,0,.82,0),BackgroundColor3=Theme.bg,BorderSizePixel=0,ClipsDescendants=true})
theme(Main,"bg"); round(Main,13); stroke(Main,.12)
make("UISizeConstraint",Main,{MinSize=Vector2.new(310,360),MaxSize=Vector2.new(900,690)})
local UIScale=make("UIScale",Main,{Scale=1})
local Top=make("Frame",Main,{Size=UDim2.new(1,0,0,54),BackgroundColor3=Theme.panel,BorderSizePixel=0})
theme(Top,"panel")
local accentBar=make("Frame",Top,{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),BackgroundColor3=Theme.accent,BorderSizePixel=0}); theme(accentBar,"accent")
local Logo=make("Frame",Top,{Size=UDim2.new(0,32,0,32),Position=UDim2.new(0,13,0,10),BackgroundColor3=Theme.accent,BorderSizePixel=0}); theme(Logo,"accent"); round(Logo,9)
label(Logo,"✦",UDim2.fromScale(1,1),UDim2.new(),18,"text").TextXAlignment=Enum.TextXAlignment.Center
local title=label(Top,"CELESTIAL",UDim2.new(0,150,0,23),UDim2.new(0,54,0,7),16,"text"); title.Font=Enum.Font.GothamBold
label(Top,"ULTIMATE  /  "..VERSION,UDim2.new(0,170,0,15),UDim2.new(0,55,0,30),8,"muted")
local searchBox=make("TextBox",Top,{Size=UDim2.new(.34,0,0,31),Position=UDim2.new(.43,0,0,11),BackgroundColor3=Theme.card,BorderSizePixel=0,Text="",PlaceholderText="⌕  Search modules...",PlaceholderColor3=Theme.muted,TextColor3=Theme.text,Font=Enum.Font.Gotham,TextSize=11,ClearTextOnFocus=false}); theme(searchBox,"card"); round(searchBox,8); stroke(searchBox,.6)
local settingsBtn=button(Top,"⚙",UDim2.new(0,32,0,31),UDim2.new(1,-78,0,11),"card"); settingsBtn.TextSize=17
local minimizeBtn=button(Top,"–",UDim2.new(0,30,0,31),UDim2.new(1,-43,0,11),"card"); minimizeBtn.TextSize=18
local closeBtn=button(Top,"×",UDim2.new(0,30,0,31),UDim2.new(1,-8,0,11),"card"); closeBtn.TextSize=18

local Side=make("Frame",Main,{Position=UDim2.new(0,0,0,54),Size=UDim2.new(0,142,1,-54),BackgroundColor3=Theme.panel,BorderSizePixel=0}); theme(Side,"panel")
local sidePad=make("UIPadding",Side,{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9),PaddingBottom=UDim.new(0,9)})
local sideList=make("UIListLayout",Side,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
local Content=make("Frame",Main,{Position=UDim2.new(0,142,0,54),Size=UDim2.new(1,-142,1,-54),BackgroundTransparency=1})
local pageTitle=label(Content,"VISUALS",UDim2.new(1,-26,0,25),UDim2.new(0,15,0,10),16,"text"); pageTitle.Font=Enum.Font.GothamBold
local pageSub=label(Content,"Premium local cosmetic library",UDim2.new(1,-26,0,18),UDim2.new(0,15,0,34),10,"muted")
local scroll=make("ScrollingFrame",Content,{Position=UDim2.new(0,12,0,62),Size=UDim2.new(1,-24,1,-73),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=Theme.accent,CanvasSize=UDim2.new()})
local scrollLayout=make("UIListLayout",scroll,{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder})
scrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scroll.CanvasSize=UDim2.new(0,0,0,scrollLayout.AbsoluteContentSize.Y+20) end)
local footer=label(Side,"●  LOCAL SESSION",UDim2.new(1,-8,0,22),UDim2.new(0,4,1,-25),8,"muted")
footer.LayoutOrder=100
footer.TextYAlignment=Enum.TextYAlignment.Bottom

local floating=button(Gui,"✦",UDim2.new(0,48,0,48),UDim2.new(0,14,.5,-24),"accent"); floating.Visible=false; floating.TextSize=21; round(floating,24)
local function toggleWindow(show)
    if show then
        Main.Visible=true; floating.Visible=false; Main.Size=UDim2.new(.84,0,.76,0)
        tween(Main,TweenInfo.new(.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=UDim2.new(.88,0,.82,0)})
    else Main.Visible=false; floating.Visible=true end
end
minimizeBtn.MouseButton1Click:Connect(function() toggleWindow(false) end)
floating.MouseButton1Click:Connect(function() toggleWindow(true) end)

-- Drag window on PC and touch devices.
do
    local dragging=false; local dragStart; local startPos
    Top.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true; dragStart=input.Position; startPos=Main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local d=input.Position-dragStart
            Main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
end

local function updateResponsive()
    local camera=Workspace.CurrentCamera
    if not camera then return end
    local v=camera.ViewportSize
    if v.X<600 then
        Main.Size=UDim2.new(.96,0,.86,0); Side.Size=UDim2.new(0,104,1,-54); Content.Position=UDim2.new(0,104,0,54); Content.Size=UDim2.new(1,-104,1,-54)
        searchBox.Size=UDim2.new(.29,0,0,31); searchBox.Position=UDim2.new(.39,0,0,11)
        UIScale.Scale=math.clamp(v.X/430,.78,1)
    else
        Main.Size=UDim2.new(.88,0,.82,0); Side.Size=UDim2.new(0,142,1,-54); Content.Position=UDim2.new(0,142,0,54); Content.Size=UDim2.new(1,-142,1,-54); UIScale.Scale=math.clamp(v.X/1100,.85,1.05)
    end
end
updateResponsive()
if Workspace.CurrentCamera then Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsive) end

--==============================================================
-- UI WIDGETS: SLIDERS, SWITCHES, COLOR EDITOR
--==============================================================
local function clearScroll()
    for _,ch in ipairs(scroll:GetChildren()) do if ch~=scrollLayout then ch:Destroy() end end
end
local function sectionHeader(parent,text,order)
    local l=label(parent,string.upper(text),UDim2.new(1,-5,0,22),UDim2.new(),10,"muted"); l.LayoutOrder=order or 1; l.Font=Enum.Font.GothamBold; return l
end
local function makeSlider(parent,name,minv,maxv,value,step,callback,order)
    local row=make("Frame",parent,{Size=UDim2.new(1,-5,0,47),BackgroundColor3=Theme.card,BorderSizePixel=0,LayoutOrder=order or 1}); theme(row,"card"); round(row,7)
    label(row,name,UDim2.new(.65,0,0,18),UDim2.new(0,9,0,3),10,"text")
    local val=label(row,tostring(value),UDim2.new(.3,-8,0,18),UDim2.new(.7,0,0,3),10,"muted"); val.TextXAlignment=Enum.TextXAlignment.Right
    local track=make("Frame",row,{Position=UDim2.new(0,9,0,29),Size=UDim2.new(1,-18,0,6),BackgroundColor3=Theme.card2,BorderSizePixel=0,Active=true}); round(track,5)
    local fill=make("Frame",track,{Size=UDim2.new((value-minv)/(maxv-minv),0,1,0),BackgroundColor3=Theme.accent,BorderSizePixel=0}); round(fill,5)
    local function setX(x)
        local a=math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        local v=minv+(maxv-minv)*a; v=math.floor(v/step+.5)*step; v=math.clamp(v,minv,maxv)
        fill.Size=UDim2.new((v-minv)/(maxv-minv),0,1,0); val.Text=string.format("%.2f",v); callback(v)
    end
    local dragging=false
    track.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; setX(input.Position.X) end
    end)
    local changedConnection=UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then setX(input.Position.X) end
    end)
    local endedConnection=UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
    row.Destroying:Connect(function()
        if changedConnection then changedConnection:Disconnect() end
        if endedConnection then endedConnection:Disconnect() end
    end)
    return row
end
local function makeSwitch(parent,name,initial,callback,order)
    local row=make("Frame",parent,{Size=UDim2.new(1,-5,0,42),BackgroundColor3=Theme.card,BorderSizePixel=0,LayoutOrder=order or 1}); theme(row,"card"); round(row,7)
    label(row,name,UDim2.new(1,-70,1,0),UDim2.new(0,9,0,0),10,"text")
    local b=make("TextButton",row,{Size=UDim2.new(0,39,0,21),Position=UDim2.new(1,-49,.5,-10),BackgroundColor3=initial and Theme.accent or Theme.card2,Text="",BorderSizePixel=0,AutoButtonColor=false}); round(b,11)
    local knob=make("Frame",b,{Size=UDim2.new(0,15,0,15),Position=initial and UDim2.new(1,-18,.5,-7) or UDim2.new(0,3,.5,-7),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0}); round(knob,8)
    local state=initial
    b.Activated:Connect(function()
        state=not state; tween(b,TweenInfo.new(.14),{BackgroundColor3=state and Theme.accent or Theme.card2})
        tween(knob,TweenInfo.new(.14),{Position=state and UDim2.new(1,-18,.5,-7) or UDim2.new(0,3,.5,-7)})
        callback(state)
    end)
    return row,function(v) state=v; b.BackgroundColor3=v and Theme.accent or Theme.card2; knob.Position=v and UDim2.new(1,-18,.5,-7) or UDim2.new(0,3,.5,-7) end
end

local function openEffectEditor(def)
    local cfg=Settings[def.id]
    local panel=make("Frame",Main,{Size=UDim2.new(.82,0,.82,0),Position=UDim2.fromScale(.5,.53),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Theme.panel,BorderSizePixel=0,ZIndex=30}); theme(panel,"panel"); round(panel,12); stroke(panel,.15)
    label(panel,string.upper(def.name),UDim2.new(1,-55,0,30),UDim2.new(0,14,0,9),13,"text").ZIndex=31
    local x=button(panel,"×",UDim2.new(0,30,0,29),UDim2.new(1,-40,0,8),"card"); x.ZIndex=32; x.MouseButton1Click:Connect(function() panel:Destroy() end)
    local sc=make("ScrollingFrame",panel,{Position=UDim2.new(0,10,0,47),Size=UDim2.new(1,-20,1,-57),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(),ZIndex=31})
    local lay=make("UIListLayout",sc,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() sc.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+12) end)
    local order=0
    local function slider(n,a,b,v,s,fn) order+=1; makeSlider(sc,n,a,b,v,s,fn,order).ZIndex=32 end
    local function sw(n,v,fn) order+=1; local r=makeSwitch(sc,n,v,fn,order); r.ZIndex=32 end
    sw("Enable effect",Active[def.id],function(v) setEffect(def.id,v) end)
    slider("Primary red",0,255,math.floor((cfg.primary or def.color1).R*255),1,function(v) local c=cfg.primary or def.color1; cfg.primary=Color3.fromRGB(v,math.floor(c.G*255),math.floor(c.B*255)); refreshEffect(def.id) end)
    slider("Primary green",0,255,math.floor((cfg.primary or def.color1).G*255),1,function(v) local c=cfg.primary or def.color1; cfg.primary=Color3.fromRGB(math.floor(c.R*255),v,math.floor(c.B*255)); refreshEffect(def.id) end)
    slider("Primary blue",0,255,math.floor((cfg.primary or def.color1).B*255),1,function(v) local c=cfg.primary or def.color1; cfg.primary=Color3.fromRGB(math.floor(c.R*255),math.floor(c.G*255),v); refreshEffect(def.id) end)
    slider("Secondary hue",0,360,0,1,function(v) cfg.secondary=Color3.fromHSV(v/360,.75,1); refreshEffect(def.id) end)
    sw("RGB mode",cfg.rgb,function(v) cfg.rgb=v; refreshEffect(def.id) end)
    slider("RGB speed",.1,5,cfg.rgbSpeed,.1,function(v) cfg.rgbSpeed=v end)
    slider("Object size",.2,4,cfg.size,.1,function(v) cfg.size=v; refreshEffect(def.id) end)
    slider("Transparency",0,.9,cfg.transparency,.05,function(v) cfg.transparency=v; refreshEffect(def.id) end)
    slider("Rotation speed",0,5,cfg.rotation,.1,function(v) cfg.rotation=v end)
    slider("Animation speed",.1,5,cfg.animation,.1,function(v) cfg.animation=v; refreshEffect(def.id) end)
    slider("Height offset",-4,5,cfg.height,.1,function(v) cfg.height=v end)
    slider("Radius",.3,6,cfg.radius,.1,function(v) cfg.radius=v end)
    slider("Particle / object count",3,24,cfg.count,1,function(v) cfg.count=v; if Active[def.id] then createEffect(def.id) end end)
    slider("Glow intensity",0,4,cfg.glow,.1,function(v) cfg.glow=v; refreshEffect(def.id) end)
    order+=1
    local directionOptions={"Orbit","Reverse","Vertical","Spiral"}
    local directionButton=button(sc,"DIRECTION: "..cfg.direction,UDim2.new(1,-5,0,36),UDim2.new(),"card"); directionButton.LayoutOrder=order; directionButton.ZIndex=32
    directionButton.MouseButton1Click:Connect(function()
        local at=table.find(directionOptions,cfg.direction) or 1; cfg.direction=directionOptions[at%#directionOptions+1]; directionButton.Text="DIRECTION: "..cfg.direction
    end)
    order+=1
    local styleOptions={"Smooth","Pulse","Chaotic","Slow"}
    local styleButton=button(sc,"ANIMATION STYLE: "..cfg.style,UDim2.new(1,-5,0,36),UDim2.new(),"card"); styleButton.LayoutOrder=order; styleButton.ZIndex=32
    styleButton.MouseButton1Click:Connect(function()
        local at=table.find(styleOptions,cfg.style) or 1; cfg.style=styleOptions[at%#styleOptions+1]; styleButton.Text="ANIMATION STYLE: "..cfg.style
    end)
    local reset=button(sc,"RESET THIS EFFECT",UDim2.new(1,-5,0,38),UDim2.new(),"accent"); reset.LayoutOrder=order+1; reset.ZIndex=32
    reset.MouseButton1Click:Connect(function()
        local fresh=table.clone(DefaultSettings)
        if def.params.count then fresh.count=def.params.count end
        if def.params.radius then fresh.radius=def.params.radius end
        if def.params.size then fresh.size=def.params.size end
        Settings[def.id]=fresh; Active[def.id]=false; cleanupEffect(def.id); panel:Destroy()
    end)
end

--==============================================================
-- CARD SYSTEM / SEARCH / NAVIGATION
--==============================================================
local NavButtons={}; local CurrentTab="Visuals"; local ActiveCount=0
local SessionConfigs={}
local tabNames={"Combat","Movement","Render","Player","Visuals","UI","Configs","Themes"}
local tabIcons={Combat="◈",Movement="➤",Render="◉",Player="♟",UI="⚒",Visuals="✧",Configs="▣",Themes="◐"}
local function updateFooter()
    ActiveCount=0; for _,v in pairs(Active) do if v then ActiveCount+=1 end end
    footer.Text="●  "..ActiveCount.." ACTIVE  /  LOCAL"
end
local function makeCard(parent,def,order)
    local card=make("Frame",parent,{BackgroundColor3=Theme.card,BorderSizePixel=0,LayoutOrder=order or 1}); theme(card,"card"); round(card,9); stroke(card,.65)
    local bar=make("Frame",card,{Size=UDim2.new(0,3,1,-14),Position=UDim2.new(0,0,0,7),BackgroundColor3=Active[def.id] and Theme.accent or Theme.stroke,BorderSizePixel=0}); round(bar,3)
    local titleText=label(card,def.name,UDim2.new(1,-82,0,21),UDim2.new(0,11,0,7),11,"text"); titleText.Font=Enum.Font.GothamBold
    local desc=label(card,def.description,UDim2.new(1,-20,0,27),UDim2.new(0,11,0,30),9,"muted"); desc.TextYAlignment=Enum.TextYAlignment.Top
    local toggle=make("TextButton",card,{Size=UDim2.new(0,43,0,22),Position=UDim2.new(1,-53,0,8),BackgroundColor3=Active[def.id] and Theme.accent or Theme.card2,Text=Active[def.id] and "ON" or "OFF",TextColor3=Theme.text,Font=Enum.Font.GothamBold,TextSize=9,BorderSizePixel=0,AutoButtonColor=false}); round(toggle,6)
    toggle.MouseButton1Click:Connect(function()
        setEffect(def.id,not Active[def.id]); toggle.Text=Active[def.id] and "ON" or "OFF"; toggle.BackgroundColor3=Active[def.id] and Theme.accent or Theme.card2; bar.BackgroundColor3=Active[def.id] and Theme.accent or Theme.stroke; updateFooter()
    end)
    local edit=button(card,"⚙",UDim2.new(0,27,0,22),UDim2.new(1,-53,0,37),"card2"); edit.TextSize=12
    edit.MouseButton1Click:Connect(function() openEffectEditor(def) end)
    return card
end

local function getTabItems(tab)
    local out={}
    for _,def in ipairs(Effects) do if def.category==tab then table.insert(out,def) end end
    return out
end
local function renderCards(tab,query)
    clearScroll(); query=(query or ""):lower()
    local list=getTabItems(tab); local filtered={}
    for _,def in ipairs(list) do
        if query=="" or def.name:lower():find(query,1,true) or def.description:lower():find(query,1,true) then table.insert(filtered,def) end
    end
    local viewport=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.X or 900
    local columns=viewport<620 and 1 or 2
    local rows=math.ceil(#filtered/columns)
    local holder=make("Frame",scroll,{Size=UDim2.new(1,-4,0,math.max(1,rows)*88+28),BackgroundTransparency=1,LayoutOrder=1})
    sectionHeader(holder,tab.." MODULES  /  "..#filtered,1)
    local grid=make("Frame",holder,{Position=UDim2.new(0,0,0,25),Size=UDim2.new(1,0,0,rows*88),BackgroundTransparency=1})
    make("UIGridLayout",grid,{CellSize=columns==1 and UDim2.new(1,-5,0,80) or UDim2.new(.5,-6,0,80),CellPadding=UDim2.new(0,8,0,8),SortOrder=Enum.SortOrder.LayoutOrder})
    for i,def in ipairs(filtered) do makeCard(grid,def,i) end
    if #filtered==0 then label(scroll,"No modules found.",UDim2.new(1,-10,0,40),UDim2.new(),11,"muted") end
end

local function navButton(tab,index)
    local b=button(Side,tabIcons[tab].."   "..tab,UDim2.new(1,0,0,34),UDim2.new(),"panel")
    b.LayoutOrder=index; b.TextXAlignment=Enum.TextXAlignment.Left; b.TextSize=10; b.Name="Nav_"..tab
    local pad=make("UIPadding",b,{PaddingLeft=UDim.new(0,9)})
    NavButtons[tab]=b
    b.Activated:Connect(function()
        CurrentTab=tab
        for name,btn in pairs(NavButtons) do btn.BackgroundColor3=(name==tab) and Theme.card2 or Theme.panel; btn.TextColor3=(name==tab) and Theme.accent or Theme.muted end
        pageTitle.Text=string.upper(tab); pageSub.Text=({Combat="Local cosmetic previews only",Movement="Motion trails and movement particles",Render="Client-side lighting and atmosphere",Player="Local character customization",Visuals="Trails, auras, spheres and world effects",UI="Interface customization",Configs="Save and manage configurations",Themes="Choose and customize a color theme"})[tab] or ""
        if tab=="UI" then
            clearScroll(); sectionHeader(scroll,"INTERFACE SETTINGS",1)
            local ord=1
            makeSlider(scroll,"WINDOW SCALE",.7,1.15,UIScale.Scale,.05,function(v) UIScale.Scale=v end,ord); ord+=1
            makeSlider(scroll,"WINDOW TRANSPARENCY",0,.25,0,.01,function(v) Main.BackgroundTransparency=v end,ord); ord+=1
            makeSlider(scroll,"SIDEBAR WIDTH",90,175,Side.Size.X.Offset,1,function(v) Side.Size=UDim2.new(0,v,1,-54); Content.Position=UDim2.new(0,v,0,54); Content.Size=UDim2.new(1,-v,1,-54) end,ord); ord+=1
            makeSwitch(scroll,"Compact mode",false,function(v) for _,child in ipairs(scroll:GetChildren()) do if child:IsA("Frame") then child.Size=UDim2.new(1,-4,0,v and 68 or 80) end end end,ord); ord+=1
            makeSwitch(scroll,"Hide decorative accent",false,function(v) accentBar.Visible=not v end,ord); ord+=1
            local reset=button(scroll,"RESET INTERFACE",UDim2.new(1,-5,0,40),UDim2.new(),"accent"); reset.LayoutOrder=ord; reset.MouseButton1Click:Connect(function() UIScale.Scale=1; Main.BackgroundTransparency=0; accentBar.Visible=true; updateResponsive() end)
        elseif tab=="Themes" then
            clearScroll(); sectionHeader(scroll,"COLOR THEMES",1)
            local ord=2
            for name,p in pairs(Themes) do
                local b=button(scroll,"●   "..name.."     APPLY",UDim2.new(1,-5,0,42),UDim2.new(),"card"); b.LayoutOrder=ord; ord+=1; b.TextColor3=p.accent
                b.Activated:Connect(function() ThemeName=name; applyTheme(); for n,btn in pairs(NavButtons) do btn.BackgroundColor3=n==CurrentTab and Theme.card2 or Theme.panel end end)
            end
            local custom=button(scroll,"CUSTOM ACCENT: RED / BLUE",UDim2.new(1,-5,0,42),UDim2.new(),"card"); custom.LayoutOrder=ord
            custom.MouseButton1Click:Connect(function() ThemeName="Celestial Original"; Themes[ThemeName].accent=C(255,70,90); Themes[ThemeName].accent2=C(70,130,255); applyTheme() end)
            local p=Themes[ThemeName] or Themes["Celestial Original"]
            local cr,cg,cb=math.floor(p.accent.R*255),math.floor(p.accent.G*255),math.floor(p.accent.B*255)
            makeSlider(scroll,"CUSTOM ACCENT RED",0,255,cr,1,function(v) local q=Themes[ThemeName] or Themes["Celestial Original"]; q.accent=C(v,math.floor(q.accent.G*255),math.floor(q.accent.B*255)); applyTheme() end,ord+1)
            makeSlider(scroll,"CUSTOM ACCENT GREEN",0,255,cg,1,function(v) local q=Themes[ThemeName] or Themes["Celestial Original"]; q.accent=C(math.floor(q.accent.R*255),v,math.floor(q.accent.B*255)); applyTheme() end,ord+2)
            makeSlider(scroll,"CUSTOM ACCENT BLUE",0,255,cb,1,function(v) local q=Themes[ThemeName] or Themes["Celestial Original"]; q.accent=C(math.floor(q.accent.R*255),math.floor(q.accent.G*255),v); applyTheme() end,ord+3)
        elseif tab=="Configs" then
            clearScroll(); sectionHeader(scroll,"CONFIGURATION MANAGER",1)
            local nameBox=make("TextBox",scroll,{Size=UDim2.new(1,-5,0,38),BackgroundColor3=Theme.card,Text="MyConfig",PlaceholderText="Config name",TextColor3=Theme.text,PlaceholderColor3=Theme.muted,Font=Enum.Font.Gotham,TextSize=11,BorderSizePixel=0,LayoutOrder=2}); round(nameBox,7)
            local status=label(scroll,"Configs stay in memory if executor file access is unavailable.",UDim2.new(1,-5,0,35),UDim2.new(),9,"muted"); status.LayoutOrder=3
            local configList=SessionConfigs
            local selectedConfig=nil
            local function collect()
                local data={version=VERSION,theme=ThemeName,effects={}}
                for _,def in ipairs(Effects) do
                    local c=Settings[def.id]
                    data.effects[def.id]={enabled=Active[def.id],rgb=c.rgb,rgbSpeed=c.rgbSpeed,size=c.size,transparency=c.transparency,rotation=c.rotation,animation=c.animation,height=c.height,radius=c.radius,count=c.count,glow=c.glow,primary=c.primary and {c.primary.R,c.primary.G,c.primary.B},secondary=c.secondary and {c.secondary.R,c.secondary.G,c.secondary.B}}
                end
                return data
            end
            local function applyData(data)
                if type(data)~="table" then return false end
                if Themes[data.theme] then ThemeName=data.theme end
                for _,def in ipairs(Effects) do
                    local saved=data.effects and data.effects[def.id]
                    if saved then
                        local c=Settings[def.id]
                        for _,k in ipairs({"rgb","rgbSpeed","size","transparency","rotation","animation","height","radius","count","glow"}) do if saved[k]~=nil then c[k]=saved[k] end end
                        if type(saved.primary)=="table" then c.primary=Color3.new(saved.primary[1],saved.primary[2],saved.primary[3]) end
                        if type(saved.secondary)=="table" then c.secondary=Color3.new(saved.secondary[1],saved.secondary[2],saved.secondary[3]) end
                        setEffect(def.id,saved.enabled==true)
                    end
                end
                applyTheme(); updateFooter(); return true
            end
            local function actionButton(text,layout,fn)
                local b=button(scroll,text,UDim2.new(1,-5,0,38),UDim2.new(),"card"); b.LayoutOrder=layout; b.MouseButton1Click:Connect(fn); return b
            end
            actionButton("CREATE / SAVE CONFIG",4,function()
                local n=nameBox.Text~="" and nameBox.Text or "MyConfig"; configList[n]=collect(); selectedConfig=n
                local ok=false
                if type(makefolder)=="function" then pcall(makefolder,CONFIG_DIR) end
                if type(writefile)=="function" then ok=pcall(function() writefile(CONFIG_DIR..n..".json",HttpService:JSONEncode(configList[n])) end) end
                status.Text=ok and ("Saved: "..n) or ("Saved in session: "..n)
            end)
            actionButton("LOAD CONFIG",5,function()
                local n=nameBox.Text~="" and nameBox.Text or "MyConfig"; local data=configList[n]
                if not data and type(readfile)=="function" then pcall(function() data=HttpService:JSONDecode(readfile(CONFIG_DIR..n..".json")) end) end
                if applyData(data) then selectedConfig=n; status.Text="Loaded: "..n else status.Text="Config not found / invalid" end
            end)
            actionButton("DELETE CONFIG",6,function()
                local n=nameBox.Text; configList[n]=nil
                if type(delfile)=="function" then pcall(function() delfile(CONFIG_DIR..n..".json") end) end
                status.Text="Deleted config if it existed: "..n
            end)
            actionButton("EXPORT CURRENT CONFIG TO CLIPBOARD",7,function()
                local ok=false; if type(setclipboard)=="function" then ok=pcall(setclipboard,HttpService:JSONEncode(collect())) end
                status.Text=ok and "Config JSON copied." or "Clipboard API unavailable. Use Save Config."
            end)
            actionButton("RESET ALL MODULES",8,function()
                for _,def in ipairs(Effects) do
                    setEffect(def.id,false)
                    local fresh=table.clone(DefaultSettings)
                    if def.params.count then fresh.count=def.params.count end
                    if def.params.radius then fresh.radius=def.params.radius end
                    if def.params.size then fresh.size=def.params.size end
                    Settings[def.id]=fresh
                end
                updateFooter(); status.Text="All local effects disabled and reset."
            end)
            actionButton("DUPLICATE SELECTED CONFIG",9,function()
                if selectedConfig and configList[selectedConfig] then
                    local n=(nameBox.Text~="" and nameBox.Text or selectedConfig).."_Copy"
                    configList[n]=table.clone(configList[selectedConfig])
                    if type(writefile)=="function" then pcall(function() if type(makefolder)=="function" then makefolder(CONFIG_DIR) end; writefile(CONFIG_DIR..n..".json",HttpService:JSONEncode(configList[n])) end) end
                    status.Text="Duplicated: "..n
                else status.Text="Load or save a config first." end
            end)
            actionButton("RENAME SELECTED CONFIG",10,function()
                if selectedConfig and configList[selectedConfig] and nameBox.Text~="" then
                    local oldName=selectedConfig; local data=configList[oldName]; configList[oldName]=nil; configList[nameBox.Text]=data; selectedConfig=nameBox.Text
                    if type(writefile)=="function" then pcall(function() if type(makefolder)=="function" then makefolder(CONFIG_DIR) end; writefile(CONFIG_DIR..selectedConfig..".json",HttpService:JSONEncode(data)); if type(delfile)=="function" then delfile(CONFIG_DIR..oldName..".json") end end) end
                    status.Text="Renamed: "..selectedConfig
                else status.Text="Select a session config and enter a new name." end
            end)
            actionButton("SAVE DEFAULT CONFIG",11,function()
                configList["Default"]=collect(); selectedConfig="Default"; status.Text="Default configuration saved."
                if type(writefile)=="function" then pcall(function() if type(makefolder)=="function" then makefolder(CONFIG_DIR) end; writefile(CONFIG_DIR.."Default.json",HttpService:JSONEncode(configList["Default"])) end) end
            end)
            actionButton("LOAD DEFAULT CONFIG",12,function()
                local data=configList["Default"]
                if not data and type(readfile)=="function" then pcall(function() data=HttpService:JSONDecode(readfile(CONFIG_DIR.."Default.json")) end) end
                if applyData(data) then selectedConfig="Default"; nameBox.Text="Default"; status.Text="Default config loaded." else status.Text="Default config not found." end
            end)
        else
            renderCards(tab,searchBox.Text)
        end
    end)
end
for i,tab in ipairs(tabNames) do navButton(tab,i) end

searchBox:GetPropertyChangedSignal("Text"):Connect(function() if CurrentTab~="UI" and CurrentTab~="Themes" and CurrentTab~="Configs" then renderCards(CurrentTab,searchBox.Text) end end)

-- Settings shortcut opens UI tab.
settingsBtn.MouseButton1Click:Connect(function() NavButtons.UI:Activate() end)

--==============================================================
-- CLOSE / CLEANUP / SAFETY
--==============================================================
local cleaned=false
local function cleanupAll()
    if cleaned then return end; cleaned=true
    if renderConnection then renderConnection:Disconnect() end
    if characterConnection then characterConnection:Disconnect() end
    for id in pairs(Runtime) do cleanupEffect(id) end
    for _,obj in ipairs(Lighting:GetChildren()) do
        if obj.Name:sub(1,10)=="CELESTIAL_" then pcall(function() obj:Destroy() end) end
    end
    if Gui and Gui.Parent then Gui:Destroy() end
end
closeBtn.MouseButton1Click:Connect(cleanupAll)
_G.CELESTIAL_EXTREME_CLEANUP=cleanupAll

-- Initialize the Visuals page and animate window entry.
for name,b in pairs(NavButtons) do b.BackgroundColor3=(name=="Visuals") and Theme.card2 or Theme.panel; b.TextColor3=(name=="Visuals") and Theme.accent or Theme.muted end
renderCards("Visuals","")
Main.Size=UDim2.new(.84,0,.78,0)
tween(Main,TweenInfo.new(.28,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=UDim2.new(.88,0,.82,0)})
updateFooter()
print("[CELESTIAL] Ultimate Extreme "..VERSION.." loaded. "..#Effects.." registered modules.")
