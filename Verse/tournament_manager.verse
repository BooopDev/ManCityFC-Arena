using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }
using { /Fortnite.com/Characters }
using { /Verse.org/Assets }
using { Karta.BetterPrint }

tournament_manager := class<concrete>:

    var CanvasMap:[player]?canvas = map{}
    CloseUIEvent:event() = event(){}
    var PlayerManagerOP:?player_manager = false
    @editable OpenUIButton:button_device = button_device{}
    
    Initialize(PlayerManager:player_manager):void=
        set PlayerManagerOP = option{PlayerManager}
        OpenUIButton.InteractedWithEvent.Subscribe(ShowUI)
        spawn {CloseUIEventListener()}

    CloseUIEventListener()<suspends>:void=
        loop:
            CloseUIEvent.Await()
            Players:= creative_device{}.GetPlayspace().GetPlayers()
            for (Player:Players) do CloseUI(Player)

    CloseUI(Player:player):void=
        if (Canvas:= CanvasMap[Player]?, PlayerUI:= GetPlayerUI[Player]):
            PlayerUI.RemoveWidget(Canvas)
            if (set CanvasMap[Player] = false){}

    OnBackButtonPressed(Message:widget_message):void = CloseUI(Message.Player)

    ShowUI(Agent:agent):void=
        if (Player:= player[Agent], PlayerUI:= GetPlayerUI[Player], not CanvasMap[Player]?):
            Canvas:= CreateCanvas(Player)
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode:= ui_input_mode.All})
            if (set CanvasMap[Player] = option{Canvas}){}

    ShowTempUI(Player:player)<suspends>:void=
        ShowUI(Player)
        Sleep(5.0)
        CloseUI(Player)

    CreateCanvas(Player:player):canvas=
        BackButton:= button_loud{DefaultText:= StringToMessage("Close")}
        BackButton.OnClick().Subscribe(OnBackButtonPressed)

        canvas:
            Slots := array:
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.5, Y:= 0.5}, Maximum:= vector2{X:= 0.5, Y:= 0.5}}
                    Offsets:= margin{Right:= 100.0, Bottom:= 30.0}
                    Alignment:= vector2{X:= 0.5, Y:= 0.5}
                    SizeToContent:= true
                    Widget:= overlay:
                        Slots:= array:
                            overlay_slot:
                                HorizontalAlignment:= horizontal_alignment.Center
                                VerticalAlignment:= vertical_alignment.Center
                                Widget:= texture_block{DefaultImage:= UI.TournamentBG, DefaultDesiredSize:= vector2{X:= 1750.0, Y:= 1050.0}}
                            overlay_slot:
                                HorizontalAlignment:= horizontal_alignment.Right
                                VerticalAlignment:= vertical_alignment.Top
                                Padding:= margin{Top:= 30.0}
                                Widget:= texture_block{DefaultImage:= UI.flag_1, DefaultDesiredSize:= vector2{X:= 366.0, Y:= 182.0}}
                            overlay_slot:
                                HorizontalAlignment:= horizontal_alignment.Left
                                VerticalAlignment:= vertical_alignment.Top
                                Padding:= margin{Left:= 220.0, Top:= 40.0}
                                Widget:= texture_block{DefaultImage:= UI.Tournament_Header, DefaultDesiredSize:= vector2{X:= 714.0, Y:= 108.0}}
                            overlay_slot:
                                HorizontalAlignment:= horizontal_alignment.Left
                                VerticalAlignment:= vertical_alignment.Top
                                Padding:= margin{Left:= 40.0, Top:= 10.0}
                                Widget:= texture_block{DefaultImage:= UI.MancityStamp, DefaultDesiredSize:= vector2{X:= 150.0, Y:= 150.0}}
                            overlay_slot:
                                HorizontalAlignment:= horizontal_alignment.Center
                                VerticalAlignment:= vertical_alignment.Top
                                Padding:= margin{Top:= 165.0}
                                Widget:= texture_block{DefaultImage:= UI.TopBar, DefaultDesiredSize:= vector2{X:= 1623.0, Y:= 74.0}}
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.5, Y:= 0.5}, Maximum:= vector2{X:= 0.5, Y:= 0.5}}
                    Offsets:= margin{Left:= 700.0, Top:= -440.0, Right:= 220.0, Bottom:= 60.0}
                    Alignment:= vector2{X:= 0.5, Y:= 0.5}
                    SizeToContent:= false
                    ZOrder:= 1
                    Widget:= BackButton
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.5, Y:= 0.5}, Maximum:= vector2{X:= 0.5, Y:= 0.5}}
                    Offsets:= margin{Top:= 115.0, Right:= 1623.0, Bottom:= 800.0}
                    Alignment:= vector2{X:= 0.5, Y:= 0.5}
                    SizeToContent:= false
                    ZOrder:= 2
                    Widget:= stack_box:
                        Orientation:= orientation.Vertical
                        Slots:= CreateLeaderboard(Player)

    CreateLeaderboard(CurrentPlayer:player):[]stack_box_slot=
        Players:= PlayerManagerOP?.GetAllActivePlayersSortedByScore() or array{}
        for(Index->Player:Players, FortChar:= Player.GetFortCharacter[], PlayerClass:= PlayerManagerOP?.PlayerClassArray[FortChar]):
            AlternateColor:= if (Mod[Index, 2] = 0) then NamedColors.White else MakeColorFromHex("5DC1EE")
            Top3Padding:= if (Index <= 2) then 1.0 else -3.5

            Opacity:= if(Player = CurrentPlayer) then 1.0 else 0.7
            Padding:= if(Player = CurrentPlayer) then 1.5 else Top3Padding
            BGColor:= if(Player = CurrentPlayer) then MakeColorFromHex("001838") else AlternateColor
            TextColor:= if(Player = CurrentPlayer) then MakeColorFromHex("3BD6FF") else MakeColorFromHex("001838")

            stack_box_slot:
                HorizontalAlignment:= horizontal_alignment.Fill
                VerticalAlignment:= vertical_alignment.Top
                Widget:= overlay:
                    Slots:= array:
                        overlay_slot:
                            HorizontalAlignment:= horizontal_alignment.Fill
                            VerticalAlignment:= vertical_alignment.Fill
                            Widget:= color_block{DefaultColor:= BGColor, DefaultOpacity:= Opacity}
                        overlay_slot:
                            HorizontalAlignment:= horizontal_alignment.Fill
                            VerticalAlignment:= vertical_alignment.Fill
                            Widget:= stack_box:
                                Orientation:= orientation.Horizontal
                                Slots:= array:
                                    stack_box_slot:
                                        HorizontalAlignment:= horizontal_alignment.Center
                                        VerticalAlignment:= vertical_alignment.Center
                                        Padding:= margin{Top:=Padding, Bottom:=Padding}
                                        Distribution:= option{0.35}
                                        Widget:= text_block{DefaultText:= StringToMessage("{Index + 1}"), DefaultTextColor:= TextColor, DefaultJustification:= text_justification.Center}
                                    stack_box_slot:
                                        HorizontalAlignment:= horizontal_alignment.Center
                                        VerticalAlignment:= vertical_alignment.Center
                                        Padding:= margin{Top:=Padding, Bottom:=Padding}
                                        Distribution:= option{1.0}
                                        Widget:= text_block{DefaultText:= PlayerToMessage(Player), DefaultTextColor:= TextColor, DefaultJustification:= text_justification.Center}
                                    stack_box_slot:
                                        HorizontalAlignment:= horizontal_alignment.Center
                                        VerticalAlignment:= vertical_alignment.Center
                                        Padding:= margin{Top:=Padding, Bottom:=Padding}
                                        Distribution:= option{0.45}
                                        Widget:= text_block{DefaultText:= StringToMessage("{PlayerClass.Eliminations}"), DefaultTextColor:= TextColor, DefaultJustification:= text_justification.Center}
                                    stack_box_slot:
                                        HorizontalAlignment:= horizontal_alignment.Center
                                        VerticalAlignment:= vertical_alignment.Center
                                        Padding:= margin{Top:=Padding, Bottom:=Padding}
                                        Distribution:= option{0.45}
                                        Widget:= text_block{DefaultText:= StringToMessage("{PlayerClass.MatchesWon}"), DefaultTextColor:= TextColor, DefaultJustification:= text_justification.Center}
                                    stack_box_slot:
                                        HorizontalAlignment:= horizontal_alignment.Center
                                        VerticalAlignment:= vertical_alignment.Center
                                        Padding:= margin{Top:=Padding, Bottom:=Padding}
                                        Distribution:= option{0.45}
                                        Widget:= text_block{DefaultText:= StringToMessage("{PlayerClass.Score}"), DefaultTextColor:= TextColor, DefaultJustification:= text_justification.Center}
