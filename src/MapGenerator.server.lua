-- ECHO (صدى) V2: Part-built dark city inspired by the approved concept sheet.
-- Install as a Script in ServerScriptService. No external models/assets required.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local old = Workspace:FindFirstChild("ECHO_MAP")
if old then old:Destroy() end
local map = Instance.new("Folder")
map.Name = "ECHO_MAP"
map.Parent = Workspace

Lighting.ClockTime = 0.2
Lighting.Brightness = 0.35
Lighting.Ambient = Color3.fromRGB(12, 14, 22)
Lighting.OutdoorAmbient = Color3.fromRGB(7, 9, 16)
Lighting.FogColor = Color3.fromRGB(13, 17, 25)
Lighting.FogStart = 22
Lighting.FogEnd = 190
Lighting.GlobalShadows = true

local C = {
 ground=Color3.fromRGB(13,15,19), road=Color3.fromRGB(25,27,32),
 wall=Color3.fromRGB(39,42,48), dark=Color3.fromRGB(17,19,25),
 trim=Color3.fromRGB(65,68,72), glass=Color3.fromRGB(7,13,19),
 rust=Color3.fromRGB(74,48,39), amber=Color3.fromRGB(190,145,75),
 red=Color3.fromRGB(115,35,40)
}
local function part(parent,name,size,pos,color,material,shape)
 local p=Instance.new("Part")
 p.Name=name; p.Size=size; p.Position=pos; p.Anchored=true
 p.Color=color; p.Material=material or Enum.Material.Concrete
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 if shape then p.Shape=shape end
 p.Parent=parent or map
 return p
end
local function model(name)
 local m=Instance.new("Model"); m.Name=name; m.Parent=map; return m
end
part(map,"City Ground",Vector3.new(440,2,440),Vector3.new(0,-1,0),C.ground,Enum.Material.Asphalt)
part(map,"North Road",Vector3.new(30,.25,410),Vector3.new(0,.05,0),C.road,Enum.Material.Asphalt)
part(map,"East Road",Vector3.new(410,.25,30),Vector3.new(0,.06,0),C.road,Enum.Material.Asphalt)
-- Sidewalks and road markings
for _,z in ipairs({-22,22}) do part(map,"Stone Sidewalk",Vector3.new(410,.5,5),Vector3.new(0,.15,z),C.trim,Enum.Material.Concrete) end
for z=-180,180,24 do
 part(map,"Faded Road Mark",Vector3.new(1,.08,9),Vector3.new(0,.22,z),Color3.fromRGB(80,75,65),Enum.Material.Concrete)
end

local function building(name,x,z,w,d,h,accent)
 local m=model(name)
 part(m,"Main Structure",Vector3.new(w,h,d),Vector3.new(x,h/2,z),C.wall)
 part(m,"Foundation",Vector3.new(w+2,2,d+2),Vector3.new(x,1,z),C.dark,Enum.Material.Slate)
 part(m,"Roof Slab",Vector3.new(w+2,1.5,d+2),Vector3.new(x,h+.75,z),C.dark,Enum.Material.Slate)
 -- Front facade faces toward the central road (negative Z)
 part(m,"Facade Header",Vector3.new(w,2,.8),Vector3.new(x,h-3,z-d/2-.45),accent or C.trim,Enum.Material.Concrete)
 for floor=1,math.max(1,math.floor(h/10)) do
  for col=-1,1 do
   local wx=x+col*(w*.29)
   local wy=5+floor*8
   local win=part(m,"Boarded Window",Vector3.new(w*.17,4,.35),Vector3.new(wx,wy,z-d/2-.55),C.glass,Enum.Material.Glass)
   win.Transparency=.12
   part(m,"Window Sill",Vector3.new(w*.19,.35,.7),Vector3.new(wx,wy-2.2,z-d/2-.65),C.rust,Enum.Material.Metal)
  end
 end
 -- Door and steps
 part(m,"Entrance Door",Vector3.new(5,8,.5),Vector3.new(x,4,z-d/2-.65),C.dark,Enum.Material.Metal)
 part(m,"Door Step",Vector3.new(8,.7,3),Vector3.new(x,.4,z-d/2-1.5),C.trim)
 for _,side in ipairs({-1,1}) do
  part(m,"Corner Pillar",Vector3.new(1.5,h-2,1.5),Vector3.new(x+side*(w/2-1),h/2,z-d/2-.4),C.dark,Enum.Material.Concrete)
 end
 return m
end

building("Abandoned Hospital",-105,-105,66,52,34,Color3.fromRGB(65,75,79))
building("Police Station",105,-105,62,48,30,Color3.fromRGB(65,70,77))
building("Old School",-105,105,68,54,26,Color3.fromRGB(70,69,61))
building("Abandoned Store",105,105,64,48,22,Color3.fromRGB(72,53,52))
building("Apartment Ruins",-178,8,42,55,38)
building("Power Station",178,8,44,50,25)
building("Small Corner Shop",0,95,42,34,17)

-- Hospital cross, police sign and store sign: simple readable geometry, no texture assets.
local function sign(name,pos,size,color)
 local p=part(map,name,size,pos,color,Enum.Material.Neon)
 p.CanCollide=false
 local light=Instance.new("PointLight"); light.Color=color; light.Range=13; light.Brightness=.45; light.Parent=p
 return p
end
sign("Hospital Cross Vertical",Vector3.new(2,9,.7),Vector3.new(-105,25,-132),Color3.fromRGB(160,35,43))
sign("Hospital Cross Horizontal",Vector3.new(9,2,.7),Vector3.new(-105,25,-132),Color3.fromRGB(160,35,43))
sign("Police Beacon",Vector3.new(8,1,.7),Vector3.new(105,25,-130),Color3.fromRGB(80,115,150))
sign("Store Neon",Vector3.new(13,1,.7),Vector3.new(105,17,80),Color3.fromRGB(170,48,65))

-- Clock tower destination
local tower=model("Clock Tower")
part(tower,"Tower Body",Vector3.new(30,55,30),Vector3.new(0,27.5,-180),C.wall,Enum.Material.Slate)
part(tower,"Upper Gallery",Vector3.new(36,3,36),Vector3.new(0,55,-180),C.dark,Enum.Material.Metal)
part(tower,"Clock Housing",Vector3.new(25,18,25),Vector3.new(0,66,-180),C.trim,Enum.Material.Slate)
part(tower,"Clock Face",Vector3.new(14,14,.6),Vector3.new(0,67,-167),Color3.fromRGB(180,174,150),Enum.Material.SmoothPlastic)
part(tower,"Clock Hand Vertical",Vector3.new(.35,5,.8),Vector3.new(0,68,-166.5),C.dark,Enum.Material.Metal)
part(tower,"Clock Hand Horizontal",Vector3.new(4,.35,.8),Vector3.new(1.7,67,-166.5),C.dark,Enum.Material.Metal)
part(tower,"Pointed Roof",Vector3.new(21,10,21),Vector3.new(0,80,-180),C.dark,Enum.Material.Metal)
part(tower,"Tower Bell",Vector3.new(5,6,5),Vector3.new(0,73,-180),C.amber,Enum.Material.Metal,Enum.PartType.Ball)

-- Narrow alley set dressing
for i=0,5 do
 local z=-45+i*14
 part(map,"Alley Pipe",Vector3.new(.7,15,.7),Vector3.new(145,7.5,z),C.rust,Enum.Material.Metal)
 part(map,"Alley Overhead Beam",Vector3.new(13,.5,.5),Vector3.new(139,14,z),C.dark,Enum.Material.Metal)
end
for i=1,16 do
 local x=math.random(-195,195); local z=math.random(-195,195)
 if math.abs(x)>35 and math.abs(z)>35 then
  local h=math.random(1,4)
  part(map,"Street Debris",Vector3.new(math.random(2,6),h,math.random(2,6)),Vector3.new(x,h/2,z),C.trim,Enum.Material.Concrete)
 end
end

local spawn=Instance.new("SpawnLocation")
spawn.Name="Echo Spawn"; spawn.Size=Vector3.new(12,1,12)
spawn.Position=Vector3.new(0,1,165); spawn.Anchored=true
spawn.Neutral=true; spawn.Duration=0; spawn.Color=C.trim; spawn.Parent=map

-- Five collectible bells; prompts are added by EchoGameplay.server.lua.
local bellSpots={
 Vector3.new(-145,3,-105),Vector3.new(145,3,-105),
 Vector3.new(-145,3,105),Vector3.new(145,3,105),Vector3.new(0,3,0)
}
for i,pos in ipairs(bellSpots) do
 local bell=part(map,"Bell_"..i,Vector3.new(2.5,3.2,2.5),pos,C.amber,Enum.Material.Metal,Enum.PartType.Ball)
 bell:SetAttribute("BellIndex",i)
 local ring=part(map,"Bell_Ring_"..i,Vector3.new(3.5,.35,3.5),pos+Vector3.new(0,1.8,0),C.amber,Enum.Material.Metal,Enum.PartType.Cylinder)
 ring.CanCollide=false
 local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,190,105); light.Range=7; light.Brightness=.55; light.Parent=bell
end
print("[ECHO] V2 dark city generated: hospital, police, school, store, alleys and clock tower.")
