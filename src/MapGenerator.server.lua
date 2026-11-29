-- ECHO (صدى) - procedural dark city map
-- Install as a Script in ServerScriptService and press Play.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local old = Workspace:FindFirstChild("ECHO_MAP")
if old then old:Destroy() end
local map = Instance.new("Folder")
map.Name = "ECHO_MAP"
map.Parent = Workspace

Lighting.ClockTime = 0
Lighting.Brightness = 0.15
Lighting.Ambient = Color3.fromRGB(3, 4, 12)
Lighting.OutdoorAmbient = Color3.fromRGB(2, 3, 10)
Lighting.FogColor = Color3.fromRGB(4, 5, 15)
Lighting.FogStart = 15
Lighting.FogEnd = 115
Lighting.GlobalShadows = true

local function part(name, size, pos, color, material, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = pos
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.Concrete
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or map
    return p
end

part("City Ground", Vector3.new(420, 2, 420), Vector3.new(0, -1, 0), Color3.fromRGB(12, 14, 19), Enum.Material.Asphalt)
part("North Road", Vector3.new(28, .2, 390), Vector3.new(0, .05, 0), Color3.fromRGB(20, 22, 28), Enum.Material.Asphalt)
part("East Road", Vector3.new(390, .2, 28), Vector3.new(0, .06, 0), Color3.fromRGB(20, 22, 28), Enum.Material.Asphalt)

local function building(name, x, z, w, d, h)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = map
    part("Ruined Building", Vector3.new(w,h,d), Vector3.new(x,h/2,z), Color3.fromRGB(24,26,34), Enum.Material.Concrete,m)
    part("Broken Roof", Vector3.new(w+2,1,d+2), Vector3.new(x,h+.5,z), Color3.fromRGB(9,10,15), Enum.Material.Slate,m)
    for side=-1,1,2 do
        for i=-1,1 do
            local win=part("Dark Window",Vector3.new(1,7,6),Vector3.new(x+i*w*.28, h*.58,z+side*(d/2+.1)),Color3.fromRGB(8,10,18),Enum.Material.Glass,m)
            win.Transparency=.2
        end
    end
    return m
end

building("Abandoned Hospital",-95,-90,58,48,30)
building("Old School",95,-95,62,48,25)
building("Apartment Block",-100,95,54,52,38)
building("Market",100,100,62,50,22)
building("Subway Entrance",-165,0,34,30,12)
building("Power Station",165,0,38,34,18)

-- Bell tower: the destination
local tower = Instance.new("Model")
tower.Name = "Bell Tower"
tower.Parent = map
part("Tower Base",Vector3.new(34,42,34),Vector3.new(0,21,-170),Color3.fromRGB(30,27,35),Enum.Material.Slate,tower)
part("Tower Roof",Vector3.new(42,5,42),Vector3.new(0,44,-170),Color3.fromRGB(12,12,18),Enum.Material.Metal,tower)
part("Tower Bell",Vector3.new(8,10,8),Vector3.new(0,36,-170),Color3.fromRGB(115,95,55),Enum.Material.Metal,tower)

-- Spawn courtyard
local spawn=Instance.new("SpawnLocation")
spawn.Name="Echo Spawn"
spawn.Size=Vector3.new(12,1,12)
spawn.Position=Vector3.new(0,1,165)
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Color=Color3.fromRGB(30,35,48)
spawn.Parent=map

-- Five collectible bells, placed around the city
local bellSpots={
    Vector3.new(-145,3,-105), Vector3.new(145,3,-105),
    Vector3.new(-145,3,105), Vector3.new(145,3,105),
    Vector3.new(0,3,0)
}
for i,pos in ipairs(bellSpots) do
    local bell=part("Bell_"..i,Vector3.new(3,4,3),pos,Color3.fromRGB(190,155,75),Enum.Material.Metal)
    bell.Shape=Enum.PartType.Ball
    bell:SetAttribute("BellIndex",i)
    local light=Instance.new("PointLight")
    light.Color=Color3.fromRGB(255,190,90)
    light.Range=5
    light.Brightness=.45
    light.Parent=bell
end

-- Rubble and cover
for i=1,32 do
    local x=math.random(-190,190)
    local z=math.random(-190,190)
    if math.abs(x)>25 and math.abs(z)>25 then
        local h=math.random(2,7)
        part("Rubble",Vector3.new(math.random(3,9),h,math.random(3,9)),Vector3.new(x,h/2,z),Color3.fromRGB(28,29,35),Enum.Material.Concrete)
    end
end

print("ECHO map generated.")
