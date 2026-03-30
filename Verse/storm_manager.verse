
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

storm_manager := class<concrete>:

    @editable StormArray: []basic_storm_controller_device = array{}

    ResetStorms(): void = {
        for (Storm : StormArray) do Storm.DestroyStorm();
    }

    GenerateStorms(): void = {
        for (Storm : StormArray) do Storm.GenerateStorm()
    }
