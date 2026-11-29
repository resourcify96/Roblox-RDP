-- RYO CITY RP - automatic starter map generator
-- Put this Script in ServerScriptService in Roblox Studio, then press Play.
-- It creates a compact roleplay town from Parts; no external assets required.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local old = Workspace:FindFirstChild("RYO_CITY_MAP")
if old then old:Destroy() end

local map = Instance.new("Folder")
map.Name = "RYO_CITY_MAP"
map.Parent = Workspace

Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.35
Lighting.OutdoorAmbient = Color3.fromRGB(145, 155, 170)

local function part(name, size, position, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Parent = parent or map
    return p
end

local grass = Color3.fromRGB(92, 156, 91)
local road = Color3.fromRGB(45, 47, 53)
local white = Color3.fromRGB(235, 235, 225)

part("Town Ground", Vector3.new(520, 2, 520), Vector3.new(0, -1, 0), grass, Enum.Material.Grass)

-- Main roads and lane markings
part("Main Road", Vector3.new(42, 0.25, 460), Vector3.new(0, 0.15, 0), road, Enum.Material.Asphalt)
part("Cross Road", Vector3.new(460, 0.25, 34), Vector3.new(0, 0.16, 0), road, Enum.Material.Asphalt)
for z = -210, 210, 28 do
    part("Road Marking", Vector3.new(1, 0.08, 12), Vector3.new(0, 0.32, z), white)
end
for x = -210, 210, 28 do
    part("Road Marking", Vector3.new(12, 0.08, 1), Vector3.new(x, 0.33, 0), white)
end

local function building(name, x, z, w, d, h, color, label)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = map
    part("Building", Vector3.new(w, h, d), Vector3.new(x, h/2, z), color, Enum.Material.Concrete, model)
    part("Roof", Vector3.new(w+2, 1, d+2), Vector3.new(x, h+0.5, z), Color3.fromRGB(55, 58, 66), Enum.Material.Slate, model)
    for side = -1, 1, 2 do
        for i = -1, 1 do
            local wx = x + i * math.min(w/3, 10)
            part("Window", Vector3.new(0.25, 8, 7), Vector3.new(wx, h*0.58, z + side*(d/2+0.14)), Color3.fromRGB(115, 195, 225), Enum.Material.Glass, model).Transparency = 0.18
        end
    end
    local sign = part("Sign", Vector3.new(math.min(w-4, 30), 5, 0.5), Vector3.new(x, 8, z-d/2-0.35), Color3.fromRGB(30, 35, 45), Enum.Material.SmoothPlastic, model)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = sign
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextScaled = true
    text.Font = Enum.Font.GothamBold
    text.TextColor3 = Color3.new(1,1,1)
    text.Parent = gui
    return model
end

building("RYO Hospital", -105, -100, 58, 48, 34, Color3.fromRGB(225, 225, 230), "HOSPITAL")
building("Police Station", 105, -100, 58, 48, 30, Color3.fromRGB(65, 105, 155), "POLICE")
building("School", -105, 105, 70, 54, 28, Color3.fromRGB(220, 185, 105), "SCHOOL")
building("Shopping Mall", 110, 105, 78, 58, 38, Color3.fromRGB(175, 115, 190), "MALL")
building("Cafe", -190, -10, 42, 38, 22, Color3.fromRGB(160, 105, 75), "CAFE")
building("Fire Station", 190, -10, 48, 40, 26, Color3.fromRGB(190, 65, 55), "FIRE")

-- Park
part("Park Lawn", Vector3.new(82, 0.3, 72), Vector3.new(-175, 0.2, 175), Color3.fromRGB(75, 175, 90), Enum.Material.Grass)
part("Park Path", Vector3.new(10, 0.35, 68), Vector3.new(-175, 0.4, 175), Color3.fromRGB(205, 190, 155), Enum.Material.Concrete)
part("Fountain Base", Vector3.new(18, 2, 18), Vector3.new(-175, 1.2, 175), Color3.fromRGB(115, 175, 205), Enum.Material.Marble)
part("Fountain Water", Vector3.new(14, 0.4, 14), Vector3.new(-175, 2.4, 175), Color3.fromRGB(65, 175, 220), Enum.Material.Glass).Transparency = 0.25

local function tree(x, z)
    part("Tree Trunk", Vector3.new(3, 13, 3), Vector3.new(x, 6.5, z), Color3.fromRGB(105, 72, 45), Enum.Material.Wood)
    local leaves = part("Tree Crown", Vector3.new(13, 13, 13), Vector3.new(x, 15, z), Color3.fromRGB(55, 135, 65), Enum.Material.Grass)
    leaves.Shape = Enum.PartType.Ball
end
for x = -225, 225, 45 do
    if math.abs(x) > 35 then
        tree(x, -225)
        tree(x, 225)
    end
end
for z = -180, 180, 45 do
    tree(-225, z)
    tree(225, z)
end

-- Spawn point near the center
local spawn = Instance.new("SpawnLocation")
spawn.Name = "RYO Spawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 1, 28)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(70, 190, 120)
spawn.Parent = map

-- Street lights
for x = -180, 180, 60 do
    for z = -180, 180, 60 do
        if math.abs(x) > 35 and math.abs(z) > 35 then
            local pole = part("Lamp Pole", Vector3.new(1, 18, 1), Vector3.new(x, 9, z), Color3.fromRGB(55, 58, 65), Enum.Material.Metal)
            local lamp = part("Lamp", Vector3.new(5, 1, 5), Vector3.new(x, 18.5, z), Color3.fromRGB(255, 240, 180), Enum.Material.Neon)
            local light = Instance.new("PointLight")
            light.Brightness = 1.2
            light.Range = 24
            light.Parent = lamp
        end
    end
end

print("RYO CITY RP map generated successfully.")
