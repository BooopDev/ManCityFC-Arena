using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Playspaces }
using {Karta.Utility}
using {Karta.BetterPrint}
using {Karta.Sort}

hub_ui_references_class := class<concrete>():
    @editable NeutralA: ?player_reference_device = false
    @editable NeutralB: ?player_reference_device = false
    @editable Win: ?player_reference_device = false
    @editable Lose: ?player_reference_device = false
    @editable ScoreManager: ?score_manager_device = false


hub_ui := class(creative_device):    
    @editable ArenaReferences: []hub_ui_references_class = array{}
    @editable PlayerManager: player_manager = player_manager{}

    @editable Billboard_LastMatchWinner: billboard_device = billboard_device{}
    @editable Billboard_LongestWinStreak: billboard_device = billboard_device{}
    @editable Billboard_MostEliminations: billboard_device = billboard_device{}
    @editable Billboard_MostWins: billboard_device = billboard_device{}

    @editable DisableWinnerName: trigger_device = trigger_device{}
    @editable EnableWinnerName: trigger_device = trigger_device{}
    @editable WinnerName1: billboard_device = billboard_device{}
    @editable WinnerName2: billboard_device = billboard_device{}
    @editable WinnerReference<public>: player_reference_device = player_reference_device{}

    var LastMatchWinner: ?player_class = false
    var LongestWinStreakPlayer: ?player_class = false

    var MostMatchesWonArray: []player_class = array{}
    var LongestWinStreakArray: []player_class = array{}
    var MostEliminationsArray: []player_class = array{}
    #var MostRoundsWonArray: []player_class = array{}

    UpdateWinnerName(Agent: agent): void = {
        PlayerName := PlayerToMessage(Agent)
        WinnerName1.SetText(PlayerName)
        WinnerName2.SetText(PlayerName)
        WinnerName1.UpdateDisplay()
        WinnerName2.UpdateDisplay()
    }

    HideWinnerName2(): void = {
        WinnerName2.HideText()
    }

    EnableWinnerNameF(Bool: logic): void = {
        if (Bool = true) then EnableWinnerName.Trigger() else DisableWinnerName.Trigger()
    }

    PopulateEliminationsArray(): void = {
        set MostEliminationsArray = array{}
        for (PlayerClass : PlayerManager.PlayerClassArray):
            set MostEliminationsArray += array{PlayerClass}

        tmpArray := MostEliminationsArray.QuickSort(PlayerManager.ComparePlayerClassesByEliminations)
        set MostEliminationsArray = tmpArray
    }
    
    <#>
        PopulateRoundsWonArray(): void = {
            set MostRoundsWonArray = array{}
            for (PlayerClass : PlayerManager.PlayerClassArray):
                set MostRoundsWonArray += array{PlayerClass}

            tmpArray := MostRoundsWonArray.QuickSort(PlayerManager.ComparePlayerClassesByRoundsWon)
            set MostRoundsWonArray = tmpArray
        }
    
    PopulateMatchesWonArray(): void = {
        set MostMatchesWonArray = array{}
        for (PlayerClass : PlayerManager.PlayerClassArray):
            set MostMatchesWonArray += array{PlayerClass}
        
        tmpArray := MostMatchesWonArray.QuickSort(PlayerManager.ComparePlayerClassesByMatchesWon)
        set MostMatchesWonArray = tmpArray
    }

    AssignLongestWinStreakPlayer(): void = {
        set LongestWinStreakArray = array{}
        for (PlayerClass : PlayerManager.PlayerClassArray):
            set LongestWinStreakArray += array{PlayerClass}
        
        tmpArray := LongestWinStreakArray.QuickSort(PlayerManager.ComparePlayerClassesByWinStreak)
        set LongestWinStreakArray = tmpArray

        if (PossiblePlayer := LongestWinStreakArray[0]) then set LongestWinStreakPlayer = option{PossiblePlayer}
    }

    AssigMatchWinner(MatchWinner: player_class): void = {
        set LastMatchWinner = option{MatchWinner}
    }

    UpdateLeaderboard(): void = {
        #var Message1: message = StringToMessage("")
        var Message2: message = StringToMessage("")
        var Message3: message = StringToMessage("")
        var Message4: message = StringToMessage("")

        PopulateMatchesWonArray()
        AssignLongestWinStreakPlayer()
        PopulateEliminationsArray()
        #PopulateRoundsWonArray()
        
        if (MatchWinner := LastMatchWinner?, Agent := MatchWinner.Agent?):
            Billboard_LastMatchWinner.SetText(PlayerToMessage(Agent))
        else:
            Billboard_LastMatchWinner.SetText(StringToMessage("---"))

        if (WinStreakPlayer := LongestWinStreakPlayer?, Agent := WinStreakPlayer.Agent?):
            set Message2 = StringToMessage("{WinStreakPlayer.WinStreak}")
            Billboard_LongestWinStreak.SetText(PlayerToMessage(Agent) + " | " + Message2 + " wins")
        else:
            Billboard_LongestWinStreak.SetText(StringToMessage("---"))
        
        for (i->Player : MostEliminationsArray, i < 3, Agent := Player.Agent?):
            set Message3 = Message3 + "#{i+1} " + PlayerToMessage(Agent) + " | " + StringToMessage("{Player.Eliminations}") + "\n"
        Billboard_MostEliminations.SetText(Message3)

        for (i->Player : MostMatchesWonArray, i < 3, Agent := Player.Agent?):
            set Message4 = Message4 + "#{i+1} " + PlayerToMessage(Agent) + " | " + StringToMessage("{Player.MatchesWon}") + "\n"
        Billboard_MostWins.SetText(Message4)
    }

    ClearPlayerReferenceDevices():void={
        for (ArenaReference : ArenaReferences):
            if:
                NeutralA := ArenaReference.NeutralA?
                NeutralB := ArenaReference.NeutralB?
                Win := ArenaReference.Win?
                Lose := ArenaReference.Lose?
            then:
                NeutralA.Clear()
                NeutralB.Clear()
                Win.Clear()
                Lose.Clear()
    }
    
    UpdatePlayerReferenceDevices(Snapshot: []snapshot_arena_UI_class):void={
        var ArenaStatus: [int]tuple(agent, string, agent, string) = map{}

        for (Entry : Snapshot):
            if:
                Agent1 := Entry.Agent1?
                Agent2 := Entry.Agent2?
            then:
                # Refrence Devices Update logic
                if (ArenaReference := ArenaReferences[Entry.ArenaIndex-1]):
                    if:
                        NeutralA := ArenaReference.NeutralA?
                        NeutralB := ArenaReference.NeutralB?
                        Win := ArenaReference.Win?
                        Lose := ArenaReference.Lose?
                        ScoreManager := ArenaReference.ScoreManager?
                    then:
                        case(Entry.Agent1Status):
                            player_status_in_arena.Win => {
                                Win.Register(Agent1)
                                NeutralA.Clear()
                                NeutralB.Clear()}
                            player_status_in_arena.Lose => {
                                Lose.Register(Agent1)
                                NeutralA.Clear()
                                NeutralB.Clear()}
                            player_status_in_arena.Default => {
                                NeutralA.Register(Agent1)
                                Win.Clear()
                                Lose.Clear()}
                        
                        case(Entry.Agent2Status):
                            player_status_in_arena.Win => {
                                Win.Register(Agent2)
                                NeutralA.Clear()
                                NeutralB.Clear()}
                            player_status_in_arena.Lose => {
                                Lose.Register(Agent2)
                                NeutralA.Clear()
                                NeutralB.Clear()}
                            player_status_in_arena.Default => {
                                NeutralB.Register(Agent2)
                                Win.Clear()
                                Lose.Clear()}
                        
                        ScoreManager.Activate(Agent1)
                        ScoreManager.Activate(Agent2)
    }

