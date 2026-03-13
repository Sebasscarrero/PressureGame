
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Assets }

goal_outcome := enum:
    Continue
    Succeed
    Fail

press_rule_type := enum:
    Exact
    AtLeast
    AtMost

# -------------------------------------------------------------------------------------------------------------------------------------------
goals_device := class(creative_device):

    OnBegin<override>()<suspends>:void={}

# -------------------------------------------------------------------------------------------------------------------------------------------

round_context := class:
    var PressCount : int = 0
    var PressedThisRound : logic = false

    Reset():void =
        set PressCount = 0
        set PressedThisRound = false

    RegisterPress():void =
        set PressCount += 1
        set PressedThisRound = true
# -------------------------------------------------------------------------------------------------------------------------------------------

goal_base := class:
    var GoalText : string = "Do something"
    var GoalRoundTime : float = 5.0
    var ImageToDisplay : ?texture = false
    var FindImageToDisplay : ?texture = false

    InitBase(Text:string, RoundTime:float):goal_base =
        set GoalText = Text
        set GoalRoundTime = RoundTime
        Self

    GetText<public>():string =
        GoalText

    GetRoundTime<public>():float =
        GoalRoundTime

    GetImageToDisplay<public>():?texture =
        ImageToDisplay

    HasImage<public>():logic =
        if (ImageToDisplay?):
            true
        else:
            false

    GetFindImageToDisplay<public>():?texture =
        FindImageToDisplay

    HasFindImage<public>():logic =
        if (FindImageToDisplay?):
            true
        else:
            false

    OnRoundStart(ctx:round_context):void = {}

    OnPress(ctx:round_context):void =
        ctx.RegisterPress()

    GetEarlyOutcome(ctx:round_context):goal_outcome =
        goal_outcome.Continue

    OnRoundEnd(ctx:round_context):goal_outcome =
        goal_outcome.Fail
# -------------------------------------------------------------------------------------------------------------------------------------------

goal_press_once := class(goal_base):
    Init(Text:string, RoundTime:float)<transacts>:goal_press_once =
        set GoalText = Text
        set GoalRoundTime = RoundTime
        set ImageToDisplay = false
        Self

    GetEarlyOutcome<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Succeed else goal_outcome.Continue

    OnRoundEnd<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Succeed else goal_outcome.Fail
# -------------------------------------------------------------------------------------------------------------------------------------------

goal_press_once_find := class(goal_base):
    Init(Text:string, RoundTime:float, GoalImage:texture)<transacts>:goal_press_once_find =
        set GoalText = Text
        set GoalRoundTime = RoundTime
        set ImageToDisplay = false
        set FindImageToDisplay = option{GoalImage}
        Self

    GetEarlyOutcome<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Succeed else goal_outcome.Continue

    OnRoundEnd<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Succeed else goal_outcome.Fail


# -------------------------------------------------------------------------------------------------------------------------------------------
goal_do_not_press := class(goal_base):
    Init(RoundTime:float)<transacts>:goal_do_not_press =
        set GoalText = "DON'T PRESS"
        set GoalRoundTime = RoundTime
        set ImageToDisplay = false
        Self

    GetEarlyOutcome<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Fail else goal_outcome.Continue

    OnRoundEnd<override>(ctx:round_context):goal_outcome =
        if (ctx.PressedThisRound?) then goal_outcome.Fail else goal_outcome.Succeed


# -------------------------------------------------------------------------------------------------------------------------------------------
# PRESS COUNT FAMILY BASE
# Reusable for exact / at least / at most / expression / image-pattern goals
# -------------------------------------------------------------------------------------------------------------------------------------------
press_count_goal_base := class(goal_base):
    var RequiredPresses : int = 1
    var RuleType : press_rule_type = press_rule_type.Exact

    InitPressGoal(Text:string, Required:int, Rule:press_rule_type, RoundTime:float, GoalImage:?texture)<transacts>:press_count_goal_base =
        set GoalText = Text
        set RequiredPresses = Required
        set RuleType = Rule
        set GoalRoundTime = RoundTime
        set ImageToDisplay = GoalImage
        set FindImageToDisplay = false
        Self

    InitPressFindGoal(Text:string, Required:int, Rule:press_rule_type, RoundTime:float, GoalFindImage:?texture)<transacts>:press_count_goal_base =
        set GoalText = Text
        set RequiredPresses = Required
        set RuleType = Rule
        set GoalRoundTime = RoundTime
        set ImageToDisplay = false
        set FindImageToDisplay = GoalFindImage
        Self

    IsSuccess(ctx:round_context)<transacts>:logic =
        if (RuleType = press_rule_type.Exact):
            if (ctx.PressCount = RequiredPresses):
                true
            else:
                false
        else if (RuleType = press_rule_type.AtLeast):
            if (ctx.PressCount >= RequiredPresses):
                true
            else:
                false
        else:
            if (ctx.PressCount <= RequiredPresses):
                true
            else:
                false

    HasAlreadyFailed(ctx:round_context)<transacts>:logic =
        if (RuleType = press_rule_type.Exact):
            if (ctx.PressCount > RequiredPresses):
                true
            else:
                false
        else if (RuleType = press_rule_type.AtLeast):
            false
        else:
            if (ctx.PressCount > RequiredPresses):
                true
            else:
                false

    GetEarlyOutcome<override>(ctx:round_context):goal_outcome =
        if (HasAlreadyFailed(ctx)?):
            goal_outcome.Fail
        else:
            goal_outcome.Continue

    OnRoundEnd<override>(ctx:round_context):goal_outcome =
        if (IsSuccess(ctx)?):
            goal_outcome.Succeed
        else:
            goal_outcome.Fail
# -------------------------------------------------------------------------------------------------------------------------------------------
# PRESS EXACT TIMES
goal_press_exact_times := class(press_count_goal_base):
    Init(Text:string, Required:int, RoundTime:float)<transacts>:goal_press_exact_times =
        InitPressGoal(Text, Required, press_rule_type.Exact, RoundTime, false)
        Self

# -------------------------------------------------------------------------------------------------------------------------------------------
# PRESS AT LEAST TIMES
goal_press_at_least_times := class(press_count_goal_base):
    Init(Text:string, Required:int, RoundTime:float)<transacts>:goal_press_at_least_times =
        InitPressGoal(Text, Required, press_rule_type.AtLeast, RoundTime, false)
        Self

# -------------------------------------------------------------------------------------------------------------------------------------------
# PRESS AT MOST TIMES
goal_press_at_most_times := class(press_count_goal_base):
    Init(Text:string, Required:int, RoundTime:float)<transacts>:goal_press_at_most_times =
        InitPressGoal(Text, Required, press_rule_type.AtMost, RoundTime, false)
        Self

# -------------------------------------------------------------------------------------------------------------------------------------------
# IMAGE-BASED PRESS COUNT GOAL
# Example: "PRESS ONCE PER CORNER" + square image => 4 presses
# -------------------------------------------------------------------------------------------------------------------------------------------
goal_press_image_pattern_times := class(press_count_goal_base):
    Init(Text:string, Required:int, RoundTime:float, GoalImage:texture)<transacts>:goal_press_image_pattern_times =
        InitPressGoal(Text, Required, press_rule_type.Exact, RoundTime, option{GoalImage})
        Self

# -------------------------------------------------------------------------------------------------------------------------------------------
goal_press_find_image_times := class(press_count_goal_base):
    Init(Text:string, Required:int, RoundTime:float, GoalImage:texture)<transacts>:goal_press_find_image_times =
        InitPressFindGoal(Text, Required, press_rule_type.Exact, RoundTime, option{GoalImage})
        Self

# -------------------------------------------------------------------------------------------------------------------------------------------
# EXPRESSION-BASED PRESS COUNT GOAL
# Example text can be "PRESS 1+2+3-2 TIMES"
# Required is precomputed when created
# -------------------------------------------------------------------------------------------------------------------------------------------
goal_press_expression_times := class(press_count_goal_base):
    var ExpressionText : string = ""

    Init(Expression:string, Required:int, RoundTime:float)<transacts>:goal_press_expression_times =
        set ExpressionText = Expression
        InitPressGoal("PRESS " + Expression + " TIMES", Required, press_rule_type.Exact, RoundTime, false)
        Self