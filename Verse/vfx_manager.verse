using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

vfx_manager := class(creative_device):
        @editable RoundWinVFX:visual_effect_powerup_device = visual_effect_powerup_device{}
        @editable SantaHat:visual_effect_powerup_device = visual_effect_powerup_device{}
        @editable RoundWinVFXClear:visual_effect_powerup_device = visual_effect_powerup_device{}
        @editable MatchWinVFX:visual_effect_powerup_device = visual_effect_powerup_device{}
        @editable MatchWinVFXClear:visual_effect_powerup_device = visual_effect_powerup_device{}

        AddRoundWinVFX(Agent: agent): void = {
            RoundWinVFX.Pickup(Agent)
            #SantaHat.Pickup(Agent)
        }

        RemoveRoundWinVFX(): void = {
            RoundWinVFXClear.Pickup() 
        }

        RemoveRoundWinVFX(Agent: agent): void = {
            RoundWinVFXClear.Pickup(Agent)
        }

        RemoveMatchWinVFX(): void = {
            MatchWinVFXClear.Pickup()
        }

        AddMatchWinVFX(Agent: agent): void = {
            MatchWinVFX.Pickup(Agent)
            #SantaHat.Pickup(Agent)
        }