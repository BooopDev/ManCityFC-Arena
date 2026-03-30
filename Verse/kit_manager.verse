using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Playspaces }
using {Karta.Utility}
using {Karta.BetterPrint}

kit_class := class<concrete>:
    @editable ItemGranterOP: ?item_granter_device = false

kit_manager := class(creative_device):
    @editable ItemRemover: item_granter_device = item_granter_device{}
    @editable Kits: []kit_class = array{}

    RemoveKits<public>(Agent: agent): void = {
        ItemRemover.GrantItem(Agent)
    }

    # Pick random kit_class
    GetRandomKitClass<public>():kit_class={
        KitId: int = GetRandomInt(0, Kits.Length-1)
        var KitClass: kit_class = kit_class{}
        for: 
            Id -> Kit : Kits, 
            KitId = Id, 
            ItemGranter := Kit.ItemGranterOP? 
        do: 
            set KitClass = Kit
        return KitClass
    }

    # Grant a kit from kit_class to an array of players
    GrantKitToPlayers<public>(KitClass: kit_class)<suspends>: void = {
        if (ItemGranter := KitClass.ItemGranterOP?):
            ItemGranter.GrantItemToAll()
    }
