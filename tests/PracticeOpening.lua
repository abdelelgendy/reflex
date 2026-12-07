-- Advances the real practice controller and combat engine together, as Heartbeat does.
return function(check, config, rules, Combat)
    local server = game:GetService("ServerScriptService"):WaitForChild("ReflexRivalsServer")
    local Bot = require(server:WaitForChild("Bot"))
    local function match(createdAt)
        local engine = Combat.new(config, rules, createdAt, {101, 202})
        return engine, Bot.new()
    end
    local function tick(engine, bot, sinceGo)
        local now = engine.starts + sinceGo
        engine:update(now)
        bot:update(engine, now)
        return engine:drain()
    end

    check("Practice gives the player the first approach after GO", function()
        local e, bot = match(0)
        local startZ = e.fighters[2].z
        tick(e, bot, -0.15)
        tick(e, bot, 0)
        tick(e, bot, 0.99)
        assert(e.fighters[2].z == startZ and e.fighters[2].moveZ == 0)
        tick(e, bot, 1.01)
        assert(e.fighters[2].moveZ > 0)
    end)

    check("Practice opener is a slow legal strike and later timing returns to normal", function()
        local e, bot = match(0)
        e.fighters[1].z, e.fighters[2].z = 2.5, -2.5
        local prepares, releases = {}, {}
        for step = 0, 900 do
            for _, event in ipairs(tick(e, bot, step / 100)) do
                if event.kind == "Prepare" then table.insert(prepares, event.at) end
                if event.kind == "Attack" then table.insert(releases, event.at) end
            end
        end
        assert(#prepares >= 2 and #releases >= 2)
        assert(math.abs(prepares[1] - e.starts - 3) < 0.011)
        local firstHold = releases[1] - prepares[1]
        assert(firstHold >= 0.799 and firstHold < 0.811)
        local nextHold = releases[2] - prepares[2]
        assert(nextHold >= 0.299 and nextHold < 0.791)
        assert(prepares[2] >= releases[1] + 0.999)
    end)

    check("A player strike that spans the opening is allowed to resolve", function()
        local e, bot = match(0)
        e.fighters[1].z, e.fighters[2].z = 2.5, -2.5
        tick(e, bot, 2.445)
        assert(e:input(1, "Attack", e.starts + 2.445))
        assert(e:input(1, "Release", e.starts + 2.995))
        local contact = e.fighters[1].attack.contact
        -- The bot first observes the committed player strike after the grace boundary.
        tick(e, bot, 3.01)
        assert(e.fighters[2].state == "Neutral")
        tick(e, bot, contact - e.starts + 0.001)
        assert(e.fighters[2].hp == config.Health - config.PerfectDamage)
        tick(e, bot, contact - e.starts + config.Recovery + 0.001)
        assert(e.fighters[2].state == "Preparing")
    end)

    check("Each practice rematch restarts the opening from its own GO", function()
        for _, createdAt in ipairs({0, 120}) do
            local e, bot = match(createdAt)
            e.fighters[1].z, e.fighters[2].z = 2.5, -2.5
            tick(e, bot, 2.99)
            assert(e.fighters[2].state == "Neutral")
            tick(e, bot, 3.01)
            assert(e.fighters[2].state == "Preparing")
            e:finish(101, "Test")
            tick(e, bot, 5)
            assert(e.fighters[2].state == "MatchEnd")
        end
    end)
end
