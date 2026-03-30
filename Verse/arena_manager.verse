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


arena_manager := class(creative_device): 
<#
    @editable PlayerManager: player_manager = player_manager{}
    @editable AccoladeManager:accolade_manager = accolade_manager{}
    @editable KitManager: kit_manager = kit_manager{}
    @editable ArenaSnapshotManager: arena_snapshot_manager = arena_snapshot_manager{}
    @editable HudMessageDevice: hud_message_device = hud_message_device{}
    @editable HubTeleporterDevice: ?teleporter_device = false
    @editable StormSequence: cinematic_sequence_device = cinematic_sequence_device{}
    @editable Arenas: []arena_class = array{}
    @editable HubUI: hub_ui = hub_ui{}
    @editable NewRoundTimer: timer_device = timer_device{}
    @editable ItemRemover: item_granter_device = item_granter_device{}
    @editable CurrentRoundNumber: billboard_device = billboard_device{}
    @editable NextRoundTimer: billboard_device = billboard_device{}
    @editable MatchTimer: billboard_device = billboard_device{}
    @editable NextMatchTimerDevice: timer_device = timer_device{}
    @editable MatchEndingCinematic: cinematic_sequence_device = cinematic_sequence_device{}
    @editable StormAudioCue: radio_device = radio_device{}
    @editable DisableFinalRoundScreenText: trigger_device = trigger_device{}
    @editable EnableFinalRoundScreenText: trigger_device = trigger_device{}
    @editable DisableWinnerName: trigger_device = trigger_device{}
    @editable EnableWinnerName: trigger_device = trigger_device{}
    @editable WinnerName1: billboard_device = billboard_device{}
    @editable WinnerName2: billboard_device = billboard_device{}
    @editable WinnerReference: player_reference_device = player_reference_device{}
    @editable LightsControlCinematicDevice: cinematic_sequence_device = cinematic_sequence_device{}
    
    @editable Screen_ROUND: creative_prop = creative_prop{}
    @editable Screen_FINAL_ROUND: creative_prop = creative_prop{}
    @editable Screen_FINAL_ROUND2: creative_prop = creative_prop{}
    @editable Screen_ROUND_ENDS_IN: creative_prop = creative_prop{}
    @editable Screen_ROUND_STARTS_IN: creative_prop = creative_prop{}
    @editable Screen_MATCH_STARTS_IN: creative_prop = creative_prop{}
    @editable Screen_WINNER: creative_prop = creative_prop{}
    @editable Screen_WINNER2: creative_prop = creative_prop{}
    @editable Screen_MATCH_TIME: creative_prop = creative_prop{}

    # Start of Match (local | everyone)
    @editable AudioCue_StartMatchRefereeWhistle : audio_player_device = audio_player_device{} 
    # Winner returns to hub (local | instigator)
    @editable AudioCue_EndRoundWinApplause : audio_player_device = audio_player_device{}
    # Countdown to last round (spatial | single location | everyone)
    @editable AudioCue_LastRound : audio_player_device = audio_player_device{} 
    # End of round (local | everyone)
    @editable AudioCue_FullTimeRefereeWhistle : audio_player_device = audio_player_device{} 
    # Celebration (spatial | single location | everyone)
    @editable AudioCue_MatchEndCelebratorySequence : audio_player_device = audio_player_device{} 
    # Looping next to goal post (spatial | single location | everyone)
    @editable AudioCue_HubPitchSFX : audio_player_device = audio_player_device{} 

#   Screen_ROUND
#   Screen_FINAL_ROUND
#   Screen_FINAL_ROUND2
#   Screen_NEXT_ROUND_IN
#   Screen_WINNER
#   Screen_WINNER2
#   Screen_MATCH_TIME
    
    # VFX
    @editable RoundWinVFX:visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable RoundWinVFXClear:visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable MatchWinVFX:visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable MatchWinVFXClear:visual_effect_powerup_device = visual_effect_powerup_device{}
    
    # Analytics
    @editable ADTotalMathces: analytics_device = analytics_device{}

    @editable ADServerHad5OrMoreRounds: analytics_device = analytics_device{}
    @editable ADServerHad10OrMoreRounds: analytics_device = analytics_device{}
    @editable ADServerHad20OrMoreRounds: analytics_device = analytics_device{}
    @editable ADServerHadOver30Rounds: analytics_device = analytics_device{}
    var ADRoundCounter: int = 0
    var ADRoundCounterLimitHit: logic = false

    @editable ADPlayedMultipleMatches: analytics_device = analytics_device{}
    @editable ADPlayedAtLeastOneMatch: analytics_device = analytics_device{}

    @editable ADMatchStartedWith5OrLessPlayers: analytics_device = analytics_device{}
    @editable ADMatchStartedBetween6And11Players: analytics_device = analytics_device{}
    @editable ADMatchStartedBetween12And19Players: analytics_device = analytics_device{}
    @editable ADMatchStartedWith20OrMorePlayers: analytics_device = analytics_device{}
    var ADMatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed: logic = false

    @editable ADFinalRoundStartedWith5OrLessPlayers: analytics_device = analytics_device{}
    @editable ADFinalRoundStartedBetween6And11Players: analytics_device = analytics_device{}
    @editable ADFinalRoundStartedBetween12And19Players: analytics_device = analytics_device{}
    @editable ADFinalRoundStartedWith20OrMorePlayers: analytics_device = analytics_device{}

    @editable ADEliminatedIn15Seconds: analytics_device = analytics_device{}
    @editable ADEliminatedIn30Seconds: analytics_device = analytics_device{}

    @editable ADStartBottom3AndWon: analytics_device = analytics_device{}
    @editable ADStartTop3AndWon: analytics_device = analytics_device{}

    @editable ADWonRoundWithoutBuilding: analytics_device = analytics_device{}
    @editable ADWonRoundWithBuilding: analytics_device = analytics_device{}
    @editable ADWonRoundAndHealed: analytics_device = analytics_device{}
    @editable ADCBMaterials: conditional_button_device = conditional_button_device{}
    @editable ADCBHeal: conditional_button_device = conditional_button_device{}
    
    @editable ADFirstMatchMore20players: analytics_device = analytics_device{}
    @editable ADFirstMatchLess20players: analytics_device = analytics_device{}
    
    # Accolades
    @editable AccoladeMatchWon: accolades_device = accolades_device{}
    @editable AccoladeRoundWon: accolades_device = accolades_device{}
    @editable AccoladeRoundLost: accolades_device = accolades_device{}
    @editable Accolade1FullMatchWon: accolades_device = accolades_device{}
    @editable Accolade3FullMatchesWon: accolades_device = accolades_device{}
    @editable Accolade6FullMatchesWon: accolades_device = accolades_device{}

    # ball
    @editable Ball: trigger_device = trigger_device{}
    
    # Agent
    @editable GuardAgent: guard_spawner_device = guard_spawner_device{}

    # Timer
    @editable NextMatchUICountDown: timer_device = timer_device{}
    
    # Cleaner prop movers
    @editable CleanerPropMovers: []prop_mover_device = array{}

    # DEBUGD BUTTONS
    @editable EndCinematicButton: button_device = button_device{}
    

    var RoundInProgress: logic = false
    var MatchComplete: logic = false
    var FinalRound: logic = false
    var RoundTime: float = 0.0
    var RoundNumber: int = 0
    var EstimaetTimeLeft: int = 0

    ROUND_MAX_DURATION: float = 35.0
    ARENA_LOOP_SLEEP: float = 1.0
    #! If size were to be changed, all the logic using TEAM_SIZE needs to be updated
    TEAM_SIZE: int = 1
    MAX_HEALTH: float = 100.0
    MAX_SHIELD: float = 999.0
    STORM_DAMAGE_PER_TICK: float = 15.0
    
    TelemetryRoundCounter():void={
        if (Agent := GetPlayspace().GetPlayers()[0]):
            # Rounds played
            if (ADRoundCounter = 5) {ADServerHad5OrMoreRounds.Submit(Agent)}
            if (ADRoundCounter = 10) {ADServerHad10OrMoreRounds.Submit(Agent)}
            if (ADRoundCounter = 20) {ADServerHad20OrMoreRounds.Submit(Agent)}
            if (ADRoundCounterLimitHit = false and ADRoundCounter = 30): 
                ADServerHadOver30Rounds.Submit(Agent)
                set ADRoundCounterLimitHit = true
    }

    TelemetryMatchStartedWithNPlayers()<suspends>:void = {
        if (Agent := GetPlayspace().GetPlayers()[0]):
            if (ADMatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed = false):
                if (RoundNumber >= 3):
                    set ADMatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed = true
                    PlayerCount := GetPlayspace().GetPlayers().Length
                    if (PlayerCount < 20):
                        ADFirstMatchLess20players.Submit(Agent)
                    if (PlayerCount >= 20):
                        ADFirstMatchMore20players.Submit(Agent)
                else:
                    return

            else if (RoundNumber = 0):
                PlayerCount := GetPlayspace().GetPlayers().Length
                if (PlayerCount <= 5) {ADMatchStartedWith5OrLessPlayers.Submit(Agent)}
                if (PlayerCount >= 6 and PlayerCount <= 11) {ADMatchStartedBetween6And11Players.Submit(Agent)}
                if (PlayerCount >= 12 and PlayerCount <= 19) {ADMatchStartedBetween12And19Players.Submit(Agent)}
                if (PlayerCount >= 20) {ADMatchStartedWith20OrMorePlayers.Submit(Agent)}
    }

    TelemetryFinalRoundStartedWithNPlayers(): void = {
        if (Agent := GetPlayspace().GetPlayers()[0]):
            PlayerCount := GetPlayspace().GetPlayers().Length
            if (PlayerCount <= 5) {ADFinalRoundStartedWith5OrLessPlayers.Submit(Agent)}
            if (PlayerCount >= 6 and PlayerCount <= 11) {ADFinalRoundStartedBetween6And11Players.Submit(Agent)}
            if (PlayerCount >= 12 and PlayerCount <= 19) {ADFinalRoundStartedBetween12And19Players.Submit(Agent)}
            if (PlayerCount >= 20) {ADFinalRoundStartedWith20OrMorePlayers.Submit(Agent)}
    }

    var PlaceholderAgent<public>:?agent = false
    GuardAgentHandle(Agent: agent):void={
        set PlaceholderAgent = option{Agent}
        Print("Guard Agent Spawned")
    }

    OnBegin<override>()<suspends>:void={
        AccoladeManager.Initialize()
        Print("Arena manager init")
        # Guard Agent
        GuardAgent.SpawnedEvent.Subscribe(GuardAgentHandle);
        Sleep(1.0)
        GuardAgent.Spawn()

        # Debug buttons
        EndCinematicButton.InteractedWithEvent.Subscribe(EndMatchDebug)

        # Initial Setup
        #if (PlayerManager.PlayerClassArray.Length < 3) then Sleep(5.0) else Sleep(8.0)
        Sleep(1.0)
        spawn {UpdateTimersLoop()}
        NextMatchTimerDevice.SuccessEvent.Subscribe(OnMatchTimerComplete)
        # Screens
        DisableFinalRoundScreenText.Trigger()
        DisableWinnerName.Trigger()
        Screen_ROUND.Show()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_ROUND_ENDS_IN.Show()
        Screen_ROUND_STARTS_IN.Show()
        Screen_WINNER.Hide()
        Screen_WINNER2.Hide()
        Screen_MATCH_STARTS_IN.Hide()
        Screen_MATCH_TIME.Show()
        EnableRedLightsOnHub(false)
        AudioCue_HubPitchSFX.Play()
        AudioCue_StartMatchRefereeWhistle.Play();
        GameLoop()
    }
    
    # FIXME: TEMP DEBUG FUNCTION
    EndMatchDebug(Agent: agent):void={
        if (GetPlayspace().GetPlayers().Length < 2):
            Print("Playing Cinematic, not enough player to play final round")
            MatchEndingCinematic.Play()
        else:
            Print("Final round")
            set FinalRound = true
            spawn {EnableRedLightsOnHub(true)}
    }

    # Set FinalRound to true so next round is final
    OnMatchTimerComplete(AgentOP:?agent):void={
        if (EndMatchInProgress = false):
            set FinalRound = true
    }

    GameLoop()<suspends>:void={
        loop:
            #UpdatePlayerDebugUI() #? Temp dev only debug UI on each players screen
            if (RoundInProgress?):
                Arenas.UpdateArenasStatus()
                Arenas.UpdatePlayersHUD()
                spawn {Arenas.UpdateStorm()}
                if (Arenas.GetActiveArenaCount() = 0 or RoundTime >= ROUND_MAX_DURATION):
                    EndRound()
                set RoundTime += ARENA_LOOP_SLEEP
            else:
                if (PlayerManager.PlayerClassArray.AreAllPlayersReady()? and GetPlayspace().GetPlayers().Length >= 2):
                    BeginRound()
                    # Telemetry
                    TelemetryMatchStartedWithNPlayers()
                    # End Telemetry
                else: 
                    PrintInfo("Waiting for all players to respawn / join")
            Sleep(ARENA_LOOP_SLEEP)
    }
    
    UpdateTimersLoop()<suspends>:void={
        loop:
            Sleep(1.0)
            if (EstimaetTimeLeft > 0) then set EstimaetTimeLeft -= 1
            NextRoundTimer.SetText(StringToMessage("{EstimaetTimeLeft}"))
            NextRoundTimer.UpdateDisplay()

            if:
                TimeLeftTotal := NextMatchTimerDevice.GetActiveDuration()
                TimeLeftMintues := Floor[TimeLeftTotal / 60.0]
                TimeLeftSeconds := Floor[TimeLeftTotal - TimeLeftMintues * 60.0]
            then:
                var TimeLeftMinutesString: string = "{TimeLeftMintues}"
                var TimeLeftSecondsString: string = "{TimeLeftSeconds}"
                if (TimeLeftMinutesString.Length < 2) then set TimeLeftMinutesString = "0" + TimeLeftMinutesString
                if (TimeLeftSecondsString.Length < 2) then set TimeLeftSecondsString = "0" + TimeLeftSecondsString
                MatchTimer.SetText(StringToMessage("{TimeLeftMinutesString}:{TimeLeftSecondsString}"))
                MatchTimer.UpdateDisplay()
            Print(">>>>>> TIME LEFT: {EstimaetTimeLeft}")
    }
    
    EndRound()<suspends>:void={
        PrintInfo("EndRound(): Ending round")
        Arenas.ExplodeConstructions()
        Arenas.UpdateArenasStatus()
        Arenas.PunishLatePlayers()
        StormSequence.Stop()
        set RoundInProgress = false
        set RoundTime = 0.0
        set RoundNumber += 1
        CurrentRoundNumber.SetText(StringToMessage("{RoundNumber+1}"))
        CurrentRoundNumber.UpdateDisplay()
        StormAudioCue.UnregisterAll()
        Sleep(0.5)
        Arenas.BackupExplodeConstructions()
        AudioCue_FullTimeRefereeWhistle.Play()
        # Match end celebration
        if (MatchComplete?): 
            PrintInfo("Ending Match")
            EndMatch()
        
        HubUI.UpdateLeaderboard()

        AccoladeManager.UpdateAccolades(PlayerManager.GetAllActivePlayersSorted())
    }
    
    var EndMatchInProgress: logic = false
    EndMatch()<suspends>:void={
        # Telemetry
        for (Player : PlayerManager.PlayerClassArray):
            set Player.ADNumberOfMatches += 1
            # Played at least one match
            if (Player.ADNumberOfMatches = 1, Agent := Player.Agent?) {ADPlayedAtLeastOneMatch.Submit(Agent);}
            # Played two or more matches, fired once per player
            if (Player.ADNumberOfMatchesFired = false and Player.ADNumberOfMatches >= 2, Agent := Player.Agent?):
                set Player.ADNumberOfMatchesFired = true;
                ADPlayedMultipleMatches.Submit(Agent);
        # Telemetry End
        set EndMatchInProgress = true

        # Persistance
        for (PlayerClass : PlayerManager.PlayerClassArray):
            if: 
                Agent := PlayerClass.Agent?
                Player := player[Agent]
                PersistantData := PlayerPeristantDataMap[Player]
            then:
                NewPersistentData:= player_persistant_class:
                    ConstructPlayerPersistentData<constructor>(PersistantData)
                    GamesPlayed := PersistantData.GamesPlayed + 1
                if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        loop:
            if (PlayerManager.PlayerClassArray.AreAllPlayersReady()?):
                break
            Sleep(1.0)
        if (Agent := GetPlayspace().GetPlayers()[0]) {ADTotalMathces.Submit(Agent)}
        EnableRedLightsOnHub(false)
        # Screens
        DisableFinalRoundScreenText.Trigger()
        Screen_ROUND.Hide()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_ROUND_ENDS_IN.Hide()
        Screen_ROUND_STARTS_IN.Hide()
        Screen_WINNER.Show()
        Screen_WINNER2.Show()
        Screen_MATCH_TIME.Hide()
        # Update winner name
        UpdateWinnerName()
        EnableWinnerName.Trigger()
        Sleep(2.0)
        HubUI.UpdateLeaderboard()
        # Celebrate
        AudioCue_MatchEndCelebratorySequence.Play();
        MatchEndingCinematic.Play()
        Sleep(10.0)
        # Grant # of Matches played XP
        for (Player : PlayerManager.PlayerClassArray):
            if (Player.ADNumberOfMatches = 1, Agent := Player.Agent?):
                Accolade1FullMatchWon.Award(Agent)
            else if (Player.ADNumberOfMatches = 3, Agent := Player.Agent?):
                Accolade3FullMatchesWon.Award(Agent)
            else if (Player.ADNumberOfMatches = 6, Agent := Player.Agent?):
                Accolade6FullMatchesWon.Award(Agent)
        # XP end
        Sleep(10.0)
        # Screens
        Screen_MATCH_STARTS_IN.Show()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_WINNER2.Hide()
        WinnerName2.HideText()
        # Match countdown 
        NextMatchTimerDevice.Reset()
        NextMatchTimerDevice.SetMaxDuration(10.0)
        NextMatchTimerDevice.Start()
        MatchTimer.ShowText()
        Sleep(5.0)
        NextMatchUICountDown.Reset()
        NextMatchUICountDown.SetMaxDuration(NextMatchTimerDevice.GetActiveDuration() - 0.5)
        NextMatchUICountDown.Start()
        Sleep(6.0)
        AudioCue_MatchEndCelebratorySequence.Stop();
        set MatchComplete = false
        # Reset all players rating
        #for (PlayerClass : PlayerManager.PlayerClassArray): #TODO: NOTE this is temporarly disabled to non shuffle
            # We used to set .Rating to 0 here, I replaced with a random int so we shuffle 
            # players before next mtach, the sorting system should take care of the rest.
            #set PlayerClass.Rating = GetRandomInt(0,12) 
        set FinalRound = false
        set RoundNumber = 0
        MatchDuration := GetPlayspace().GetPlayers().Length * 0.5 * (ROUND_MAX_DURATION + 8.0)
        NextMatchTimerDevice.SetMaxDuration(Max(MatchDuration, 300.0))
        NextMatchTimerDevice.Reset()
        NextMatchTimerDevice.Start()
        CurrentRoundNumber.SetText(StringToMessage("{RoundNumber+1}"))
        CurrentRoundNumber.UpdateDisplay()
        # Screens
        Screen_MATCH_STARTS_IN.Hide()
        DisableWinnerName.Trigger()
        Screen_WINNER.Hide()
        Screen_ROUND.Show()
        Screen_MATCH_TIME.Show()
        AudioCue_StartMatchRefereeWhistle.Play();

        set EndMatchInProgress = false

    }

    BeginRound()<suspends>:void={
        if (GetPlayspace().GetPlayers().Length < 2) then return
        # Telemetry
        set ADRoundCounter += 1
        TelemetryRoundCounter()
        # Storm audio cue
        StormAudioCue.Stop()
        StormAudioCue.Play()

        # Prepare final round
        if (FinalRound?):
            set MatchComplete = true
            #TODO: Add a way to notify players about last round
            Print("THIS IS A LAST ROUND")
            Print("THIS IS A LAST ROUND")
            Print("THIS IS A LAST ROUND")
            spawn {EnableRedLightsOnHub(true)}
            AudioCue_LastRound.Play()
            # Screens
            EnableFinalRoundScreenText.Trigger()
            Screen_ROUND.Hide()
            Screen_FINAL_ROUND.Show()
            Screen_FINAL_ROUND2.Show()
            Screen_ROUND_ENDS_IN.Hide()
            Screen_ROUND_STARTS_IN.Show()
            Screen_WINNER.Hide()
            Screen_WINNER2.Hide()
            Screen_MATCH_TIME.Hide()

            # Telemetry
            TelemetryFinalRoundStartedWithNPlayers()
            # End Telemetry
        else:
            NextMatchTimerDevice.Start()
            Screen_ROUND_ENDS_IN.Hide()
            Screen_ROUND_STARTS_IN.Show()

        set EstimaetTimeLeft = 6
        HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots)
        Print("WAIIITNING 3 SECOND")
        NewRoundTimer.Enable()
        NewRoundTimer.Start()
        Arenas.BackupExplodeConstructions()
        Arenas.CleanConstructions()
        Sleep(3.0) # 3 seconds to look at old standings
        PrintInfo("BeginRound(): Starting round")
        Arenas.Reset()
        Arenas.FillWithPlayers(PlayerManager.GetAllActivePlayersSorted())
        ArenaSnapshotManager.DoArenaSnapshots(Arenas)
        HubUI.ClearPlayerReferenceDevices()
        HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots)
        Print("WAIIITNING 3 SECONDS")
        Sleep(3.0) # 3 seconds to show new standings
        RoundWinVFXClear.Pickup() # Remove round win SFX
        Arenas.Initialise()
        AccoladeManager.CloseUIEvent.Signal()
        StormSequence.Stop()
        set RoundInProgress = true
        if (RoundedRoundDuration := Int[ROUND_MAX_DURATION]): # Change estimate time left 
            set EstimaetTimeLeft = RoundedRoundDuration
        Screen_ROUND_ENDS_IN.Show()
        Screen_ROUND_STARTS_IN.Hide()
        # Start storm
        Sleep(0.1)
        StormSequence.SetPlaybackTime(0.0)
        Sleep(0.1)
        StormSequence.Play()

        Ball.Trigger()
    }
    

    ### Methods ###
    # Initialise all arenas
    (ArenasArray: []arena_class).Initialise()<suspends>:void={
        for (ArenaNumber -> Arena : ArenasArray) do spawn{Arena.PreparePlayers()}
        Sleep(1.0)
        for (ArenaNumber -> Arena : ArenasArray) do Arena.SpawnPlayers()
    }
    

    # Spawn players in designated Arenas
    (Arena: arena_class).PreparePlayers()<suspends>:void={
        RandomKit := KitManager.GetRandomKitClass()
        spawn{KitManager.GrantKitToPlayers(Arena.PlayerClassArray, RandomKit)}

        Sleep(0.8)
        for (PlayerIndex -> PlayerClass : Arena.PlayerClassArray):
            if:
                Agent := PlayerClass.Agent?
                Fort := PlayerClass.Fort?
                Teleporter := Arena.Teleporters[PlayerIndex]
            then:
                Fort.Heal(MAX_HEALTH)
                Fort.SetShield(MAX_SHIELD)
                PlayerManager.SelectorDeviceArena.ChangeClass(Agent)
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
                Teleporter.Teleport(Agent)
                set Arena.InProgress = true
            else:
                PrintError("Arena.Run(): Wrong count of Agents, References or Teleporters")
                return
    }


    # Fill arena teams with players
    (ArenasArray: []arena_class).FillWithPlayers(PlayerClassArray: []player_class):void={        
        # Telemetry
        var ADArenaIndex: int = 11
        ADHas8PlayersOrMore: logic = if (GetPlayspace().GetPlayers().Length >= 8) then true else false;
        # Telemetry End
        var Offset: int = 0


        # TempTeamSize:= TEAM_SIZE*2-1
        # for (Index->Arena:Arenas, Offset+TempTeamSize <= PlayerClassArray.Length-1):
        #     if (Index = Arenas.Length - 1, OffsetPlayer:= PlayerClassArray[Offset], LastPlayer:= PlayerClassArray[PlayerClassArray.Length - 1]): # Is Arena 11
        #         set Arena.PlayerClassArray += array{OffsetPlayer}
        #         set Arena.PlayerClassArray += array{LastPlayer}
        #     else:
        #         for(PlayerIndex:= Offset..Offset+TempTeamSize, PlayerClass:= PlayerClassArray[PlayerIndex]):
        #             set Arena.PlayerClassArray += array{PlayerClass}
        #     set Offset += TEAM_SIZE*2

        
        for (Arena : Arenas):
            if (Offset+TEAM_SIZE*2-1 <= PlayerClassArray.Length-1):
                for (PlayerIndex := Offset..Offset+TEAM_SIZE*2-1, PlayerClass := PlayerClassArray[PlayerIndex]):
                    set Arena.PlayerClassArray += array{PlayerClass}
                    # Telemetry
                    set PlayerClass.ADLatestArena = 11 - ADArenaIndex + 1
                    if (RoundNumber = 0 and ADHas8PlayersOrMore = true):
                        ArenaID := PlayerClass.ADLatestArena
                        if (ArenaID >= 1 and ArenaID <= 3):
                            set PlayerClass.ADStartTop3 = true
                        else if (ArenaID >= 9 and ArenaID <= 11):
                            set PlayerClass.ADStartBottom3 = true
                        else:
                            set PlayerClass.ADStartBottom3 = false
                            set PlayerClass.ADStartTop3 = false
                    else if (RoundNumber = 0): # If not enough players to fill 4 arenas then reset
                        set PlayerClass.ADStartBottom3 = false
                        set PlayerClass.ADStartTop3 = false
                    # Telemetry End
                set Offset += TEAM_SIZE*2
                # Telemetry
                set ADArenaIndex -= 1
                # Telemetry End
    }


    # Reset Arenas 
    (ArenasArray: []arena_class).Reset()<transacts>:void={
        for (Arena : ArenasArray):
            set Arena.PlayerClassArray = array{}
            set Arena.InProgress = false
    }


    # Return count of currently 'InProgress' arenas
    (ArenasArray: []arena_class).GetActiveArenaCount()<transacts>:int={
        var ActiveArenas: int = 0
        for (Arena : ArenasArray, Arena.InProgress = true) do set ActiveArenas += 1
        return ActiveArenas
    }
    

    # Update InProgress status of the Arena based on which team was eliminated
    # Increase/Decrease players rating based on the outcome
    (ArenasArray: []arena_class).UpdateArenasStatus():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?):
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
            then:
                if (PlayerClass1.Eliminated? or PlayerClass2.Eliminated?): # Handle Player Eliminations
                    if (PlayerClass1.Eliminated? and not PlayerClass2.Eliminated?): # Player2 won
                        set PlayerClass2.Rating = ArenaIndex-1
                        set PlayerClass1.Rating = ArenaIndex+1
                        TeleportToHub(PlayerClass2, ?Winner:=true)
                        ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Win, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
                        # Grant XP
                        spawn {AwardLoserXPAfterRespawn(PlayerClass1)}
                        # Telemetry
                        if (RoundTime < 15.0, Agent := PlayerClass1.Agent?):
                            ADEliminatedIn15Seconds.Submit(Agent)
                        else if (Agent := PlayerClass1.Agent?):
                            ADEliminatedIn30Seconds.Submit(Agent)
                        # Telemetry End

                    else if (PlayerClass2.Eliminated? and not PlayerClass1.Eliminated?): # Player1 won
                        set PlayerClass1.Rating = ArenaIndex-1
                        set PlayerClass2.Rating = ArenaIndex+1
                        TeleportToHub(PlayerClass1, ?Winner:=true)
                        ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Win, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)
                        # Grant XP
                        spawn {AwardLoserXPAfterRespawn(PlayerClass2)}

                        # Telemetry
                        if (RoundTime < 15.0, Agent := PlayerClass1.Agent?):
                            ADEliminatedIn15Seconds.Submit(Agent)
                        else if (Agent := PlayerClass1.Agent?):
                            ADEliminatedIn30Seconds.Submit(Agent)
                        # Telemetry End

                    else if (PlayerClass1.Eliminated? and PlayerClass2.Eliminated?): # Both players died!? :D
                        set PlayerClass1.Rating = ArenaIndex+1
                        set PlayerClass2.Rating = ArenaIndex+1
                        ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)

                        # Grant XP
                        spawn {AwardLoserXPAfterRespawn(PlayerClass1)}
                        spawn {AwardLoserXPAfterRespawn(PlayerClass2)}
                    
                    set Arena.InProgress = false

                else if (not PlayerClass1.Online? or not PlayerClass2.Online?): # Handle Player Disconnections mid round
                    if (PlayerClass2.Online? and not PlayerClass1.Online?): # Player1 disconnected thus Player2 won
                        set PlayerClass2.Rating = ArenaIndex-1
                        set PlayerClass1.Rating = ArenaIndex+1
                        TeleportToHub(PlayerClass2, ?Winner:=true)
                        ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Win, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)

                    else if (PlayerClass1.Online? and not PlayerClass2.Online?): # Player2 disconnected thus Player1 won
                        set PlayerClass1.Rating = ArenaIndex-1
                        set PlayerClass2.Rating = ArenaIndex+1
                        TeleportToHub(PlayerClass1, ?Winner:=true)
                        ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Win, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)

                    else if (not PlayerClass1.Online? and not PlayerClass2.Online?): # Both players disconnected
                        set PlayerClass1.Rating = ArenaIndex
                        set PlayerClass2.Rating = ArenaIndex
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
                        ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)

                    set Arena.InProgress = false
                # Upadte HUB UI
                HubUI.UpdatePlayerReferenceDevices(ArenaSnapshotManager.ArenaSnapshots);
    }


    # Update UI hud of the active players
    (ArenasArray: []arena_class).UpdatePlayersHUD():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?):
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
                Agent1 := PlayerClass1.Agent?
                Agent2 := PlayerClass2.Agent?
                # Update HUD UI
            then:
                HudMessageDevice.Show(Agent1, GenerateHUDMessage(ArenaIndex, RoundTime))
                HudMessageDevice.Show(Agent2, GenerateHUDMessage(ArenaIndex, RoundTime))
    }
    

    # Update Storm Damage and post processing
    (ArenasArray: []arena_class).UpdateStorm()<suspends>:void={

        # Damage players outisde of the zone
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?):
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
                Agent1 := PlayerClass1.Agent?
                Agent2 := PlayerClass2.Agent?
                Fort1 := PlayerClass1.Fort?
                Fort2 := PlayerClass2.Fort?
            then:
                if (not Arena.StormZone.IsInVolume[Agent1]):
                    Fort1.Damage(STORM_DAMAGE_PER_TICK)

                if (not Arena.StormZone.IsInVolume[Agent2]):
                    Fort2.Damage(STORM_DAMAGE_PER_TICK)

        # This is a HACK, most Storm stuff probably should be outsourced into seperate device
        # so its not limited by 1 second update cycles
        # This checks ~10 times in 1 second if storm audio/visuals need to be toggled on/off
        UpdateFrequncy := 0.10
        var UpdateTime: float = 0.0
        loop:
            for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?):
                if:
                    PlayerClass1 := Arena.PlayerClassArray[0]
                    PlayerClass2 := Arena.PlayerClassArray[1]
                    Agent1 := PlayerClass1.Agent?
                    Agent2 := PlayerClass2.Agent?
                then:
                    if (not Arena.StormZone.IsInVolume[Agent1]):
                        StormAudioCue.Register(Agent1)
                        AddStromTint(Agent1)
                    else:
                        StormAudioCue.Unregister(Agent1)
                        RemoveStromTint(Agent1)

                    if (not Arena.StormZone.IsInVolume[Agent2]):
                        StormAudioCue.Register(Agent2)
                        AddStromTint(Agent2)
                    else:
                        StormAudioCue.Unregister(Agent2)
                        RemoveStromTint(Agent2)
            if (UpdateTime >= 1.0 - UpdateFrequncy) then return
            Sleep(UpdateFrequncy)
            set UpdateTime += UpdateFrequncy
    }


    (ArenasArray: []arena_class).PunishLatePlayers():void={
        for (ArenaIndex -> Arena : ArenasArray, Arena.InProgress?):
            if:
                PlayerClass1 := Arena.PlayerClassArray[0]
                PlayerClass2 := Arena.PlayerClassArray[1]
                not PlayerClass1.Eliminated? and not PlayerClass2.Eliminated? # Both players alive
            then:
                PlayerClass1Health := PlayerClass1.GetHealth()
                PlayerClass2Health := PlayerClass2.GetHealth()
                if (PlayerClass1Health > PlayerClass2Health): # Player 1 won
                    set PlayerClass1.Rating = ArenaIndex-1
                    set PlayerClass2.Rating = ArenaIndex+1
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Win, ArenaIndex)
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)
                else if (PlayerClass1Health < PlayerClass2Health): # Player 2 won
                    set PlayerClass1.Rating = ArenaIndex+1
                    set PlayerClass2.Rating = ArenaIndex-1
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Win, ArenaIndex)
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
                else:  # Both players have same health so both lose
                    set PlayerClass1.Rating = ArenaIndex+1
                    set PlayerClass2.Rating = ArenaIndex+1
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(1, player_status_in_arena.Lose, ArenaIndex)
                    ArenaSnapshotManager.UpdateSnapshotPlayerStatusForPlayerNumber(2, player_status_in_arena.Lose, ArenaIndex)
                
                ForceDisableStormEffects(PlayerClass1, PlayerClass2)
                set Arena.InProgress = false
                # Teleport players back to hub
                TeleportToHub(PlayerClass1)
                TeleportToHub(PlayerClass2)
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
        for (PropMover : CleanerPropMovers):
            PropMover.Begin()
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
        if (RoundedTime := Floor[RoundTimeTaken]):
            set Text += "ARENA #{ArenaID+1} of 11\nTIME {35-RoundedTime}\n"
        StringToMessage(Text)
    }


    TeleportToHub(PlayerClass: player_class, ?Winner: logic = false): void = {
        if:
            HTD := HubTeleporterDevice?
            Agent := PlayerClass.Agent?
        then:
            HTD.Activate(Agent)
            ItemRemover.GrantItem(Agent)
            Print(">>>>>>>>>>>>>>>>>>>> Items cleared")
            PlayerManager.SelectorDeviceHub.ChangeClass(Agent)
            
            if (Winner = true):
                RoundWinVFX.Pickup(Agent)
                AudioCue_EndRoundWinApplause.Play(Agent)
                # Grant XP
                AccoladeRoundWon.Award(Agent)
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
                # Telemetry
                WoodRemaining := ADCBMaterials.GetItemCount(Agent, 0)
                StoneRemaining := ADCBMaterials.GetItemCount(Agent, 1)
                MetalRemaining := ADCBMaterials.GetItemCount(Agent, 2)
                if (WoodRemaining < 500 or StoneRemaining < 300 or MetalRemaining < 100):
                    ADWonRoundWithBuilding.Submit(Agent)
                else:
                    ADWonRoundWithoutBuilding.Submit(Agent)
                HealsRemaining := ADCBHeal.GetItemCount(Agent, 0)
                if (HealsRemaining = 0):
                    ADWonRoundAndHealed.Submit(Agent)
                # Telemetry End
            else:
                # Grant XP
                AccoladeRoundLost.Award(Agent)
                set PlayerClass.WinStreak = 0
                PlayerClass.StatsClimbStreak.SetText(StringToMessage("{PlayerClass.WinStreak}"))
        else:
            PrintError("TeleportWinnerToHub(): HubTeleporterDevice not set")
    }
    

    ForceDisableStormEffects(PlayerClass1: player_class, PlayerClass2: player_class): void={
        if:
            Agent1 := PlayerClass1.Agent?
            Agent2 := PlayerClass2.Agent?
        then:
            StormAudioCue.Unregister(Agent1)
            StormAudioCue.Unregister(Agent2)
            RemoveStromTint(Agent1)
            RemoveStromTint(Agent2)

    }

    EnableRedLightsOnHub(Boolean: logic)<suspends>: void = {
        if (Boolean = true):
            LightsControlCinematicDevice.SetPlaybackFrame(20)
            Sleep(0.033)
            LightsControlCinematicDevice.Play()
            Sleep(0.033)
            LightsControlCinematicDevice.Pause()
        else:
            LightsControlCinematicDevice.SetPlaybackFrame(1)
            Sleep(0.033)
            LightsControlCinematicDevice.Play()
            Sleep(0.033)
            LightsControlCinematicDevice.Pause()
    }
    
    var UIStormTintOP : [player]?canvas = map{}
    AddStromTint(Agent: agent) : void =
        if (InPlayer := player[Agent], not UIStormTintOP[InPlayer]?):
            if (PlayerUI := GetPlayerUI[InPlayer]):
                NewUI :=  canvas{Slots := array{canvas_slot{Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}} ,Widget := color_block{DefaultColor := NamedColors.CornflowerBlue, DefaultOpacity := 0.3, DefaultDesiredSize := vector2{X := 128.0, Y := 128.0}}}}}
                PlayerUI.AddWidget(NewUI)
                if (set UIStormTintOP[InPlayer] = option{NewUI}) {}

    RemoveStromTint(Agent: agent) : void =
        if (InPlayer := player[Agent], MyUI := UIStormTintOP[InPlayer]?):
            if (PlayerUI := GetPlayerUI[InPlayer]):
                PlayerUI.RemoveWidget(MyUI)
                if (set UIStormTintOP[InPlayer] = false) {}


    UpdateWinnerName(): void={
        MaybeAgent := WinnerReference.GetAgent()
        if (Agent := MaybeAgent?):
            # Apply match winner VFX 
            RoundWinVFXClear.Pickup(Agent)
            MatchWinVFXClear.Pickup()
            MatchWinVFX.Pickup(Agent)

            PlayerName := PlayerToMessage(Agent)
            for (Player : PlayerManager.PlayerClassArray, rAgent := Player.Agent?, Agent = rAgent):
                set Player.MatchesWon += 1
                Player.StatsMatchWins.SetText(StringToMessage("{Player.MatchesWon}"))
                HubUI.AssigMatchWinner(Player)

            WinnerName1.SetText(PlayerName)
            WinnerName2.SetText(PlayerName)
            WinnerName1.UpdateDisplay()
            WinnerName2.UpdateDisplay()
            
            # Grant XP
            AccoladeMatchWon.Award(Agent)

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

            # Telemetry
            for (Player : PlayerManager.PlayerClassArray, rAgent := Player.Agent?, Agent = rAgent):
                if (Player.ADStartTop3 = true):
                    ADStartTop3AndWon.Submit(rAgent)
                else if (Player.ADStartBottom3 = true):
                    ADStartBottom3AndWon.Submit(rAgent)
                return
    }
    
    AwardLoserXPAfterRespawn(PlayerClass: player_class)<suspends>:void=
        loop: 
            if (PlayerClass.Alive = true) then break
            Sleep(1.0)
        if (AgentLoser := PlayerClass.Agent?):
            AccoladeRoundLost.Award(AgentLoser)
            set PlayerClass.WinStreak = 0
            PlayerClass.StatsClimbStreak.SetText(StringToMessage("{PlayerClass.WinStreak}"))
            return
        

    ### DEBUG UI ### 
    PlayerToMessage<localizes>(Agent:agent):message = "{Agent}"
    StringToMessage<localizes>(String:string):message = "{String}"
    CombineMessages<localizes>(Message1: message, Message2: message):message = "{Message1}{Message2}"

    operator'+'(M1:message, M2:message):message=
        return CombineMessages(M1, M2)

    operator'+'(S:[]char, M:message):message=
        return CombineMessages(StringToMessage(S), M)

    operator'+'(M:message, S:[]char):message=
        return CombineMessages(M, StringToMessage(S))

    operator'+'(M:message, A: agent):message=
        return CombineMessages(M, PlayerToMessage(A))

    operator'+'(A: agent, M: message):message=
        return CombineMessages(M, PlayerToMessage(A))

    operator'+'(S:[]char, A: agent):message=
        return StringToMessage(S) + A

    operator'+'(A: agent, S:[]char):message=
        return A + StringToMessage(S)
    
    GenerateDebugText():message={
        var Text: message = StringToMessage("\n\n\n\n\n")
        for (ArenaIndex -> Arena : Arenas):
            set Text = Text + StringToMessage("> Arena {ArenaIndex} : {Arena.InProgress.ToString()}\n")
            if (PlayerClass := Arena.PlayerClassArray[0], Agent := PlayerClass.Agent?):
                set Text = Text + "->" + PlayerToMessage(Agent) + " {PlayerClass.ToString()}\n"
            if (PlayerClass := Arena.PlayerClassArray[1], Agent := PlayerClass.Agent?):
                set Text = Text + "->" + PlayerToMessage(Agent) + " {PlayerClass.ToString()}\n"
        Text
    }


    var MaybeMyUIPerPlayer : [player]?text_block = map{}


    UpdatePlayerDebugUI() : void =
        for (PlayerClass : PlayerManager.PlayerClassArray, Agent := PlayerClass.Agent?):
            if (InPlayer := player[Agent], PlayerUI := GetPlayerUI[InPlayer]):
                if (MyUI := MaybeMyUIPerPlayer[InPlayer]?):
                    PlayerUI.RemoveWidget(MyUI)
                    if (set MaybeMyUIPerPlayer[InPlayer] = false) {}
                NewUI := text_block{DefaultText := GenerateDebugText(), DefaultTextColor := NamedColors.LimeGreen, DefaultShadowColor:= color{R:=0.0, G:=0.0, B:=0.0}, DefaultShadowOffset := option{vector2{X:=5.0, Y:=2.0}}}
                PlayerUI.AddWidget(NewUI)
                if (set MaybeMyUIPerPlayer[InPlayer] = option{NewUI}) {}
#>