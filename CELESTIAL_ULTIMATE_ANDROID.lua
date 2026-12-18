--[[
    CELESTIAL ULTIMATE - ANDROID EDITION
    Version: 3.0.0
    Platform: Roblox Luau / Android touch interface
    Scope: local cosmetic effects and interface only.
    No combat automation, targeting, remote manipulation, or anti-cheat bypass.

    Installation:
      Place this LocalScript in StarterPlayerScripts for your own Roblox experience.
      For executor environments, compatibility depends on the executor and Roblox updates.
      This source intentionally uses standard Roblox APIs only.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    return
end

if not UserInputService.TouchEnabled then
    warn("[CELESTIAL] Android touch input is required.")
    return
end

local VERSION = "3.0.0"
local GUI_NAME = "CelestialUltimateAndroid"
local ACCENT_RED = Color3.fromRGB(236, 62, 85)
local ACCENT_BLUE = Color3.fromRGB(67, 137, 255)
local BACKGROUND = Color3.fromRGB(12, 13, 18)
local PANEL = Color3.fromRGB(20, 22, 30)
local CARD = Color3.fromRGB(27, 30, 40)
local TEXT = Color3.fromRGB(240, 242, 248)
local MUTED = Color3.fromRGB(139, 145, 160)
local BORDER = Color3.fromRGB(48, 52, 66)

local function safeDestroy(instance)
    if instance and instance.Parent then
        instance:Destroy()
    end
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or BORDER,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, parent)
end

local function tween(object, duration, properties, style)
    if not object or not object.Parent then
        return nil
    end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local function gradient(parent, first, second, rotation)
    return make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(1, second)
        }),
        Rotation = rotation or 0
    }, parent)
end

local function isAlive()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function makeLabel(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or TEXT,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 22)
    }, parent)
end

local function makeButton(parent, text, height)
    local button = make("TextButton", {
        AutoButtonColor = false,
        Text = text,
        TextColor3 = TEXT,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        BackgroundColor3 = CARD,
        Size = UDim2.new(1, 0, 0, height or 42)
    }, parent)
    corner(button, 9)
    stroke(button, BORDER, 0.2, 1)
    button.Activated:Connect(function()
        tween(button, 0.08, {BackgroundColor3 = Color3.fromRGB(43, 47, 61)})
        task.delay(0.09, function()
            if button.Parent then
                tween(button, 0.16, {BackgroundColor3 = CARD})
            end
        end)
    end)
    return button
end

local function makeToggle(parent, initial)
    local toggle = make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = initial and ACCENT_BLUE or Color3.fromRGB(55, 59, 72),
        Size = UDim2.fromOffset(46, 26)
    }, parent)
    corner(toggle, 13)
    local knob = make("Frame", {
        BackgroundColor3 = Color3.fromRGB(250, 250, 252),
        Size = UDim2.fromOffset(20, 20),
        Position = initial and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3)
    }, toggle)
    corner(knob, 10)
    return toggle, knob
end

local oldGui
pcall(function()
    oldGui = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild(GUI_NAME)
end)
safeDestroy(oldGui)

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local ScreenGui = make("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999
}, playerGui)

local state = {
    currentTab = "Visuals",
    search = "",
    minimized = false,
    active = {},
    settings = {},
    theme = "Celestial Original",
    effects = {},
    connections = {},
    savedConfigs = {},
    characterConnections = {},
    destroyed = false
}

local THEMES = {
    ["Celestial Original"] = {ACCENT_RED, ACCENT_BLUE, BACKGROUND, PANEL, CARD},
    ["Midnight"] = {Color3.fromRGB(110, 116, 255), Color3.fromRGB(52, 75, 160), BACKGROUND, PANEL, CARD},
    ["Crimson"] = {Color3.fromRGB(255, 65, 78), Color3.fromRGB(150, 28, 48), BACKGROUND, PANEL, CARD},
    ["Ocean"] = {Color3.fromRGB(40, 190, 220), Color3.fromRGB(40, 95, 210), BACKGROUND, PANEL, CARD},
    ["Purple Haze"] = {Color3.fromRGB(190, 90, 255), Color3.fromRGB(92, 65, 220), BACKGROUND, PANEL, CARD},
    ["Emerald"] = {Color3.fromRGB(55, 220, 155), Color3.fromRGB(35, 130, 100), BACKGROUND, PANEL, CARD},
    ["Arctic"] = {Color3.fromRGB(180, 230, 255), Color3.fromRGB(70, 145, 220), BACKGROUND, PANEL, CARD},
    ["Golden"] = {Color3.fromRGB(255, 195, 65), Color3.fromRGB(190, 115, 35), BACKGROUND, PANEL, CARD},
    ["Void"] = {Color3.fromRGB(170, 80, 210), Color3.fromRGB(45, 35, 85), BACKGROUND, PANEL, CARD}
}

local function currentTheme()
    return THEMES[state.theme] or THEMES["Celestial Original"]
end

local function primaryColor()
    return currentTheme()[1]
end

local function secondaryColor()
    return currentTheme()[2]
end

local function makeWorldFolder()
    local character = LocalPlayer.Character
    if not character then
        return nil
    end
    local folder = character:FindFirstChild("CelestialLocalEffects")
    if not folder then
        folder = make("Folder", {Name = "CelestialLocalEffects"}, character)
    end
    return folder
end

local function trackEffect(name, instance)
    state.effects[name] = state.effects[name] or {}
    table.insert(state.effects[name], instance)
    return instance
end

local function clearEffect(name)
    local list = state.effects[name]
    if list then
        for _, instance in ipairs(list) do
            safeDestroy(instance)
        end
    end
    state.effects[name] = {}
end

local function clearAllEffects()
    for name in pairs(state.effects) do
        clearEffect(name)
    end
end

local function attachPart(name, size, color, transparency, shape)
    local folder = makeWorldFolder()
    if not folder then
        return nil
    end
    local part = make("Part", {
        Name = name,
        Size = size,
        Color = color,
        Transparency = transparency or 0.2,
        Material = Enum.Material.Neon,
        Shape = shape or Enum.PartType.Block,
        Anchored = false,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        Massless = true,
        CastShadow = false
    }, folder)
    return part
end

local function weldToRoot(part, offset)
    local _, _, root = isAlive()
    if not part or not root then
        return
    end
    part.CFrame = root.CFrame * (offset or CFrame.new())
    local weld = make("WeldConstraint", {Part0 = root, Part1 = part}, part)
    return weld
end

local function addParticleEmitter(parent, colorA, colorB, rate, lifetime, speed)
    local emitter = make("ParticleEmitter", {
        Color = ColorSequence.new(colorA, colorB),
        LightEmission = 0.8,
        LightInfluence = 0,
        Rate = rate or 12,
        Lifetime = NumberRange.new(lifetime or 0.8, (lifetime or 0.8) * 1.5),
        Speed = NumberRange.new(speed or 1, (speed or 1) * 2),
        Rotation = NumberRange.new(0, 360),
        RotSpeed = NumberRange.new(-90, 90),
        SpreadAngle = Vector2.new(180, 180),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(0.5, 0.22),
            NumberSequenceKeypoint.new(1, 0)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1)
        }),
        Texture = "rbxasset://textures/particles/sparkles_main.dds"
    }, parent)
    return emitter
end

local function makeAttachment(parent, name, position)
    return make("Attachment", {
        Name = name,
        Position = position or Vector3.zero
    }, parent)
end

local function makeTrail(name, colorA, colorB, width, lifetime)
    local _, _, root = isAlive()
    if not root then
        return
    end
    local folder = makeWorldFolder()
    local a0 = makeAttachment(root, name .. "_A0", Vector3.new(-0.65, -0.8, 0))
    local a1 = makeAttachment(root, name .. "_A1", Vector3.new(0.65, -0.8, 0))
    trackEffect(name, a0)
    trackEffect(name, a1)
    local trail = make("Trail", {
        Attachment0 = a0,
        Attachment1 = a1,
        Color = ColorSequence.new(colorA, colorB),
        Lifetime = lifetime or 0.45,
        MinLength = 0.05,
        FaceCamera = true,
        LightEmission = 0.85,
        WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, width or 0.65),
            NumberSequenceKeypoint.new(1, 0)
        })
    }, folder)
    trackEffect(name, trail)
end

local function makeAura(name, colorA, colorB, particleRate)
    local _, _, root = isAlive()
    if not root then
        return
    end
    local attachment = makeAttachment(root, name .. "_AuraAttachment", Vector3.new(0, 0, 0))
    trackEffect(name, attachment)
    local emitter = addParticleEmitter(attachment, colorA, colorB, particleRate or 14, 1.1, 1.5)
    trackEffect(name, emitter)
    local light = make("PointLight", {
        Color = colorA,
        Brightness = 0.7,
        Range = 9,
        Shadows = false
    }, root)
    trackEffect(name, light)
end

local function makeOrbit(name, colorA, colorB, count, radius, size, height)
    local _, _, root = isAlive()
    if not root then
        return
    end
    local folder = makeWorldFolder()
    local objects = {}
    for index = 1, count do
        local orb = make("Part", {
            Name = name .. "_Orb_" .. index,
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(size, size, size),
            Material = Enum.Material.Neon,
            Color = index % 2 == 0 and colorA or colorB,
            Transparency = 0.08,
            Anchored = true,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false
        }, folder)
        table.insert(objects, orb)
        trackEffect(name, orb)
    end
    local started = os.clock()
    local connection
    connection = RunService.RenderStepped:Connect(function()
        if state.destroyed or not root.Parent then
            if connection then connection:Disconnect() end
            return
        end
        local elapsed = os.clock() - started
        for index, orb in ipairs(objects) do
            if orb.Parent then
                local angle = elapsed * 1.1 + (math.pi * 2 * index / #objects)
                local bob = math.sin(elapsed * 1.8 + index) * 0.18
                local x = math.cos(angle) * radius
                local z = math.sin(angle) * radius
                orb.CFrame = root.CFrame * CFrame.new(x, height + bob, z)
            end
        end
    end)
    trackEffect(name, connection)
end

local function makeRing(name, color, radius, height, thickness)
    local _, _, root = isAlive()
    if not root then
        return
    end
    local ring = attachPart(name, Vector3.new(thickness or 0.12, radius * 2, radius * 2),
        color, 0.2, Enum.PartType.Cylinder)
    if not ring then
        return
    end
    ring.CFrame = root.CFrame * CFrame.new(0, height, 0) * CFrame.Angles(0, 0, math.rad(90))
    weldToRoot(ring, CFrame.new(0, height, 0) * CFrame.Angles(0, 0, math.rad(90)))
    trackEffect(name, ring)
end

local function makeSphere(name, colorA, colorB, size, offset, count)
    local _, _, root = isAlive()
    if not root then
        return
    end
    local folder = makeWorldFolder()
    local sphere = make("Part", {
        Name = name,
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(size, size, size),
        Material = Enum.Material.ForceField,
        Color = colorA,
        Transparency = 0.55,
        Anchored = false,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        Massless = true,
        CastShadow = false
    }, folder)
    weldToRoot(sphere, offset or CFrame.new(0, 2.8, 0))
    trackEffect(name, sphere)
    local attachment = makeAttachment(sphere, "SphereParticles")
    local emitter = addParticleEmitter(attachment, colorA, colorB, count or 8, 0.7, 0.8)
    trackEffect(name, attachment)
    trackEffect(name, emitter)
end

local function setActive(name, enabled)
    state.active[name] = enabled
    if not enabled then
        clearEffect(name)
    end
end

local function getActiveCount()
    local total = 0
    for _, enabled in pairs(state.active) do
        if enabled then
            total += 1
        end
    end
    return total
end

local MODULES = {
    {name = "Celestial Trail", category = "Trail", description = "A dual-tone luminous movement ribbon.", kind = "trail", value = 0.7, secondary = 0.48},
    {name = "Crimson Trail", category = "Trail", description = "A sharp crimson ribbon with a short fade.", kind = "trail", value = 0.62, secondary = 0.36},
    {name = "Nebula Trail", category = "Trail", description = "A soft cosmic ribbon with violet particles.", kind = "trail", value = 0.76, secondary = 0.58},
    {name = "Plasma Trail", category = "Trail", description = "A bright plasma stream behind the character.", kind = "trail", value = 0.82, secondary = 0.42},
    {name = "Electric Trail", category = "Trail", description = "An electric-blue trail with spark emission.", kind = "trail", value = 0.58, secondary = 0.3},
    {name = "Void Trail", category = "Trail", description = "A dark violet trail with a subtle glow.", kind = "trail", value = 0.72, secondary = 0.64},
    {name = "Galaxy Trail", category = "Trail", description = "A wide galaxy-colored ribbon.", kind = "trail", value = 0.9, secondary = 0.62},
    {name = "Crystal Trail", category = "Trail", description = "A cool crystalline movement trail.", kind = "trail", value = 0.56, secondary = 0.5},
    {name = "Solar Trail", category = "Trail", description = "A warm solar ribbon with golden highlights.", kind = "trail", value = 0.72, secondary = 0.4},
    {name = "Phantom Trail", category = "Trail", description = "A translucent phantom-style afterimage trail.", kind = "trail", value = 0.86, secondary = 0.72},
    {name = "Cosmic Aura", category = "Aura", description = "Orbiting cosmic dust and soft local light.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Crimson Aura", category = "Aura", description = "A crimson particle aura around the body.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Plasma Aura", category = "Aura", description = "Dense plasma motes with energetic motion.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Void Aura", category = "Aura", description = "A restrained dark-violet aura.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Electric Aura", category = "Aura", description = "Electric sparks surrounding the character.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Solar Aura", category = "Aura", description = "Warm golden particles and soft illumination.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Frost Aura", category = "Aura", description = "Cool icy particles with pale-blue light.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Galaxy Aura", category = "Aura", description = "Purple and blue cosmic dust.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Crystal Aura", category = "Aura", description = "Small crystalline glints around the player.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Phantom Aura", category = "Aura", description = "A subtle spectral aura.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Energy Sphere", category = "Sphere", description = "A translucent energy globe above the head.", kind = "sphere", value = 3.2, secondary = 0.0},
    {name = "Plasma Sphere", category = "Sphere", description = "A plasma globe with particle emission.", kind = "sphere", value = 3.0, secondary = 0.0},
    {name = "Cosmic Sphere", category = "Sphere", description = "A cosmic sphere with orbiting accents.", kind = "sphere", value = 3.4, secondary = 0.0},
    {name = "Void Sphere", category = "Sphere", description = "A dark force-field sphere above the player.", kind = "sphere", value = 3.1, secondary = 0.0},
    {name = "Electric Sphere", category = "Sphere", description = "An electric sphere with bright particles.", kind = "sphere", value = 3.0, secondary = 0.0},
    {name = "Solar Sphere", category = "Sphere", description = "A warm solar sphere above the player.", kind = "sphere", value = 3.2, secondary = 0.0},
    {name = "Crystal Sphere", category = "Sphere", description = "A cool crystal-like energy sphere.", kind = "sphere", value = 3.0, secondary = 0.0},
    {name = "Nebula Sphere", category = "Sphere", description = "A violet-blue nebula sphere.", kind = "sphere", value = 3.3, secondary = 0.0},
    {name = "Crimson Sphere", category = "Sphere", description = "A crimson energy sphere.", kind = "sphere", value = 3.0, secondary = 0.0},
    {name = "Celestial Sphere", category = "Sphere", description = "A large dual-tone celestial sphere.", kind = "sphere", value = 3.5, secondary = 0.0},
    {name = "Energy Rings", category = "Additional", description = "A pair of luminous rings around the waist.", kind = "ring", value = 1.4, secondary = 0.0},
    {name = "Orbiting Objects", category = "Additional", description = "Three orbiting energy objects.", kind = "orbit", value = 3, secondary = 0.0},
    {name = "Floating Crystals", category = "Additional", description = "Small crystals orbiting the player.", kind = "orbit", value = 4, secondary = 0.0},
    {name = "Lightning Particles", category = "Additional", description = "Short-lived electric particle bursts.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Cosmic Dust", category = "Additional", description = "A gentle cloud of cosmic dust.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Energy Waves", category = "Additional", description = "A local energy wave ring.", kind = "ring", value = 2.0, secondary = 0.0},
    {name = "Rotating Halos", category = "Additional", description = "A halo ring above the head.", kind = "ring", value = 3.1, secondary = 0.0},
    {name = "Pulse Waves", category = "Additional", description = "A pulsing energy ring around the feet.", kind = "ring", value = 0.35, secondary = 0.0},
    {name = "Light Beams", category = "Additional", description = "Vertical light accents around the character.", kind = "orbit", value = 3, secondary = 0.0},
    {name = "Magical Runes", category = "Additional", description = "Orbiting rune-like luminous pieces.", kind = "orbit", value = 2, secondary = 0.0},
    {name = "Particle Storm", category = "Additional", description = "A higher-density local particle aura.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Starfield", category = "Additional", description = "Tiny star-like objects in a small orbit.", kind = "orbit", value = 5, secondary = 0.0},
    {name = "Energy Core", category = "Additional", description = "A bright core sphere near the torso.", kind = "sphere", value = 0.2, secondary = 0.0},
    {name = "Floating Shards", category = "Additional", description = "Small floating shards around the player.", kind = "orbit", value = 4, secondary = 0.0},
    {name = "Circular Energy Field", category = "Additional", description = "A broad circular energy field.", kind = "ring", value = 0.15, secondary = 0.0},
    {name = "Footstep Particles", category = "Movement", description = "Particles emitted near the feet.", kind = "footstep", value = 0.0, secondary = 0.0},
    {name = "Landing Particles", category = "Movement", description = "A burst of particles on landing.", kind = "landing", value = 0.0, secondary = 0.0},
    {name = "Jump Effect", category = "Movement", description = "A brief particle burst when jumping.", kind = "jump", value = 0.0, secondary = 0.0},
    {name = "Speed Lines Visual", category = "Movement", description = "Local streaks while moving quickly.", kind = "speed", value = 0.0, secondary = 0.0},
    {name = "Movement Aura", category = "Movement", description = "A light aura that follows movement.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Motion Rings", category = "Movement", description = "A ring around the character while moving.", kind = "ring", value = 0.8, secondary = 0.0},
    {name = "Floating Particles", category = "Movement", description = "Slow particles around the character.", kind = "aura", value = 0.0, secondary = 0.0},
    {name = "Visual Combat Status", category = "Combat", description = "A local-only status indicator preview.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Hit Effect Preview", category = "Combat", description = "A local hit-spark preview; no player targeting.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Impact Particles Preview", category = "Combat", description = "A local impact-particle demonstration.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Damage Indicator Preview", category = "Combat", description = "A dummy damage-number preview.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Custom Effect Colors", category = "Combat", description = "Apply current theme colors to previews.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Bloom-style Glow", category = "Render", description = "A restrained local bloom effect.", kind = "render", value = 0.0, secondary = 0.0},
    {name = "Color Correction", category = "Render", description = "A local color-correction preset.", kind = "render", value = 0.0, secondary = 0.0},
    {name = "Atmosphere", category = "Render", description = "A soft atmosphere preset.", kind = "render", value = 0.0, secondary = 0.0},
    {name = "Ambient Effects", category = "Render", description = "A local ambient lighting preset.", kind = "render", value = 0.0, secondary = 0.0},
    {name = "Light Effects", category = "Render", description = "A local point-light accent.", kind = "render", value = 0.0, secondary = 0.0},
    {name = "Custom Character Colors", category = "Player", description = "A local character highlight effect.", kind = "player", value = 0.0, secondary = 0.0},
    {name = "Character Scale Preview", category = "Player", description = "A non-invasive scale preview indicator.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Accessory Preview", category = "Player", description = "A local accessory slot preview.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Cosmetic Attachments", category = "Player", description = "Cosmetic attachment visual markers.", kind = "orbit", value = 3, secondary = 0.0},
    {name = "Character Visual Presets", category = "Player", description = "A preset selector for local visual effects.", kind = "preview", value = 0.0, secondary = 0.0},
    {name = "Reset Appearance", category = "Player", description = "Remove local cosmetic effects.", kind = "reset", value = 0.0, secondary = 0.0},
}


-- Per-module default tuning profiles.
local DEFAULT_PROFILES = {
    ["Celestial Trail"] = {size = 0.7, speed = 0.6, particles = 6, radius = 1.0, transparency = 0.12},
    ["Crimson Trail"] = {size = 0.85, speed = 0.8, particles = 9, radius = 1.35, transparency = 0.22},
    ["Nebula Trail"] = {size = 1.0, speed = 1.0, particles = 12, radius = 1.7, transparency = 0.32},
    ["Plasma Trail"] = {size = 1.15, speed = 1.2, particles = 15, radius = 2.05, transparency = 0.42},
    ["Electric Trail"] = {size = 1.3, speed = 1.4, particles = 18, radius = 2.4, transparency = 0.52},
    ["Void Trail"] = {size = 1.45, speed = 0.6, particles = 21, radius = 1.0, transparency = 0.12},
    ["Galaxy Trail"] = {size = 0.7, speed = 0.8, particles = 24, radius = 1.35, transparency = 0.22},
    ["Crystal Trail"] = {size = 0.85, speed = 1.0, particles = 27, radius = 1.7, transparency = 0.32},
    ["Solar Trail"] = {size = 1.0, speed = 1.2, particles = 6, radius = 2.05, transparency = 0.42},
    ["Phantom Trail"] = {size = 1.15, speed = 1.4, particles = 9, radius = 2.4, transparency = 0.52},
    ["Cosmic Aura"] = {size = 1.3, speed = 0.6, particles = 12, radius = 1.0, transparency = 0.12},
    ["Crimson Aura"] = {size = 1.45, speed = 0.8, particles = 15, radius = 1.35, transparency = 0.22},
    ["Plasma Aura"] = {size = 0.7, speed = 1.0, particles = 18, radius = 1.7, transparency = 0.32},
    ["Void Aura"] = {size = 0.85, speed = 1.2, particles = 21, radius = 2.05, transparency = 0.42},
    ["Electric Aura"] = {size = 1.0, speed = 1.4, particles = 24, radius = 2.4, transparency = 0.52},
    ["Solar Aura"] = {size = 1.15, speed = 0.6, particles = 27, radius = 1.0, transparency = 0.12},
    ["Frost Aura"] = {size = 1.3, speed = 0.8, particles = 6, radius = 1.35, transparency = 0.22},
    ["Galaxy Aura"] = {size = 1.45, speed = 1.0, particles = 9, radius = 1.7, transparency = 0.32},
    ["Crystal Aura"] = {size = 0.7, speed = 1.2, particles = 12, radius = 2.05, transparency = 0.42},
    ["Phantom Aura"] = {size = 0.85, speed = 1.4, particles = 15, radius = 2.4, transparency = 0.52},
    ["Energy Sphere"] = {size = 1.0, speed = 0.6, particles = 18, radius = 1.0, transparency = 0.12},
    ["Plasma Sphere"] = {size = 1.15, speed = 0.8, particles = 21, radius = 1.35, transparency = 0.22},
    ["Cosmic Sphere"] = {size = 1.3, speed = 1.0, particles = 24, radius = 1.7, transparency = 0.32},
    ["Void Sphere"] = {size = 1.45, speed = 1.2, particles = 27, radius = 2.05, transparency = 0.42},
    ["Electric Sphere"] = {size = 0.7, speed = 1.4, particles = 6, radius = 2.4, transparency = 0.52},
    ["Solar Sphere"] = {size = 0.85, speed = 0.6, particles = 9, radius = 1.0, transparency = 0.12},
    ["Crystal Sphere"] = {size = 1.0, speed = 0.8, particles = 12, radius = 1.35, transparency = 0.22},
    ["Nebula Sphere"] = {size = 1.15, speed = 1.0, particles = 15, radius = 1.7, transparency = 0.32},
    ["Crimson Sphere"] = {size = 1.3, speed = 1.2, particles = 18, radius = 2.05, transparency = 0.42},
    ["Celestial Sphere"] = {size = 1.45, speed = 1.4, particles = 21, radius = 2.4, transparency = 0.52},
    ["Energy Rings"] = {size = 0.7, speed = 0.6, particles = 24, radius = 1.0, transparency = 0.12},
    ["Orbiting Objects"] = {size = 0.85, speed = 0.8, particles = 27, radius = 1.35, transparency = 0.22},
    ["Floating Crystals"] = {size = 1.0, speed = 1.0, particles = 6, radius = 1.7, transparency = 0.32},
    ["Lightning Particles"] = {size = 1.15, speed = 1.2, particles = 9, radius = 2.05, transparency = 0.42},
    ["Cosmic Dust"] = {size = 1.3, speed = 1.4, particles = 12, radius = 2.4, transparency = 0.52},
    ["Energy Waves"] = {size = 1.45, speed = 0.6, particles = 15, radius = 1.0, transparency = 0.12},
    ["Rotating Halos"] = {size = 0.7, speed = 0.8, particles = 18, radius = 1.35, transparency = 0.22},
    ["Pulse Waves"] = {size = 0.85, speed = 1.0, particles = 21, radius = 1.7, transparency = 0.32},
    ["Light Beams"] = {size = 1.0, speed = 1.2, particles = 24, radius = 2.05, transparency = 0.42},
    ["Magical Runes"] = {size = 1.15, speed = 1.4, particles = 27, radius = 2.4, transparency = 0.52},
    ["Particle Storm"] = {size = 1.3, speed = 0.6, particles = 6, radius = 1.0, transparency = 0.12},
    ["Starfield"] = {size = 1.45, speed = 0.8, particles = 9, radius = 1.35, transparency = 0.22},
    ["Energy Core"] = {size = 0.7, speed = 1.0, particles = 12, radius = 1.7, transparency = 0.32},
    ["Floating Shards"] = {size = 0.85, speed = 1.2, particles = 15, radius = 2.05, transparency = 0.42},
    ["Circular Energy Field"] = {size = 1.0, speed = 1.4, particles = 18, radius = 2.4, transparency = 0.52},
    ["Footstep Particles"] = {size = 1.15, speed = 0.6, particles = 21, radius = 1.0, transparency = 0.12},
    ["Landing Particles"] = {size = 1.3, speed = 0.8, particles = 24, radius = 1.35, transparency = 0.22},
    ["Jump Effect"] = {size = 1.45, speed = 1.0, particles = 27, radius = 1.7, transparency = 0.32},
    ["Speed Lines Visual"] = {size = 0.7, speed = 1.2, particles = 6, radius = 2.05, transparency = 0.42},
    ["Movement Aura"] = {size = 0.85, speed = 1.4, particles = 9, radius = 2.4, transparency = 0.52},
    ["Motion Rings"] = {size = 1.0, speed = 0.6, particles = 12, radius = 1.0, transparency = 0.12},
    ["Floating Particles"] = {size = 1.15, speed = 0.8, particles = 15, radius = 1.35, transparency = 0.22},
    ["Visual Combat Status"] = {size = 1.3, speed = 1.0, particles = 18, radius = 1.7, transparency = 0.32},
    ["Hit Effect Preview"] = {size = 1.45, speed = 1.2, particles = 21, radius = 2.05, transparency = 0.42},
    ["Impact Particles Preview"] = {size = 0.7, speed = 1.4, particles = 24, radius = 2.4, transparency = 0.52},
    ["Damage Indicator Preview"] = {size = 0.85, speed = 0.6, particles = 27, radius = 1.0, transparency = 0.12},
    ["Custom Effect Colors"] = {size = 1.0, speed = 0.8, particles = 6, radius = 1.35, transparency = 0.22},
    ["Bloom-style Glow"] = {size = 1.15, speed = 1.0, particles = 9, radius = 1.7, transparency = 0.32},
    ["Color Correction"] = {size = 1.3, speed = 1.2, particles = 12, radius = 2.05, transparency = 0.42},
    ["Atmosphere"] = {size = 1.45, speed = 1.4, particles = 15, radius = 2.4, transparency = 0.52},
    ["Ambient Effects"] = {size = 0.7, speed = 0.6, particles = 18, radius = 1.0, transparency = 0.12},
    ["Light Effects"] = {size = 0.85, speed = 0.8, particles = 21, radius = 1.35, transparency = 0.22},
    ["Custom Character Colors"] = {size = 1.0, speed = 1.0, particles = 24, radius = 1.7, transparency = 0.32},
    ["Character Scale Preview"] = {size = 1.15, speed = 1.2, particles = 27, radius = 2.05, transparency = 0.42},
    ["Accessory Preview"] = {size = 1.3, speed = 1.4, particles = 6, radius = 2.4, transparency = 0.52},
    ["Cosmetic Attachments"] = {size = 1.45, speed = 0.6, particles = 9, radius = 1.0, transparency = 0.12},
    ["Character Visual Presets"] = {size = 0.7, speed = 0.8, particles = 12, radius = 1.35, transparency = 0.22},
    ["Reset Appearance"] = {size = 0.85, speed = 1.0, particles = 15, radius = 1.7, transparency = 0.32},
}


local function buildEffect(module)
    local name = module.name
    local colors = currentTheme()
    local c1 = state.settings[name .. ":Color1"] or colors[1]
    local c2 = state.settings[name .. ":Color2"] or colors[2]
    local size = state.settings[name .. ":Size"] or 1
    local rate = state.settings[name .. ":ParticleCount"] or 12
    if module.kind == "trail" then
        makeTrail(name, c1, c2, 0.65 * size, module.value or 0.45)
    elseif module.kind == "aura" then
        makeAura(name, c1, c2, rate)
    elseif module.kind == "sphere" then
        makeSphere(name, c1, c2, (module.value or 3) * size, CFrame.new(0, 2.8, 0), rate)
    elseif module.kind == "ring" then
        makeRing(name, c1, module.value or 1.4, module.secondary or 0, 0.12 * size)
    elseif module.kind == "orbit" then
        makeOrbit(name, c1, c2, math.clamp(math.floor(module.value or 3), 2, 8),
            1.8 * size, 0.22 * size, 1.5)
    elseif module.kind == "footstep" or module.kind == "landing" or module.kind == "jump" then
        local _, humanoid, root = isAlive()
        if not humanoid or not root then return end
        local attachment = makeAttachment(root, name .. "Attachment", Vector3.new(0, -2, 0))
        trackEffect(name, attachment)
        local emitter = addParticleEmitter(attachment, c1, c2, 0, 0.65, 2)
        trackEffect(name, emitter)
        local lastState = humanoid:GetState()
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not humanoid.Parent or not root.Parent then
                connection:Disconnect()
                return
            end
            local current = humanoid:GetState()
            if module.kind == "footstep" and humanoid.MoveDirection.Magnitude > 0.1 then
                if math.random() < 0.12 then emitter:Emit(2) end
            elseif module.kind == "landing" and lastState == Enum.HumanoidStateType.Freefall
                and current == Enum.HumanoidStateType.Landed then
                emitter:Emit(14)
            elseif module.kind == "jump" and current == Enum.HumanoidStateType.Jumping
                and lastState ~= current then
                emitter:Emit(10)
            end
            lastState = current
        end)
        trackEffect(name, connection)
    elseif module.kind == "speed" then
        local _, humanoid, root = isAlive()
        if not humanoid or not root then return end
        local attachment = makeAttachment(root, name .. "SpeedAttachment")
        trackEffect(name, attachment)
        local emitter = addParticleEmitter(attachment, c1, c2, 0, 0.25, 5)
        trackEffect(name, emitter)
        local connection = RunService.Heartbeat:Connect(function()
            if humanoid.MoveDirection.Magnitude > 0.2 and humanoid.WalkSpeed > 12 then
                emitter:Emit(1)
            end
        end)
        trackEffect(name, connection)
    elseif module.kind == "render" then
        if name == "Bloom-style Glow" then
            local effect = make("BloomEffect", {Intensity = 0.35, Size = 18, Threshold = 1.1}, Lighting)
            trackEffect(name, effect)
        elseif name == "Color Correction" then
            local effect = make("ColorCorrectionEffect", {
                Brightness = 0.02, Contrast = 0.08, Saturation = 0.12,
                TintColor = c1
            }, Lighting)
            trackEffect(name, effect)
        elseif name == "Atmosphere" then
            local effect = make("Atmosphere", {
                Density = 0.22, Offset = 0.1, Color = c1,
                Decay = c2, Glare = 0.12, Haze = 1.1
            }, Lighting)
            trackEffect(name, effect)
        elseif name == "Ambient Effects" then
            local oldAmbient = Lighting.Ambient
            Lighting.Ambient = c1
            state.settings[name .. ":OldAmbient"] = oldAmbient
        elseif name == "Light Effects" then
            local _, _, root = isAlive()
            if root then
                local light = make("PointLight", {Color = c1, Brightness = 1.1, Range = 12}, root)
                trackEffect(name, light)
            end
        end
    elseif module.kind == "preview" then
        local _, _, root = isAlive()
        if root then
            local attachment = makeAttachment(root, name .. "Preview")
            trackEffect(name, attachment)
            local emitter = addParticleEmitter(attachment, c1, c2, 0, 0.7, 2)
            emitter:Emit(18)
            trackEffect(name, emitter)
        end
    elseif module.kind == "reset" then
        clearAllEffects()
        for key in pairs(state.active) do
            state.active[key] = false
        end
    elseif module.kind == "player" then
        local character = LocalPlayer.Character
        if character then
            local highlight = make("Highlight", {
                FillColor = c1,
                OutlineColor = c2,
                FillTransparency = 0.78,
                OutlineTransparency = 0.12,
                DepthMode = Enum.HighlightDepthMode.Occluded
            }, character)
            trackEffect(name, highlight)
        end
    end
end

local function toggleModule(module, enabled)
    if module.kind == "reset" and enabled then
        buildEffect(module)
        state.active[module.name] = false
        return
    end
    setActive(module.name, enabled)
    if enabled then
        buildEffect(module)
    end
end

local function applyTheme(themeName)
    if not THEMES[themeName] then return end
    state.theme = themeName
    local colors = currentTheme()
    if ScreenGui and ScreenGui.Parent then
        local root = ScreenGui:FindFirstChild("MainWindow")
        if root then
            local top = root:FindFirstChild("TopBar")
            if top then
                local bar = top:FindFirstChild("AccentLine")
                if bar then
                    bar.BackgroundColor3 = colors[1]
                    gradient(bar, colors[1], colors[2], 0)
                end
            end
        end
    end
end

local function makeSlider(parent, labelText, minValue, maxValue, initial, callback)
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 54)
    }, parent)
    makeLabel(holder, labelText, 12, MUTED).Size = UDim2.new(1, 0, 0, 18)
    local valueLabel = makeLabel(holder, tostring(initial), 11, TEXT)
    valueLabel.Size = UDim2.new(0, 48, 0, 18)
    valueLabel.Position = UDim2.new(1, -48, 0, 0)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local rail = make("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(53, 57, 70),
        Position = UDim2.new(0, 0, 0, 29),
        Size = UDim2.new(1, 0, 0, 8)
    }, holder)
    corner(rail, 5)
    local fill = make("Frame", {
        BackgroundColor3 = primaryColor(),
        Size = UDim2.new((initial - minValue) / (maxValue - minValue), 0, 1, 0)
    }, rail)
    corner(fill, 5)
    local dragging = false
    local function update(input)
        local relative = math.clamp((input.Position.X - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        local value = minValue + (maxValue - minValue) * relative
        value = math.floor(value * 100) / 100
        fill.Size = UDim2.new(relative, 0, 1, 0)
        valueLabel.Text = tostring(value)
        callback(value)
    end
    rail.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    return holder
end

local function makeColorRow(parent, labelText, settingKey, defaultColor)
    local holder = make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38)
    }, parent)
    makeLabel(holder, labelText, 12, MUTED).Size = UDim2.new(1, -56, 1, 0)
    local swatch = make("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = state.settings[settingKey] or defaultColor,
        Position = UDim2.new(1, -46, 0, 5),
        Size = UDim2.fromOffset(40, 26)
    }, holder)
    corner(swatch, 7)
    stroke(swatch, BORDER, 0.1, 1)
    local colors = {
        Color3.fromRGB(235, 65, 90), Color3.fromRGB(65, 140, 255),
        Color3.fromRGB(185, 90, 255), Color3.fromRGB(55, 220, 155),
        Color3.fromRGB(255, 190, 65), Color3.fromRGB(230, 240, 255)
    }
    local index = 1
    swatch.Activated:Connect(function()
        index = index % #colors + 1
        local chosen = colors[index]
        state.settings[settingKey] = chosen
        tween(swatch, 0.18, {BackgroundColor3 = chosen})
    end)
    return holder
end

local function clearContent(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

local function moduleMatches(module, query)
    if query == "" then return true end
    local text = string.lower(module.name .. " " .. module.description .. " " .. module.category)
    return string.find(text, string.lower(query), 1, true) ~= nil
end

local updateStatus
local openSettings

local function createModuleCard(parent, module)
    local card = make("Frame", {
        BackgroundColor3 = CARD,
        Size = UDim2.new(1, 0, 0, 76)
    }, parent)
    corner(card, 11)
    stroke(card, BORDER, 0.25, 1)
    local accent = make("Frame", {
        BackgroundColor3 = primaryColor(),
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9)
    }, card)
    corner(accent, 3)
    local title = makeLabel(card, module.name, 13, TEXT, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(13, 8)
    title.Size = UDim2.new(1, -105, 0, 21)
    local description = makeLabel(card, module.description, 10, MUTED)
    description.Position = UDim2.fromOffset(13, 32)
    description.Size = UDim2.new(1, -105, 0, 28)
    description.TextWrapped = true
    description.TextYAlignment = Enum.TextYAlignment.Top
    local toggle, knob = makeToggle(card, state.active[module.name] == true)
    toggle.Position = UDim2.new(1, -58, 0, 12)
    local settingsButton = make("TextButton", {
        Text = "•••",
        TextColor3 = MUTED,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -56, 0, 43),
        Size = UDim2.fromOffset(48, 25)
    }, card)
    local function refreshToggle(enabled)
        tween(toggle, 0.16, {BackgroundColor3 = enabled and primaryColor() or Color3.fromRGB(55, 59, 72)})
        tween(knob, 0.16, {Position = enabled and UDim2.new(1, -23, 0, 3) or UDim2.fromOffset(3, 3)})
        accent.BackgroundTransparency = enabled and 0 or 0.65
    end
    toggle.Activated:Connect(function()
        local enabled = not state.active[module.name]
        toggleModule(module, enabled)
        refreshToggle(enabled)
        updateStatus()
    end)
    settingsButton.Activated:Connect(function()
        openSettings(module)
    end)
    refreshToggle(state.active[module.name] == true)
    return card
end

local function colorLerp(a, b, alpha)
    return Color3.new(
        a.R + (b.R - a.R) * alpha,
        a.G + (b.G - a.G) * alpha,
        a.B + (b.B - a.B) * alpha
    )
end

local function rgbColor(speed, phase)
    local hue = (os.clock() * (speed or 1) + (phase or 0)) % 1
    return Color3.fromHSV(hue, 0.82, 1)
end

local function copySettings(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = value
    end
    return result
end

local function snapshotState()
    return {
        active = copySettings(state.active),
        settings = copySettings(state.settings),
        theme = state.theme
    }
end

local function restoreState(snapshot)
    if type(snapshot) ~= "table" then
        return false
    end
    clearAllEffects()
    state.active = copySettings(snapshot.active or {})
    state.settings = copySettings(snapshot.settings or {})
    if THEMES[snapshot.theme] then
        applyTheme(snapshot.theme)
    end
    for _, module in ipairs(MODULES) do
        if state.active[module.name] then
            buildEffect(module)
        end
    end
    updateStatus()
    return true
end

local function validateModuleRegistry()
    local seen = {}
    for _, module in ipairs(MODULES) do
        assert(type(module.name) == "string", "Module name must be a string")
        assert(type(module.category) == "string", "Module category must be a string")
        assert(not seen[module.name], "Duplicate module: " .. module.name)
        seen[module.name] = true
    end
    return true
end

local function getModuleByName(name)
    for _, module in ipairs(MODULES) do
        if module.name == name then
            return module
        end
    end
    return nil
end

local function getModulesByCategory(category)
    local result = {}
    for _, module in ipairs(MODULES) do
        if module.category == category then
            table.insert(result, module)
        end
    end
    return result
end

local function countModulesByCategory(category)
    return #getModulesByCategory(category)
end

local function applyRgbToActiveEffects()
    for _, module in ipairs(MODULES) do
        if state.active[module.name] then
            state.settings[module.name .. ":Color1"] = rgbColor(0.12, 0)
            state.settings[module.name .. ":Color2"] = rgbColor(0.12, 0.45)
        end
    end
end

local function stopAllConnections()
    for _, list in pairs(state.effects) do
        for _, item in ipairs(list) do
            if typeof(item) == "RBXScriptConnection" then
                pcall(function() item:Disconnect() end)
            end
        end
    end
end

local function removeCharacterFolder()
    local character = LocalPlayer.Character
    if character then
        safeDestroy(character:FindFirstChild("CelestialLocalEffects"))
    end
end

local function getCurrentCharacterName()
    local character = LocalPlayer.Character
    return character and character.Name or "No character"
end

local function getCurrentHumanoidState()
    local _, humanoid = isAlive()
    return humanoid and humanoid:GetState().Name or "Unavailable"
end

local function isModuleEnabled(name)
    return state.active[name] == true
end

local function enableCategory(category)
    for _, module in ipairs(MODULES) do
        if module.category == category then
            toggleModule(module, true)
        end
    end
    updateStatus()
end

local function disableCategory(category)
    for _, module in ipairs(MODULES) do
        if module.category == category then
            toggleModule(module, false)
        end
    end
    updateStatus()
end

local function enableAllVisuals()
    for _, module in ipairs(MODULES) do
        if module.category == "Trail" or module.category == "Aura"
            or module.category == "Sphere" or module.category == "Additional" then
            toggleModule(module, true)
        end
    end
    updateStatus()
end

local function disableAllVisuals()
    for _, module in ipairs(MODULES) do
        toggleModule(module, false)
    end
    updateStatus()
end

local function setModuleSetting(moduleName, settingName, value)
    local module = getModuleByName(moduleName)
    if not module then return false end
    state.settings[moduleName .. ":" .. settingName] = value
    return true
end

local function getModuleSetting(moduleName, settingName)
    return state.settings[moduleName .. ":" .. settingName]
end

local function resetModuleSettings(moduleName)
    for key in pairs(state.settings) do
        if string.sub(key, 1, #moduleName + 1) == moduleName .. ":" then
            state.settings[key] = nil
        end
    end
end

local function resetEverything()
    disableAllVisuals()
    state.settings = {}
    state.theme = "Celestial Original"
    applyTheme(state.theme)
    updateStatus()
end

local function makeDiagnosticReport()
    return {
        version = VERSION,
        platform = UserInputService.TouchEnabled and "Touch" or "Desktop",
        moduleCount = #MODULES,
        activeCount = getActiveCount(),
        character = getCurrentCharacterName(),
        humanoidState = getCurrentHumanoidState(),
        theme = state.theme
    }
end

validateModuleRegistry()

for moduleName, profile in pairs(DEFAULT_PROFILES) do
    state.settings[moduleName .. ":Size"] = profile.size
    state.settings[moduleName .. ":Speed"] = profile.speed
    state.settings[moduleName .. ":ParticleCount"] = profile.particles
    state.settings[moduleName .. ":Radius"] = profile.radius
    state.settings[moduleName .. ":Transparency"] = profile.transparency
end

local MainWindow = make("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0.94, 0, 0.82, 0),
    BackgroundColor3 = BACKGROUND,
    ClipsDescendants = true
}, ScreenGui)
corner(MainWindow, 16)
stroke(MainWindow, BORDER, 0.05, 1.2)

local sizeConstraint = make("UISizeConstraint", {
    MinSize = Vector2.new(300, 360),
    MaxSize = Vector2.new(620, 720)
}, MainWindow)

local TopBar = make("Frame", {
    Name = "TopBar",
    BackgroundColor3 = PANEL,
    Size = UDim2.new(1, 0, 0, 58)
}, MainWindow)
makeLabel(TopBar, "✦", 23, primaryColor(), Enum.Font.GothamBold).Size = UDim2.fromOffset(38, 48)
local title = makeLabel(TopBar, "CELESTIAL", 15, TEXT, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(38, 5)
title.Size = UDim2.fromOffset(150, 24)
local subtitle = makeLabel(TopBar, "ULTIMATE  •  ANDROID", 9, MUTED)
subtitle.Position = UDim2.fromOffset(39, 28)
subtitle.Size = UDim2.fromOffset(150, 17)
local searchBox = make("TextBox", {
    PlaceholderText = "Search modules...",
    Text = "",
    ClearTextOnFocus = false,
    TextColor3 = TEXT,
    PlaceholderColor3 = MUTED,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    BackgroundColor3 = CARD,
    Position = UDim2.new(1, -160, 0, 13),
    Size = UDim2.fromOffset(104, 32)
}, TopBar)
corner(searchBox, 8)
local minimizeButton = make("TextButton", {
    Text = "—", TextColor3 = TEXT, TextSize = 18,
    BackgroundColor3 = CARD, Position = UDim2.new(1, -49, 0, 13),
    Size = UDim2.fromOffset(32, 32)
}, TopBar)
corner(minimizeButton, 8)
local AccentLine = make("Frame", {
    Name = "AccentLine",
    BackgroundColor3 = primaryColor(),
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(1, 0, 0, 2)
}, TopBar)
gradient(AccentLine, primaryColor(), secondaryColor(), 0)

local Body = make("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, 60),
    Size = UDim2.new(1, 0, 1, -92)
}, MainWindow)

local Sidebar = make("ScrollingFrame", {
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.new(0, 104, 1, -8),
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = primaryColor(),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Body)
corner(Sidebar, 10)
local sideLayout = make("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
make("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
    PaddingBottom = UDim.new(0, 8)
}, Sidebar)

local Content = make("ScrollingFrame", {
    Name = "Content",
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 120, 0, 8),
    Size = UDim2.new(1, -128, 1, -8),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = primaryColor(),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Body)
local contentLayout = make("UIGridLayout", {
    CellSize = UDim2.new(1, -6, 0, 76),
    CellPadding = UDim2.fromOffset(6, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)
make("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 12)
}, Content)

local Footer = make("Frame", {
    BackgroundColor3 = PANEL,
    Position = UDim2.new(0, 0, 1, -30),
    Size = UDim2.new(1, 0, 0, 30)
}, MainWindow)
local statusLabel = makeLabel(Footer, "● READY  |  0 ACTIVE EFFECTS", 10, MUTED)
statusLabel.Position = UDim2.fromOffset(12, 3)
statusLabel.Size = UDim2.new(1, -24, 0, 22)

local SettingsOverlay = make("Frame", {
    Name = "SettingsOverlay",
    BackgroundColor3 = Color3.fromRGB(8, 9, 13),
    BackgroundTransparency = 0.08,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
    ZIndex = 20
}, MainWindow)
local SettingsPanel = make("Frame", {
    BackgroundColor3 = PANEL,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0.88, 0, 0.82, 0),
    ZIndex = 21
}, SettingsOverlay)
corner(SettingsPanel, 13)
stroke(SettingsPanel, BORDER, 0.05, 1)
local settingsTitle = makeLabel(SettingsPanel, "MODULE SETTINGS", 14, TEXT, Enum.Font.GothamBold)
settingsTitle.Position = UDim2.fromOffset(14, 9)
settingsTitle.Size = UDim2.new(1, -60, 0, 28)
settingsTitle.ZIndex = 22
local settingsClose = makeButton(SettingsPanel, "CLOSE", 34)
settingsClose.Position = UDim2.new(1, -76, 0, 7)
settingsClose.Size = UDim2.fromOffset(64, 30)
settingsClose.ZIndex = 22
local settingsScroll = make("ScrollingFrame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 48),
    Size = UDim2.new(1, -24, 1, -60),
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 22
}, SettingsPanel)
local settingsLayout = make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, settingsScroll)

updateStatus = function()
    statusLabel.Text = "● READY  |  " .. tostring(getActiveCount()) .. " ACTIVE EFFECTS"
end

openSettings = function(module)
    clearContent(settingsScroll)
    settingsTitle.Text = string.upper(module.name)
    makeLabel(settingsScroll, module.description, 11, MUTED).Size = UDim2.new(1, 0, 0, 36)
    makeColorRow(settingsScroll, "Primary Color", module.name .. ":Color1", primaryColor())
    makeColorRow(settingsScroll, "Secondary Color", module.name .. ":Color2", secondaryColor())
    makeSlider(settingsScroll, "Object Size", 0.3, 2.5,
        state.settings[module.name .. ":Size"] or 1, function(value)
            state.settings[module.name .. ":Size"] = value
        end)
    makeSlider(settingsScroll, "Particle Count", 1, 40,
        state.settings[module.name .. ":ParticleCount"] or 12, function(value)
            state.settings[module.name .. ":ParticleCount"] = value
        end)
    makeSlider(settingsScroll, "Animation Speed", 0.1, 3,
        state.settings[module.name .. ":Speed"] or 1, function(value)
            state.settings[module.name .. ":Speed"] = value
        end)
    local rebuild = makeButton(settingsScroll, "REBUILD EFFECT", 38)
    rebuild.Activated:Connect(function()
        if state.active[module.name] then
            clearEffect(module.name)
            buildEffect(module)
        end
    end)
    local reset = makeButton(settingsScroll, "RESET MODULE SETTINGS", 38)
    reset.Activated:Connect(function()
        for key in pairs(state.settings) do
            if string.sub(key, 1, #module.name + 1) == module.name .. ":" then
                state.settings[key] = nil
            end
        end
        if state.active[module.name] then
            clearEffect(module.name)
            buildEffect(module)
        end
        openSettings(module)
    end)
    SettingsOverlay.Visible = true
    SettingsPanel.Size = UDim2.new(0.82, 0, 0.76, 0)
    tween(SettingsPanel, 0.2, {Size = UDim2.new(0.88, 0, 0.82, 0)})
end

settingsClose.Activated:Connect(function()
    tween(SettingsPanel, 0.14, {Size = UDim2.new(0.82, 0, 0.76, 0)})
    task.delay(0.15, function()
        SettingsOverlay.Visible = false
    end)
end)

local tabs = {"Combat", "Movement", "Render", "Player", "Visuals", "UI", "Configs", "Themes"}
local tabButtons = {}

local function renderTab(tabName)
    state.currentTab = tabName
    clearContent(Content)
    if tabName == "UI" then
        makeLabel(Content, "INTERFACE SETTINGS", 14, TEXT, Enum.Font.GothamBold)
        makeSlider(Content, "Window Scale", 0.75, 1.15, 1, function(value)
            MainWindow.Size = UDim2.new(0.94 * value, 0, 0.82 * value, 0)
        end)
        makeSlider(Content, "UI Transparency", 0, 0.35, 0, function(value)
            MainWindow.BackgroundTransparency = value
        end)
        makeSlider(Content, "Animation Speed", 0.5, 2, 1, function(value)
            state.settings["UI:AnimationSpeed"] = value
        end)
        local compact = makeButton(Content, "COMPACT MODE", 40)
        compact.Activated:Connect(function()
            Sidebar.Size = UDim2.new(0, 82, 1, -8)
            Content.Position = UDim2.new(0, 98, 0, 8)
            Content.Size = UDim2.new(1, -106, 1, -8)
        end)
        local expanded = makeButton(Content, "EXPANDED MODE", 40)
        expanded.Activated:Connect(function()
            Sidebar.Size = UDim2.new(0, 104, 1, -8)
            Content.Position = UDim2.new(0, 120, 0, 8)
            Content.Size = UDim2.new(1, -128, 1, -8)
        end)
        local resetUi = makeButton(Content, "RESET INTERFACE", 40)
        resetUi.Activated:Connect(function()
            MainWindow.Size = UDim2.new(0.94, 0, 0.82, 0)
            MainWindow.BackgroundTransparency = 0
            Sidebar.Size = UDim2.new(0, 104, 1, -8)
            Content.Position = UDim2.new(0, 120, 0, 8)
            Content.Size = UDim2.new(1, -128, 1, -8)
        end)
        return
    elseif tabName == "Themes" then
        makeLabel(Content, "SELECT A COLOR SYSTEM", 14, TEXT, Enum.Font.GothamBold)
        for themeName in pairs(THEMES) do
            local button = makeButton(Content, themeName, 42)
            button.Activated:Connect(function()
                applyTheme(themeName)
                for _, tabButton in pairs(tabButtons) do
                    tabButton.TextColor3 = tabButton.Name == themeName and primaryColor() or MUTED
                end
            end)
        end
        return
    elseif tabName == "Configs" then
        makeLabel(Content, "CONFIGURATION MANAGER", 14, TEXT, Enum.Font.GothamBold)
        local nameBox = make("TextBox", {
            PlaceholderText = "Config name",
            Text = "MyConfig",
            TextColor3 = TEXT,
            PlaceholderColor3 = MUTED,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            BackgroundColor3 = CARD,
            Size = UDim2.new(1, 0, 0, 38)
        }, Content)
        corner(nameBox, 8)
        local save = makeButton(Content, "CREATE / SAVE CONFIG", 40)
        save.Activated:Connect(function()
            local snapshot = {
                active = table.clone(state.active),
                settings = table.clone(state.settings),
                theme = state.theme
            }
            state.savedConfigs[nameBox.Text] = snapshot
        end)
        local load = makeButton(Content, "LOAD CONFIG", 40)
        load.Activated:Connect(function()
            local config = state.savedConfigs[nameBox.Text]
            if config then
                clearAllEffects()
                state.active = table.clone(config.active)
                state.settings = table.clone(config.settings)
                applyTheme(config.theme)
                for _, module in ipairs(MODULES) do
                    if state.active[module.name] then buildEffect(module) end
                end
                updateStatus()
            end
        end)
        local duplicate = makeButton(Content, "DUPLICATE CONFIG", 40)
        duplicate.Activated:Connect(function()
            local config = state.savedConfigs[nameBox.Text]
            if config then
                state.savedConfigs[nameBox.Text .. "_Copy"] = {
                    active = table.clone(config.active),
                    settings = table.clone(config.settings),
                    theme = config.theme
                }
            end
        end)
        local delete = makeButton(Content, "DELETE CONFIG", 40)
        delete.Activated:Connect(function()
            state.savedConfigs[nameBox.Text] = nil
        end)
        local reset = makeButton(Content, "RESET ALL EFFECTS", 40)
        reset.Activated:Connect(function()
            clearAllEffects()
            state.active = {}
            updateStatus()
        end)
        return
    end

    for _, module in ipairs(MODULES) do
        local categoryMatches = tabName == "Visuals"
            and (module.category == "Trail" or module.category == "Aura"
                or module.category == "Sphere" or module.category == "Additional")
            or module.category == tabName
        if categoryMatches and moduleMatches(module, state.search) then
            createModuleCard(Content, module)
        end
    end
end

for index, tabName in ipairs(tabs) do
    local button = make("TextButton", {
        Name = tabName,
        Text = tabName,
        TextColor3 = tabName == "Visuals" and primaryColor() or MUTED,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        BackgroundColor3 = CARD,
        BackgroundTransparency = tabName == "Visuals" and 0 or 0.35,
        Size = UDim2.new(1, 0, 0, 36),
        LayoutOrder = index
    }, Sidebar)
    corner(button, 8)
    tabButtons[tabName] = button
    button.Activated:Connect(function()
        for name, other in pairs(tabButtons) do
            other.BackgroundTransparency = name == tabName and 0 or 0.35
            other.TextColor3 = name == tabName and primaryColor() or MUTED
        end
        renderTab(tabName)
    end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    state.search = searchBox.Text
    renderTab(state.currentTab)
end)

minimizeButton.Activated:Connect(function()
    state.minimized = not state.minimized
    Body.Visible = not state.minimized
    Footer.Visible = not state.minimized
    MainWindow.Size = state.minimized and UDim2.new(0.72, 0, 0, 58)
        or UDim2.new(0.94, 0, 0.82, 0)
    minimizeButton.Text = state.minimized and "+" or "—"
end)

-- Dragging is touch-first. The top bar is the only drag handle.
local dragging = false
local dragStart
local startPosition
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = MainWindow.Position
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch and dragging and dragStart then
        local delta = input.Position - dragStart
        MainWindow.Position = UDim2.new(startPosition.X.Scale,
            startPosition.X.Offset + delta.X, startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Rebuild active local effects after respawn.
local function onCharacterAdded()
    task.wait(1)
    if state.destroyed then return end
    for _, module in ipairs(MODULES) do
        if state.active[module.name] then
            clearEffect(module.name)
            buildEffect(module)
        end
    end
end

table.insert(state.characterConnections, LocalPlayer.CharacterAdded:Connect(onCharacterAdded))

-- A small heartbeat updates the footer without creating per-effect loops.
local heartbeatAccumulator = 0
table.insert(state.connections, RunService.Heartbeat:Connect(function(deltaTime)
    heartbeatAccumulator += deltaTime
    if heartbeatAccumulator >= 1 then
        heartbeatAccumulator = 0
        updateStatus()
    end
end))

local function cleanup()
    if state.destroyed then return end
    state.destroyed = true
    clearAllEffects()
    for _, connection in ipairs(state.connections) do
        pcall(function() connection:Disconnect() end)
    end
    for _, connection in ipairs(state.characterConnections) do
        pcall(function() connection:Disconnect() end)
    end
    local oldAmbient = state.settings["Ambient Effects:OldAmbient"]
    if oldAmbient then Lighting.Ambient = oldAmbient end
    safeDestroy(ScreenGui)
end

-- A small close button is available from the top bar on touch devices.
local closeButton = make("TextButton", {
    Text = "×",
    TextColor3 = Color3.fromRGB(255, 120, 130),
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    BackgroundColor3 = CARD,
    Position = UDim2.new(1, -13, 0, 13),
    AnchorPoint = Vector2.new(1, 0),
    Size = UDim2.fromOffset(32, 32)
}, TopBar)
corner(closeButton, 8)
closeButton.Activated:Connect(cleanup)

renderTab("Visuals")
updateStatus()
MainWindow.Size = UDim2.new(0.82, 0, 0.72, 0)
tween(MainWindow, 0.24, {Size = UDim2.new(0.94, 0, 0.82, 0)})

print("[CELESTIAL] Android GUI initialized. Local cosmetic mode.")
