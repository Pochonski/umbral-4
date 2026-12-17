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
    TargetFacing = math.cos(math.rad(55)),
    SampleInterval = 0.1,
    RevealSamples = 1,
    RequestRate = 2,
    RequestBurst = 2,
    PlateWidth = 2.25,
    PlateHeight = 0.75,
    PlateForeheadHeight = 0.25, -- Fraction of head height above its center.
    PlateSurfaceGap = 0.08,
    PlateThickness = 0.12,
}

return table.freeze(Config)
