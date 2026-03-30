using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Fortnite.com/UI }

trophy_tour := class<concrete>:

    @editable ShowUIButton:button_device = button_device{}
    @editable StampAccolade:accolades_device = accolades_device{}
    @editable Complete50Accolade:accolades_device = accolades_device{}
    @editable Complete100Accolade:accolades_device = accolades_device{}

    LightBlue:color = MakeColorFromSRGBValues(108, 173, 223)
    DarkBlue:color = MakeColorFromSRGBValues(0, 24, 56)
    Cyan:color = MakeColorFromSRGBValues(59, 214, 255)
    var CanvasMap:[player]?canvas = map{}
    CloseUIEvent:event() = event(){}
    S2M<localizes>(S:string):message = "{S}"
    (L:logic).ToInt()<transacts>:int = if (L?) then 1 else 0

    Initialize():void=
        ShowUIButton.InteractedWithEvent.Subscribe(ShowTrophyUI)
        spawn {CloseUIEventListener()}
    
    CloseUIEventListener()<suspends>:void=
        loop:
            CloseUIEvent.Await()
            Players:= creative_device{}.GetPlayspace().GetPlayers()
            for (Player:Players) do CloseUI(Player)
            ShowUIButton.Disable()
            Sleep(5.0)
            ShowUIButton.Enable()

    CloseUI(Player:player):void=
        if (Canvas:= CanvasMap[Player]?, PlayerUI:= GetPlayerUI[Player]):
            PlayerUI.RemoveWidget(Canvas)
            if (set CanvasMap[Player] = false){}

    ShowTrophyUI(Agent:agent):void=
        if (Player:= player[Agent], PlayerUI:= GetPlayerUI[Player], PersistentData:= PlayerPeristantDataMap[Player], not CanvasMap[Player]?):
            NewData:= UpdatePassport(Player, PersistentData)
            Canvas:= CreateCanvas(Player, NewData)
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode:= ui_input_mode.All})
            if (set CanvasMap[Player] = option{Canvas}){}

    UpdatePassport(Player:player, PersistentData:player_persistant_class):player_persistant_class=
        if (PersistentData.USA?): #! Update Location Here
            return PersistentData
        else:
            Total:= 1 + PersistentData.India.ToInt() + PersistentData.UAE.ToInt() + PersistentData.Brazil.ToInt() + PersistentData.Canada.ToInt() + PersistentData.USA.ToInt()
            StampAccolade.Award(Player) #! Disable when not in use
            if (Total = 3) then Complete50Accolade.Award(Player)
            if (Total = 5) then Complete100Accolade.Award(Player)

            NewData:= player_persistant_class:
                ConstructPlayerPersistentData<constructor>(PersistentData)
                USA:= true #! Update Location Here
                Complete50:= if (Total >= 3) then true else false
                Complete100:= if (Total >= 5) then true else false
            if (set PlayerPeristantDataMap[Player] = NewData){}
            return NewData

    OnBackButtonPressed(Message:widget_message):void = CloseUI(Message.Player)

    CreateCanvas(Player:player, PersistentData:player_persistant_class):canvas=
        BackButton:= button_loud{DefaultText:= S2M("Go Back")}
        BackButton.OnClick().Subscribe(OnBackButtonPressed)

        canvas:
            Slots:= array:
                canvas_slot: #* Background
                    Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
                    Offsets:= margin{Left:= 192.0, Top:= 54.0, Right:= 192.0}
                    Widget:= texture_block{DefaultImage:= UI.PassportBackground}
                canvas_slot:
                    Anchors:= anchors{Minimum:= vector2{X:= 0.0, Y:= 0.0}, Maximum:= vector2{X:= 1.0, Y:= 1.0}}
                    Offsets:= margin{Left:= 250.0, Top:= 70.0, Right:= 240.0, Bottom:= 110.0}
                    Widget:= stack_box: #* Container
                        Orientation:= orientation.Horizontal
                        Slots:= array:
                            stack_box_slot: #* Left
                                Padding:= margin{Top:= 20.0, Bottom:= 20.0, Left:= 20.0, Right:= 20.0}
                                HorizontalAlignment:= horizontal_alignment.Fill
                                VerticalAlignment:= vertical_alignment.Fill
                                Distribution:= option{1.0}
                                Widget:= stack_box:
                                    Orientation:= orientation.Vertical
                                    Slots:= CreateLeftPassport(PersistentData)
                            stack_box_slot: #* Right
                                Padding:= margin{Top:= 20.0, Bottom:= 20.0, Left:= 20.0, Right:= 20.0}
                                HorizontalAlignment:= horizontal_alignment.Fill
                                VerticalAlignment:= vertical_alignment.Fill
                                Distribution:= option{1.0}
                                Widget:= stack_box:
                                    Orientation:= orientation.Vertical
                                    Slots:= CreateRightPassport(PersistentData) + array:
                                        stack_box_slot:
                                            HorizontalAlignment:= horizontal_alignment.Fill
                                            VerticalAlignment:= vertical_alignment.Fill
                                            Distribution:= option{1.0}
                                            Widget:= overlay:
                                                Slots:= array:
                                                    overlay_slot:
                                                        Padding:= margin{Left:= 150.0, Top:= 40.0, Right:= 150.0, Bottom:= 40.0}
                                                        HorizontalAlignment:= horizontal_alignment.Fill
                                                        VerticalAlignment:= vertical_alignment.Fill
                                                        Widget:= BackButton

    CreateLeftPassport(PersistentData:player_persistant_class):[]stack_box_slot=
        array:
            stack_box_slot:
                HorizontalAlignment:= horizontal_alignment.Fill
                VerticalAlignment:= vertical_alignment.Center
                Distribution:= option{1.0}
                Widget:= texture_block{DefaultImage:= UI.passportText, DefaultDesiredSize:= vector2{X:= 600.0, Y:= 110.0}}
            CreateLocationElement(UI.India, UI.IndiaDate, PersistentData.India)
            CreateLocationElement(UI.UAE, UI.UAEDate, PersistentData.UAE)
            CreateLocationElement(UI.Brazil, UI.BrazilDate, PersistentData.Brazil)

    CreateRightPassport(PersistentData:player_persistant_class):[]stack_box_slot=
        array:
            CreateLocationElement(UI.Canada, UI.CanadaDate, PersistentData.Canada)
            CreateLocationElement(UI.USA, UI.USADate, PersistentData.USA)
            CreateAchievementElement(UI._50Complete, PersistentData.Complete50)
            CreateAchievementElement(UI._100Complete, PersistentData.Complete100)
            

    CreateLocationElement(Text:texture, Date:texture, IsStamped:logic):stack_box_slot=
        StampSize:= if (IsStamped?) then vector2{X:= 115.0, Y:= 115.0} else vector2{}
        
        stack_box_slot:
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Center
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Left
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.PassportBar, DefaultDesiredSize:= vector2{X:= 768.0, Y:= 115.0}, DefaultTint:= LightBlue}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Right
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.circle, DefaultDesiredSize:= vector2{X:= 115.0, Y:= 115.0}}
                    overlay_slot:
                        Padding:= margin{Left:= 5.0}
                        HorizontalAlignment:= horizontal_alignment.Left
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= Text, DefaultDesiredSize:= vector2{X:= 300.0, Y:= 65.0}, DefaultTint:= DarkBlue}
                    overlay_slot:
                        Padding:= margin{Left:= 220.0}
                        HorizontalAlignment:= horizontal_alignment.Left
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= Date, DefaultDesiredSize:= vector2{X:= 300.0, Y:= 65.0}, DefaultTint:= DarkBlue}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Right
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.MancityStamp, DefaultDesiredSize:= StampSize}

    CreateAchievementElement(Text:texture, IsStamped:logic):stack_box_slot=
        StampSize:= if (IsStamped?) then vector2{X:= 300.0, Y:= 65.0} else vector2{}
        
        stack_box_slot:
            HorizontalAlignment:= horizontal_alignment.Fill
            VerticalAlignment:= vertical_alignment.Center
            Distribution:= option{1.0}
            Widget:= overlay:
                Slots:= array:
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Left
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.PassportBar, DefaultDesiredSize:= vector2{X:= 768.0, Y:= 115.0}, DefaultTint:= Cyan}
                    overlay_slot:
                        HorizontalAlignment:= horizontal_alignment.Right
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.circle, DefaultDesiredSize:= vector2{X:= 115.0, Y:= 115.0}}
                    overlay_slot:
                        Padding:= margin{Left:= 5.0}
                        HorizontalAlignment:= horizontal_alignment.Left
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= Text, DefaultDesiredSize:= vector2{X:= 384.0, Y:= 83.0}, DefaultTint:= DarkBlue}
                    overlay_slot:
                        Padding:= margin{Left:= 220.0}
                        HorizontalAlignment:= horizontal_alignment.Right
                        VerticalAlignment:= vertical_alignment.Center
                        Widget:= texture_block{DefaultImage:= UI.MancityStamp, DefaultDesiredSize:= StampSize}