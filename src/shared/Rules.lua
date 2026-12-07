-- Pure functions, shared by the server, HUD, and boundary tests.
local Rules = {}
local EPS = 1e-7
function Rules.finite(n)
    return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end
function Rules.grade(seconds, c)
    if not Rules.finite(seconds) or seconds < 0 or seconds >= c.PrepareLimit - EPS then
        return 0, "Expired"
    end
    if seconds >= c.PerfectMin - EPS and seconds <= c.PerfectMax + EPS then
        return c.PerfectDamage, "Perfect"
    end
    if seconds >= c.GoodMin - EPS and seconds <= c.GoodMax + EPS then
        return c.GoodDamage, "Good"
    end
    return c.WeakDamage, "Weak"
end
function Rules.defense(contact, parryAt, c)
    if not parryAt then return "Hit" end
    local d = contact - parryAt
    if d < -EPS then return "Hit" end
    if d <= c.ParryWindow + EPS then return "Parry" end
    if d <= c.BlockWindow + EPS then return "Block" end
    return "Hit"
end
function Rules.evading(contact, dodgeAt, c)
    if not dodgeAt then return false end
    local d = contact - dodgeAt
    return d >= c.EvadeStart - EPS and d <= c.EvadeEnd + EPS
end
function Rules.unit(x, z)
    local length = math.sqrt(x*x + z*z)
    if length > 1 then return x/length, z/length end
    return x,z
end
function Rules.clampRing(x, z, radius)
    local d = math.sqrt(x*x + z*z)
    if d > radius then return x*radius/d, z*radius/d end
    return x,z
end
return Rules
