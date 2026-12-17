-- Transport/poses are simulated; callbacks below are extracted unchanged from production.
local Rules = require("../src/shared/Rules")
local Config = require("../src/shared/Config")
local Modes = require("../src/shared/Modes")
local modeId="numbers"
local codePool=Rules.newCodePool()
local random={NextInteger=function(_,low) return low end}
local clock = 100
local function time() return clock end
local roster, scores, codeIndex = {}, {}, {}
local phase, roundId, deadline, goal = "playing", 8, 99999, 100
local dirty, metrics = false, {}
local messages = {}
local Players = {GetPlayerByUserId = function(_, id)
    for player in roster do if player.UserId == id then return player end end
end}
local update = {FireClient = function(_, player, ...)
    table.insert(messages, {player = player, args = {...}})
end}
local function signal() return {Connect = function(self, fn) self.callback = fn end} end
local request, submit = {OnServerEvent = signal()}, {OnServerEvent = signal()}
local Arena = {raycast = {}}
local Geometry = {eligible = function(origin, target)
    return origin.sight[target] == true, 2
end}
local function combatPose(record) return if record.inBounds then record else nil end
local function active(record, now)
    return record and record.participating and record.status == "alive"
        and now >= record.protectedUntil and record.humanoid and record.humanoid.Health > 0
end
local RunService = {IsStudio = function() return false end}
local debug = {profilebegin = function() end, profileend = function() end}
local snapshot = function() end
local finish = function() error("Unexpected round completion") end
local queueSpawn=function(r)r.status="spawning"end
local function record(id, code)
    local player = {UserId = id, DisplayName = "Player" .. id, Parent = Players}
    local r = {player = player, participating = true, status = "alive", lifeId = 3,
        protectedUntil = 0, humanoid = {Health = 100}, code = code, reveals = {},
        bucket = {tokens = 2, updated = clock}, sight = {}, inBounds = true,
        lastSync = -math.huge, lastMode=-math.huge, modeChoice="numbers", codeRevision=0}
    roster[player] = r
    scores[id] = {userId = id, name = player.DisplayName, kills = 0, deaths = 0, left = false}
    codeIndex[code] = r
    codePool.used[code]=true;codePool.active[code]=true
    return r
end
