using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Devices/CreativeAnimation }
using { /Fortnite.com/Devices/CreativeAnimation/InterpolationTypes }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/Random }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

Karta<public>:= module:
    
    Subscribe<public>:= module:

        (Listenable : listenable(agent)).SubscribeAgent<public>(OutputFunc : tuple(agent, t)->void, ExtraData : t where t:type) : cancelable =
            Wrapper := wrapper_agent(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
            Listenable.Subscribe(Wrapper.InputFunc)
        
        wrapper_agent(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: tuple(agent, t) -> void
            InputFunc<public>(Agent : agent):void = OutputFunc(Agent, ExtraData)

        (Listenable : listenable(player)).SubscribePlayer<public>(OutputFunc : tuple(player, t)->void, ExtraData : t where t:type) : cancelable =
            Wrapper := wrapper_player(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
            Listenable.Subscribe(Wrapper.InputFunc)
        
        wrapper_player(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: tuple(player, t) -> void
            InputFunc<public>(Player : player):void = OutputFunc(Player, ExtraData)

        (Listenable : listenable(tuple(agent, float))).SubscribeReleased<public>(OutputFunc : tuple(agent, float, t)->void, ExtraData : t where t:type) : cancelable =
                    Wrapper := wrapper_released(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
                    Listenable.Subscribe(Wrapper.InputFunc)
        
        wrapper_released(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: tuple(agent, float, t) -> void
            InputFunc<public>(Agent : agent, Float : float):void = OutputFunc(Agent, Float, ExtraData)

        (ListenableOptional : listenable(?agent)).SubscribeAgentOptional<public>(OutputFunc : tuple(?agent, t)->void, ExtraData : t where t:type) : cancelable =
            Wrapper := wrapper_agent_optional(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
            ListenableOptional.Subscribe(Wrapper.InputFunc)
        
        wrapper_agent_optional<public>(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: tuple(?agent, t) -> void
            InputFunc<public>(Agent : ?agent):void = OutputFunc(Agent, ExtraData)
        
        (ListenableDamage : listenable(damage_result)).SubscribeDamage<public>(OutputFunc : tuple(damage_result, t)->void, ExtraData : t where t:type) : cancelable =
            Wrapper := wrapper_damage_optional(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
            ListenableDamage.Subscribe(Wrapper.InputFunc)
        
        wrapper_damage_optional(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: tuple(damage_result, t) -> void
            InputFunc<public>(Damage : damage_result):void = OutputFunc(Damage, ExtraData)
        
        (Listenable : listenable(tuple())).SubscribeEmpty<public>(OutputFunc : t -> void, ExtraData : t where t:type) : cancelable =
            Wrapper := wrapper_empty(t) {ExtraData := ExtraData, OutputFunc := OutputFunc}
            Listenable.Subscribe(Wrapper.InputFunc)
        
        wrapper_empty<public>(t : type) := class():
            ExtraData<public>: t;
            OutputFunc<public>: t -> void
            InputFunc<public>():void = OutputFunc(ExtraData)

    Utility<public>:= module:

        GetPlayers<public>()<transacts>:[]player={
            creative_device{}.GetPlayspace().GetPlayers()
        }

        GetPlayerCount<public>()<transacts>:int={
            GetPlayers().Length
        }

        GetPlayer<public>(Index:int)<transacts>:?player={
            if (Player:= GetPlayers()[Index]):
                option {Player}
            else:
                false
        }

        GetAgents<public>()<transacts>:[]agent={
            for:
                Player:GetPlayers()
                Agent:=agent[Player]
            do:
                Agent
        }

        GetAgent<public>()<transacts>:?agent={
            if (Agent:= GetAgents()[0]):
                option {Agent}
            else:
                false
        }

        GetPlayerTeamIndex<public>(Player:player)<transacts>:int={
            TeamCollection := creative_device{}.GetPlayspace().GetTeamCollection()
            Teams:= TeamCollection.GetTeams()
            if (PlayerTeam := TeamCollection.GetTeam[Player]):
                for (Index->Team:Teams):
                    if (PlayerTeam = Team):
                        return Index
            return -1
        }

        GetFortCharacters<public>()<transacts>:[]fort_character={
            for:
                Player:GetPlayers()
                Agent:=agent[Player]
                FortChar:= Agent.GetFortCharacter[]
            do:
                FortChar
        }

        GetFortCharacter<public>(Index:int)<transacts>:?fort_character={
            if (FortChar:= GetFortCharacters()[Index]):
                option {FortChar}
            else:
                false
        }

        (PlayerReference:player_reference_device).GetAgentRollback<public>()<transacts>:?agent={
            for (Agent:GetAgents()):
                if (PlayerReference.IsReferenced[Agent]):
                    return option{Agent}
            return false
        }
        
        (State:animation_controller_state).ToString<public>()<transacts>:string={
            case(State):
                animation_controller_state.InvalidObject => "InvalidObject",
                animation_controller_state.AnimationNotSet => "AnimationNotSet",
                animation_controller_state.Stopped => "Stopped",
                animation_controller_state.Playing => "Playing",
                animation_controller_state.Paused => "Paused"
        }

        (Logic:logic).ToString<public>()<transacts>:string= if(Logic?) then "t" else "f"

        (CurrentMap:[comparable]comparable).RemoveElementFromMap<public>(ElementToRemove:comparable):[comparable]comparable={
        var NewMap:[comparable]comparable = map{}
        for (Key -> Value : CurrentMap, Key <> ElementToRemove):
            set NewMap = ConcatenateMaps(NewMap, map{Key => Value})
        return NewMap
        }

        Sum<public>(Nums:[]int)<transacts>:int={
            var Total:int=0
            for(Num:Nums):
                set Total += Num
            return Total
        }

        (Nums:[]int).Sum<public>()<transacts>:int={
            Sum(Nums)
        }

        RoundToDecimalPlaces<public>(Value:float, DecimalPlaces:int)<reads><allocates><decides>:float =
            DecimalPlaces >= 0
            Multiplier := Pow(10.0, DecimalPlaces * 1.0)
            RoundedValues := Round[Value * Multiplier] * 1.0
            return RoundedValues / Multiplier
        
        RoundToDecimalPlacesStr<public>(Value:float, DecimalPlaces:int)<decides><transacts>:string =
            DecimalPlaces >= 0
            Multiplier := Pow(10.0, DecimalPlaces * 1.0)
            RoundedValues := Round[Value * Multiplier] * 1.0
            Val: float = RoundedValues / Multiplier
            var Result: string = "NaN"
            if (ResultTmp := ToString(Val).Slice[0,ToString(Round[Val]).Length + DecimalPlaces + 1]):
                set Result = ResultTmp
            return Result
        
        (Vector:vector3).Magnitude<public>()<transacts>:float={
            return Sqrt(
                Pow(Vector.X, 2.0) +
                Pow(Vector.Y, 2.0) +
                Pow(Vector.Z, 2.0))
        }
        
        Max<public>(VectorA:vector3, VectorB:vector3):vector3={
            return vector3{
                X:= Max(VectorA.X, VectorB.X),
                Y:= Max(VectorA.Y, VectorB.Z),
                Z:= Max(VectorA.Z, VectorB.Z)}
        }
        
        Min<public>(VectorA:vector3, VectorB:vector3):vector3={
            return vector3{
                X:= Min(VectorA.X, VectorB.X),
                Y:= Min(VectorA.Y, VectorB.Z),
                Z:= Min(VectorA.Z, VectorB.Z)}
        }

        GetAngle<public>(VectorA:vector3, VectorB:vector3)<transacts>:float={
            Dot:= DotProduct(VectorA, VectorB)
            MagA:= VectorA.Length()
            MagB:= VectorB.Length()
            Radians:= ArcCos(Dot / (MagA * MagB))
            Degrees:= RadiansToDegrees(Radians)
            return Degrees
        }

        GetWeightedInt<public>(Low:int, High:int, Weight:float)<transacts>:int={
            var Bias:float = Weight
            if (Bias < 0.0):
                set Bias = 0.0
            if (Bias > 1.0):
                set Bias = 1.0

            var BiasDirection:float = 0.0
            if (Bias > 0.5):
                set BiasDirection = 1.0
            else:
                set BiasDirection = 1.0 - Bias
            
            var Adjustment:float = 0.0
            if (Bias <= 0.5):
                set Adjustment = Bias
            else:
                set Adjustment = 1.0 - Bias

            RandomFloat:= GetRandomFloat(0.0, 1.0)
            WeightedFloat:= Pow(RandomFloat, BiasDirection * Adjustment)
            var Result:int = 0

            if (FinalValue:= Low + Round[WeightedFloat * (High - Low + 1)]):
                set Result = FinalValue

            return Result
            }

            Range<public>(Value:int)<transacts>:[]int={
                var Result:[]int = array{}
                for (Index:= 0..Value-1):
                    set Result += array{Index}
                return Result
            }

    Raycast<public>:= module:

        ray<public>:=struct:
            Origin<public>:vector3
            Direction<public>:vector3
            Thickness<public>:float=20.0
            Range<public>:float=200.0

        HasIntersected<public>(Ray:ray, Intersection:vector3)<transacts>:logic={
            if:
                NormalizedDirection:= Ray.Direction.MakeUnitVector[]
                ToPoint:= Intersection - Ray.Origin
                ClosestPoint:= Ray.Origin + NormalizedDirection * DotProduct(ToPoint, NormalizedDirection)
                DistanceToClosestPoint:= Distance(ClosestPoint, Intersection)
                DistanceFromOrigin:= Distance(Ray.Origin, ClosestPoint)
            then:
                return logic{ DistanceToClosestPoint <= Ray.Thickness and DistanceFromOrigin <= Ray.Range }
            return false
        }

    BetterMove<public>:= module:

        (Prop:creative_prop).MoveProp<public>(Pos:vector3, ?Rot:rotation=IdentityRotation(), ?Scale:vector3=vector3{X:=1.0, Y:=1.0, Z:=1.0}, ?Time:float=0.0, ?Interpolation:cubic_bezier_parameters=InterpolationTypes.Linear)<suspends>:void={
            if(AnimController:= Prop.GetAnimationController[]):
                Transform:= Prop.GetTransform()

                DeltaLocation:= Pos - Transform.Translation 
                DeltaRotation:= Rot.UnrotateBy(Transform.Rotation)
                DeltaScale:= vector3:
                    X:= NonZeroDivide(Scale.X, Transform.Scale.X)
                    Y:= NonZeroDivide(Scale.Y, Transform.Scale.Y)
                    Z:= NonZeroDivide(Scale.Z, Transform.Scale.Z)

                Keyframes:= array:
                    keyframe_delta:
                        DeltaLocation:= DeltaLocation
                        DeltaRotation:= DeltaRotation
                        DeltaScale:= DeltaScale
                        Time:= Time
                        Interpolation:= Interpolation
                
                AnimController.SetAnimation(Keyframes, ?Mode:=animation_mode.OneShot)
                AnimController.Play()
                AnimController.AwaitNextKeyframe()
        }

        (Prop:creative_prop).MoveProp<public>(Transform:transform, ?Time:float=0.0, ?Interpolation:cubic_bezier_parameters=InterpolationTypes.Linear)<suspends>:void={
            Prop.MoveProp(Transform.Translation, ?Rot:=Transform.Rotation, ?Scale:=Transform.Scale, ?Time:=Time, ?Interpolation:=Interpolation)
        }

        NonZeroDivide(Num:float, Denom:float)<transacts>:float={
            if (Denom = 0.0):
                return 0.001
            return Num / Denom
        }
        
    BetterInput<public>:= module:

        input_triggers<public>:=class<concrete>:
            @editable Fire<public>:input_trigger_device=input_trigger_device{}
            @editable Target<public>:input_trigger_device=input_trigger_device{}
            @editable Crouch<public>:input_trigger_device=input_trigger_device{}
            @editable Jump<public>:input_trigger_device=input_trigger_device{}
            @editable Sprint<public>:input_trigger_device=input_trigger_device{}
            @editable Interact<public>:input_trigger_device=input_trigger_device{}
            @editable Forward<public>:input_trigger_device=input_trigger_device{}
            @editable Backward<public>:input_trigger_device=input_trigger_device{}
            @editable Left<public>:input_trigger_device=input_trigger_device{}
            @editable Right<public>:input_trigger_device=input_trigger_device{}
            @editable PreviousItem<public>:input_trigger_device=input_trigger_device{}
            @editable NextItem<public>:input_trigger_device=input_trigger_device{}
            @editable SwapQuickitem<public>:input_trigger_device=input_trigger_device{}
            @editable HarvestingTool<public>:input_trigger_device=input_trigger_device{}

    Noise<public>:= module:
        #? Potential improvement, make it possible to pass a custom seed as an optional value
        SEED: int = 0;

        Hash: []int = array{208,34,231,213,32,248,233,56,161,78,24,140,71,48,140,254,245,255,247,247,40,185,248,251,245,28,124,204,204,76,36,1,107,28,234,163,202,224,245,128,167,204,9,92,217,54,239,174,173,102,193,189,190,121,100,108,167,44,43,77,180,204,8,81,70,223,11,38,24,254,210,210,177,32,81,195,243,125,8,169,112,32,97,53,195,13,203,9,47,104,125,117,114,124,165,203,181,235,193,206,70,180,174,0,167,181,41,164,30,116,127,198,245,146,87,224,149,206,57,4,192,210,65,210,129,240,178,105,228,108,245,148,140,40,35,195,38,58,65,207,215,253,65,85,208,76,62,3,237,55,89,232,50,217,64,244,157,199,121,252,90,17,212,203,149,152,140,187,234,177,73,174,193,100,192,143,97,53,145,135,19,103,13,90,135,151,199,91,239,247,33,39,145,101,120,99,3,186,86,99,41,237,203,111,79,220,135,158,42,30,154,120,67,87,167,135,176,183,191,253,115,184,21,233,58,129,233,142,39,128,211,118,137,139,255,114,20,218,113,154,27,127,246,250,1,8,198,250,209,92,222,173,21,88,102,219}

        noise2(x: int, y: int):int={
            if (tmp: int = Hash[Mod[(y + SEED),256]], ret := Hash[Mod[(tmp + x), 256]]):
                return ret;
            return 0
        }

        lin_inter(x: float, y: float, s: float):float={
            return x + s * (y-x);
        }

        smooth_inter(x: float, y: float, s: float):float={
            return lin_inter(x, y, s * s * (3.0-2.0*s));
        }

        noise2d(x: float, y: float):float={
            if (x_int: int = Int[x], y_int: int = Int[y]):
                x_frac: float = x - (x_int*1.0);
                y_frac: float = y - (y_int*1.0);
                s: int = noise2(x_int, y_int);
                t: int = noise2(x_int+1, y_int);
                u: int = noise2(x_int, y_int+1);
                v: int = noise2(x_int+1, y_int+1);
                low: float = smooth_inter(s*1.0, t*1.0, x_frac*1.0);
                high: float = smooth_inter(u*1.0, v*1.0, x_frac*1.0);
                return smooth_inter(low*1.0, high*1.0, y_frac*1.0)*1.0;
            return 0.0
        }

        perlin2d<public>(x: float, y: float, freq: float, depth: float):float=
        {
            var xa: float = (x+1.0)*freq;
            var ya: float = (y+1.0)*freq;
            var amp: float = 1.0;
            var fin: float = 0.0;
            var div: float = 0.0;

            var i: int=0;
            var depthInt: int = 0;
            if (newvar := Int[depth], set depthInt = newvar){}
            loop:
                if (i >= depthInt) then break
                set div += 256 * amp;
                set fin += noise2d(xa, ya) * amp;
                set amp = amp / 2.0;
                set xa = xa * 2.0;
                set ya = ya * 2.0;
                set i = i + 1

            return fin/div;
        }


    BetterPrint<public>:= module:
    
        PrintError<public>(String:string):void={
            Print("{String}", ?Color:=color{R:=1.0,G:=0.0,B:=0.0}, ?Duration:=10.0)
        }

        PrintWarning<public>(String:string):void={
            Print("{String}", ?Color:=color{R:=1.0,G:=1.0,B:=0.0}, ?Duration:=5.0)
        }

        PrintInfo<public>(String:string):void={
            Print("{String}", ?Color:=color{R:=0.0,G:=0.0,B:=1.0})
        }

        PlayerToMessage<public><localizes>(Agent:agent):message = "{Agent}"
        StringToMessage<public><localizes>(String:string):message = "{String}"
        CombineMessages<public><localizes>(Message1: message, Message2: message):message = "{Message1}{Message2}"

        operator'+'<public>(M1:message, M2:message):message=
            return CombineMessages(M1, M2)

        operator'+'<public>(S:[]char, M:message):message=
            return CombineMessages(StringToMessage(S), M)

        operator'+'<public>(M:message, S:[]char):message=
            return CombineMessages(M, StringToMessage(S))

        operator'+'<public>(M:message, A: agent):message=
            return CombineMessages(M, PlayerToMessage(A))

        operator'+'<public>(A: agent, M: message):message=
            return CombineMessages(M, PlayerToMessage(A))

        operator'+'<public>(S:[]char, A: agent):message=
            return StringToMessage(S) + A

        operator'+'<public>(A: agent, S:[]char):message=
            return A + StringToMessage(S)
    
    Sort<public> := module:
        (Input:[]t where t:type).QuickSort<public>(CompareFunction(Element1:t, Element2:t)<transacts>:int)<transacts>:[]t = 

            if (Input.Length <= 1):
                return Input
        
            var Less : []t = array {}
            var Equal : []t = array {}
            var Greater : []t = array {}
        
            if (Pivot := Input[Int[Input.Length * 0.5]]):
                for (Element : Input):
                    Result := CompareFunction(Element, Pivot)
                    ArrayElement := array { Element }
                    if (Result < 0):
                        set Less += ArrayElement
                    else if (Result > 0):
                        set Greater += ArrayElement
                    else:
                        set Equal += ArrayElement
        
            Less.QuickSort(CompareFunction) + Equal + Greater.QuickSort(CompareFunction)