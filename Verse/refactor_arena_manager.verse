using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/Characters }
using { /Fortnite.com/UI }
using { /Verse.org/Colors }
using { /Verse.org/Random }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/Playspaces }
using {Karta.Utility}
using {Karta.BetterPrint}


arena_manager_refactor := class(creative_device): 
    @editable PlayerManager: player_manager = player_manager{}
    @editable TrophyTour: trophy_tour = trophy_tour{}
    @editable AnalyticsManager: analytics_manager = analytics_manager{}
    @editable TournamentManager:tournament_manager = tournament_manager{}
    @editable VFXManager: vfx_manager = vfx_manager{}
    @editable AudioManager: audio_manager = audio_manager{}
    @editable ScreensManager: screens_manager = screens_manager{}
    @editable GoalScorer: goal_scoring = goal_scoring{}
    @editable KitManager: kit_manager = kit_manager{}
    @editable TimersManager: timers_manager = timers_manager{}
    @editable AccoladeManager: accolade_manager = accolade_manager{}
    @editable CinematicsManager: cinematics_manager = cinematics_manager{}
    @editable StormManager: storm_manager = storm_manager{}
    @editable Arenas: []arena_class = array{}
    @editable CleanerPropMovers: []prop_mover_device = array{}
    @editable HubUI: hub_ui = hub_ui{}
    @editable HubTeleporterDevice: ?teleporter_device = false
    @editable HudMessageDevice: hud_message_device = hud_message_device{}       
    @editable Ball: trigger_device = trigger_device{}
    @editable GuardAgent: guard_spawner_device = guard_spawner_device{}

    ArenaSnapshotManager: arena_snapshot_manager = arena_snapshot_manager{}
    
    var RoundInProgress: logic = false
    var MatchComplete: logic = false
    var FinalRound: logic = false
    var FirstRound:logic = true
    var RoundTime: float = 0.0
    var RoundNumber: int = 0
    
    ROUND_MAX_DURATION: float = 120.0
    ARENA_LOOP_SLEEP: float = 1.0
    #! If size were to be changed, all the logic using TEAM_SIZE needs to be updated
    TEAM_SIZE: int = 1
    MAX_HEALTH: float = 100.0
    MAX_SHIELD: float = 999.0
    
    var PlaceholderAgent<public>:?agent = false
    
    ##########################
    # INITIALIZATION METHODS #
    ##########################

    OnBegin<override>()<suspends>:void={
        InitializeManagers()
        InitializeDevices()
        ScreensManager.InitializeScreens()
        spawn {TimersManager.UpdateTimersLoop()}
        GameLoop()
    }

    InitializeManagers()<suspends>: void = {
        AccoladeManager.Initialize()
        TrophyTour.Initialize()
        #TournamentManager.Initialize(PlayerManager)
        #GoalScorer.Initialize()
        InitializeGuardAgent()
        TimersManager.NextMatchTimerDevice.SuccessEvent.Subscribe(OnMatchTimerComplete)
    }

    InitializeGuardAgent()<suspends>: void = {
        GuardAgent.SpawnedEvent.Subscribe(HandleGuardAgentSpawn);
        Sleep(1.0)
        GuardAgent.Spawn()
    }

    HandleGuardAgentSpawn(Agent: agent):void={
        set PlaceholderAgent = option{Agent}
    }

    InitializeDevices()<suspends>: void = {
        ScreensManager.EnableFinalRoundScreenTextF(false)
        HubUI.EnableWinnerNameF(false)
        CinematicsManager.SetRedLightsOnHub(false)
        AudioManager.Initialize()
    }

    #####################
    # GAME LOOP METHODS #
    #####################

    GameLoop()<suspends>: void = {
        loop 
        {
            if (RoundInProgress?) then UpdateRound() else TryBeginRound()
            Sleep(ARENA_LOOP_SLEEP)
        }
    }

    UpdateRound()<suspends>: void = {
        Arenas.UpdateArenasStatus()
        Arenas.UpdatePlayersHUD()
        if (Arenas.GetActiveArenaCount() = 0 or RoundTime >= ROUND_MAX_DURATION). EndRound()
        set RoundTime += ARENA_LOOP_SLEEP
    }

    TryBeginRound()<suspends>: void = {
        if (PlayerManager.PlayerClassArray.AreAllPlayersReady()? and GetPlayspace().GetPlayers().Length >= 2)
        {
            BeginRound()
            AnalyticsManager.MatchStartedWithNPlayers()
        }
    }

    ############################
    # ROUND MANAGEMENT METHODS #
    ############################

    BeginRound()<suspends>:void={
        if (GetPlayspace().GetPlayers().Length < 2) then return

        AnalyticsManager.IncreaseRoundCounter()
        AnalyticsManager.CheckRoundCounter()

        PrepareRound()
        StartRound()
    }

    PrepareRound()<suspends>: void = {
        if (FinalRound?) then PrepareFinalRound() else PrepareNormalRound()

        if (not FirstRound?):
            CloseUI()
            #for (Player:GetPlayspace().GetPlayers()) do spawn{TournamentManager.ShowTempUI(Player)}
            
        set FirstRound = false
        
        TimersManager.SetEstimatedTimeLeft(11)

        HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots)
        TimersManager.EnableAndStartNewRoundTimer()

        Arenas.BackupExplodeConstructions()
        Arenas.CleanConstructions()

        Sleep(6.5) # 7 seconds to look at old standings

        Arenas.Reset()
        Arenas.FillWithPlayers(PlayerManager.GetAllActivePlayersSorted())
        ArenaSnapshotManager.DoArenaSnapshots(Arenas)
        HubUI.ClearPlayerReferenceDevices()
        HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots)

        Sleep(3.0) # 3 seconds to show new standings
    }

    StartRound()<suspends>: void = {
        VFXManager.RemoveRoundWinVFX()
        Arenas.Initialize()
        CloseUI()
        #GoalScorer.RemoveFromAll()
        StormManager.ResetStorms()
        
        set RoundInProgress = true
        if (RoundedRoundDuration := Int[ROUND_MAX_DURATION]). TimersManager.SetEstimatedTimeLeft(RoundedRoundDuration)
        ScreensManager.UpdateScreensForRoundStart()
        StormManager.GenerateStorms()

        Ball.Trigger()
    }

    CloseUI():void=
        #TournamentManager.CloseUIEvent.Signal()
        AccoladeManager.CloseUIEvent.Signal()
        TrophyTour.CloseUIEvent.Signal()

    PrepareFinalRound(): void = {
        set MatchComplete = true

        spawn { CinematicsManager.SetRedLightsOnHub(true) }
        AudioManager.PlayLastRoundAudio()
        ScreensManager.EnableFinalRoundScreenTextF(true)
        ScreensManager.UpdateScreensForFinalRound()
        AnalyticsManager.FinalRoundStartedWithNPlayers()
    }

    PrepareNormalRound(): void = {
        TimersManager.StartNextMatchTimerDevice()
        ScreensManager.UpdateScreensForPreparingNormalRound()
    }

    OnMatchTimerComplete(AgentOP: ?agent): void = {
        SetNextRoundAsFinal()
    }

    SetNextRoundAsFinal(): void = {
        if (EndMatchInProgress = false). set FinalRound = true
    }

    EndRound()<suspends>:void={
        #GoalScorer.AssignToAll()
        Print("End")
        Arenas.ExplodeConstructions()
        Arenas.UpdateArenasStatus()
        Arenas.PunishLatePlayers()
        StormManager.ResetStorms()
        ResetRoundState()
        UpdateRoundNumber()
        CleanupRound()
        # Match end celebration
        if (MatchComplete?). EndMatch()
        
        HubUI.UpdateLeaderboard()
        AccoladeManager.UpdateAccolades(PlayerManager.GetAllActivePlayersSorted())
    }

    ResetRoundState(): void = {
        set RoundInProgress = false
        set RoundTime = 0.0
    }

    UpdateRoundNumber(): void = {
        set RoundNumber += 1
        ScreensManager.UpdateRoundNumber(RoundNumber)
    }

    CleanupRound()<suspends>: void = {
        Arenas.BackupExplodeConstructions()
        AudioManager.PlayFullTimeRefereeWhistle()
    }

    ############################
    # MATCH MANAGEMENT METHODS #
    ############################
    
    var EndMatchInProgress: logic = false
    EndMatch()<suspends>: void = {
        AnalyticsManager.CheckPlayerAnalytics()
        set EndMatchInProgress = true
        UpdatePersistentData()
        WaitForPlayersToBeReady()
        AnalyticsManager.CheckTotalMatches()
        PerformEndMatchActions()
        CelebrateMatchEnd()
        GrantXP()
        Sleep(10.0)
        PrepareNextMatch()
    }

    GrantXP(): void = {
        for (Player : PlayerManager.PlayerClassArray)
        {
            if      (Player.ADNumberOfMatches = 1, Agent := Player.Agent?). AccoladeManager.GrantFullMatchWon1(Agent)
            else if (Player.ADNumberOfMatches = 3, Agent := Player.Agent?). AccoladeManager.GrantFullMatchWon3(Agent)
            else if (Player.ADNumberOfMatches = 6, Agent := Player.Agent?). AccoladeManager.GrantFullMatchWon6(Agent)
        }
    }

    PerformEndMatchActions()<suspends>: void = {
        CinematicsManager.SetRedLightsOnHub(false)
        ScreensManager.UpdateScreensForMatchEnd()
        ScreensManager.EnableFinalRoundScreenTextF(false)
        UpdateWinnerName()
        HubUI.EnableWinnerNameF(true)
        Sleep(2.0)
        HubUI.UpdateLeaderboard()
    }

    PrepareNextMatch()<suspends>: void = {
        ScreensManager.UpdateScreensForNextMatchPreparation()
        HubUI.HideWinnerName2()
        UpdateNextMatchSettings()
        ResetMatchState()
        UpdateMatchDuration()
        ScreensManager.UpdateScreensForNextMatch()
        HubUI.EnableWinnerNameF(false)
        AudioManager.PlayStartMatchRefereeWhistle()

        set EndMatchInProgress = false
    }

    ResetMatchState(): void = {
        set MatchComplete = false
        set FinalRound = false
        set RoundNumber = 0
    }

    UpdateMatchDuration(): void = {
        MatchDuration := GetPlayspace().GetPlayers().Length * 0.5 * (ROUND_MAX_DURATION + 8.0)
        TimersManager.UpdateStartOfNextMatchDurationTimer(MatchDuration)
        ScreensManager.UpdateRoundNumber(RoundNumber)
    }

    UpdateNextMatchSettings()<suspends>: void = {
        TimersManager.UpdateNextMatchTimerSettings()
        AudioManager.StopMatchEndCelebratorySequence()
    }

    CelebrateMatchEnd()<suspends>: void = {
        CloseUI()
        AudioManager.PlayMatchEndCelebratorySequence()
        CinematicsManager.PlayMatchEndingCinematic()
    }

    UpdatePersistentData(): void = {
        for (PlayerClass : PlayerManager.PlayerClassArray)
        {
            if: 
                Agent := PlayerClass.Agent?
                Player := player[Agent]
                PersistantData := PlayerPeristantDataMap[Player]
            then:
                NewPersistentData := player_persistant_class {
                    ConstructPlayerPersistentData<constructor>(PersistantData)
                    GamesPlayed := PersistantData.GamesPlayed + 1
                }
                if (set PlayerPeristantDataMap[Player] = NewPersistentData){}
        }    
    }

    WaitForPlayersToBeReady()<suspends>: void = {
        loop 
        {
            if (PlayerManager.PlayerClassArray.AreAllPlayersReady()?). break
            Sleep(1.0)
        }
    }

    ####################
    # ARENA MANAGEMENT #
    ####################
    
    (ArenasArray: []arena_class).Initialize()<suspends>:void={
        for (ArenaNumber -> Arena : ArenasArray) do spawn{ Arena.PreparePlayers() }

        Sleep(0.5)

        RandomKit := KitManager.GetRandomKitClass()
        spawn{KitManager.GrantKitToPlayers(RandomKit)}

        Sleep(0.5)

        for (ArenaNumber -> Arena : ArenasArray) do Arena.SpawnPlayers()
    }
    
    (Arena: arena_class).PreparePlayers()<suspends>:void={
        Sleep(0.8)
        for (PlayerIndex -> PlayerClass : Arena.PlayerClassArray):
            if:
                Agent := PlayerClass.Agent?
                Fort := PlayerClass.Fort?
                Teleporter := Arena.Teleporters[PlayerIndex]
            then:
                Fort.Heal(MAX_HEALTH)
                Fort.SetShield(MAX_SHIELD)
                PlayerClass.Reset()
            else:
                PrintError("Arena.Run(): Wrong count of Agents, References or Teleporters")
                return
    }

    (Arena: arena_class).SpawnPlayers():void={
        for (PlayerIndex -> PlayerClass : Arena.PlayerClassArray):
            if:
                Agent := PlayerClass.Agent?
                Fort := PlayerClass.Fort?
                Teleporter := Arena.Teleporters[PlayerIndex]
            then:
                PlayerManager.SelectorDeviceArena.ChangeClass(Agent)
                Teleporter.Teleport(Agent)
                set Arena.InProgress = true
            else:
                PrintError("Arena.Run(): Wrong count of Agents, References or Teleporters")
                return
    }

    (ArenasArray: []arena_class).FillWithPlayers(PlayerClassArray: []player_class):void={        
        var Offset: int = 0
        var ADArenaIndex: int = 11
        ADHas8PlayersOrMore: logic = if (GetPlayspace().GetPlayers().Length >= 8) then true else false;

        for (Arena : Arenas)
        {
            if (Offset+TEAM_SIZE*2-1 <= PlayerClassArray.Length-1)
            {
                AssignPlayersToArena(Arena, PlayerClassArray, Offset, ADArenaIndex, ADHas8PlayersOrMore)
                set Offset += TEAM_SIZE*2
                set ADArenaIndex -= 1
            }
        }
    }

    AssignPlayersToArena(Arena: arena_class, PlayerClassArray: []player_class, Offset: int, ADArenaIndex: int, ADHas8PlayersOrMore: logic): void = {
        for (PlayerIndex := Offset..Offset+TEAM_SIZE*2-1, PlayerClass := PlayerClassArray[PlayerIndex]) 
        {
            set Arena.PlayerClassArray += array{PlayerClass}
            UpdatePlayerTelemetry(PlayerClass, ADArenaIndex, ADHas8PlayersOrMore)
        }
    }
    
    UpdatePlayerTelemetry(PlayerClass: player_class, ADArenaIndex: int, ADHas8PlayersOrMore: logic): void = {
        set PlayerClass.ADLatestArena = 11 - ADArenaIndex + 1
        
        if (RoundNumber = 0 and ADHas8PlayersOrMore = true)
        {
            ArenaID := PlayerClass.ADLatestArena
            if      (ArenaID >= 1 and ArenaID <= 3 ). set PlayerClass.ADStartTop3 = true
            else if (ArenaID >= 9 and ArenaID <= 11). set PlayerClass.ADStartBottom3 = true
            else:
                set PlayerClass.ADStartBottom3 = false
                set PlayerClass.ADStartTop3 = false
        }    
        else if (RoundNumber = 0) # If not enough players to fill 4 arenas then reset
        {
            set PlayerClass.ADStartBottom3 = false
            set PlayerClass.ADStartTop3 = false
        }  
    }

    (ArenasArray: []arena_class).Reset()<transacts>:void={
        for (Arena : ArenasArray):
            set Arena.PlayerClassArray = array{}
            set Arena.InProgress = false
    }

    (ArenasArray: []arena_class).GetActiveArenaCount()<transacts>:int={
        var ActiveArenas: int = 0
        for (Arena : ArenasArray, Arena.InProgress = true) do set ActiveArenas += 1
        return ActiveArenas
    }
    

    # Update InProgress status of the Arena based on which team was eliminated
    # Increase/Decrease players rating based on the outcome
    (ArenasArray: []arena_class).UpdateArenasStatus():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?)
        {
            if (PlayerClass1 := Arena.PlayerClassArray[0], PlayerClass2 := Arena.PlayerClassArray[1]) 
            {
                if      (PlayerClass1.Eliminated? or PlayerClass2.Eliminated?). HandlePlayerEliminations(ArenaIndex, PlayerClass1, PlayerClass2, Arena)
                else if (not PlayerClass1.Online? or not PlayerClass2.Online?). HandlePlayerDisconnections(ArenaIndex, PlayerClass1, PlayerClass2, Arena)
                
                HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots)
            }
        }
    }

    HandlePlayerEliminations(ArenaIndex: int, PlayerClass1: player_class, PlayerClass2: player_class, Arena: arena_class): void = {
        #GoalScorer.AssignTo(PlayerClass1)
        #GoalScorer.AssignTo(PlayerClass2)
        if      (PlayerClass1.Eliminated? and not PlayerClass2.Eliminated?). HandleWinner(ArenaIndex, PlayerClass2, PlayerClass1, 2, 1)
        else if (PlayerClass2.Eliminated? and not PlayerClass1.Eliminated?). HandleWinner(ArenaIndex, PlayerClass1, PlayerClass2, 1, 2)
        else if (PlayerClass1.Eliminated? and     PlayerClass2.Eliminated?). HandleDraw(ArenaIndex, PlayerClass1, PlayerClass2)
        set Arena.InProgress = false
    }

    HandlePlayerDisconnections(ArenaIndex: int, PlayerClass1: player_class, PlayerClass2: player_class, Arena: arena_class): void = {
        #GoalScorer.AssignTo(PlayerClass1)
        #GoalScorer.AssignTo(PlayerClass2)
        if      (PlayerClass2.Online? and not PlayerClass1.Online?    ). HandleWinner(ArenaIndex, PlayerClass2, PlayerClass1, 2, 1)
        else if (PlayerClass1.Online? and not PlayerClass2.Online?    ). HandleWinner(ArenaIndex, PlayerClass1, PlayerClass2, 1, 2)
        else if (not PlayerClass1.Online? and not PlayerClass2.Online?). HandleBothDisconnected(ArenaIndex, PlayerClass1, PlayerClass2)
        set Arena.InProgress = false
    }

    HandleWinner(ArenaIndex: int, Winner: player_class, Loser: player_class, WinnerNumber: int, LoserNumber: int): void = {
        set Winner.Rating = ArenaIndex - 1
        set Loser.Rating = ArenaIndex + 1
        
        TeleportToHub(Winner, ?Winner := true)
                
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(WinnerNumber, player_status_in_arena.Win, ArenaIndex)
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(LoserNumber, player_status_in_arena.Lose, ArenaIndex)
        
        spawn { AwardLoserXPAfterRespawn(Loser) }
        AnalyticsManager.CheckEliminatedAnalytics(RoundTime, Loser)
    }

    HandleDraw(ArenaIndex: int, PlayerClass1: player_class, PlayerClass2: player_class): void = {
        set PlayerClass1.Rating = ArenaIndex+1
        set PlayerClass2.Rating = ArenaIndex+1
                
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)

        spawn {AwardLoserXPAfterRespawn(PlayerClass1)}
        spawn {AwardLoserXPAfterRespawn(PlayerClass2)}
    }

    HandleBothDisconnected(ArenaIndex: int, PlayerClass1: player_class, PlayerClass2: player_class): void = {
        set PlayerClass1.Rating = ArenaIndex
        set PlayerClass2.Rating = ArenaIndex
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)
    }

    (ArenasArray: []arena_class).UpdatePlayersHUD():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?)
        {
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
                Agent1 := PlayerClass1.Agent?
                Agent2 := PlayerClass2.Agent?
            then:
                HudMessageDevice.Show(Agent1, GenerateHUDMessage(ArenaIndex, RoundTime))
                HudMessageDevice.Show(Agent2, GenerateHUDMessage(ArenaIndex, RoundTime))
        }
    }

    (ArenasArray: []arena_class).PunishLatePlayers():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?)
        {
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
                not PlayerClass1.Eliminated? and not PlayerClass2.Eliminated? # Both players alive
            then:
                PunishLatePlayersInArena(ArenaIndex, PlayerClass1, PlayerClass2, Arena)
        }   
    }

    PunishLatePlayersInArena(ArenaIndex: int, PlayerClass1: player_class, PlayerClass2: player_class, Arena: arena_class): void = {
        PlayerClass1Health := PlayerClass1.GetHealth()
        PlayerClass2Health := PlayerClass2.GetHealth()
        
        if      (PlayerClass1Health > PlayerClass2Health). HandleLateWinner(ArenaIndex, PlayerClass1, PlayerClass2, 1, 2)
        else if (PlayerClass1Health < PlayerClass2Health). HandleLateWinner(ArenaIndex, PlayerClass2, PlayerClass1, 2, 1)
        else.                                              HandleLateDraw(ArenaIndex, PlayerClass1, PlayerClass2)
        
        set Arena.InProgress = false

        TeleportToHub(PlayerClass1)
        TeleportToHub(PlayerClass2)
    }

    HandleLateWinner(ArenaIndex: int, Winner: player_class, Loser: player_class, WinnerNumber: int, LoserNumber: int): void = {
        set Winner.Rating = ArenaIndex - 1
        set Loser.Rating = ArenaIndex + 1
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(WinnerNumber, player_status_in_arena.Win, ArenaIndex)
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(LoserNumber, player_status_in_arena.Lose, ArenaIndex)  
    }

    HandleLateDraw(ArenaIndex: int, Winner: player_class, Loser: player_class): void = {
        set Winner.Rating = ArenaIndex + 1
        set Loser.Rating = ArenaIndex + 1
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)  
    }

    (Arena: arena_class).ExplodeConstructions()<suspends>: void = {
        if:
            ExplosiveDevice := Arena.ExplosiveDevice?
            Agent := PlaceholderAgent?
        then:
            Sleep(0.2 + GetRandomFloat(0.0,1.0))
            ExplosiveDevice.Explode(Agent)
            Sleep(1.0)
            ExplosiveDevice.Reset()
        else:
            PrintError("Arena.ExplodeConstructions(): ExplosiveDevice not set or Agent not set")
    }

    (Arena: arena_class).BackupExplodeConstructions()<suspends>: void = {
        if:
            BackupExplosiveDevice := Arena.BackupExplosiveDevice?
            Agent := PlaceholderAgent?
        then:
            BackupExplosiveDevice.Explode(Agent)
            Sleep(1.0)
            BackupExplosiveDevice.Reset()
        else:
            PrintError("Arena.BackupExplodeConstructions(): BackupExplosiveDevice not set or Agent not set")
    }

    (Arena: arena_class).CleanConstruction()<suspends>: void = {
        for (PropMover : CleanerPropMovers) do PropMover.Begin()
    }


    (ArenasArray: []arena_class).ExplodeConstructions(): void = {
        for (Arena : ArenasArray) do spawn {Arena.ExplodeConstructions()}
    }

    (ArenasArray: []arena_class).BackupExplodeConstructions(): void = {
        for (Arena : ArenasArray) do spawn {Arena.BackupExplodeConstructions()}
    }

    (ArenasArray: []arena_class).CleanConstructions(): void = {
        for (Arena : ArenasArray) do spawn {Arena.CleanConstruction()}
    }


    GenerateHUDMessage(ArenaID: int, RoundTimeTaken: float):message={
        var Text: string = ""
        if (RoundedTime := Floor[RoundTimeTaken], RoundMaxTime:= Floor[ROUND_MAX_DURATION]):
            set Text += "ARENA #{ArenaID+1} of 11\nTIME LEFT {RoundMaxTime-RoundedTime}\n"
        StringToMessage(Text)
    }


    TeleportToHub(PlayerClass: player_class, ?Winner: logic = false): void = {
        if:
            HTD := HubTeleporterDevice?
            Agent := PlayerClass.Agent?
        then:
            HTD.Activate(Agent)
            KitManager.RemoveKits(Agent)
            PlayerManager.SelectorDeviceHub.ChangeClass(Agent)
            
            if (Winner = true):
                VFXManager.AddRoundWinVFX(Agent)
                AudioManager.PlayEndRoundWinApplause(Agent)
                # Grant XP
                AccoladeManager.GrantRoundWon(Agent)
                set PlayerClass.WinStreak += 1
                set PlayerClass.RoundsWon += 1
                PlayerClass.StatsClimbStreak.SetText(StringToMessage("{PlayerClass.WinStreak}"))
                # Persistance
                if: 
                    Player := player[Agent]
                    PersistantData := PlayerPeristantDataMap[Player]
                    PlayerClass.WinStreak > PersistantData.RoundClimbStreak
                then:
                    NewPersistentData:= player_persistant_class:
                        ConstructPlayerPersistentData<constructor>(PersistantData)
                        RoundClimbStreak := PlayerClass.WinStreak
                    if (set PlayerPeristantDataMap[Player] = NewPersistentData){}
                
                    AnalyticsManager.CheckRoundEndedPlayerConditions(Agent)
            else:
                # Grant XP
                AccoladeManager.GrantRoundLost(Agent)
                set PlayerClass.WinStreak = 0
                PlayerClass.StatsClimbStreak.SetText(StringToMessage("{PlayerClass.WinStreak}"))
        else:
            PrintError("TeleportWinnerToHub(): HubTeleporterDevice not set")
    }

    UpdateWinnerName(): void={
        MaybeAgent := HubUI.WinnerReference.GetAgent()
        if (Agent := MaybeAgent?):
            # Apply match winner VFX 
            VFXManager.RemoveRoundWinVFX(Agent)
            VFXManager.RemoveMatchWinVFX()
            VFXManager.AddMatchWinVFX(Agent)

            for (Player : PlayerManager.PlayerClassArray, rAgent := Player.Agent?, Agent = rAgent):
                set Player.MatchesWon += 1
                set Player.Score += 3
                Player.StatsMatchWins.SetText(StringToMessage("{Player.MatchesWon}"))
                HubUI.AssigMatchWinner(Player)

            HubUI.UpdateWinnerName(Agent)
            # Grant XP
            AccoladeManager.GrantRoundWon(Agent)

            # Persistance
            if: 
                Fort := Agent.GetFortCharacter[]
                PlayerClass := PlayerManager.PlayerClassArray[Fort]
                Player := player[Agent]
                PersistantData := PlayerPeristantDataMap[Player]
            then:
                NewPersistentData:= player_persistant_class:
                    ConstructPlayerPersistentData<constructor>(PersistantData)
                    MatchesWon := PersistantData.MatchesWon + 1
                if (set PlayerPeristantDataMap[Player] = NewPersistentData){}
                AccoladeManager.UpdateAccolades(array{PlayerClass})

            AnalyticsManager.CheckMatchEndedPlayerConditions(Agent)
    }
    
    AwardLoserXPAfterRespawn(PlayerClass: player_class)<suspends>:void=
        loop: 
            if (PlayerClass.Alive = true) then break
            Sleep(1.0)
        if (AgentLoser := PlayerClass.Agent?):
            AccoladeManager.GrantRoundLost(AgentLoser)
            set PlayerClass.WinStreak = 0
            PlayerClass.StatsClimbStreak.SetText(StringToMessage("{PlayerClass.WinStreak}"))
            return