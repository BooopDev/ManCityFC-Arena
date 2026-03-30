using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/Characters }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /Fortnite.com/Playspaces }
using {Karta.Utility}
using {Karta.BetterPrint}

# A player might win, or lose an arena, if draw, both lose.
player_status_in_arena<public> := enum:
    Win,
    Lose,
    Default


(PlayerStatus: player_status_in_arena).ToString()<computes>: []char = 
    case(PlayerStatus):
        player_status_in_arena.Win => "Win"
        player_status_in_arena.Lose => "Lose"
        player_status_in_arena.Default => "Default"


# To store a snapshot of all arenas after players have been assigned to them
snapshot_arena_UI_class<public> := class<public><concrete>:
    var ArenaIndex: int = 0
    var Agent1: ?agent = false
    var Agent2: ?agent = false
    var Agent1Status: player_status_in_arena = player_status_in_arena.Default
    var Agent2Status: player_status_in_arena = player_status_in_arena.Default


arena_snapshot_manager := class(creative_device):
    var ArenaSnapshots: []snapshot_arena_UI_class = array{}

    # Creates and returns the current image of an arena: who are in the arena, and the arena number
    DoArenaSnapshot(Arena: arena_class, ArenaIndex: int): snapshot_arena_UI_class = {
        var Snapshot: snapshot_arena_UI_class = snapshot_arena_UI_class{}
        if:
            PlayerClass1 := Arena.PlayerClassArray[0]
            PlayerClass2 := Arena.PlayerClassArray[1]
        then:
            set Snapshot.Agent1 = PlayerClass1.Agent
            set Snapshot.Agent2 = PlayerClass2.Agent
            set Snapshot.ArenaIndex = ArenaIndex+1
            if (set ArenaSnapshots[ArenaIndex] = Snapshot){}
        return Snapshot
    }

    # Creates and stores snapshots of an array of arenas
    DoArenaSnapshots(ArenasArray: []arena_class): void = {
        set ArenaSnapshots = array{}
        var TemplateSnapshot: snapshot_arena_UI_class = snapshot_arena_UI_class{}
        for (Arena : ArenasArray) do set ArenaSnapshots += array{TemplateSnapshot}
        for (ArenaIndex -> Arena : ArenasArray) do DoArenaSnapshot(Arena, ArenaIndex)
    }

    # Updates the status of a player in an arena snapshot
    UpdateSnapshotPlayerStatusForPlayerNumber(PlayerNumber: int, PlayerStatus: player_status_in_arena, ArenaIndex: int): void = {
        if (Snapshot := ArenaSnapshots[ArenaIndex]):
            if (PlayerNumber = 1) then set Snapshot.Agent1Status = PlayerStatus else set Snapshot.Agent2Status = PlayerStatus
        else:
            PrintError("UpdateSnapshotPlayerStatusForPlayerNumber(): Snapshot not set")
    }