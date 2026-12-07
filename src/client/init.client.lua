local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("ReflexRivals")
local Config=require(shared.Config)
local UI=require(script.UI)
local Rig=require(script.Rig)
local Feedback=require(script.Feedback)
local remotes=shared:WaitForChild("Remotes")
local command=remotes:WaitForChild("Command")
local update=remotes:WaitForChild("Update")
local ui=UI.new(player:WaitForChild("PlayerGui"),Config)
local presentation=Instance.new("Folder");presentation.Name="ReflexPresentation";presentation.Parent=workspace
local feedback=Feedback.new(Config,presentation)
local rigs={}
local snapshot,origin=nil,Vector3.zero
local sequence=0
local attackPointer,attackOrigin,heldAt,cancelGesture=nil,nil,nil,false
local movePointer,moveOrigin=nil,nil
local stickVector=Vector2.zero
local keys={}
local pressed={}
local lastMove=0
local DuelCamera = require(script.DuelCamera)
local duelCamera = DuelCamera.new()
local function aspectOf(camera)
    return camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
end
local function now() return workspace:GetServerTimeNow() end
local function send(kind,extra)
    sequence=sequence+1
    local message=extra or {}
    message.kind=kind;message.seq=sequence;message.matchId=snapshot and snapshot.matchId or nil
    command:FireServer(message)
end
local function pointer(input)
    return input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1
end
local function samePointer(a,b)
    return a and (a==b or (a.UserInputType==Enum.UserInputType.MouseButton1 and b.UserInputType==Enum.UserInputType.MouseButton1))
end
local knobReturn
local function trackStick(input)
    if knobReturn then knobReturn:Cancel(); knobReturn = nil end
    local diameter = math.max(ui.stick.AbsoluteSize.X, 1)
    local travel = math.max(0.1, (1 - ui.knob.AbsoluteSize.X / diameter) * 0.5 - 0.025)
    local offset = Vector2.new(input.Position.X, input.Position.Y) - moveOrigin
    stickVector = offset / (diameter * travel)
    if stickVector.Magnitude > 1 then stickVector = stickVector.Unit end
    ui.knob.Position = UDim2.fromScale(0.5 + stickVector.X * travel, 0.5 + stickVector.Y * travel)
end
local function centerStick(animate)
    if knobReturn then knobReturn:Cancel(); knobReturn = nil end
    local center = UDim2.fromScale(0.5, 0.5)
    if animate and not feedback.low then
        knobReturn = TweenService:Create(ui.knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = center})
        knobReturn:Play()
    else
        ui.knob.Position = center
    end
end
local function resetInputs(cancel)
    if cancel and heldAt then send("Cancel") end
    attackPointer=nil;heldAt=nil;attackOrigin=nil;cancelGesture=false
    movePointer=nil;moveOrigin=nil;stickVector=Vector2.zero;keys={}
    centerStick(false)
    for button in pairs(pressed) do ui:release(button) end
    pressed={}
end
local function beginAttack(input)
    if attackPointer or not snapshot then return end
    local f=snapshot.fighters[snapshot.you]
    if snapshot.phase~="Fight" and snapshot.phase~="Overtime" then return end
    if f.state=="CounterReady" and now()<=f.counterUntil then
        send("Attack"); return
    end
    if f.state~="Neutral" then return end
    attackPointer=input;attackOrigin=Vector2.new(input.Position.X,input.Position.Y);heldAt=now();cancelGesture=false
    ui:press(ui.attack);pressed[ui.attack]=input
    send("Attack")
end
local function releaseAttack()
    if not attackPointer then return end
    send(cancelGesture and "Cancel" or "Release")
    attackPointer=nil;heldAt=nil;cancelGesture=false
    ui:release(ui.attack);pressed[ui.attack]=nil
end
local function actionButton(button,kind)
    button.InputBegan:Connect(function(input)
        if not pointer(input) then return end
        ui:press(button);pressed[button]=input
        send(kind)
    end)
end
ui.attack.InputBegan:Connect(function(input) if pointer(input) then beginAttack(input) end end)
actionButton(ui.parry,"Parry");actionButton(ui.dodge,"Dodge")
for button,kind in pairs({[ui.queue]="Queue",[ui.practice]="Practice",[ui.rematch]="Rematch"}) do
    button.Activated:Connect(function() resetInputs(true);send(kind) end)
end
ui.lowFX.Activated:Connect(function()
    feedback.low=not feedback.low
    ui:setReducedEffects(feedback.low)
    if feedback.low then feedback.freezeUntil=0;feedback.impulse=0 end
    ui.lowFX.Text=feedback.low and "Reduced FX" or "Full FX"
end)
ui.stick.InputBegan:Connect(function(input)
    if not pointer(input) or movePointer then return end
    movePointer=input
    moveOrigin=ui.stick.AbsolutePosition+ui.stick.AbsoluteSize/2
    trackStick(input)
end)
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then beginAttack(input)
    elseif input.UserInputType==Enum.UserInputType.Keyboard then
        keys[input.KeyCode]=true
        if input.KeyCode==Enum.KeyCode.F then send("Parry");ui:press(ui.parry);pressed[ui.parry]=input
        elseif input.KeyCode==Enum.KeyCode.Space then send("Dodge");ui:press(ui.dodge);pressed[ui.dodge]=input
        elseif input.KeyCode==Enum.KeyCode.Escape then resetInputs(true) end
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if movePointer and (input==movePointer or (movePointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        trackStick(input)
    end
    if attackPointer and (input==attackPointer or (attackPointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        cancelGesture=input.Position.Y<attackOrigin.Y-125*ui.scale.Scale
    end
end)
UserInputService.InputEnded:Connect(function(input)
    keys[input.KeyCode]=nil
    if samePointer(attackPointer,input) then releaseAttack() end
    if samePointer(movePointer,input) then
        movePointer=nil;stickVector=Vector2.zero;centerStick(true)
    end
    for button,began in pairs(pressed) do
        if samePointer(began,input) or began.KeyCode==input.KeyCode and input.UserInputType==Enum.UserInputType.Keyboard then
            ui:release(button);pressed[button]=nil
        end
    end
end)
UserInputService.WindowFocusReleased:Connect(function() resetInputs(true);send("Move",{x=0,z=0}) end)

update.OnClientEvent:Connect(function(data)
    if type(data)~="table" or not data.fighters then return end
    local changed=not snapshot or data.matchId~=snapshot.matchId
    if changed then
        resetInputs(false);feedback:clear()
        for _,rig in pairs(rigs) do rig:destroy() end
        rigs={}
        origin=Vector3.new(data.origin.x,0,data.origin.z)
        for index,f in ipairs(data.fighters) do rigs[f.id]=Rig.new(f.id,index==data.you and 1 or 2,presentation) end
        workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable
        local f,o=data.fighters[data.you],data.fighters[3-data.you]
        local start=origin+Vector3.new(f.x,0.5,f.z)
        local opponent=origin+Vector3.new(o.x,0.5,o.z)
        duelCamera = DuelCamera.new()
        local camera = workspace.CurrentCamera
        camera.CFrame, camera.FieldOfView = duelCamera:step(start, opponent, f, o, data.phase, now(), 0, aspectOf(camera), feedback.low)
    end
    snapshot=data
    ui:setSnapshot(data)
    local t=now()
    local me=data.fighters[data.you]
    if heldAt and me.state=="Preparing" then heldAt=me.prepareAt end
    if heldAt and me.state~="Preparing" and me.state~="Neutral" then
        attackPointer=nil;heldAt=nil;cancelGesture=false;ui:release(ui.attack)
    end
    if data.phase=="Result" then resetInputs(false) end
    for _,event in ipairs(data.events or {}) do
        feedback:emit(event,origin,t,data.fighters)
        if event.kind=="Parry" then ui:announce(event.target==me.id and "PERFECT PARRY" or "PARRIED",t)
        elseif event.kind=="Counter" then ui:announce(event.actor==me.id and "COUNTER!" or "COUNTER HIT",t)
        elseif event.kind=="Block" then ui:announce("BLOCK",t)
        elseif event.kind=="Miss" and event.actor==me.id then ui:announce("OUT OF REACH",t)
        elseif event.kind=="Evade" then ui:announce("DODGED",t)
        elseif event.kind=="Hit" and event.grade=="Perfect" and event.actor==me.id then ui:announce("PERFECT STRIKE",t)
        elseif event.kind=="Go" then ui:announce("DUEL!",t)
        elseif event.kind=="Overtime" then ui:announce("OVERTIME",t) end
    end
end)
RunService:BindToRenderStep("ReflexRivalsPresentation",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not snapshot then return end
    local t=now()
    local f,o=snapshot.fighters[snapshot.you],snapshot.fighters[3-snapshot.you]
    for i,fighter in ipairs(snapshot.fighters) do
        rigs[fighter.id]:render(fighter,snapshot.fighters[3-i],origin,t,dt,feedback.freezeUntil)
    end
    local me,other=rigs[f.id].position,rigs[o.id].position
    if me and other then
        local camera=workspace.CurrentCamera
        local desired, fov, away, side = duelCamera:step(me, other, f, o, snapshot.phase, t, dt, aspectOf(camera), feedback.low)
        camera.CameraType=Enum.CameraType.Scriptable
        camera.FieldOfView=fov
        camera.Focus=CFrame.new(duelCamera.pivot)
        local amplitude=feedback.impulse
        desired=desired*CFrame.new(math.sin(t*71)*amplitude,math.cos(t*63)*amplitude*0.6,0)
        camera.CFrame=desired
        local horizontal=(keys[Enum.KeyCode.D] and 1 or 0)-(keys[Enum.KeyCode.A] and 1 or 0)
        local vertical=(keys[Enum.KeyCode.S] and 1 or 0)-(keys[Enum.KeyCode.W] and 1 or 0)
        local v=Vector2.new(horizontal,vertical)
        if v.Magnitude<0.01 then v=stickVector end
        if v.Magnitude>1 then v=v.Unit end
        if t-lastMove>=1/Config.MoveSendRate then
            local movement = side * v.X + away * v.Y
            if movement.Magnitude>1 then movement=movement.Unit end
            send("Move",{x=movement.X,z=movement.Z});lastMove=t
        end
    end
    if heldAt and t-heldAt>=Config.PrepareLimit then
        send("Cancel");heldAt=nil;attackPointer=nil;cancelGesture=false;ui:release(ui.attack)
    end
    ui:step(t,heldAt,cancelGesture)
    feedback:step(t,dt)
end)
send("Hello")
print("Reflex Rivals M1 client ready. LMB: hold/release; F: parry; Space: dodge; WASD: move.")
