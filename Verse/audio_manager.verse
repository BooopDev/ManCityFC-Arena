using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

# A Verse-authored creative device that can be placed in a level
audio_manager := class(creative_device):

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

    Initialize<public>(): void = {
        AudioCue_HubPitchSFX.Play()
        AudioCue_StartMatchRefereeWhistle.Play();
    }

    PlayStartMatchRefereeWhistle<public>(): void = {
        AudioCue_StartMatchRefereeWhistle.Play();
    }

    PlayFullTimeRefereeWhistle<public>(): void = {
        AudioCue_FullTimeRefereeWhistle.Play()
    }

    PlayMatchEndCelebratorySequence<public>(): void = {
        AudioCue_MatchEndCelebratorySequence.Play()
    }

    StopMatchEndCelebratorySequence<public>(): void = {
        AudioCue_MatchEndCelebratorySequence.Stop()
    }
    
    PlayLastRoundAudio<public>(): void = {
        AudioCue_LastRound.Play()
    }

    PlayEndRoundWinApplause<public>(Agent: agent): void = {
        AudioCue_EndRoundWinApplause.Play(Agent)
    }