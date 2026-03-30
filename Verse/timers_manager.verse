using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { Karta.BetterPrint }

timers_manager := class<concrete>:
    @editable NewRoundTimer: timer_device = timer_device{}
    @editable NextRoundTimer: billboard_device = billboard_device{}
    @editable MatchTimer: billboard_device = billboard_device{}
    @editable NextMatchTimerDevice<public>: timer_device = timer_device{}
    @editable NextMatchUICountDown: timer_device = timer_device{}

    var EstimatedTimeLeft: int = 0

    GetEstimatedTimeLeft<public>(): int = {
        return EstimatedTimeLeft
    }

    SetEstimatedTimeLeft<public>(Value: int): void = {
        set EstimatedTimeLeft = Value
    }

    UpdateEstimatedTimeLeftText<public>(): void = {
        NextRoundTimer.SetText(StringToMessage("{EstimatedTimeLeft}"))
        NextRoundTimer.UpdateDisplay()
    }

    UpdateTimersLoop<public>()<suspends>:void={
        loop 
        {
            Sleep(1.0)
            UpdateEstimatedTimeLeft()
            UpdateMatchTimer()
        }
    }

    UpdateEstimatedTimeLeft<public>(): void = {
        if (EstimatedTimeLeft > 0). set EstimatedTimeLeft -= 1
        UpdateEstimatedTimeLeftText()
    }

    UpdateMatchTimer<public>(): void = {
        if:
            TimeLeftTotal := NextMatchTimerDevice.GetActiveDuration()
            TimeLeftMinutes := Floor[TimeLeftTotal / 60.0]
            TimeLeftSeconds := Floor[TimeLeftTotal - TimeLeftMinutes * 60.0]
        then:
            var TimeLeftMinutesString: string = "{TimeLeftMinutes}"
            var TimeLeftSecondsString: string = "{TimeLeftSeconds}"
            if (TimeLeftMinutesString.Length < 2) then set TimeLeftMinutesString = "0" + TimeLeftMinutesString
            if (TimeLeftSecondsString.Length < 2) then set TimeLeftSecondsString = "0" + TimeLeftSecondsString
            MatchTimer.SetText(StringToMessage("{TimeLeftMinutesString}:{TimeLeftSecondsString}"))
            MatchTimer.UpdateDisplay()
    }

    EnableAndStartNewRoundTimer<public>(): void = {
        NewRoundTimer.Enable()
        NewRoundTimer.Start()
    }

    StartNextMatchTimerDevice<public>(): void = {
        NextMatchTimerDevice.Start()
    }

    UpdateStartOfNextMatchDurationTimer<public>(MatchDuration: float): void = {
        NextMatchTimerDevice.SetMaxDuration(Max(MatchDuration, 300.0))
        NextMatchTimerDevice.Reset()
        NextMatchTimerDevice.Start()
    }

    UpdateNextMatchTimerSettings<public>()<suspends>: void = {
        NextMatchTimerDevice.Reset()
        NextMatchTimerDevice.SetMaxDuration(10.0)
        NextMatchTimerDevice.Start()
        MatchTimer.ShowText()
        Sleep(5.0)
        NextMatchUICountDown.Reset()
        NextMatchUICountDown.SetMaxDuration(NextMatchTimerDevice.GetActiveDuration() - 0.5)
        NextMatchUICountDown.Start()
        Sleep(6.0)
    }

    