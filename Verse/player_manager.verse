using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/UI }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /Verse.org/Simulation/Tags }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/Playspaces }
using {Karta.Utility}
using {Karta.BetterPrint}
using {Karta.Sort}

var PlayerPeristantDataMap:weak_map(player, player_persistant_class) = map{}

GetPlayerPeristantData(Player:player)<transacts><decides>:player_persistant_class=
    PlayerPeristantData:= PlayerPeristantDataMap[Player]

ConstructPlayerPersistentData<constructor>(OldPlayerPersistent:player_persistant_class)<transacts>:=
    player_persistant_class:
        Version:= OldPlayerPersistent.Version;
        RewardedPlay5Games:= OldPlayerPersistent.RewardedPlay5Games;
        RewardedPlay10Games:= OldPlayerPersistent.RewardedPlay10Games
        RewardedPlay25Games:= OldPlayerPersistent.RewardedPlay25Games
        RewardedPlay50Games:= OldPlayerPersistent.RewardedPlay50Games
        RewardedPlay100Games:= OldPlayerPersistent.RewardedPlay100Games
        GamesPlayed:= OldPlayerPersistent.GamesPlayed
        Rewarded3RoundClimbStreak:= OldPlayerPersistent.Rewarded3RoundClimbStreak
        Rewarded6RoundClimbStreak:= OldPlayerPersistent.Rewarded6RoundClimbStreak
        Rewarded10RoundClimbStreak:= OldPlayerPersistent.Rewarded10RoundClimbStreak
        Rewarded15RoundClimbStreak:= OldPlayerPersistent.Rewarded15RoundClimbStreak
        RoundClimbStreak:= OldPlayerPersistent.RoundClimbStreak
        Rewarded10Eliminations:= OldPlayerPersistent.Rewarded10Eliminations
        Rewarded30Eliminations:= OldPlayerPersistent.Rewarded30Eliminations
        Rewarded60Eliminations:= OldPlayerPersistent.Rewarded60Eliminations
        Rewarded100Eliminations:= OldPlayerPersistent.Rewarded100Eliminations
        Eliminations:= OldPlayerPersistent.Eliminations
        RewardedWin5Matches:= OldPlayerPersistent.RewardedWin5Matches
        RewardedWin10Matches:= OldPlayerPersistent.RewardedWin10Matches
        RewardedWin25Matches:= OldPlayerPersistent.RewardedWin25Matches
        RewardedWin50Matches:= OldPlayerPersistent.RewardedWin50Matches
        MatchesWon:= OldPlayerPersistent.MatchesWon

player_persistant_class<public> := class<final><persistable>:
    Version:int = 0
    # Play X Games (matches)
    RewardedPlay5Games: logic = false;
    RewardedPlay10Games: logic = false;
    RewardedPlay25Games: logic = false;
    RewardedPlay50Games: logic = false;
    RewardedPlay100Games: logic = false;
    GamesPlayed: int = 0;
    # X Round Climb Streak
    Rewarded3RoundClimbStreak: logic = false;
    Rewarded6RoundClimbStreak: logic = false;
    Rewarded10RoundClimbStreak: logic = false;
    Rewarded15RoundClimbStreak: logic = false;
    RoundClimbStreak: int = 0;
    # X Eliminations
    Rewarded10Eliminations: logic = false;
    Rewarded30Eliminations: logic = false;
    Rewarded60Eliminations: logic = false;
    Rewarded100Eliminations: logic = false;
    Eliminations: int = 0;
    # Win X Matches
    RewardedWin5Matches: logic = false;
    RewardedWin10Matches: logic = false;
    RewardedWin25Matches: logic = false;
    RewardedWin50Matches: logic = false;
    MatchesWon: int = 0;
    # Passport
    Japan:logic = false
    India:logic = false
    UAE:logic = false
    Brazil:logic = false
    Canada:logic = false
    USA:logic = false
    Complete50:logic = false
    Complete100:logic = false

player_class<public> := class<public><concrete>:
    var UniqueID<public>: int = -1
    var Agent<public>: ?agent = false
    var Fort<public>: ?fort_character = false
    var Active<public>: logic = false
    var Online<public>: logic = false
    var Alive<public>: logic = true
    var Eliminated<public>: logic = false
    var Rating<public>: int = 999
    # Telemetry
    var ADNumberOfMatches: int = 0
    var ADNumberOfMatchesFired: logic = false
    var ADLatestArena: int = -1
    var ADStartBottom3: logic = false
    var ADStartTop3: logic = false
    # Telemetry End
    var WinStreak: int = 0
    var Score:int = 0
    var MatchesWon: int = 0
    var RoundsWon: int = 0
    var Eliminations: int = 0
    # UI
    var EliminatedCount: int = 0
    var StatsCanvas: ?canvas = false
    var StatsEliminations: text_block = text_block{}  
    var StatsClimbStreak: text_block = text_block{}  
    var StatsMatchWins: text_block = text_block{}  
    

# Reset player status
(PlayerClass: player_class).Reset<public>()<transacts>:void={
    set PlayerClass.Eliminated = false
    set PlayerClass.Rating = 0
}
    
### ToString Methods ###
(PlayerClass: player_class).ToString<public>():string={
    return "\{({PlayerClass.Rating}): A:{PlayerClass.Active.ToString()}, O:{PlayerClass.Online.ToString()}, A:{PlayerClass.Alive.ToString()}, E:{PlayerClass.Eliminated.ToString()}\}"
}

# Get Health of the player
(PlayerClass: player_class).GetHealth<public>(): float = {
    if (Fort := PlayerClass.Fort?) then return Fort.GetHealth()
    return 0.0
}

# Check if everyone who is 'Active' && 'Online' are also 'Alive'
(PlayerClassArray: [fort_character]player_class).AreAllPlayersReady<public>()<transacts>:logic={
    for (PlayerClass : PlayerClassArray, PlayerClass.Active? and PlayerClass.Online? and not PlayerClass.Alive?):
        return false
    return true
}

# Reset Rating For All Players (Not used)
(PlayerClassArray: [fort_character]player_class).ResetRating<public>()<transacts>:void={
    for (PlayerClass : PlayerClassArray) do set PlayerClass.Rating = 0
}

spawn_tag := class(tag):
    
player_manager := class(creative_device):
    @editable SelectorDeviceHub: class_and_team_selector_device = class_and_team_selector_device{}
    @editable SelectorDeviceArena: class_and_team_selector_device = class_and_team_selector_device{}

    # Analytics
    @editable ADDisconnectedFromArena1: analytics_device = analytics_device{}
    @editable ADDisconnectedFromArena2to3: analytics_device = analytics_device{}
    @editable ADDisconnectedFromArena4to6: analytics_device = analytics_device{}
    @editable ADDisconnectedFromArena7to9: analytics_device = analytics_device{}
    @editable ADDisconnectedFromArena10to11: analytics_device = analytics_device{}

    var PlayerClassArray<public>: [fort_character]player_class = map{}

    var IdOffset: int = 1000

    OnBegin<override>()<suspends>:void={

        GetPlayspace().PlayerAddedEvent().Subscribe(RegisterAgent)
        GetPlayspace().PlayerRemovedEvent().Subscribe(DeactivateAgent)
        for (Agent : GetAgents()) do RegisterAgent(Agent)

        PlayerSpawners := FindCreativeObjectsWithTag(spawn_tag{})
        for (SpawnerRaw:PlayerSpawners, Spawner:=player_spawner_device[SpawnerRaw]):
            Spawner.SpawnedEvent.Subscribe(PlayerRespawned)
            
        UpdateActiveStatusLoop()
    }
    
    # Failsafe for setting players as alive if spawn pad failed
    UpdateActiveStatusLoop()<suspends>:void={
        loop:
            for (PlayerClass : PlayerClassArray, Fort := PlayerClass.Fort?):
                if (Fort.IsActive[]):
                    set PlayerClass.Alive = true
                else:
                    set PlayerClass.Alive = false
            Sleep(2.0)
    }

    PlayerRespawned(Agent: agent):void={
        if (Fort := Agent.GetFortCharacter[], PlayerClass := PlayerClassArray[Fort]):
            set PlayerClass.Alive = true
            SelectorDeviceHub.ChangeClass(Agent)
    }

    DeactivateAgent(Agent: agent):void={
        for (PlayerClass : PlayerClassArray, lAgent := PlayerClass.Agent?, lAgent = Agent):
            set PlayerClass.Online = false
            set PlayerClass.Active = false
            set PlayerClass.Agent = false
            set PlayerClass.Fort = false
            set PlayerClass.Rating = 0

            if:
                InPlayer := player[Agent]
                PlayerUI := GetPlayerUI[InPlayer]
                StatsUI := PlayerClass.StatsCanvas?
            then:
                PlayerUI.RemoveWidget(StatsUI)
                set PlayerClass.StatsCanvas = false

            # Telemetry
            if (PlayerClass.ADLatestArena = 1) {ADDisconnectedFromArena1.Submit(Agent)};
            if (PlayerClass.ADLatestArena >= 2 and PlayerClass.ADLatestArena <= 3):
                ADDisconnectedFromArena2to3.Submit(Agent);
            if (PlayerClass.ADLatestArena >= 4 and PlayerClass.ADLatestArena <= 6):
                ADDisconnectedFromArena4to6.Submit(Agent);
            if (PlayerClass.ADLatestArena >= 7 and PlayerClass.ADLatestArena <= 9):
                ADDisconnectedFromArena7to9.Submit(Agent);
            if (PlayerClass.ADLatestArena >= 10):
                ADDisconnectedFromArena10to11.Submit(Agent);
            # Telemetry End
    }

    RegisterAgent(Agent: agent):void={
        # Persitable data
        if (Player := player[Agent], not PlayerPeristantDataMap[Player]):
            if(set PlayerPeristantDataMap[Player] = player_persistant_class{}){}

        if (Fort := Agent.GetFortCharacter[], PlayerClass := PlayerClassArray[Fort]):
            PrintInfo("PlayerClass is already registered {PlayerClass.UniqueID}")
            return

        if:
            Fort := Agent.GetFortCharacter[]
            set PlayerClassArray[Fort] = player_class{
                                            UniqueID := IdOffset, 
                                            Agent    := option{Agent},
                                            Fort     := option{Fort}, 
                                            Online   := true, 
                                            Alive    := false, 
                                            Active   := true,
                                            Rating   := IdOffset
                                            }
            PlayerClass := PlayerClassArray[Fort]
        then:
            set IdOffset += 1
            Fort.EliminatedEvent().Subscribe(PlayerWasEliminated)
            SelectorDeviceHub.ChangeClass(Agent)
            RegisterStatsUI(PlayerClass)
    }

    # UI
    StatSlotGenerator(String: string):tuple(text_block, stack_box_slot)={
        ShadowOffset := vector2{X := 2.0, Y := 2.0}
        ShadowOppacity := 0.5

        TextBlockDynamic := text_block:
            DefaultText := StringToMessage("0")
            DefaultTextColor := NamedColors.White
            DefaultJustification := text_justification.Right
            DefaultShadowColor := NamedColors.Black
            DefaultShadowOffset := option {ShadowOffset}
            DefaultShadowOpacity := ShadowOppacity

        StackBock := stack_box_slot:
            HorizontalAlignment := horizontal_alignment.Fill
            Widget := stack_box:
                Orientation := orientation.Horizontal
                Slots := array:
                    stack_box_slot:
                        Widget := TextBlockDynamic
                        Distribution := option {0.20}
                        HorizontalAlignment := horizontal_alignment.Right
                    stack_box_slot:
                        Padding := margin{Top := 0.0, Left := 10.0, Right := 0.0, Bottom := 0.0}
                        Widget := text_block:
                                    DefaultText := StringToMessage(String)
                                    DefaultTextColor := NamedColors.White
                                    DefaultJustification := text_justification.Left
                                    DefaultShadowColor := NamedColors.Black
                                    DefaultShadowOffset := option {ShadowOffset}
                                    DefaultShadowOpacity := ShadowOppacity
                        Distribution := option {0.80}
                        HorizontalAlignment := horizontal_alignment.Left
        return (TextBlockDynamic,StackBock)
    }

    RegisterStatsUI(PlayerClass: player_class):void={
        if:
            Agent := PlayerClass.Agent?
            InPlayer := player[Agent]
            PlayerUI := GetPlayerUI[InPlayer]
        then:
            ShadowOffset := vector2{X := 2.0, Y := 2.0}
            ShadowOppacity := 0.5

            var EliminationsLine:tuple(text_block, stack_box_slot) = StatSlotGenerator("Eliminations")
            set PlayerClass.StatsEliminations = EliminationsLine(0)
            var ClimbStreakLine:tuple(text_block, stack_box_slot) = StatSlotGenerator("Climb Streak")
            set PlayerClass.StatsClimbStreak = ClimbStreakLine(0)
            var MatchWinsLine:tuple(text_block, stack_box_slot) = StatSlotGenerator("Match Wins")
            set PlayerClass.StatsMatchWins = MatchWinsLine(0)

            Canvas := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors:
                            Minimum := vector2{X := 1.0, Y := 0.0}
                            Maximum := vector2{X := 1.0, Y := 0.0}
                        Offsets := margin{Top := 50.0, Left := -50.0, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 1.0, Y := 0.0}
                        SizeToContent := true
                        Widget := stack_box:
                            Orientation := orientation.Vertical
                            Slots := array:
                                EliminationsLine(1)
                                ClimbStreakLine(1)
                                MatchWinsLine(1)

            set PlayerClass.StatsCanvas = option {Canvas}
            PlayerUI.AddWidget(Canvas)
    }

    PlayerWasEliminated(Result: elimination_result):void={
        EliminatedFort: fort_character = Result.EliminatedCharacter
        if (PlayerClass := PlayerClassArray[EliminatedFort]):
            set PlayerClass.Alive = false
            set PlayerClass.Eliminated = true
            set PlayerClass.EliminatedCount += 1
        if:
            EliminatingFort := Result.EliminatingCharacter?
            PlayerClass := PlayerClassArray[EliminatingFort]
            EliminatingFort <> EliminatedFort
        then:
            set PlayerClass.Eliminations += 1
            set PlayerClass.Score += 1
            PlayerClass.StatsEliminations.SetText(StringToMessage("{PlayerClass.Eliminations}"))
            # Persistance
            if: 
                Agent := PlayerClass.Agent?
                Player := player[Agent]
                PersistantData := PlayerPeristantDataMap[Player]
            then:
                NewPersistentData:= player_persistant_class:
                    ConstructPlayerPersistentData<constructor>(PersistantData)
                    Eliminations := PersistantData.Eliminations + 1
                if (set PlayerPeristantDataMap[Player] = NewPersistentData){}
    }
    
    ###  Methods ###
    
    # Returns array of all Active players sorted by ascending Rating
    GetAllActivePlayersSorted()<transacts>:[]player_class={
        var ActivePlayers: []player_class = array{}
        for (PlayerClass : PlayerClassArray, PlayerClass.Online?, PlayerClass.Active?):
            set ActivePlayers = ActivePlayers + array{PlayerClass}
        # Sorting array
        for (i := 0..ActivePlayers.Length-1):
            for (j := 0..ActivePlayers.Length-i-1):
                if (ActivePlayers[j].Rating > ActivePlayers[j+1].Rating):
                    if (Right := ActivePlayers[j+1], Left := ActivePlayers[j]):
                        if (set ActivePlayers[j] = Right){}
                        if (set ActivePlayers[j+1] = Left){}

        #var Reversed: []player_class = array{}
        #for (Player : ActivePlayers):
            #set Reversed = array{Player} + Reversed

        #return Reversed
        
        return ActivePlayers
    }

    GetAllActivePlayersSortedByScore()<transacts>:[]player={
        var ActivePlayers:[]player_class = for (PlayerClass : PlayerClassArray, PlayerClass.Online?, PlayerClass.Active?) do PlayerClass
        for (i := 0..ActivePlayers.Length-1):
            for (j := 0..ActivePlayers.Length-i-1):
                if (ActivePlayers[j].Score < ActivePlayers[j+1].Score):
                    if (Right := ActivePlayers[j+1], Left := ActivePlayers[j]):
                        if (set ActivePlayers[j] = Right){}
                        if (set ActivePlayers[j+1] = Left){}

        PlayerArray:= for(ActivePlayer:ActivePlayers, Player:=player[ActivePlayer.Agent?]) do Player
    }

    ComparePlayerClassesByScores(Player1:player_class, Player2:player_class)<transacts>:int=
        if (Player1.Score > Player2.Score) then return -1
        if (Player1.Score < Player2.Score) then return 1
        return 0

    ComparePlayerClassesByEliminations(Player1: player_class, Player2: player_class)<transacts>: int = {
        if (Player1.Eliminations > Player2.Eliminations):
            -1
        else if (Player1.Eliminations < Player2.Eliminations):
            1
        else:
            0
    }

    ComparePlayerClassesByRoundsWon(Player1: player_class, Player2: player_class)<transacts>:int={
        if (Player1.RoundsWon > Player2.RoundsWon):
            -1
        else if (Player1.RoundsWon < Player2.RoundsWon):
            1
        else:
            0
    }

    ComparePlayerClassesByMatchesWon(Player1: player_class, Player2: player_class)<transacts>:int={
        if (Player1.MatchesWon > Player2.MatchesWon):
            -1
        else if (Player1.MatchesWon < Player2.MatchesWon):
            1
        else:
            0
    }

    ComparePlayerClassesByWinStreak(Player1: player_class, Player2: player_class)<transacts>:int={
        if (Player1.WinStreak > Player2.WinStreak):
            -1
        else if (Player1.WinStreak < Player2.WinStreak):
            1
        else:
            0
    }

