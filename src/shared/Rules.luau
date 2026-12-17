--!strict
local Rules = {}

export type Score = {
    userId: number,
    name: string,
    kills: number,
    deaths: number,
    left: boolean,
}

export type Bucket = { tokens: number, updated: number }
export type CodePool = { used: {[string]: boolean}, active: {[string]: boolean}, nextFree: number, capacity: number, encode: (number)->string }
export type CodeGrant = { roundId: number, observerLifeId: number, lifeId: number, codeRevision: number, samples: number, learned: boolean }

function Rules.knowsCode(grant: CodeGrant?, roundId: number, observerLifeId: number, targetLifeId: number, revision: number?): boolean
    return grant ~= nil and grant.learned and grant.roundId == roundId
        and grant.observerLifeId == observerLifeId and grant.lifeId == targetLifeId and grant.codeRevision==(revision or 0)
end

-- Only server-validated sightings call this. Losing sight resets an incomplete
-- observation, but never erases a code already learned during these two lives.
function Rules.observeCode(grant: CodeGrant?, roundId: number, observerLifeId: number,
    targetLifeId: number, visible: boolean, requiredSamples: number, revision: number?): (CodeGrant?, boolean)
    if grant and (grant.roundId ~= roundId or grant.observerLifeId ~= observerLifeId or grant.lifeId ~= targetLifeId
        or grant.codeRevision~=(revision or 0)) then
        grant = nil
    end
    if not visible then
        if grant then grant.samples = 0 end
        return grant, false
    end
    local observed: CodeGrant = grant or {
        roundId = roundId, observerLifeId = observerLifeId, lifeId = targetLifeId, codeRevision=revision or 0, samples = 0, learned = false,
    }
    observed.samples = math.min(observed.samples + 1, requiredSamples)
    local discovered = not observed.learned and observed.samples >= requiredSamples
    if discovered then observed.learned = true end
    return observed, discovered
end

function Rules.validCode(value: unknown): boolean
    return type(value) == "string" and #value == 4 and value:match("^[0-9]+$") ~= nil
end

function Rules.newCodePool(capacity: number?, encode: ((number)->string)?): CodePool
    return { used = {}, active = {}, nextFree = 0, capacity=capacity or 10000,
        encode=encode or function(ordinal) return string.format("%04d",ordinal) end }
end

function Rules.drawCode(pool: CodePool, pick: (number, number) -> number): string?
    local capacity=pool.capacity
    for _ = 1, 12 do
        local code = pool.encode(pick(0, capacity-1))
        if not pool.used[code] then
            pool.used[code] = true;pool.active[code]=true
            return code
        end
    end
    while pool.nextFree < capacity do
        local code = pool.encode(pool.nextFree)
        pool.nextFree += 1
        if not pool.used[code] then
            pool.used[code] = true;pool.active[code]=true
            return code
        end
    end
    -- Three symbols have only 125 combinations. Recycle retired strings only
    -- after trying the whole catalog, never a live player's code.
    for ordinal=0,capacity-1 do
        local code=pool.encode(ordinal)
        if not pool.active[code] then
            pool.used={};for active in pool.active do pool.used[active]=true end
            pool.used[code]=true;pool.active[code]=true;pool.nextFree=0
            return code
        end
    end
    return nil
end

function Rules.releaseCode(pool: CodePool, code: string) pool.active[code]=nil end

function Rules.consume(bucket: Bucket, now: number, rate: number, capacity: number): boolean
    bucket.tokens = math.min(capacity, bucket.tokens + math.max(0, now - bucket.updated) * rate)
    bucket.updated = now
    if bucket.tokens < 1 then
        return false
    end
    bucket.tokens -= 1
    return true
end

function Rules.goal(playerCount: number): number
    if playerCount <= 3 then
        return 10
    elseif playerCount <= 5 then
        return 15
    end
    return 25
end

function Rules.ranking(scores: {[number]: Score}): ({Score}, {number})
    local ranking: {Score} = {}
    for _, score in scores do
        table.insert(ranking, score)
    end
    table.sort(ranking, function(a: Score, b: Score)
        if a.left ~= b.left then return not a.left end
        if a.kills ~= b.kills then return a.kills > b.kills end
        return a.userId < b.userId
    end)
    local winners: {number} = {}
    local leader = ranking[1]
    if leader and not leader.left then
        for _, score in ranking do
            if score.left or score.kills ~= leader.kills then break end
            table.insert(winners, score.userId)
        end
    end
    return ranking, winners
end

return Rules
