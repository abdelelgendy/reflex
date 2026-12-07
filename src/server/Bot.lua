local Bot={}
Bot.__index=Bot
function Bot.new()
    return setmetatable({random=Random.new(),nextAttack=0,seenAttack=0,reactAt=nil,releaseAt=nil},Bot)
end
function Bot:update(engine,now)
    if not engine:isActive() then return end
    local f,o=engine.fighters[2],engine.fighters[1]
    local dx,dz=o.x-f.x,o.z-f.z
    local distance=math.sqrt(dx*dx+dz*dz)
    local mx,mz=0,0
    if distance>5.3 then mx,mz=dx/distance,dz/distance end
    engine:input(2,"Move",now,{x=mx,z=mz})
    -- Reads only the same committed wind-up revealed to the player.
    if o.attack and o.attack.id~=self.seenAttack and now>=o.attack.contact-engine.c.Windup then
        self.seenAttack=o.attack.id
        if self.random:NextNumber()<0.48 then
            self.reactAt=math.max(now+0.18,o.attack.contact-self.random:NextNumber(0.06,0.24))
        end
    end
    if self.reactAt and now>=self.reactAt then
        engine:input(2,"Parry",now); self.reactAt=nil
    end
    if f.state=="CounterReady" then
        engine:input(2,"Attack",now)
    elseif f.state=="Preparing" and self.releaseAt and now>=self.releaseAt then
        engine:input(2,"Release",now); self.releaseAt=nil
        self.nextAttack=now+self.random:NextNumber(1.0,1.8)
    elseif f.state=="Neutral" and now>=self.nextAttack and distance<6.7 and not self.reactAt then
        if engine:input(2,"Attack",now) then self.releaseAt=now+self.random:NextNumber(0.30,0.78) end
    end
end
return Bot
