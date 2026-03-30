using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Verse.org/Assets }

VFX:= module:
    Textures<public>:= module{}

accolade_manager := class<concrete>:
    @editable PlayGames10:accolades_device = accolades_device{}
    @editable PlayGames25:accolades_device = accolades_device{}
    @editable PlayGames50:accolades_device = accolades_device{}
    @editable PlayGames100:accolades_device = accolades_device{}

    @editable RoundStreak3:accolades_device = accolades_device{}
    @editable RoundStreak6:accolades_device = accolades_device{}
    @editable RoundStreak10:accolades_device = accolades_device{}
    @editable RoundStreak15:accolades_device = accolades_device{}
    
    @editable Eliminations10:accolades_device = accolades_device{}
    @editable Eliminations30:accolades_device = accolades_device{}
    @editable Eliminations60:accolades_device = accolades_device{}
    @editable Eliminations100:accolades_device = accolades_device{}

    @editable MatchWins5:accolades_device = accolades_device{}
    @editable MatchWins10:accolades_device = accolades_device{}
    @editable MatchWins25:accolades_device = accolades_device{}
    @editable MatchWins50:accolades_device = accolades_device{}

    @editable MatchWon: accolades_device = accolades_device{}
    @editable RoundWon: accolades_device = accolades_device{}
    @editable RoundLost: accolades_device = accolades_device{}
    @editable FullMatchWon1: accolades_device = accolades_device{}
    @editable FullMatchWon3: accolades_device = accolades_device{}
    @editable FullMatchWon6: accolades_device = accolades_device{}
    
    @editable ShowStatsButton:button_device = button_device{}
    @editable HudMessage:hud_message_device = hud_message_device{}

    var CanvasMap:[player]?canvas = map{}
    CloseUIEvent:event() = event(){}
    S2M<localizes>(S:string):message = "{S}"
    (L:logic).ToInt()<transacts>:int = if (L?) then 1 else 0
    DarkBlueColor:color = color{R:= 0.0, G:= 0.009, B:= 0.039}

    GrantFullMatchWon1(Agent: agent): void = {
        FullMatchWon1.Award(Agent)
    }

    GrantFullMatchWon3(Agent: agent): void = {
        FullMatchWon3.Award(Agent)
    }

    GrantFullMatchWon6(Agent: agent): void = {
        FullMatchWon6.Award(Agent)
    }

    GrantMatchWon(Agent: agent): void = {
        MatchWon.Award(Agent)
    }

    GrantRoundWon(Agent: agent): void = {
        RoundWon.Award(Agent)
    }

    GrantRoundLost(Agent: agent): void = {
        RoundLost.Award(Agent)
    }

    Initialize():void=
        ShowStatsButton.InteractedWithEvent.Subscribe(ShowStatsUI)
        spawn {CloseUIEventListener()}

    CloseUIEventListener()<suspends>:void=
        loop:
            CloseUIEvent.Await()
            Players:= creative_device{}.GetPlayspace().GetPlayers()
            for (Player:Players) do CloseUI(Player)
            ShowStatsButton.Disable()
            Sleep(5.0)
            ShowStatsButton.Enable()

    UpdateAccolades(PlayerClassArray:[]player_class):void=
        for (PlayerClass:PlayerClassArray, Player:= player[PlayerClass.Agent?], PersistentData:= GetPlayerPeristantData[Player]):
            
            CheckGamesPlayed(PersistentData, Player)
            CheckRoundClimbStreak(PersistentData, Player)
            CheckEliminations(PersistentData, Player)
            CheckMatchesWon(PersistentData, Player)
      
    ShowStatsUI(Agent:agent):void=
        if (Player:= player[Agent], PlayerUI:= GetPlayerUI[Player], PersistentData:= PlayerPeristantDataMap[Player], not CanvasMap[Player]?):
            #HudMessage.Show(Player)
            Canvas:= CreateDynamicElements(Player, PersistentData)
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode:= ui_input_mode.All})
            if (set CanvasMap[Player] = option{Canvas}){}        

    OnBackButtonPressed(Message:widget_message):void = CloseUI(Message.Player)

    CloseUI(Player:player):void=
        if (Canvas:= CanvasMap[Player]?, PlayerUI:= GetPlayerUI[Player]):
            PlayerUI.RemoveWidget(Canvas)
            #HudMessage.Hide(Player)
            if (set CanvasMap[Player] = false){}


    CheckGamesPlayed(PersistentData:player_persistant_class, Player:player):void=
        if (PersistentData.GamesPlayed >= 10 and not PersistentData.RewardedPlay10Games?):
            PlayGames10.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedPlay10Games:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.GamesPlayed >= 25 and not PersistentData.RewardedPlay25Games?):
            PlayGames25.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedPlay25Games:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.GamesPlayed >= 50 and not PersistentData.RewardedPlay50Games?):
            PlayGames50.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedPlay50Games:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.GamesPlayed >= 100 and not PersistentData.RewardedPlay100Games?):
            PlayGames100.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedPlay100Games:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}


    CheckRoundClimbStreak(PersistentData:player_persistant_class, Player:player):void=
        if (PersistentData.RoundClimbStreak >= 3 and not PersistentData.Rewarded3RoundClimbStreak?):
            RoundStreak3.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded3RoundClimbStreak:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.RoundClimbStreak >= 6 and not PersistentData.Rewarded6RoundClimbStreak?):
            RoundStreak6.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded6RoundClimbStreak:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.RoundClimbStreak >= 10 and not PersistentData.Rewarded10RoundClimbStreak?):
            RoundStreak10.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded10RoundClimbStreak:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.RoundClimbStreak >= 15 and not PersistentData.Rewarded15RoundClimbStreak?):
            RoundStreak15.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded15RoundClimbStreak:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}


    CheckEliminations(PersistentData:player_persistant_class, Player:player):void=
        if (PersistentData.Eliminations >= 10 and not PersistentData.Rewarded10Eliminations?):
            Eliminations10.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded10Eliminations:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.Eliminations >= 30 and not PersistentData.Rewarded30Eliminations?):
            Eliminations30.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded30Eliminations:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.Eliminations >= 60 and not PersistentData.Rewarded60Eliminations?):
            Eliminations60.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded60Eliminations:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.Eliminations >= 100 and not PersistentData.Rewarded100Eliminations?):
            Eliminations100.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                Rewarded100Eliminations:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

    
    CheckMatchesWon(PersistentData:player_persistant_class, Player:player):void=
        if (PersistentData.MatchesWon >= 5 and not PersistentData.RewardedWin5Matches?):
            MatchWins5.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedWin5Matches:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.MatchesWon >= 10 and not PersistentData.RewardedWin10Matches?):
            MatchWins10.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedWin10Matches:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.MatchesWon >= 25 and not PersistentData.RewardedWin25Matches?):
            MatchWins25.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedWin25Matches:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}

        if (PersistentData.MatchesWon >= 50 and not PersistentData.RewardedWin50Matches?):
            MatchWins50.Award(Player)
            NewPersistentData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                RewardedWin50Matches:= true
            if (set PlayerPeristantDataMap[Player] = NewPersistentData){}


    CreateDynamicElements(Player:player, PersistentData:player_persistant_class):canvas=
        BackButton:= button_regular{DefaultText:= S2M("Go Back")}
        BackButton.OnClick().Subscribe(OnBackButtonPressed)

        canvas:
            Slots:= array:
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
                    ZOrder:= 0
                    Widget:= texture_block{DefaultImage:= UI.T_StatsBackground}
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
                    Offsets:= margin{Left:= 25.0, Top:= 25.0, Right:= 25.0, Bottom:= 25.0}
                    ZOrder:= 1
                    Widget:= overlay:
                        Slots:= array:
                            overlay_slot:
                                Padding:= margin{Left:= 50.0, Top:= 50.0, Right:= 50.0, Bottom:= 50.0}
                                HorizontalAlignment:= horizontal_alignment.Fill
                                VerticalAlignment:= vertical_alignment.Fill
                                Widget:= stack_box:
                                    Orientation:= orientation.Horizontal
                                    Slots:= array:
                                        stack_box_slot:
                                            Padding:= margin{Right:= 25.0}
                                            HorizontalAlignment:= horizontal_alignment.Fill
                                            VerticalAlignment:= vertical_alignment.Fill
                                            Distribution:= option{1.0}
                                            Widget:= stack_box: # Left
                                                Orientation:= orientation.Vertical
                                                Slots:= array:
                                                    stack_box_slot:
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Fill
                                                        Distribution:= option{0.5}
                                                        Widget:= color_block{DefaultOpacity:= 0.0}
                                                    stack_box_slot:
                                                        Padding:= margin{Bottom:= 25.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Fill
                                                        Distribution:= option{1.0}
                                                        Widget:= stack_box:
                                                            Orientation:= orientation.Horizontal
                                                            Slots:= array:
                                                                GamesPlayedUI(PersistentData)
                                                                ClimbStreakUI(PersistentData)
                                                    stack_box_slot:
                                                        Padding:= margin{Top:= 25.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Fill
                                                        Distribution:= option{1.0}
                                                        Widget:= stack_box:
                                                            Orientation:= orientation.Horizontal
                                                            Slots:= array:
                                                                EliminationsUI(PersistentData)
                                                                MatchWinsUI(PersistentData)
                                        stack_box_slot:
                                            Padding:= margin{Left:= 25.0, Bottom:= 100.0}
                                            HorizontalAlignment:= horizontal_alignment.Fill
                                            VerticalAlignment:= vertical_alignment.Fill
                                            Distribution:= option{0.35}
                                            Widget:= stack_box: # Right
                                                Orientation:= orientation.Vertical
                                                Slots:= array:
                                                    stack_box_slot:
                                                        HorizontalAlignment:= horizontal_alignment.Center
                                                        VerticalAlignment:= vertical_alignment.Center
                                                        Widget:= color_block{DefaultOpacity:= 0.0, DefaultDesiredSize:= vector2{X:= 300.0, Y:= 300.0}}
                                                    stack_box_slot:
                                                        Padding:= margin{Top:= 40.0, Bottom:= 15.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Bottom
                                                        Distribution:= option{1.0}
                                                        Widget:= text_block{DefaultText:= S2M("{PersistentData.MatchesWon}"), DefaultTextColor:= NamedColors.White, DefaultJustification:= text_justification.Center}
                                                    stack_box_slot:
                                                        Padding:= margin{Top:= 40.0, Bottom:= 15.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Bottom
                                                        Distribution:= option{1.0}
                                                        Widget:= text_block{DefaultText:= S2M("{PersistentData.RoundClimbStreak}"), DefaultTextColor:= NamedColors.White, DefaultJustification:= text_justification.Center}
                                                    stack_box_slot:
                                                        Padding:= margin{Top:= 40.0, Bottom:= 15.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Bottom
                                                        Distribution:= option{1.0}
                                                        Widget:= text_block{DefaultText:= S2M("{PersistentData.Eliminations}"), DefaultTextColor:= NamedColors.White, DefaultJustification:= text_justification.Center}
                            overlay_slot:
                                Padding:= margin{Right:= 150.0, Bottom:= 50.0}
                                HorizontalAlignment:= horizontal_alignment.Right
                                VerticalAlignment:= vertical_alignment.Bottom
                                Widget:= BackButton


    GamesPlayedUI(PersistentData:player_persistant_class):stack_box_slot=
        GamesPlayed:= PersistentData.GamesPlayed
        TotalStars:= if (GamesPlayed >= 100). 4 else if (GamesPlayed >= 50). 3 else if (GamesPlayed >= 25). 2 else if (GamesPlayed >= 10). 1 else 0
        DisplayText:= case (TotalStars):
            0 => "You Have Played {GamesPlayed}/10"
            1 => "You Have Played {GamesPlayed}/25"
            2 => "You Have Played {GamesPlayed}/50"
            3 => "You Have Played {GamesPlayed}/100"
            _ => "You Have Completed Every Challenge!"
        stack_box_slot:
            Padding:= margin{Right:= 25.0}
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Fill
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        Padding:= margin{Bottom:= 30.0}
                        HorizontalAlignment:= horizontal_alignment.Center
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= text_block{DefaultText:= S2M(DisplayText), DefaultTextColor:= DarkBlueColor}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Fill
                        VerticalAlignment:= vertical_alignment.Bottom
                        Widget:= stack_box:
                            Orientation:= orientation.Horizontal
                            Slots:= CreateStarsUI(TotalStars)


    ClimbStreakUI(PersistentData:player_persistant_class):stack_box_slot=
        Streak:= PersistentData.RoundClimbStreak
        TotalStars:= if (Streak >= 15). 4 else if (Streak >= 10). 3 else if (Streak >= 6). 2 else if (Streak >= 3). 1 else 0
        DisplayText:= case (TotalStars):
            0 => "Your Best Streak Is {Streak}/3"
            1 => "Your Best Streak Is {Streak}/6"
            2 => "Your Best Streak Is {Streak}/10"
            3 => "Your Best Streak Is {Streak}/15"
            _ => "You Have Completed Every Challenge!"

        stack_box_slot:
            Padding:= margin{Left:= 25.0}
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Fill
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        Padding:= margin{Bottom:= 30.0}
                        HorizontalAlignment:= horizontal_alignment.Center
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= text_block{DefaultText:= S2M(DisplayText), DefaultTextColor:= DarkBlueColor}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Fill
                        VerticalAlignment:= vertical_alignment.Bottom
                        Widget:= stack_box:
                            Orientation:= orientation.Horizontal
                            Slots:= CreateStarsUI(TotalStars)


    EliminationsUI(PersistentData:player_persistant_class):stack_box_slot=
        Eliminations:= PersistentData.Eliminations
        TotalStars:= if (Eliminations >= 100). 4 else if (Eliminations >= 60). 3 else if (Eliminations >= 30). 2 else if (Eliminations >= 10). 1 else 0
        DisplayText:= case (TotalStars):
            0 => "You Have Eliminated {Eliminations}/10"
            1 => "You Have Eliminated {Eliminations}/30"
            2 => "You Have Eliminated {Eliminations}/60"
            3 => "You Have Eliminated {Eliminations}/100"
            _ => "You Have Completed Every Challenge!"

        stack_box_slot:
            Padding:= margin{Right:= 25.0}
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Fill
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        Padding:= margin{Bottom:= 30.0}
                        HorizontalAlignment:= horizontal_alignment.Center
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= text_block{DefaultText:= S2M(DisplayText), DefaultTextColor:= DarkBlueColor}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Fill
                        VerticalAlignment:= vertical_alignment.Bottom
                        Widget:= stack_box:
                            Orientation:= orientation.Horizontal
                            Slots:= CreateStarsUI(TotalStars)


    MatchWinsUI(PersistentData:player_persistant_class):stack_box_slot=
        Wins:= PersistentData.MatchesWon
        TotalStars:= if (Wins >= 50). 4 else if (Wins >= 25). 3 else if (Wins >= 10). 2 else if (Wins >= 5). 1 else 0
        DisplayText:= case (TotalStars):
            0 => "You Have Won {Wins}/5"
            1 => "You Have Won {Wins}/10"
            2 => "You Have Won {Wins}/25"
            3 => "You Have Won {Wins}/50"
            _ => "You Have Completed Every Challenge!"

        stack_box_slot:
            Padding:= margin{Left:= 25.0}
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Fill
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        Padding:= margin{Bottom:= 30.0}
                        HorizontalAlignment:= horizontal_alignment.Center
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= text_block{DefaultText:= S2M(DisplayText), DefaultTextColor:= DarkBlueColor}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Fill
                        VerticalAlignment:= vertical_alignment.Bottom
                        Widget:= stack_box:
                            Orientation:= orientation.Horizontal
                            Slots:= CreateStarsUI(TotalStars)


    CreateStarsUI(Total:int):[]stack_box_slot=
        Complete:= for (X:=1..Total):
            stack_box_slot:
                Padding:= margin{Bottom:= 60.0}
                HorizontalAlignment:= horizontal_alignment.Center
                VerticalAlignment:= vertical_alignment.Top
                Distribution:= option{1.0}
                Widget:= texture_block:
                    DefaultDesiredSize:= vector2{X:= 56.0, Y:= 56.0}
                    DefaultImage:= VFX.Textures.StarIcon
                    DefaultTint:= NamedColors.Gold

        LeftOver:= for (X:=1..4 - Total):
            stack_box_slot:
                Padding:= margin{Bottom:= 60.0}
                HorizontalAlignment:= horizontal_alignment.Center
                VerticalAlignment:= vertical_alignment.Top
                Distribution:= option{1.0}
                Widget:= texture_block:
                    DefaultDesiredSize:= vector2{X:= 56.0, Y:= 56.0}
                    DefaultImage:= VFX.Textures.StarIcon
                    DefaultTint:= NamedColors.White
        
        return Complete + LeftOver








    # CreateUICanvas(Player:player, PersistentData:player_persistant_class):canvas=
    #     BackButton:= button_regular{DefaultText:= S2M("Go Back")}
    #     BackButton.OnClick().Subscribe(OnBackButtonPressed)

    #     canvas:
    #         Slots:= array:
    #             # canvas_slot:
    #             #     Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
    #             #     Widget:= color_block{DefaultColor:= color{R:= 0.026, G:= 0.327, B:= 0.871}, DefaultOpacity:= 0.9}
    #             canvas_slot:
    #                 Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
    #                 Offsets:= margin{Left:= 250.0, Top:= 50.0, Right:= 250.0, Bottom:= 50.0}
    #                 Widget:= overlay:
    #                     Slots:= array:
    #                         overlay_slot:
    #                             HorizontalAlignment:= horizontal_alignment.Left
    #                             VerticalAlignment:= vertical_alignment.Top
    #                             Widget:= BackButton
    #                         overlay_slot:
    #                             HorizontalAlignment:= horizontal_alignment.Center
    #                             VerticalAlignment:= vertical_alignment.Top
    #                             Padding:= margin{Top:= 50.0}
    #                             Widget:= text_block {DefaultText:= P2M(Player), DefaultTextColor:= DarkBlueColor}
    #                         overlay_slot:
    #                             HorizontalAlignment:= horizontal_alignment.Center
    #                             VerticalAlignment:= vertical_alignment.Top
    #                             Padding:= margin{Top:= 125.0}
    #                             Widget:= text_block {DefaultText:= S2M("The Ladder: Achievements"), DefaultTextColor:= NamedColors.White}
    #                         overlay_slot:
    #                             HorizontalAlignment:= horizontal_alignment.Fill
    #                             VerticalAlignment:= vertical_alignment.Fill
    #                             Padding:= margin{Left:= 150.0, Top:= 200.0, Right:= 150.0, Bottom:= 100.0}
    #                             Widget:= stack_box: #* Vertical
    #                                 Orientation:= orientation.Vertical
    #                                 Slots:= array:
    #                                     stack_box_slot:
    #                                         HorizontalAlignment:= horizontal_alignment.Fill
    #                                         VerticalAlignment:= vertical_alignment.Fill
    #                                         Distribution:= option{1.0}
    #                                         Widget:= stack_box: #* Horizontal
    #                                             Orientation:= orientation.Horizontal
    #                                             Slots:= array:
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Distribution:= option{0.5}
    #                                                     Widget:= stack_box: # *Titles
    #                                                         Orientation:= orientation.Vertical
    #                                                         Slots:= array:
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Right
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Right:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Achievement Name"), DefaultTextColor:= DarkBlueColor}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Right
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Right:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Games Played"), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Right
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Right:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Round Climb Streak"), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Right
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Right:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Eliminations"), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Right
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Right:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Match Wins"), DefaultTextColor:= NamedColors.White}
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Widget:= color_block{DefaultDesiredSize:= vector2{X:= 6.0, Y:= 32.0}}
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Distribution:= option{1.0}
    #                                                     Widget:= stack_box: #* Stats
    #                                                         Orientation:= orientation.Vertical
    #                                                         Slots:= array:
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Left
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Padding:= margin{Left:= 50.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Milestones Achieved"), DefaultTextColor:= DarkBlueColor}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Fill
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= stack_box:
    #                                                                     Orientation:= orientation.Horizontal
    #                                                                     Slots:= array:
    #                                                                         stack_box_slot: #* 5 played games
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("5 ({PersistentData.RewardedPlay5Games.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 10 played games
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("10 ({PersistentData.RewardedPlay10Games.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 30 played games (Blank)
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M(""), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 50 played games (Blank)
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M(""), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Fill
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= stack_box:
    #                                                                     Orientation:= orientation.Horizontal
    #                                                                     Slots:= array:
    #                                                                         stack_box_slot: #* 3 Round Climb Streak
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("3 ({PersistentData.Rewarded3RoundClimbStreak.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 6 Round Climb Streak
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("6 ({PersistentData.Rewarded6RoundClimbStreak.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 10 Round Climb Streak
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("10 ({PersistentData.Rewarded10RoundClimbStreak.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 15 Round Climb Streak (Blank)
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M(""), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Fill
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= stack_box:
    #                                                                     Orientation:= orientation.Horizontal
    #                                                                     Slots:= array:
    #                                                                         stack_box_slot: #* 10 Eliminations
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("10 ({PersistentData.Rewarded10Eliminations.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 25 Eliminations
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("30 ({PersistentData.Rewarded30Eliminations.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 60 Eliminations
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("60 ({PersistentData.Rewarded60Eliminations.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 100 Eliminations
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("100 ({PersistentData.Rewarded100Eliminations.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Fill
    #                                                                 VerticalAlignment:= vertical_alignment.Center
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= stack_box:
    #                                                                     Orientation:= orientation.Horizontal
    #                                                                     Slots:= array:
    #                                                                         stack_box_slot: #* 5 Match Wins
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("5 ({PersistentData.RewardedWin5Matches.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 10 Match Wins
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("10 ({PersistentData.RewardedWin10Matches.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 25 Match Wins
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("25 ({PersistentData.RewardedWin25Matches.ToCheckBox()})"), DefaultTextColor:= NamedColors.White}
    #                                                                         stack_box_slot: #* 50 Match Wins (Blank)
    #                                                                             HorizontalAlignment:= horizontal_alignment.Left
    #                                                                             VerticalAlignment:= vertical_alignment.Center
    #                                                                             Distribution:= option{1.0}
    #                                                                             Padding:= margin{Left:= 50.0}
    #                                                                             Widget:= text_block {DefaultText:= S2M("")}
    #                                     stack_box_slot:
    #                                         HorizontalAlignment:= horizontal_alignment.Fill
    #                                         VerticalAlignment:= vertical_alignment.Fill
    #                                         Distribution:= option{0.3}
    #                                         Padding:= margin{Top:= 50.0}
    #                                         Widget:= stack_box:
    #                                             Orientation:= orientation.Horizontal
    #                                             Slots:= array:
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Distribution:= option{1.0}
    #                                                     Widget:= stack_box: #* Match Wins
    #                                                         Orientation:= orientation.Vertical
    #                                                         Slots:= array:
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Bottom
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Total Match Wins"), DefaultTextColor:= DarkBlueColor}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Top
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("{PersistentData.MatchesWon}"), DefaultTextColor:= NamedColors.White}
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Distribution:= option{1.0}
    #                                                     Widget:= stack_box: #* Best Climb Streak
    #                                                         Orientation:= orientation.Vertical
    #                                                         Slots:= array:
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Bottom
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Best Climb Streak"), DefaultTextColor:= DarkBlueColor}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Top
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("{PersistentData.RoundClimbStreak}"), DefaultTextColor:= NamedColors.White}
    #                                                 stack_box_slot:
    #                                                     HorizontalAlignment:= horizontal_alignment.Fill
    #                                                     VerticalAlignment:= vertical_alignment.Fill
    #                                                     Distribution:= option{1.0}
    #                                                     Widget:= stack_box: #* Total Eliminations
    #                                                         Orientation:= orientation.Vertical
    #                                                         Slots:= array:
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Bottom
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("Total Eliminations"), DefaultTextColor:= DarkBlueColor}
    #                                                             stack_box_slot:
    #                                                                 HorizontalAlignment:= horizontal_alignment.Center
    #                                                                 VerticalAlignment:= vertical_alignment.Top
    #                                                                 Distribution:= option{1.0}
    #                                                                 Widget:= text_block {DefaultText:= S2M("{PersistentData.Eliminations}"), DefaultTextColor:= NamedColors.White}