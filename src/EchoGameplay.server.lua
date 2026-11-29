-- ECHO gameplay prototype: bells, sound reveals, timer, blind hunter and learned sound hotspots.
-- Install as a Script in ServerScriptService alongside MapGenerator.server.lua.

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Workspace=game:GetService("Workspace")
local ReplicatedStorage=game:GetService("ReplicatedStorage")

local ROUND_SECONDS=420
local REQUIRED_BELLS=5
local collected=0
local timeLeft=ROUND_SECONDS
local hotspots={}
local lastPositions={}
local lastStep={}
local hunterTarget=nil
local roundEnded=false

local function announce(message)
    local event=ReplicatedStorage:FindFirstChild("EchoAnnouncement")
    if event then event:FireAllClients(message) end
    print("[ECHO] "..message)
end

local function makeEvent(name)
    local e=ReplicatedStorage:FindFirstChild(name)
    if not e then e=Instance.new("RemoteEvent"); e.Name=name; e.Parent=ReplicatedStorage end
    return e
end
local soundEvent=makeEvent("EchoSound")
local announceEvent=makeEvent("EchoAnnouncement")
local roleEvent=makeEvent("EchoRole")

local roles={"Scout","Decoy","Silent","Medic"}
local roleNames={Scout="الكشّاف",Decoy="المشتت",Silent="الصامت",Medic="المسعف"}

local function assignRoles()
    local list=Players:GetPlayers()
    table.sort(list,function(a,b) return a.UserId<b.UserId end)
    for i,p in ipairs(list) do
        local role=roles[((i-1)%#roles)+1]
        p:SetAttribute("EchoRole",role)
        roleEvent:FireClient(p,role,roleNames[role])
    end
end

local function pulse(position,radius)
    local orb=Instance.new("Part")
    orb.Name="SoundWave"
    orb.Shape=Enum.PartType.Ball
    orb.Anchored=true
    orb.CanCollide=false
    orb.CanTouch=false
    orb.Material=Enum.Material.Neon
    orb.Color=Color3.fromRGB(95,190,255)
    orb.Transparency=.72
    orb.Size=Vector3.new(2,2,2)
    orb.Position=position
    orb.Parent=Workspace
    task.spawn(function()
        for n=1,12 do
            if not orb.Parent then break end
            local s=2+(radius*2)*(n/12)
            orb.Size=Vector3.new(s,s,s)
            orb.Transparency=.72+(n/12)*.27
            task.wait(.08)
        end
        orb:Destroy()
    end)
end

local function recordSound(position,strength,source)
    pulse(position,math.clamp(strength,8,45))
    table.insert(hotspots,1,{position=position,score=strength,stamp=os.clock()})
    while #hotspots>12 do table.remove(hotspots) end
    soundEvent:FireAllClients(position,strength,source or "sound")
    hunterTarget=position
end

-- Assign role on join and expose simple role gear prompts.
Players.PlayerAdded:Connect(function(player)
    task.wait(1)
    assignRoles()
    player.CharacterAdded:Connect(function(character)
        task.wait(1)
        local root=character:FindFirstChild("HumanoidRootPart")
        if root then lastPositions[player]=root.Position end
    end)
end)
Players.PlayerRemoving:Connect(function(p)
    lastPositions[p]=nil
    lastStep[p]=nil
end)
assignRoles()

-- Bell pickup prompts
task.spawn(function()
    local map=Workspace:WaitForChild("ECHO_MAP",20)
    if not map then warn("ECHO_MAP missing; run map generator first"); return end
    for _,bell in ipairs(map:GetChildren()) do
        if bell:IsA("BasePart") and bell.Name:match("^Bell_") then
            local prompt=Instance.new("ProximityPrompt")
            prompt.ActionText="اجمع الجرس"
            prompt.ObjectText="جرس صدى"
            prompt.HoldDuration=1
            prompt.MaxActivationDistance=10
            prompt.Parent=bell
            prompt.Triggered:Connect(function(player)
                if bell:GetAttribute("Collected") or roundEnded then return end
                bell:SetAttribute("Collected",true)
                collected+=1
                recordSound(bell.Position,18,"bell")
                bell:Destroy()
                announce("تم جمع جرس "..collected.."/"..REQUIRED_BELLS)
                if collected>=REQUIRED_BELLS then
                    announce("اجمعتم الأجراس الخمسة! توجهوا إلى برج المدينة.")
                end
            end)
        end
    end
end)

-- Movement makes sound; Silent role has a much smaller radius.
RunService.Heartbeat:Connect(function()
    for _,p in ipairs(Players:GetPlayers()) do
        local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health>0 then
            local old=lastPositions[p]
            local now=root.Position
            if old and (Vector3.new(now.X,0,now.Z)-Vector3.new(old.X,0,old.Z)).Magnitude>1.7 then
                if os.clock()-(lastStep[p] or 0)>1.15 then
                    lastStep[p]=os.clock()
                    local role=p:GetAttribute("EchoRole")
                    recordSound(now,role=="Silent" and 7 or 15,"footstep")
                end
            end
            lastPositions[p]=now
        end
    end
end)

-- Blind hunter: follows sound positions, then favors places where the team made repeated noise.
local hunter=Instance.new("Model")
hunter.Name="The Echo Hunter"
hunter.Parent=Workspace
local body=Instance.new("Part")
body.Name="HumanoidRootPart"
body.Size=Vector3.new(5,8,4)
body.Position=Vector3.new(0,5,-35)
body.Anchored=false
body.CanCollide=true
body.Color=Color3.fromRGB(5,5,8)
body.Material=Enum.Material.Slate
body.Parent=hunter
local head=Instance.new("Part")
head.Name="Head"
head.Size=Vector3.new(4,3,4)
head.Position=body.Position+Vector3.new(0,5,0)
head.Anchored=false
head.Color=Color3.fromRGB(8,8,12)
head.Material=Enum.Material.Slate
head.Parent=hunter
local weld=Instance.new("WeldConstraint"); weld.Part0=body; weld.Part1=head; weld.Parent=body
local hum=Instance.new("Humanoid")
hum.WalkSpeed=12
hum.MaxHealth=100
hum.Parent=hunter
hunter.PrimaryPart=body

task.spawn(function()
    while not roundEnded do
        task.wait(1.2)
        local target=hotspots[1]
        -- After enough noise history, sometimes revisit the strongest recent hotspot.
        if #hotspots>=4 and math.random()<.28 then
            local best=hotspots[1]
            for _,spot in ipairs(hotspots) do
                if spot.score>best.score then best=spot end
            end
            target=best
        end
        if target and body.Parent then
            hum:MoveTo(target.position)
        end
    end
end)

-- Round timer and tower victory check
task.spawn(function()
    announce("أهلاً بكم في صدى. اجمعوا 5 أجراس واهربوا إلى البرج!")
    while timeLeft>0 and not roundEnded do
        task.wait(1)
        timeLeft-=1
        if collected>=REQUIRED_BELLS then
            local towerPos=Vector3.new(0,20,-170)
            for _,p in ipairs(Players:GetPlayers()) do
                local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if root and (root.Position-towerPos).Magnitude<24 then
                    roundEnded=true
                    announce("نجح الفريق! هربتم من المدينة.")
                    return
                end
            end
        end
    end
    if not roundEnded then
        roundEnded=true
        announce("انتهى الوقت! المدينة ابتلعت أصواتكم.")
    end
end)

print("ECHO gameplay prototype started.")
