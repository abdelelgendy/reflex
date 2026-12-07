-- The input basis tracks the opponent; the lens and pivot ease independently of controls.
local DuelCamera = {}
DuelCamera.__index = DuelCamera

local function smooth(dt, speed)
    return 1 - math.exp(-dt * speed)
end

function DuelCamera.new()
    return setmetatable({fov = 65, lean = 0, lead = Vector3.zero}, DuelCamera)
end

local function windup(fighter, time)
    local attack = fighter.attack
    if not attack or attack.contact <= time then return 0 end
    local duration = attack.counter and 0.25 or 0.55
    return 1 - math.clamp((attack.contact - time) / duration, 0, 1)
end

function DuelCamera:step(me, other, playerState, rivalState, phase, time, dt, aspect, reduced)
    local delta = Vector3.new(me.X - other.X, 0, me.Z - other.Z)
    local distance = delta.Magnitude
    local away = distance > 0.1 and delta.Unit or self.away or Vector3.zAxis
    self.away = away
    local side = Vector3.new(away.Z, 0, -away.X)
    local rawYaw = math.atan2(away.X, away.Z)
    if self.yaw then
        local turn = math.atan2(math.sin(rawYaw - self.yaw), math.cos(rawYaw - self.yaw))
        self.yaw += math.clamp(turn, -3.5 * dt, 3.5 * dt)
    else
        self.yaw = rawYaw
    end

    local active = phase == "Fight" or phase == "Overtime"
    local incoming, outgoing = 0, 0
    if active and not reduced then
        incoming, outgoing = windup(rivalState, time), windup(playerState, time)
    end
    local close = math.clamp((12 - distance) / 8, 0, 1)
    local focus = me:Lerp(other, 0.47 + 0.09 * (incoming - outgoing))
    local tracking = Vector3.zero
    if active and self.lastCenter and dt > 0 and not reduced then
        local velocity = (me:Lerp(other, 0.47) - self.lastCenter) / dt
        if velocity.Magnitude > 14 then velocity = velocity.Unit * 14 end
        tracking = velocity * 0.09
    end
    self.lastCenter = me:Lerp(other, 0.47)
    self.lead = self.lead:Lerp(tracking, smooth(dt, 8))
    local pressure = math.max(incoming, outgoing)
    local angle = 0.92 + 0.18 * close
    if active and not reduced then angle += math.clamp(self.lead:Dot(side) * 0.13, -0.12, 0.12) end
    self.lean += (angle - self.lean) * (self.pivot and smooth(dt, 6) or 1)
    local viewYaw = self.yaw + self.lean
    local heading = Vector3.new(math.sin(viewYaw), 0, math.cos(viewYaw))
    local fov = reduced and 65 or 65 + math.clamp((distance - 10) * 0.22, 0, 4) - pressure * 2
    self.fov += (fov - self.fov) * smooth(dt, 7)
    local radius = math.max(13.1 - pressure * 0.55, (distance * 0.65 + 4) / math.max(0.35, aspect * 0.58))
    focus += self.lead + Vector3.new(0, 2.65 + pressure * 0.15, 0)
    self.pivot = self.pivot and self.pivot:Lerp(focus, smooth(dt, 12)) or focus
    local desiredEye = self.pivot + heading * radius + Vector3.new(0, 4.55 + math.min(distance * 0.035, 0.8), 0)
    self.eye = self.eye and self.eye:Lerp(desiredEye, smooth(dt, 12)) or desiredEye
    return CFrame.lookAt(self.eye, self.pivot), self.fov, away, side
end

return DuelCamera
