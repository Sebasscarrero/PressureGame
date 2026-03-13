using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Assets }

Assets := module:
    Background<public>:= module:
        PressIf<public>:= module:
    Buttons<public>:= module:
    ButtonRing<public>:= module:
    TimerDots<public>:= module:
    Logos<public>:= module:
    Shapes<public>:= module:

RemoveKeyFromMap(ExampleMap:[string]int, ElementToRemove:string):[string]int= {
    var NewMap:[string]int = map{}
    for (Key -> Value : ExampleMap, Key <> ElementToRemove):
        set NewMap = ConcatenateMaps(NewMap, map{Key => Value})
    return NewMap
}

# Remove a specific agent from the array
RemoveAgentFromArray(Agents: []agent, TargetAgent: agent) : []agent =
    for (Agent : Agents, Agent <> TargetAgent):
        Agent

CreateMessage<localizes>(Str:string):message = "{Str}"
GetPlayerName<localizes>(Agent:agent):message = "{Agent}"
ConcatenateMessages<public><localizes>(Lhs:message, Rhs:message):message = "{Lhs}{Rhs}"
ConcatenateThreeMessages<public><localizes>(One:message, Two:message, Three:message):message = "{One}{Two}{Three}"

# Converts a float to int using Floor in a failure context
FloatToInt(Value:float):int =
    if (Result := Floor[Value]):
        Result
    else:
        0

# Clamp value to MaxValue
ClampValueWithMaxValue(Value:float, MaxValue: float)<transacts>:float =
    if (Value >= MaxValue) then MaxValue else Value

# Code to be able to pass more arguments to event subscriptions. Works for events that send an agent and that don't send anything.
(Listenable : listenable(agent)).SubscribeAgent(OutputFunc : tuple(agent, t)->void, ExtraData : t where t:type) : cancelable =
    Wrapper := wrapper_agent(t){ExtraData := ExtraData, OutputFunc := OutputFunc}
    Listenable.Subscribe(Wrapper.InputFunc)
wrapper_agent(t : type) := class():
    ExtraData : t;
    OutputFunc : tuple(agent, t) -> void
    InputFunc(Agent : agent):void = OutputFunc(Agent, ExtraData)

GetTimerDotsImages():[]texture =
    array{
        Assets.TimerDots.Timer_0,
        Assets.TimerDots.Timer_1,
        Assets.TimerDots.Timer_2,
        Assets.TimerDots.Timer_3,
        Assets.TimerDots.Timer_4,
        Assets.TimerDots.Timer_5,
        Assets.TimerDots.Timer_6,
        Assets.TimerDots.Timer_7,
        Assets.TimerDots.Timer_8,
        Assets.TimerDots.Timer_9,
        Assets.TimerDots.Timer_10,
        Assets.TimerDots.Timer_11,
        Assets.TimerDots.Timer_12,
        Assets.TimerDots.Timer_13,
        Assets.TimerDots.Timer_14,
        Assets.TimerDots.Timer_15,
        Assets.TimerDots.Timer_16,
        Assets.TimerDots.Timer_17,
        Assets.TimerDots.Timer_18,
        Assets.TimerDots.Timer_19,
        Assets.TimerDots.Timer_20,
        Assets.TimerDots.Timer_21,
        Assets.TimerDots.Timer_22,
        Assets.TimerDots.Timer_23,
        Assets.TimerDots.Timer_24
    }