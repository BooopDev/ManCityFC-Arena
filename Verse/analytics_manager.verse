using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

analytics_manager := class(creative_device):
    @editable PlayerManager: player_manager = player_manager{}

    @editable TotalMatches: analytics_device = analytics_device{}

    @editable ServerHadRounds5: analytics_device = analytics_device{}
    @editable ServerHadRounds10: analytics_device = analytics_device{}
    @editable ServerHadRounds20: analytics_device = analytics_device{}
    @editable ServerHadRounds30: analytics_device = analytics_device{}
    var RoundCounter: int = 0
    var RoundCounterLimitHit: logic = false

    @editable PlayerPlayedMultipleMatches: analytics_device = analytics_device{}
    @editable PlayerPlayedOneMatch: analytics_device = analytics_device{}

    @editable MatchStartedWithPlayersEqualOrLessThan5: analytics_device = analytics_device{}
    @editable MatchStartedWithPlayersBetween6And11: analytics_device = analytics_device{}
    @editable MatchStartedWithPlayersBetween12And19: analytics_device = analytics_device{}
    @editable MatchStartedWithPlayersEqualOrMoreThan20: analytics_device = analytics_device{}
    var MatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed: logic = false

    @editable FinalRoundStartedWithPlayersEqualOrLessThan5: analytics_device = analytics_device{}
    @editable FinalRoundStartedWithPlayersBetween6And11: analytics_device = analytics_device{}
    @editable FinalRoundStartedWithPlayersBetween12And19: analytics_device = analytics_device{}
    @editable FinalRoundStartedWithPlayersEqualOrMoreThan20: analytics_device = analytics_device{}

    @editable PlayerEliminatedInSeconds15: analytics_device = analytics_device{}
    @editable PlayerEliminatedInSeconds30: analytics_device = analytics_device{}

    @editable PlayerStartBottom3AndWon: analytics_device = analytics_device{}
    @editable PlayerStartTop3AndWon: analytics_device = analytics_device{}

    @editable PlayerWonRoundWithoutBuilding: analytics_device = analytics_device{}
    @editable PlayerWonRoundWithBuilding: analytics_device = analytics_device{}
    @editable PlayerWonRoundAndHealed: analytics_device = analytics_device{}
    @editable CBMaterials: conditional_button_device = conditional_button_device{}
    @editable CBHeal: conditional_button_device = conditional_button_device{}
    
    @editable FirstMatchMore20players: analytics_device = analytics_device{}
    @editable FirstMatchLess20players: analytics_device = analytics_device{}

    IncreaseRoundCounter<public>(): void = {
        set RoundCounter += 1
    }

    CheckRoundCounter<public>(): void = {
        if (Agent := GetPlayspace().GetPlayers()[0])
        {
            if (RoundCounter = 5 ) { ServerHadRounds5.Submit(Agent)  }
            if (RoundCounter = 10) { ServerHadRounds10.Submit(Agent) }
            if (RoundCounter = 20) { ServerHadRounds20.Submit(Agent) }
            if (RoundCounter = 30 and RoundCounterLimitHit = false)
            {
                ServerHadRounds30.Submit(Agent)
                set RoundCounterLimitHit = true
            } 
        }
    }

    MatchStartedWithNPlayers<public>()<suspends>:void = {
        if (Agent := GetPlayspace().GetPlayers()[0])
        {
            if (MatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed = false)
            {
                if (RoundCounter >= 3)
                {
                    set MatchStartedWithNPlayersFirstMatchHaveThreeRoundsPassed = true
                    PlayerCount := GetPlayspace().GetPlayers().Length
                    if (PlayerCount <  20) { FirstMatchLess20players.Submit(Agent) }
                    if (PlayerCount >= 20) { FirstMatchMore20players.Submit(Agent) }
                }
                else. return
            }
            else if (RoundCounter = 0)
            {
                PlayerCount := GetPlayspace().GetPlayers().Length 
                if (PlayerCount <= 5                       ) { MatchStartedWithPlayersEqualOrLessThan5.Submit(Agent)  }
                if (PlayerCount >= 6  and PlayerCount <= 11) { MatchStartedWithPlayersBetween6And11.Submit(Agent)     }
                if (PlayerCount >= 12 and PlayerCount <= 19) { MatchStartedWithPlayersBetween12And19.Submit(Agent)    }
                if (PlayerCount >= 20                      ) { MatchStartedWithPlayersEqualOrMoreThan20.Submit(Agent) }
            }
        }    
    }

    FinalRoundStartedWithNPlayers<public>(): void = {
        if (Agent := GetPlayspace().GetPlayers()[0]):
            PlayerCount := GetPlayspace().GetPlayers().Length
            if (PlayerCount <= 5                       ) { FinalRoundStartedWithPlayersEqualOrLessThan5.Submit(Agent)  }
            if (PlayerCount >= 6  and PlayerCount <= 11) { FinalRoundStartedWithPlayersBetween6And11.Submit(Agent)     }
            if (PlayerCount >= 12 and PlayerCount <= 19) { MatchStartedWithPlayersBetween12And19.Submit(Agent)         }
            if (PlayerCount >= 20                      ) { FinalRoundStartedWithPlayersEqualOrMoreThan20.Submit(Agent) } 
    }

    CheckPlayerAnalytics<public>(): void = {
        for (Player : PlayerManager.PlayerClassArray):
            set Player.ADNumberOfMatches += 1
            CheckPlayerHasPlayedAtLeastOneMatch(Player)
            CheckPlayerHasPlayedMultipleMatches(Player)
    }

    CheckPlayerHasPlayedAtLeastOneMatch<public>(Player: player_class): void = {
        if (Player.ADNumberOfMatches = 1, Agent := Player.Agent?) 
        { 
            PlayerPlayedOneMatch.Submit(Agent) 
        }
    }

    CheckPlayerHasPlayedMultipleMatches<public>(Player: player_class): void = {
        if (Player.ADNumberOfMatchesFired = false and Player.ADNumberOfMatches >= 2, Agent := Player.Agent?)
        {
            set Player.ADNumberOfMatchesFired = true
            PlayerPlayedMultipleMatches.Submit(Agent)
        }
    }

    CheckTotalMatches<public>(): void = {
        if (Agent := GetPlayspace().GetPlayers()[0])
        {
            TotalMatches.Submit(Agent) 
        }
    }

    CheckEliminatedAnalytics<public>(RoundTime: float, PlayerClass1: player_class): void = {
        if (RoundTime < 15.0, Agent := PlayerClass1.Agent?)
        {
            PlayerEliminatedInSeconds15.Submit(Agent)
        }  
        else if (Agent := PlayerClass1.Agent?)
        {
            PlayerEliminatedInSeconds30.Submit(Agent)
        }
    }

    CheckRoundEndedPlayerConditions<public>(Agent: agent): void = {
        WoodRemaining  := CBMaterials.GetItemCount(Agent, 0)
        StoneRemaining := CBMaterials.GetItemCount(Agent, 1)
        MetalRemaining := CBMaterials.GetItemCount(Agent, 2)
        
        if (WoodRemaining < 500 or StoneRemaining < 300 or MetalRemaining < 100)
        {
            PlayerWonRoundWithBuilding.Submit(Agent)
        }
        else
        {
            PlayerWonRoundWithoutBuilding.Submit(Agent)
        }
            
        HealsRemaining := CBHeal.GetItemCount(Agent, 0)
        if (HealsRemaining = 0)
        {
            PlayerWonRoundAndHealed.Submit(Agent)
        }
    }

    CheckMatchEndedPlayerConditions<public>(Agent: agent): void = {
        for (Player : PlayerManager.PlayerClassArray, rAgent := Player.Agent?, Agent = rAgent){
            if (Player.ADStartTop3 = true)
            {
                PlayerStartTop3AndWon.Submit(rAgent)
            }    
            else if (Player.ADStartBottom3 = true)
            {
                PlayerStartBottom3AndWon.Submit(rAgent)
            }
            return
        }    
    }