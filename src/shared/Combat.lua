-- Engine independent deterministic state machine. Dependencies are injected for testing.
local Combat = {}
Combat.__index = Combat

function Combat.new(config, rules, now, ids)
    local c = {}
    for k,v in pairs(config) do c[k] = v end
    local self = setmetatable({c=c, rules=rules, time=now, starts=now+c.Countdown,
        ends=now+c.Countdown+c.RoundTime, phase="Countdown", fighters={},
        events={}, eventSeq=0, actionSeq=0, result=nil}, Combat)
    for i,id in ipairs(ids) do
        self.fighters[i] = {id=id, hp=c.Health, x=0, z=(i==1 and 1 or -1)*c.StartSeparation/2,
            state="Neutral", untilTime=0, moveX=0, moveZ=0, moveAt=now,
            parryReady=0, dodgeReady=0, attack=nil, counterUntil=0}
    end
    return self
end
function Combat:emit(kind, fields)
    self.eventSeq = self.eventSeq + 1
    local e = fields or {}
    e.kind, e.id, e.at = kind, self.eventSeq, self.time
    table.insert(self.events, e)
end
function Combat:drain()
    local events = self.events
    self.events = {}
    return events
end
function Combat:finish(winner, reason)
    if self.phase == "Result" then return end
    self.phase, self.result = "Result", {winner=winner or 0, reason=reason}
    for _,f in ipairs(self.fighters) do f.attack=nil; f.counterUntil=0; f.state="MatchEnd" end
    self:emit("Result", self.result)
end
function Combat:isActive()
    return self.phase == "Fight" or self.phase == "Overtime"
end
function Combat:refresh(f, now)
    if f.state == "Preparing" and now-f.prepareAt >= self.c.PrepareLimit then
        f.state, f.untilTime = "Recovering", f.prepareAt+self.c.PrepareLimit+self.c.CancelRecovery
        self:emit("Expired", {actor=f.id})
    end
    if f.state == "CounterReady" and now > f.counterUntil then
        f.counterUntil=0; f.state="Neutral"
    end
    if f.state ~= "Preparing" and f.state ~= "Committed" and f.state ~= "CounterReady"
        and f.state ~= "MatchEnd" and now >= f.untilTime then f.state="Neutral" end
end
function Combat:input(index, kind, now, data)
    if not self.rules.finite(now) or now < self.time then return false, "time" end
    self:update(now)
    local f = self.fighters[index]
    if not f or not self:isActive() or f.hp <= 0 then return false, "inactive" end
    local c = self.c
    if kind == "Move" then
        if type(data) ~= "table" or not self.rules.finite(data.x) or not self.rules.finite(data.z)
            or math.abs(data.x)>1 or math.abs(data.z)>1 then return false,"vector" end
        f.moveX,f.moveZ = self.rules.unit(data.x,data.z); f.moveAt=now
        return true
    end
    self:refresh(f,now)
    if kind == "Cancel" and (f.state == "Preparing" or f.state == "CounterReady") then
        f.state,f.untilTime,f.counterUntil = "Recovering",now+c.CancelRecovery,0
        self:emit("Cancel",{actor=f.id}); return true
    end
    if kind == "Release" then
        if f.state ~= "Preparing" then return false,"not preparing" end
        local damage,grade = self.rules.grade(now-f.prepareAt,c)
        if damage == 0 then return false,"expired" end
        self.actionSeq=self.actionSeq+1
        local windupStart=now+c.DeliveryLead
        f.attack={id=self.actionSeq, contact=windupStart+c.Windup, damage=damage, grade=grade, counter=false}
        f.state="Committed"
        self:emit("Attack",{actor=f.id,action=f.attack.id,start=windupStart,contact=f.attack.contact,grade=grade})
        return true
    end
    if kind == "Attack" and f.state == "CounterReady" then
        if now > f.counterUntil then return false,"expired counter" end
        f.counterUntil=0; self.actionSeq=self.actionSeq+1
        f.attack={id=self.actionSeq,contact=now+c.CounterWindup,damage=c.CounterDamage,grade="Counter",counter=true}
        f.state="Committed"
        self:emit("Attack",{actor=f.id,action=f.attack.id,start=now,contact=f.attack.contact,grade="Counter"})
        return true
    end
    if f.state ~= "Neutral" and f.state ~= "CounterReady" then return false,"busy" end
    if kind == "Attack" then
        f.state,f.prepareAt,f.counterUntil="Preparing",now,0
        self:emit("Prepare",{actor=f.id}); return true
    elseif kind == "Parry" then
        if now < f.parryReady then return false,"cooldown" end
        f.state,f.parryAt,f.parryReady="Defending",now,now+c.ParryCooldown
        f.untilTime,f.counterUntil=now+c.DefenseRecovery,0
        self:emit("Guard",{actor=f.id}); return true
    elseif kind == "Dodge" then
        if now < f.dodgeReady then return false,"cooldown" end
        local x,z=f.moveX,f.moveZ
        if now-f.moveAt>c.MoveTimeout or x*x+z*z<0.01 then
            local other=self.fighters[3-index]
            x,z=f.x-other.x,f.z-other.z
            local d=math.sqrt(x*x+z*z)
            if d<0.01 then x,z=0,index==1 and 1 or -1 else x,z=x/d,z/d end
        else
            local d=math.sqrt(x*x+z*z); x,z=x/d,z/d
        end
        f.state,f.dodgeAt,f.dodgeReady="Dodging",now,now+c.DodgeCooldown
        f.untilTime,f.counterUntil=now+c.DodgeRecovery,0
        f.dodgeX,f.dodgeZ=x,z
        self:emit("Dodge",{actor=f.id,x=f.x,z=f.z,dx=x,dz=z}); return true
    end
    return false,"unknown"
end
function Combat:outcome(index, attack)
    local a,b=self.fighters[index],self.fighters[3-index]
    local reach=attack.counter and self.c.CounterReach or self.c.Reach
    if (a.x-b.x)^2+(a.z-b.z)^2 > reach^2 then return "Miss",0 end
    if self.rules.evading(attack.contact,b.dodgeAt,self.c) then return "Evade",0 end
    if not attack.counter then
        local defense=self.rules.defense(attack.contact,b.parryAt,self.c)
        if defense=="Parry" then return "Parry",0 end
        if defense=="Block" then return "Block",math.ceil(attack.damage/2) end
    end
    return attack.counter and "Counter" or "Hit",attack.damage
end
function Combat:contacts(now)
    local a,b=self.fighters[1].attack,self.fighters[2].attack
    local batch={}
    if a and b and math.abs(a.contact-b.contact)<=self.c.TradeWindow and math.max(a.contact,b.contact)<=self.ends then
        -- Preserve true contact times; adjudicate the trade atomically after BOTH are due.
        if math.max(a.contact,b.contact)>now+1e-7 then return end
        batch={{index=1,attack=a},{index=2,attack=b}}
    else
        local i=(a and (not b or a.contact<b.contact)) and 1 or 2
        local attack=self.fighters[i].attack
        if attack and attack.contact<=now+1e-7 then batch={{index=i,attack=attack}} end
    end
    for _,entry in ipairs(batch) do
        entry.kind,entry.damage=self:outcome(entry.index,entry.attack)
        self.fighters[entry.index].attack=nil
    end
    for _,entry in ipairs(batch) do
        local f,o=self.fighters[entry.index],self.fighters[3-entry.index]
        f.state,f.untilTime="Recovering",entry.attack.contact+self.c.Recovery
        o.hp=math.max(0,o.hp-entry.damage)
    end
    for _,entry in ipairs(batch) do
        local f,o=self.fighters[entry.index],self.fighters[3-entry.index]
        if entry.kind=="Parry" then
            f.state,f.untilTime="Staggered",now+self.c.ParryStagger
            o.state,o.counterUntil="CounterReady",now+self.c.CounterWindow
        elseif entry.kind=="Hit" or entry.kind=="Counter" then
            o.attack=nil; o.counterUntil=0; o.state="Staggered"
            o.untilTime=math.max(o.untilTime,now+self.c.HitStagger)
        end
        self:emit(entry.kind,{actor=f.id,target=o.id,damage=entry.damage,
            x=(f.x+o.x)/2,z=(f.z+o.z)/2,grade=entry.attack.grade,contact=entry.attack.contact})
    end
    if #batch>0 then
        local f,g=self.fighters[1],self.fighters[2]
        if f.hp==0 or g.hp==0 then
            self:finish(f.hp==g.hp and 0 or (f.hp>g.hp and f.id or g.id),"Knockout")
        elseif self.phase=="Overtime" and f.hp~=g.hp then
            self:finish(f.hp>g.hp and f.id or g.id,"Overtime")
        end
    end
end
function Combat:update(now)
    if now < self.time then return end
    local previous=self.time
    local dt=math.min(now-previous,0.10)
    self.time=now
    if self.phase=="Result" then return end
    if self.phase=="Countdown" then
        if now<self.starts then return end
        self.phase="Fight"; self:emit("Go")
        dt=math.min(dt,math.max(0,now-self.starts))
    end
    -- Timeouts take priority over contacts scheduled beyond the round boundary.
    local effective=math.min(now,self.ends)
    for _,f in ipairs(self.fighters) do
        local dx,dz=0,0
        if f.state=="Dodging" and f.dodgeAt then
            local travel=math.max(0,math.min(effective,f.dodgeAt+self.c.DodgeTravel)-math.max(previous,f.dodgeAt))
            dx,dz=f.dodgeX*travel*self.c.DodgeDistance/self.c.DodgeTravel,f.dodgeZ*travel*self.c.DodgeDistance/self.c.DodgeTravel
        elseif now-f.moveAt <= self.c.MoveTimeout then
            local speed=(f.state=="Neutral" or f.state=="CounterReady") and self.c.MoveSpeed
                or (f.state=="Preparing" and self.c.PrepareSpeed or (f.state=="Recovering" and self.c.RecoverySpeed or 0))
            dx,dz=f.moveX*speed*dt,f.moveZ*speed*dt
        end
        f.x,f.z=self.rules.clampRing(f.x+dx,f.z+dz,self.c.ArenaRadius)
    end
    local f,g=self.fighters[1],self.fighters[2]
    local dx,dz=g.x-f.x,g.z-f.z
    local distance=math.sqrt(dx*dx+dz*dz)
    if distance<self.c.BodySeparation then
        if distance<0.001 then dx,dz,distance=0,1,1 end
        local push=(self.c.BodySeparation-distance)/2
        f.x,f.z=self.rules.clampRing(f.x-dx/distance*push,f.z-dz/distance*push,self.c.ArenaRadius)
        g.x,g.z=self.rules.clampRing(g.x+dx/distance*push,g.z+dz/distance*push,self.c.ArenaRadius)
    end
    self:contacts(effective)
    if self.phase=="Result" then return end
    for _,fighter in ipairs(self.fighters) do self:refresh(fighter,now) end
    if now>=self.ends then
        if f.hp~=g.hp then self:finish(f.hp>g.hp and f.id or g.id,"Timeout")
        elseif self.phase=="Fight" then
            self.phase="Overtime"; self.ends=now+self.c.Overtime; self:emit("Overtime")
        else self:finish(0,"Draw") end
    end
end
function Combat:snapshot()
    local fighters={}
    for i,f in ipairs(self.fighters) do
        fighters[i]={id=f.id,hp=f.hp,x=f.x,z=f.z,state=f.state,untilTime=f.untilTime,
            prepareAt=f.prepareAt,parryAt=f.parryAt,dodgeAt=f.dodgeAt,
            counterUntil=f.counterUntil,parryReady=f.parryReady,dodgeReady=f.dodgeReady,
            attack=f.attack}
    end
    return {time=self.time,starts=self.starts,ends=self.ends,phase=self.phase,result=self.result,
        fighters=fighters,version=self.c.Version}
end
return Combat
