local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local shared=ReplicatedStorage:WaitForChild("ReflexRivals")
local Config=require(shared.Config)
local Rules=require(shared.Rules)
local Combat=require(shared.Combat)
local World=require(script.World)
local Bot=require(script.Bot)
Players.CharacterAutoLoads=false

local remotes=Instance.new("Folder"); remotes.Name="Remotes"; remotes.Parent=shared
local command=Instance.new("RemoteEvent"); command.Name="Command"; command.Parent=remotes
local update=Instance.new("RemoteEvent"); update.Name="Update"; update.Parent=remotes
local matches,playerMatches,clients,queue={}, {}, {}, {}
local nextMatch=0
local function now() return workspace:GetServerTimeNow() end
local function dequeue(player)
    for i=#queue,1,-1 do if queue[i]==player then table.remove(queue,i) end end
end
local function flush(match,force)
    local events=match.engine:drain()
    local t=now()
    if not force and #events==0 and t-match.sentAt<1/Config.SnapshotRate then return end
    match.sentAt=t
    local snapshot=match.engine:snapshot()
    snapshot.matchId=match.id; snapshot.origin={x=match.origin.X,z=match.origin.Z}
    snapshot.mode=match.bot and "Practice" or "Duel"
    snapshot.names=match.names; snapshot.events=events
    for i,player in ipairs(match.players) do
        if player.Parent==Players then
            snapshot.you=match.engine.fighters[1].id==player.UserId and 1 or 2
            snapshot.queued=table.find(queue,player)~=nil
            snapshot.rematch=match.rematch[player.UserId]==true
            update:FireClient(player,snapshot)
        end
    end
end
local function destroyIfUnused(match)
    if #match.players==0 then
        matches[match.id]=nil; match.world:Destroy()
    end
end
local function detach(player,reason)
    local match=playerMatches[player]
    if not match then return end
    local opponent
    for _,p in ipairs(match.players) do if p~=player then opponent=p end end
    if opponent then
        match.engine:finish(match.engine.phase=="Countdown" and 0 or opponent.UserId,reason or "Opponent left")
        flush(match,true)
    end
    for i=#match.players,1,-1 do if match.players[i]==player then table.remove(match.players,i) end end
    playerMatches[player]=nil
    destroyIfUnused(match)
end
local function createMatch(players)
    for _,p in ipairs(players) do detach(p,"New match"); dequeue(p) end
    nextMatch=nextMatch+1
    -- Reuse free slots: long sessions do not drift into huge floating-point coordinates.
    local slot=0
    while true do
        local used=false
        for _,m in pairs(matches) do if m.slot==slot then used=true; break end end
        if not used then break end
        slot=slot+1
    end
    local origin=Vector3.new(slot*52,0,0)
    -- Studio can give the first test player a negative ID. Keep the bot distinct.
    local opponentId = players[2] and players[2].UserId or math.min(-1, players[1].UserId - 1)
    local ids={players[1].UserId,opponentId}
    local m={id=nextMatch,slot=slot,origin=origin,players=players,names={players[1].DisplayName,
        players[2] and players[2].DisplayName or "SPARRING BOT"},rematch={},sentAt=0}
    m.engine=Combat.new(Config,Rules,now(),ids)
    m.world=World.create(origin,m.id)
    if #players==1 then m.bot=Bot.new() end
    matches[m.id]=m
    for _,p in ipairs(players) do playerMatches[p]=m end
    flush(m,true)
    return m
end
local function validEnvelope(player,payload,t)
    if type(payload)~="table" then return false end
    local count=0
    for key in pairs(payload) do
        count=count+1
        if count>6 or (key~="kind" and key~="seq" and key~="matchId" and key~="x" and key~="z") then return false end
    end
    if type(payload.kind)~="string" or #payload.kind>20 then return false end
    local state=clients[player]
    if not state then state={seq=0,tokens=Config.RemoteBurst,last=t}; clients[player]=state end
    state.tokens=math.min(Config.RemoteBurst,state.tokens+(t-state.last)*Config.RemotePerSecond); state.last=t
    if state.tokens<1 then return false end
    state.tokens=state.tokens-1
    if not Rules.finite(payload.seq) or payload.seq%1~=0 or payload.seq<=state.seq or payload.seq>2147483647 then return false end
    state.seq=payload.seq
    return true
end
command.OnServerEvent:Connect(function(player,payload)
    local t=now()
    if not validEnvelope(player,payload,t) then return end
    local kind=payload.kind
    local m=playerMatches[player]
    if kind=="Hello" then
        if m then flush(m,true) else createMatch({player}) end
        return
    end
    if not m or payload.matchId~=m.id then return end
    if kind=="Practice" then
        dequeue(player)
        if not m.bot or m.engine.phase=="Result" then createMatch({player}) else flush(m,true) end
    elseif kind=="Queue" then
        if table.find(queue,player) then dequeue(player) else table.insert(queue,player) end
        flush(m,true)
        if #queue>=2 then
            local p1,p2=queue[1],queue[2]
            if p1.Parent==Players and p2.Parent==Players then createMatch({p1,p2}) end
        end
    elseif kind=="Rematch" and m.engine.phase=="Result" then
        if not m.bot and t-m.engine.result.at>10 then return end
        m.rematch[player.UserId]=true
        if m.bot then createMatch({player})
        elseif #m.players==2 and m.rematch[m.players[1].UserId] and m.rematch[m.players[2].UserId] then
            createMatch({m.players[1],m.players[2]})
        else flush(m,true) end
    else
        local index=m.engine.fighters[1].id==player.UserId and 1 or 2
        m.engine:input(index,kind,t,{x=payload.x,z=payload.z})
        flush(m,kind~="Move")
    end
end)
Players.PlayerRemoving:Connect(function(player)
    dequeue(player); detach(player,"Disconnect"); clients[player]=nil
end)
RunService.Heartbeat:Connect(function()
    local t=now()
    for _,m in pairs(matches) do
        m.engine:update(t)
        if m.bot then m.bot:update(m.engine,t) end
        flush(m,false)
    end
end)
print("Reflex Rivals M1 server ready; practice starts when the client HUD is ready.")
if RunService:IsStudio() then
    local tests=game:GetService("ServerStorage"):FindFirstChild("ReflexRivalsTests")
    if tests and tests:FindFirstChild("Run") then
        local passed,err=pcall(function() require(tests.Run)() end)
        if not passed then warn("Reflex Rivals combat tests FAILED: "..tostring(err)) end
    end
end
