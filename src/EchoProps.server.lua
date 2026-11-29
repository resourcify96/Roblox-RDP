-- ECHO props pack: decorative Part-built reference props from the approved concept sheet.
-- Install as a Script in ServerScriptService after MapGenerator.server.lua.
local Workspace=game:GetService("Workspace")
local map=Workspace:WaitForChild("ECHO_MAP",30)
if not map then warn("[ECHO] Run MapGenerator before EchoProps"); return end
local old=map:FindFirstChild("ECHO_PROPS"); if old then old:Destroy() end
local folder=Instance.new("Folder"); folder.Name="ECHO_PROPS"; folder.Parent=map
local function part(name,size,pos,color,material,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos
 p.Anchored=true; p.Color=color; p.Material=material or Enum.Material.Metal
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 if shape then p.Shape=shape end; p.Parent=folder; return p
end
local iron=Color3.fromRGB(48,50,54)
local brass=Color3.fromRGB(160,125,67)
local fabric=Color3.fromRGB(75,83,68)
local function tableAt(name,pos)
 local m=Instance.new("Model"); m.Name=name; m.Parent=folder
 part("Tabletop",Vector3.new(12,.7,4),pos,iron,Enum.Material.Metal)
 for x=-1,1,2 do for z=-1,1,2 do
  part("TableLeg",Vector3.new(.45,3,.45),pos+Vector3.new(x*5.3,-1.8,z*1.5),iron)
 end end
 return m
end
-- Bell display beside the spawn courtyard
tableAt("Bell Display",Vector3.new(-18,3,150))
for i=1,5 do
 local x=-22+(i-1)*2
 local bell=part("Ancient Bell Prop "..i,Vector3.new(1.2,1.8,1.2),Vector3.new(x,4.2,150),brass,Enum.Material.Metal,Enum.PartType.Ball)
 local ring=part("Bell Handle",Vector3.new(.5,.5,.5),Vector3.new(x,5.25,150),brass,Enum.Material.Metal,Enum.PartType.Ball)
end
-- Sound device, small stone, whistle, med-kit and lantern arranged on a second table
tableAt("Equipment Table",Vector3.new(18,3,150))
local radio=part("Sound Device",Vector3.new(1.4,2.6,.7),Vector3.new(14,4.6,150),Color3.fromRGB(25,34,36),Enum.Material.Metal)
part("Radio Screen",Vector3.new(.9,.6,.08),Vector3.new(14,5.1,149.6),Color3.fromRGB(80,145,145),Enum.Material.Neon)
part("Radio Antenna",Vector3.new(.12,1.5,.12),Vector3.new(14.4,6.5,150),iron,Enum.Material.Metal)
part("Small Stone",Vector3.new(1.8,1.1,1.5),Vector3.new(18,4.2,150),Color3.fromRGB(112,112,102),Enum.Material.Slate,Enum.PartType.Ball)
part("Whistle",Vector3.new(1.6,.35,.5),Vector3.new(21,4.2,150),brass,Enum.Material.Metal)
part("Med Kit",Vector3.new(2.4,1.5,1.6),Vector3.new(25,4.4,150),Color3.fromRGB(105,55,54),Enum.Material.Fabric)
part("Med Kit Cross V",Vector3.new(.35,.9,.12),Vector3.new(25,4.5,149.15),Color3.fromRGB(220,210,190),Enum.Material.SmoothPlastic)
part("Med Kit Cross H",Vector3.new(.9,.35,.12),Vector3.new(25,4.5,149.15),Color3.fromRGB(220,210,190),Enum.Material.SmoothPlastic)
local lantern=part("Decorative Lantern",Vector3.new(1.2,2.3,1.2),Vector3.new(29,4.8,150),brass,Enum.Material.Metal)
local glow=Instance.new("PointLight"); glow.Color=Color3.fromRGB(255,185,90); glow.Range=10; glow.Brightness=.8; glow.Parent=lantern
-- Ornate gate at the clock tower approach
local gx,gz=0,-151
part("Clock Gate Left Post",Vector3.new(1.5,13,1.5),Vector3.new(gx-8,6.5,gz),iron)
part("Clock Gate Right Post",Vector3.new(1.5,13,1.5),Vector3.new(gx+8,6.5,gz),iron)
part("Clock Gate Arch",Vector3.new(18,1.5,1.5),Vector3.new(gx,13,gz),iron)
for x=-6,6,2 do part("Gate Bar",Vector3.new(.35,10,.35),Vector3.new(gx+x,6,gz),brass) end
for x=-7,7,14 do part("Gate Finial",Vector3.new(1.2,1.2,1.2),Vector3.new(gx+x,14,gz),brass,Enum.Material.Metal,Enum.PartType.Ball) end
print("[ECHO] Equipment props and clock tower gate generated.")
