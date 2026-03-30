using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { Karta.BetterPrint }

screens_manager := class(creative_device):

    @editable Screen_ROUND: creative_prop = creative_prop{}
    @editable Screen_FINAL_ROUND: creative_prop = creative_prop{}
    @editable Screen_FINAL_ROUND2: creative_prop = creative_prop{}
    @editable Screen_ROUND_ENDS_IN: creative_prop = creative_prop{}
    @editable Screen_ROUND_STARTS_IN: creative_prop = creative_prop{}
    @editable Screen_MATCH_STARTS_IN: creative_prop = creative_prop{}
    @editable Screen_WINNER: creative_prop = creative_prop{}
    @editable Screen_WINNER2: creative_prop = creative_prop{}
    @editable Screen_MATCH_TIME: creative_prop = creative_prop{}

    @editable CurrentRoundNumber: billboard_device = billboard_device{}
    @editable DisableFinalRoundScreenText: trigger_device = trigger_device{}
    @editable EnableFinalRoundScreenText: trigger_device = trigger_device{}

    InitializeScreens<public>()<suspends>: void = {
        Screen_ROUND.Show()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_ROUND_ENDS_IN.Hide()
        Screen_ROUND_STARTS_IN.Show()
        Screen_WINNER.Hide()
        Screen_WINNER2.Hide()
        Screen_MATCH_STARTS_IN.Hide()
        Screen_MATCH_TIME.Show()
    }

    UpdateScreensForRoundStart<public>(): void = {
        Screen_ROUND_ENDS_IN.Show()
        Screen_ROUND_STARTS_IN.Hide()
    }

    UpdateScreensForFinalRound<public>(): void = {
        Screen_ROUND.Hide()
        Screen_FINAL_ROUND.Show()
        Screen_FINAL_ROUND2.Show()
        Screen_ROUND_ENDS_IN.Hide()
        Screen_ROUND_STARTS_IN.Show()
        Screen_WINNER.Hide()
        Screen_WINNER2.Hide()
        Screen_MATCH_TIME.Hide()
    }

    UpdateScreensForPreparingNormalRound<public>(): void = {
        Screen_ROUND_ENDS_IN.Hide()
        Screen_ROUND_STARTS_IN.Show()
    }

    UpdateScreensForNextMatch<public>(): void = {
        Screen_MATCH_STARTS_IN.Hide()
        Screen_WINNER.Hide()
        Screen_ROUND.Show()
        Screen_MATCH_TIME.Show()
    }

    UpdateScreensForNextMatchPreparation<public>(): void = {
        Screen_MATCH_STARTS_IN.Show()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_WINNER2.Hide()
    }

    UpdateScreensForMatchEnd<public>(): void = {
        Screen_ROUND.Hide()
        Screen_FINAL_ROUND.Hide()
        Screen_FINAL_ROUND2.Hide()
        Screen_ROUND_ENDS_IN.Hide()
        Screen_ROUND_STARTS_IN.Hide()
        Screen_WINNER.Show()
        Screen_WINNER2.Show()
        Screen_MATCH_TIME.Hide()
    }

    EnableFinalRoundScreenTextF<public>(Bool: logic): void = {
        if (Bool = true) then EnableFinalRoundScreenText.Trigger() else DisableFinalRoundScreenText.Trigger()
    }

    UpdateRoundNumber(RoundNumber: int): void = {
        CurrentRoundNumber.SetText(StringToMessage("{RoundNumber+1}"))
        CurrentRoundNumber.UpdateDisplay()
    }