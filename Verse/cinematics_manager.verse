using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

cinematics_manager := class<concrete>:
    @editable LightsControlCinematicDevice: cinematic_sequence_device = cinematic_sequence_device{} 
    @editable MatchEndingCinematic: cinematic_sequence_device = cinematic_sequence_device{}

    PlayMatchEndingCinematic<public>()<suspends>: void = {
        MatchEndingCinematic.Play()
        Sleep(10.0)
    }

    SetRedLightsOnHub<public>(Boolean: logic)<suspends>: void = {
        if (Boolean = true)
        {
            LightsControlCinematicDevice.SetPlaybackFrame(20)
            Sleep(0.033)
            LightsControlCinematicDevice.Play()
            Sleep(0.033)
            LightsControlCinematicDevice.Pause()
        }
        else 
        {
            LightsControlCinematicDevice.SetPlaybackFrame(1)
            Sleep(0.033)
            LightsControlCinematicDevice.Play()
            Sleep(0.033)
            LightsControlCinematicDevice.Pause()
        } 
    }