-- One match snapshots this configuration. All values are untested GDD v0.1 targets.
return {
    Version = "0.1.0-m1",
    Health = 100, Countdown = 3, RoundTime = 75, Overtime = 15,
    ArenaRadius = 14.5, StartSeparation = 10, BodySeparation = 2.6,
    MoveSpeed = 10, PrepareSpeed = 5, RecoverySpeed = 2,
    Reach = 7, CounterReach = 8.5,
    PrepareLimit = 0.90, CancelRecovery = 0.15,
    PerfectMin = 0.48, PerfectMax = 0.62,
    GoodMin = 0.35, GoodMax = 0.75,
    WeakDamage = 12, GoodDamage = 18, PerfectDamage = 22,
    Windup = 0.55, Recovery = 0.45,
    DeliveryLead = 0.10, -- M1 fixed scheduling lead. Adaptive scheduling is not implemented.
    ParryWindow = 0.14, BlockWindow = 0.28,
    DefenseRecovery = 0.55, ParryCooldown = 0.70,
    ParryStagger = 0.75, CounterWindow = 0.45,
    CounterWindup = 0.25, CounterDamage = 18,
    DodgeTravel = 0.35, DodgeDistance = 3,
    EvadeStart = 0.06, EvadeEnd = 0.23,
    DodgeRecovery = 0.50, DodgeCooldown = 1.10,
    HitStagger = 0.20, TradeWindow = 0.08,
    SnapshotRate = 20, MoveSendRate = 20, MoveTimeout = 0.30,
    RemoteBurst = 45, RemotePerSecond = 35,
    Feedback = {
        Press = 0.060, Release = 0.090,
        HitStop = 0.045, SparkClear = 0.18, DustClear = 0.35,
        CalloutHold = 0.18, CalloutEnd = 0.45, HealthTrail = 0.25,
    },
    -- No invented asset IDs. Add uploaded, reviewed audio to this catalog later.
    Audio = {Hit = "", Block = "", Parry = "", Counter = "", Dodge = "", Miss = ""},
}
