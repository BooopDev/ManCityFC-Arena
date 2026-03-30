using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { Karta.Utility }
using { Karta.BetterPrint }
goal_scoring := class<concrete>:

    @editable TextDevice:hud_message_device = hud_message_device{}
    @editable GoalTracker:tracker_device = tracker_device{}
    @editable GoalTrigger:trigger_device = trigger_device{}
    @editable Accolade10:accolades_device = accolades_device{}
    @editable Accolade100:accolades_device = accolades_device{}
    @editable AnalyticsDevice:analytics_device = analytics_device{}

    var HasCompleted:logic = false

    Initialize():void=
        GoalTrigger.TriggeredEvent.Subscribe(OnGoalTriggered)
        GoalTracker.CompleteEvent.Subscribe(OnTrackerComplete)

    OnGoalTriggered(AgentOP:?agent):void=
        if (Agent:= AgentOP?, GoalTracker.IsActive[Agent]):
            GoalTracker.Increment(Agent)
            if (Mod[GoalTracker.GetValue(), 10] = 0):
                for (Player:GetPlayers()) do Accolade10.Award(Player)

    OnTrackerComplete(Agent:agent):void=
        if (HasCompleted?) then return
        set HasCompleted = true
        AnalyticsDevice.Submit(Agent)
        for (Player:GetPlayers()):
            Accolade100.Award(Player)

    RemoveFromAll():void = GoalTracker.RemoveFromAll()
    AssignToAll():void = GoalTracker.AssignToAll()
    AssignTo(PlayerClass:player_class):void = if (Agent:= PlayerClass.Agent?). GoalTracker.Assign(Agent)