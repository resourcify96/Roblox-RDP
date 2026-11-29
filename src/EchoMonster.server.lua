-- ECHO V3 articulated blind monster. Put this Script in ServerScriptService.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local PathfindingService=game:GetService("PathfindingService")
local Workspace=game:GetService("Workspace")
local signal=ReplicatedStorage:WaitForChild("EchoNoiseSignal",30)
if not signal then warn("EchoNoiseSignal missing; enable EchoGameplay first"); return end
local old=Workspace:FindFirstChild("The Echo Hunter"); if old then old:Destroy() end
local model=Instance.new("Model"); model.Name="The Echo Hunter"; model:SetAttribute("Blind",true); model.Parent=Workspace
local function part(n,s,p,c,shape)
 local x=Instance.new("Part"); x.Name=n; x.Size=s; x.Position=p; x.Color=c; x.Material=Enum.Material.Slate; x.Shape=shape or Enum.PartType.Block; x.CanCollide=false; x.Massless=true; x.Parent=model; return x
end
local root=part("HumanoidRootPart",Vector3.new(3,5,2),Vector3.new(0,5,-35),Color3.new(0,0,0)); root.Transparency=1; root.Massless=false; root.CanCollide=true
local torso=part("Torso",Vector3.new(3.2,4.2,1.8),root.Position,Color3.fromRGB(14,15,20))
local head=part("BlindHead",Vector3.new(2.5,2.4,2.3),root.Position+Vector3.new(0,3,0),Color3.fromRGB(5,6,10),Enum.PartType.Ball)
local jaw=part("Jaw",Vector3.new(1.8,.65,1.4),head.Position+Vector3.new(0,-.9,-.3),Color3.fromRGB(18,19,24))
local parts={}
for _,side in ipairs({-1,1}) do
 local arm=part(side<0 and "LeftArm" or "RightArm",Vector3.new(.9,3.7,1),root.Position+Vector3.new(side*2,1,0),Color3.fromRGB(12,13,18))
 local hand=part(side<0 and "LeftClaw" or "RightClaw",Vector3.new(1.1,1.1,1.1),arm.Position+Vector3.new(0,-2,0),Color3.fromRGB(4,5,8),Enum.PartType.Ball)
 local leg=part(side<0 and "LeftLeg" or "RightLeg",Vector3.new(1.1,3.4,1.2),root.Position+Vector3.new(side*.8,-3,0),Color3.fromRGB(17,18,23))
 local foot=part(side<0 and "LeftFoot" or "RightFoot",Vector3.new(1.2,.7,1.7),leg.Position+Vector3.new(0,-1.8,-.2),Color3.fromRGB(5,6,9))
 parts[#parts+1]={arm=arm,hand=hand,leg=leg,foot=foot,side=side}
end
local function joint(n,p0,p1,c0,c1)
 local j=Instance.new("Motor6D"); j.Name=n; j.Part0=p0; j.Part1=p1; j.C0=c0; j.C1=c1 or CFrame.new(); j.Parent=p0; return j
end
local rootJ=joint("Root",root,torso,CFrame.new())
local neck=joint("Neck",torso,head,CFrame.new(0,2.8,0))
local jawJ=joint("JawJoint",head,jaw,CFrame.new(0,-.8,-.45))
local joints={}
for _,v in ipairs(parts) do
 local s=v.side
 joints[#joints+1]={leg=joint("Hip",torso,v.leg,CFrame.new(s*.8,-1.8,0),CFrame.new(0,1.4,0)),arm=joint("Shoulder",torso,v.arm,CFrame.new(s*1.7,1.5,0),CFrame.new(0,1.7,0)),hand=joint("Wrist",v.arm,v.hand,CFrame.new(0,-1.8,0)),foot=joint("Ankle",v.leg,v.foot,CFrame.new(0,-1.7,0))}
end
local blind=part("SealedEyeBand",Vector3.new(2.2,.5,.2),head.Position+Vector3.new(0,.2,-1.1),Color3.fromRGB(1,1,2))
joint("Blindfold",head,blind,CFrame.new(0,.2,-1.05))
local hum=Instance.new("Humanoid"); hum.WalkSpeed=10; hum.MaxHealth=999; hum.Health=999; hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.Parent=model
model.PrimaryPart=root
for _,v in ipairs(model:GetDescendants()) do if v:IsA("BasePart") then pcall(function() v:SetNetworkOwner(nil) end) end end
local target,lastNoise,state=nil,0,"Listen"
local function setState(s) state=s; model:SetAttribute("State",s) end
signal.Event:Connect(function(pos,strength)
 if typeof(pos)=="Vector3" then target=pos; lastNoise=os.clock(); if strength>=25 then setState("Chase") end end
end)
local function nearby()
 local best,dist=nil,8
 for _,p in ipairs(Players:GetPlayers()) do
  local ch=p.Character; local r=ch and ch:FindFirstChild("HumanoidRootPart"); local h=ch and ch:FindFirstChildOfClass("Humanoid")
  if r and h and h.Health>0 then local d=(r.Position-root.Position).Magnitude; if d<dist then best,dist=p,d end end
 end
 return best
end
task.spawn(function()
 while model.Parent do
  task.wait(.45)
  local p=nearby()
  if p and p.Character then
   local r=p.Character:FindFirstChild("HumanoidRootPart"); local h=p.Character:FindFirstChildOfClass("Humanoid")
   if r then target=r.Position; setState("Attack"); hum.WalkSpeed=16; hum:MoveTo(r.Position); if h then h:TakeDamage(12) end end
  elseif target and os.clock()-lastNoise<20 then
   local d=(target-root.Position).Magnitude; setState(d>28 and "Chase" or "Listen"); hum.WalkSpeed=d>28 and 14 or 9
   local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=7,AgentCanJump=true})
   local ok=pcall(function() path:ComputeAsync(root.Position,target) end)
   if ok and path.Status==Enum.PathStatus.Success and path:GetWaypoints()[2] then hum:MoveTo(path:GetWaypoints()[2].Position) else hum:MoveTo(target) end
   if d<7 then setState("Ambush"); task.wait(1); target=nil end
  else setState("Listen"); hum.WalkSpeed=7; hum:MoveTo(root.Position) end
 end
end)
local t=0
RunService.Heartbeat:Connect(function(dt)
 t+=dt; local moving=hum.MoveDirection.Magnitude>.08; local speed=state=="Chase" and 10 or 6
 local swing=moving and math.sin(t*speed) or 0; local lean=state=="Chase" and -.3 or (state=="Ambush" and -.5 or -.1)
 rootJ.Transform=CFrame.Angles(lean+math.abs(swing)*.04,0,0)
 neck.Transform=CFrame.Angles(state=="Attack" and -.25 or .08, state=="Listen" and math.sin(t)*.25 or 0,0)
 jawJ.Transform=CFrame.Angles(state=="Attack" and math.max(0,math.sin(t*8))*.5 or 0,0,0)
 for _,j in ipairs(joints) do
  j.leg.Transform=CFrame.Angles(swing*.65*j.Part0.CFrame.RightVector.X,0,0)
  j.arm.Transform=CFrame.Angles((state=="Chase" and -.7 or -.3)-swing*.25,0,j.Part0.CFrame.RightVector.X*.08)
  j.hand.Transform=CFrame.Angles(.15,0,0)
  j.foot.Transform=CFrame.Angles(-swing*.15,0,0)
 end
end)
print("[ECHO] V3 blind articulated monster spawned.")
