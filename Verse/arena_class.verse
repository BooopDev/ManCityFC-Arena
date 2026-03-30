using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

team_class<public> := class<public><concrete>:

arena_class<public> := class<public><concrete>:
    @editable Teleporters: []teleporter_device = array{}
    @editable ExplosiveDevice: ?explosive_device = false
    @editable BackupExplosiveDevice: ?explosive_device = false
    
    var PlayerClassArray: []player_class = array{} 
    var InProgress: logic = false