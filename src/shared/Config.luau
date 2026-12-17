--!strict
local Config = {
    VoteDuration = 10,
    StartMap = "relevo",
    MinPlayers = 2,
    MaxPlayers = 8,
    Countdown = 10,
    RoundDuration = 240,
    ResultsDuration = 10,
    RespawnDelay = 6,
    ProtectionTime = 2.5,
    InputTimeout = 2,
    Range = 45,
    AttackerFacing = math.cos(math.rad(65)),
    SampleInterval = 0.1,
    RevealSamples = 1,
    RequestRate = 2,
    RequestBurst = 2,
    PlateWidth = 2.25,
    PlateHeight = 0.75,
    PlateVerticalOffset = 0.65, -- Clearance above the top of the head, not its center.
}

return table.freeze(Config)
