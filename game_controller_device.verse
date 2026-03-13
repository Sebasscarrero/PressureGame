using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Assets }
using { /Verse.org/Random }

button_canvas_ui_info := class:
    StartLogo: texture_block
    StartButton: button_loud
    PressButton: button_quiet
    TextGoal: text_block
    ImageGoal: texture_block
    TextRoundNumber: text_block
    TextPlayerScore: text_block
    RoomHighScore: text_block
    ImageTimerDots: texture_block
    ImageButton: texture_block
    ImageButtonRing: texture_block
    ImageBackground: texture_block
    ButonInfoCanvas: canvas

# Per-player game state
player_round_state := class:
    var Ctx : round_context = round_context{}

    var MandatoryGoals : []goal_base = array{}
    var RandomGoalBuckets : []goal_bucket = array{}
    var CurrentGoal : ?goal_base = false
    var CurrentRoundIndex : int = 0

    var RoundSeconds : float = 5.0
    var RoundActive : logic = false
    var RoundToken : int = 0
    var PauseToken : int = 0
    var RoundNumber : int = 1
    var PendingRoundSatisfied : logic = true
    var InMenu : logic = true

    ResetProgress():void =
        set CurrentRoundIndex = 0
        set CurrentGoal = false
        set RoundSeconds = 5.0
        set RoundNumber = 1
        set RoundActive = false
        set InMenu = true

next_round_action := enum:
    Advance
    Reset

ranking_entry := class:
    RankedPlayer : player
    Score : int

goal_bucket := class:
    var Weight : int = 1
    var Goals : []goal_base = array{}

game_controller_device := class(creative_device):

    @editable
    var PlayerDataDevice: player_data = player_data{}
    var PlayerButtonUIMap : [player]button_canvas_ui_info = map{}
    var PlayerStates : [player]player_round_state = map{}

    @editable
    ConnectButtons: []button_device = array{}

    # ----------------------------------------------------------------------------------------------------
    HighScoreText<localizes> : message = "High Score"
    RoomHighScoreText<localizes> : message = "ROOM HIGHSCORE"
    StartText<localizes> : message = "Start"
    PressText<localizes> : message = "Press"
    RoundText<localizes> : message = "Round"

    var CachedMandatoryGoals : []goal_base = array{}
    var CachedRandomGoalBuckets : []goal_bucket = array{}


    # ----------------------------------------------------------------------------------------------------
    OnBegin<override>()<suspends>:void =
        Sleep(0.2)

        set CachedMandatoryGoals = CreateMandatoryGoals()
        set CachedRandomGoalBuckets = CreateRandomGoalBuckets()

        # Subscribe all world buttons first
        for (ConnectButton : ConnectButtons):
            ConnectButton.InteractedWithEvent.Subscribe(OnConnectButtonInteracted)

        # Playspace := GetPlayspace()
        # for (P : Playspace.GetPlayers()):
        #     InitPlayerUI(P)

        # Playspace.PlayerAddedEvent().Subscribe(OnPlayerAdded)

    # ----------------------------------------------------------------------------------------------------

    OnConnectButtonInteracted(Player:agent):void =
        if (ActualPlayer := player[Player]):
            InitPlayerUI(ActualPlayer)
    # ----------------------------------------------------------------------------------------------------

    OnPlayerAdded(NewPlayer:player):void =
        InitPlayerUI(NewPlayer)
    # ----------------------------------------------------------------------------------------------------

    InitPlayerUI(Player:player):void =
        State := EnsurePlayerState(Player)

        if (not PlayerButtonUIMap[Player]):
            CreateButtoCanvas(Player)

        # start in menu state
        State.ResetProgress()
        ShowMenu(Player)

    # ----------------------------------------------------------------------------------------------------

    CreateMandatoryGoals()<transacts>:[]goal_base =
        array{
            goal_press_once{}.Init("PRESS", 3.0),
            goal_do_not_press{}.Init(3.0)
        }
    # ----------------------------------------------------------------------------------------------------

    CreateBasicGoals()<transacts>:[]goal_base =
        array{
            goal_press_exact_times{}.Init("WOULD YOU KINDLY\nNOT PRESS ", 0, 3.0),
            goal_press_exact_times{}.Init("PLEASE PLEASE PLEASE\nNOT PRESS ", 0, 2.0),
            goal_press_exact_times{}.Init("RELAX FOR A BIT", 0, 5.0),

            goal_press_once{}.Init("WOULD YOU KINDLY\nPRESS 1 TIME", 3.0),
            goal_press_once{}.Init("PRESS IF YOU EXISTS", 3.0),
            goal_press_once{}.Init("PRESSSSSSSSSSSSSSSSS", 1.0),
            goal_press_once{}.Init("P  R  E  S  S", 2.0),
            goal_press_once{}.Init("Okay one small press", 3.0),
            goal_press_once{}.Init("JUST ONE", 2.0),
            goal_press_once{}.Init("1", 1.0),
            goal_press_once{}.Init("YOU KNOW WHAT\nTO DO", 3.0),

            goal_press_exact_times{}.Init("PRESS ONCE", 1, 3.0),
            goal_press_exact_times{}.Init("PRESS TWICE", 2, 5.0),
            goal_press_at_most_times{}.Init("PRESS LESS THAN\n2 TIMES", 1, 4.0),
            goal_press_exact_times{}.Init("PRESS EXACTLY 3 TIMES", 3, 3.0),
            goal_press_exact_times{}.Init("PRESS EXACTLY 5\nTIMES", 5, 4.0),
            goal_press_exact_times{}.Init("PRESS EXACTLY 6\nTIMES", 6, 4.0),
            goal_press_exact_times{}.Init("PRESS EXACTLY 0\nTIMES", 0, 1.5),
            goal_press_exact_times{}.Init("PRESS EXACTLY 10\nTIMES", 10, 6.0),

            goal_press_at_least_times{}.Init("PRESS MORE THAN\n10 TIMES", 11, 5.0),
            goal_press_at_least_times{}.Init("PRESS MORE THAN\n20 TIMES", 21, 7.0),
            goal_press_at_least_times{}.Init("PRESS MORE THAN\n30 TIMES", 31, 10.0),
            goal_press_at_least_times{}.Init("PRESS MORE THAN\n50 TIMES", 51, 13.5)
        }

    # ----------------------------------------------------------------------------------------------------
    CreateMathGoals()<transacts>:[]goal_base =
        array{
            goal_press_expression_times{}.Init("1+2+3-2", 4, 5.0),
            goal_press_expression_times{}.Init("1+2", 3, 3.0),
            goal_press_expression_times{}.Init("1+2+3+4+5x0", 0, 3.0),
            goal_press_expression_times{}.Init("3+1-2", 2, 4.0),
            goal_press_expression_times{}.Init("5-3-1", 1, 4.0)
        }

    # ----------------------------------------------------------------------------------------------------
    CreateShapeGoals()<transacts>:[]goal_base =
        array{
            goal_press_image_pattern_times{}.Init("PRESS ONCE PER CORNER", 3, 3.5, Assets.Shapes.Triangle),
            goal_press_image_pattern_times{}.Init("PRESS ONCE PER CORNER", 0, 3.0, Assets.Shapes.Circle),
            goal_press_image_pattern_times{}.Init("PRESS ONCE PER CORNER", 5, 5.0, Assets.Shapes.Hepta),
            goal_press_image_pattern_times{}.Init("PRESS ONCE PER CORNER", 6, 5.0, Assets.Shapes.Hexa),
            goal_press_image_pattern_times{}.Init("PRESS ONCE PER CORNER", 4, 4.0, Assets.Shapes.Square)
        }

    # ----------------------------------------------------------------------------------------------------
    CreateFindCountGoals()<transacts>:[]goal_base =
        array{
            goal_press_find_image_times{}.Init("PRESS FOR EACH DOG", 1, 6.0, Assets.Background.PressIf.Dog1_Cat4_Bird3),
            goal_press_find_image_times{}.Init("PRESS FOR EACH CAT", 4, 6.0, Assets.Background.PressIf.Dog1_Cat4_Bird3),
            goal_press_find_image_times{}.Init("PRESS FOR EACH BIRD", 3, 6.0, Assets.Background.PressIf.Dog1_Cat4_Bird3),

            goal_press_find_image_times{}.Init("PRESS FOR EACH DOG", 2, 6.0, Assets.Background.PressIf.Dog2_Cat2_Bird4),
            goal_press_find_image_times{}.Init("PRESS FOR EACH CAT", 2, 6.0, Assets.Background.PressIf.Dog2_Cat2_Bird4),
            goal_press_find_image_times{}.Init("PRESS FOR EACH BIRD", 4, 6.0, Assets.Background.PressIf.Dog2_Cat2_Bird4),

            goal_press_find_image_times{}.Init("PRESS FOR EACH DOG", 3, 6.0, Assets.Background.PressIf.Dog3_Cat1_Bird1),
            goal_press_find_image_times{}.Init("PRESS FOR EACH CAT", 1, 6.0, Assets.Background.PressIf.Dog3_Cat1_Bird1),
            goal_press_find_image_times{}.Init("PRESS FOR EACH BIRD", 1, 6.0, Assets.Background.PressIf.Dog3_Cat1_Bird1),

            goal_press_find_image_times{}.Init("PRESS FOR EACH DOG", 4, 6.0, Assets.Background.PressIf.Dog4_Cat3_Bird2),
            goal_press_find_image_times{}.Init("PRESS FOR EACH CAT", 3, 6.0, Assets.Background.PressIf.Dog4_Cat3_Bird2),
            goal_press_find_image_times{}.Init("PRESS FOR EACH BIRD", 2, 6.0, Assets.Background.PressIf.Dog4_Cat3_Bird2),

            goal_press_find_image_times{}.Init("PRESS FOR EACH ANIMAL", 9, 7.0, Assets.Background.PressIf.Dog4_Cat3_Bird2),
            goal_press_find_image_times{}.Init("PRESS FOR EACH ANIMAL", 5, 7.0, Assets.Background.PressIf.Dog3_Cat1_Bird1),
            goal_press_find_image_times{}.Init("PRESS FOR EACH ANIMAL", 8, 7.0, Assets.Background.PressIf.Dog1_Cat4_Bird3),

            goal_press_find_image_times{}.Init("PRESS FOR EACH FISH", 0, 5.0, Assets.Background.PressIf.Dog4_Cat3_Bird2),
            goal_press_find_image_times{}.Init("PRESS FOR EACH LION", 0, 5.0, Assets.Background.PressIf.Dog3_Cat1_Bird1),
            goal_press_find_image_times{}.Init("PRESS FOR EACH\nDINOSAUR", 0, 5.0, Assets.Background.PressIf.Dog1_Cat4_Bird3)
        }

    # ----------------------------------------------------------------------------------------------------
    CreateSeeItGoals()<transacts>:[]goal_base =
        array{
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA DOG", 5.0, Assets.Background.PressIf.OneDog),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA CAT", 5.0, Assets.Background.PressIf.OneCat),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA BIRD", 5.0, Assets.Background.PressIf.OneBird),
            goal_press_exact_times{}.Init("PRESS IF YOU SEE\nA DOG", 0, 5.0),
            goal_press_exact_times{}.Init("PRESS IF YOU SEE\nA CAT", 0, 5.0),
            goal_press_exact_times{}.Init("PRESS IF YOU SEE\nA BIRD", 0, 5.0),

            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN APPLE", 7.5, Assets.Background.PressIf.YesApple1),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN APPLE", 7.5, Assets.Background.PressIf.YesApple2),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN APPLE", 7.5, Assets.Background.PressIf.YesApple3),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN APPLE", 7.5, Assets.Background.PressIf.YesApple4),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nAN APPLE", 0, 7.5, Assets.Background.PressIf.NoApple),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nAN APPLE", 0, 7.5, Assets.Background.PressIf.NoApple),

            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA PEAR", 7.5, Assets.Background.PressIf.YesPear1),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA PEAR", 7.5, Assets.Background.PressIf.YesPear2),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA PEAR", 7.5, Assets.Background.PressIf.YesPear3),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nA PEAR", 7.5, Assets.Background.PressIf.YesPear4),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nA PEAR", 0, 7.5, Assets.Background.PressIf.NoPear),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nA PEAR", 0, 7.5, Assets.Background.PressIf.NoPear),

            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN ORANGE", 7.5, Assets.Background.PressIf.YesOrange1),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN ORANGE", 7.5, Assets.Background.PressIf.YesOrange2),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN ORANGE", 7.5, Assets.Background.PressIf.YesOrange3),
            goal_press_once_find{}.Init("PRESS IF YOU SEE\nAN ORANGE", 7.5, Assets.Background.PressIf.YesOrange4),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nAN ORANGE", 0, 7.5, Assets.Background.PressIf.NoOrange),
            goal_press_find_image_times{}.Init("PRESS IF YOU SEE\nAN ORANGE", 0, 7.5, Assets.Background.PressIf.NoOrange)
        }

    # ----------------------------------------------------------------------------------------------------
    CreateRandomGoalBuckets()<transacts>:[]goal_bucket =
        array{
            goal_bucket{
                Weight := 35
                Goals := CreateBasicGoals()
            },
            goal_bucket{
                Weight := 15
                Goals := CreateMathGoals()
            },
            goal_bucket{
                Weight := 15
                Goals := CreateShapeGoals()
            },
            goal_bucket{
                Weight := 20
                Goals := CreateFindCountGoals()
            },
            goal_bucket{
                Weight := 15
                Goals := CreateSeeItGoals()
            }
        }

    # ----------------------------------------------------------------------------------------------------
    PickRandomBucket(Buckets:[]goal_bucket)<transacts>:?goal_bucket =
        var TotalWeight : int = 0

        for (Bucket : Buckets):
            set TotalWeight += Bucket.Weight

        if (TotalWeight <= 0):
            return false

        Roll := GetRandomInt(1, TotalWeight)
        var Running : int = 0

        for (Bucket : Buckets):
            set Running += Bucket.Weight
            if (Roll <= Running):
                return option{Bucket}

        false

    # ----------------------------------------------------------------------------------------------------
    PickRandomGoalFromBucket(Bucket:goal_bucket)<transacts>:?goal_base =
        Count := Bucket.Goals.Length
        if (Count <= 0):
            false
        else:
            Index := GetRandomInt(0, Count - 1)
            if (Goal := Bucket.Goals[Index]):
                option{Goal}
            else:
                false

    # ----------------------------------------------------------------------------------------------------

    GetGoalForRound(Player:player)<transacts>:?goal_base =
        State := EnsurePlayerState(Player)

        if (State.CurrentRoundIndex = 0):
            if (Goal := State.MandatoryGoals[0]):
                option{Goal}
            else:
                false

        else if (State.CurrentRoundIndex = 1):
            if (Goal := State.MandatoryGoals[1]):
                option{Goal}
            else:
                false

        else:
            if (Bucket := PickRandomBucket(State.RandomGoalBuckets)?):
                PickRandomGoalFromBucket(Bucket)
            else:
                false

    # ----------------------------------------------------------------------------------------------------
    # Speed
    GetScaledRoundTime(BaseTime:float, RoundNumber:int):float =
        # Reduce 0.05 seconds every round after round 1, minimum 1.5 seconds
        Scaled := BaseTime - ((RoundNumber - 1) * 0.05)
        if (Scaled < 1.5):
            1.5
        else:
            Scaled

    # ----------------------------------------------------------------------------------------------------
    InsertRankingEntrySorted(CurrentEntries:[]ranking_entry, NewEntry:ranking_entry):[]ranking_entry =
        var Result : []ranking_entry = array{}
        var Inserted : logic = false

        for (ExistingEntry : CurrentEntries):
            if (Inserted = false and NewEntry.Score > ExistingEntry.Score):
                set Result += array{NewEntry}
                set Inserted = true

            set Result += array{ExistingEntry}

        if (Inserted = false):
            set Result += array{NewEntry}

        Result
    # ----------------------------------------------------------------------------------------------------

    GetSortedRoomRankingEntries():[]ranking_entry =
        Playspace := GetPlayspace()
        var SortedEntries : []ranking_entry = array{}

        for (P : Playspace.GetPlayers()):
            PlayerData := PlayerDataDevice.GetPlayerData(P)

            Entry := ranking_entry:
                RankedPlayer := P
                Score := PlayerData.PlayerScore

            set SortedEntries = InsertRankingEntrySorted(SortedEntries, Entry)

        SortedEntries
    # ----------------------------------------------------------------------------------------------------

    GetRoomRankingMessage():message =
        SortedEntries := GetSortedRoomRankingEntries()

        var Result : message = CreateMessage("")
        var Position : int = 1
        var IsFirstLine : logic = true

        for (Entry : SortedEntries):
            PlayerName := GetPlayerName(Entry.RankedPlayer)
            Line := ConcatenateThreeMessages( CreateMessage("{Position}. ") , PlayerName , CreateMessage(":  {Entry.Score}"))
            if (IsFirstLine = true):
                set Result = Line
                set IsFirstLine = false
            else:
                set Result = ConcatenateThreeMessages( Result , CreateMessage("\n") , Line)
            set Position += 1

        Result
    # ----------------------------------------------------------------------------------------------------

    EnsurePlayerState(Player:player)<transacts>:player_round_state =
        if (State := PlayerStates[Player]):
            State
        else:
            NewState := player_round_state{}
            set NewState.MandatoryGoals = CachedMandatoryGoals
            set NewState.RandomGoalBuckets = CachedRandomGoalBuckets
            if (set PlayerStates[Player] = NewState) {}
            NewState
    # ----------------------------------------------------------------------------------------------------

    StartGameForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)

        # Create UI if not created yet
        if (not PlayerButtonUIMap[Player]):
            CreateButtoCanvas(Player)

        State.ResetProgress()
        StartRoundForPlayer(Player)
    # ----------------------------------------------------------------------------------------------------

    StartRoundForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)

        set State.RoundToken += 1
        LocalToken := State.RoundToken

        set State.RoundActive = true
        State.Ctx.Reset()

        if (Goal := GetGoalForRound(Player)?):
            set State.CurrentGoal = option{Goal}

            BaseTime := Goal.GetRoundTime()
            set State.RoundSeconds = GetScaledRoundTime(BaseTime, State.RoundNumber)

            UpdateRoundNumberText(Player)

            if (UIInfo := PlayerButtonUIMap[Player]):
                UIInfo.TextGoal.SetVisibility(widget_visibility.Visible)

            UpdateGoalTextDescription(Player, Goal.GetText())
            UpdateGoalImage(Player, Goal.GetImageToDisplay())
            UpdateBackgroundImage(Player, Goal.GetFindImageToDisplay())


            Goal.OnRoundStart(State.Ctx)

            spawn { UpdateTimerDotsForPlayer(Player, LocalToken) }
            spawn { SleepAndTimeOutRound(Player, LocalToken) }

    # ----------------------------------------------------------------------------------------------------

    SleepAndTimeOutRound(Player:player, Token:int)<suspends>:void =
        State := EnsurePlayerState(Player)

        if (State.RoundToken <> Token):
            return

        Sleep(State.RoundSeconds)

        if (State.RoundToken <> Token):
            return
        if (State.RoundActive = false):
            return

        # Time expired -> ask goal for end-of-round outcome
        if (Goal := State.CurrentGoal?):
            Outcome := Goal.OnRoundEnd(State.Ctx)
            FinishRoundFromOutcome(Player, Token, Outcome)
    # ----------------------------------------------------------------------------------------------------

    UpdateTimerDotsForPlayer(Player:player, Token:int)<suspends>:void =
        State := EnsurePlayerState(Player)

        if (UIInfo := PlayerButtonUIMap[Player]):
            Images := GetTimerDotsImages()
            Num := Images.Length

            if (Num <= 0):
                return

            Total := State.RoundSeconds
            if (Total <= 0.0):
                if (LastImage := Images[Num - 1]):
                    UIInfo.ImageTimerDots.SetImage(LastImage)
                return

            # Reserve a small hold time for the last frame so it feels readable
            var LastFrameHold: float = 0.20

            # Clamp so very short rounds don't break timing
            if (LastFrameHold >= Total):
                set LastFrameHold = Total * 0.25

            MainAnimationTime := Total - LastFrameHold

            # If only 1 image, just show it for the whole time
            if (Num = 1):
                if (OnlyImage := Images[0]):
                    UIInfo.ImageTimerDots.SetImage(OnlyImage)
                Sleep(Total)
                return

            # Show frames 0..Num-2 evenly across MainAnimationTime
            StepTime := MainAnimationTime / ((Num - 1) * 1.0)

            var Index : int = 0

            loop:
                if (State.RoundToken <> Token):
                    return
                if (State.RoundActive = false):
                    return

                if (Index >= Num - 1):
                    break

                if (Image := Images[Index]):
                    UIInfo.ImageTimerDots.SetImage(Image)

                Sleep(StepTime)
                set Index += 1

            # Show the final frame and hold it briefly
            if (State.RoundToken <> Token):
                return
            if (State.RoundActive = false):
                return

            if (LastImage := Images[Num - 1]):
                UIInfo.ImageTimerDots.SetImage(LastImage)

            Sleep(LastFrameHold)
    # ----------------------------------------------------------------------------------------------------

    PlayTimerDotsCountdown(Player:player, Token:int, TotalDuration:float, EndHold:float)<suspends>:void =
        State := EnsurePlayerState(Player)

        if (UIInfo := PlayerButtonUIMap[Player]):
            Images := GetTimerDotsImages()
            Num := Images.Length

            if (Num <= 0):
                return

            var HoldTime: float = EndHold
            if (HoldTime < 0.0):
                set HoldTime = 0.0
            if (HoldTime >= TotalDuration):
                set HoldTime = 0.0

            var AnimationTime: float = TotalDuration - HoldTime
            if (AnimationTime <= 0.0):
                set AnimationTime = TotalDuration

            Step := AnimationTime / (Num * 1.0)

            var I:int = Num - 1

            loop:
                if (I < 0):
                    break

                if (Image := Images[I]):
                    UIInfo.ImageTimerDots.SetImage(Image)

                if (I > 0):
                    Sleep(Step)

                set I -= 1

            # small extra pause on the final frame
            if (HoldTime > 0.0):
                Sleep(HoldTime)
    # ----------------------------------------------------------------------------------------------------
    SleepAndEndRound(Player:player, Token:int)<suspends>:void =
        State := EnsurePlayerState(Player)

        # If some new round started, stop
        if (State.RoundToken <> Token):
            return

        Sleep(State.RoundSeconds)

        # Stop if invalidated meanwhile
        if (State.RoundToken <> Token):
            return

        # If round already ended early, stop
        if (State.RoundActive = false):
            return

        # Time ran out -> evaluate once
        if (Goal := State.CurrentGoal?):
            Success := Goal.OnRoundEnd(State.Ctx)

            if (Success = true):
                #Print("jcarrero - ✅ Goal Satisfied (TIME): " + Goal.GetText())
                FinishRound(Player, Token, next_round_action.Advance, true)
            else:
                #Print("jcarrero - ❌ Goal Failed (TIME): " + Goal.GetText())
                FinishRound(Player, Token, next_round_action.Reset, false)
    # ----------------------------------------------------------------------------------------------------
    # DEPRECATED
    EndRoundForPlayer(Player:player, Token:int):void =
        State := EnsurePlayerState(Player)

        # stale coroutine guard
        if (State.RoundToken <> Token):
            return

        if (State.RoundActive = false):
            return

        set State.RoundActive = false

        if (Goal := State.CurrentGoal?):
            Success := Goal.OnRoundEnd(State.Ctx)

            if (Success = true):
                IncreaseRoundNumber(Player, true)

                #Print("jcarrero - ✅ Goal Satisfied: " + Goal.GetText() + " | PressCount=" + ToString(State.Ctx.PressCount))
                spawn { BetweenRoundsPauseAndContinue(Player, Token, next_round_action.Advance, true) }
            else:
                IncreaseRoundNumber(Player, false)

                #Print("jcarrero - ❌ Goal Failed: " + Goal.GetText() + " | PressCount=" + ToString(State.Ctx.PressCount))
                spawn { BetweenRoundsPauseAndContinue(Player, Token, next_round_action.Reset, false) }

    # ----------------------------------------------------------------------------------------------------
    BetweenRoundsPauseAndContinue(Player:player, PauseTok:int, Action:next_round_action, GoalSatisfied:logic)<suspends>:void =
        State := EnsurePlayerState(Player)

        if (State.PauseToken <> PauseTok):
            return

        WaitTime := GetRandomFloat(2.0, 3.5)
        EndHold := 0.20

        spawn { UpdateButtonImageOnRoundOver(Player, PauseTok, GoalSatisfied, WaitTime) }
        spawn { PlayTimerDotsCountdown(Player, State.RoundToken, 1.0, EndHold) }

        Sleep(WaitTime)

        if (State.PauseToken <> PauseTok):
            return

        if (Action = next_round_action.Advance):
            AdvanceForPlayer(Player)
        else:
            State.ResetProgress()
            ShowMenu(Player)

    # ----------------------------------------------------------------------------------------------------
    AdvanceForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)
        set State.CurrentRoundIndex += 1
        StartRoundForPlayer(Player)

    # ----------------------------------------------------------------------------------------------------
    ResetGameForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)

        State.ResetProgress()
        StartRoundForPlayer(Player)

    # ----------------------------------------------------------------------------------------------------
    # Ends the current round immediately (success or fail) and starts the intermission flow.
    FinishRound(Player:player, Token:int, Action:next_round_action, GoalSatisfied:logic):void =
        State := EnsurePlayerState(Player)

        if (State.RoundToken <> Token):
            return
        if (State.RoundActive = false):
            return

        set State.RoundActive = false
        set State.RoundToken += 1

        set State.PauseToken += 1
        PauseTok := State.PauseToken

        spawn { BetweenRoundsPauseAndContinue(Player, PauseTok, Action, GoalSatisfied) }

    # ----------------------------------------------------------------------------------------------------
    IncreaseRoundNumber(Player:player, GoalSatisfied:logic):void =
        State := EnsurePlayerState(Player)

        if (GoalSatisfied?):
            set State.RoundNumber += 1
        else:
            set State.RoundNumber = 1

    # ----------------------------------------------------------------------------------------------------
    UpdateRoundNumberText(Player:player):void =
        State := EnsurePlayerState(Player)

        if (UIInfo := PlayerButtonUIMap[Player]):
            RoundTxt:= RoundText
            Number:= CreateMessage(": " + ToString(State.RoundNumber))
            UIInfo.TextRoundNumber.SetText(ConcatenateMessages(RoundTxt, Number))

    # ----------------------------------------------------------------------------------------------------
    UpdateGoalImage(Player:player, GoalImage:?texture):void =
        if (UIInfo := PlayerButtonUIMap[Player]):
            if (Image := GoalImage?):
                UIInfo.ImageGoal.SetImage(Image)
                UIInfo.ImageGoal.SetVisibility(widget_visibility.Visible)
            else:
                UIInfo.ImageGoal.SetVisibility(widget_visibility.Collapsed)

    # ----------------------------------------------------------------------------------------------------
    IncreasePlayerScore(Player:player):void =
        PlayerData := PlayerDataDevice.GetPlayerData(Player)
        State := EnsurePlayerState(Player)
        NewScore := State.RoundNumber 
        PlayerDataDevice.Update_PlayerScore(Player, NewScore)

        # Update UI immediately (no waiting for next round)
        UpdatePlayerScoreText(Player, NewScore)

        # Update ranking for everyone in the room
        Playspace := GetPlayspace()
        for (P : Playspace.GetPlayers()):
            UpdateRoomRankingText(P)
    # ----------------------------------------------------------------------------------------------------

    UpdatePlayerScoreText(Player:player, Score:int):void =
        State := EnsurePlayerState(Player)
        if (UIInfo := PlayerButtonUIMap[Player]):
            PlayerData := PlayerDataDevice.GetPlayerData(Player)
            PlayerName := GetPlayerName(Player)
            var FullScoresMsg: message = CreateMessage("")
            CurrentScore:= CreateMessage("\nCurrent Score: {Score}")
            NewScore:= CreateMessage("\nHigh Score: {PlayerData.PlayerScore}")
            if (State.InMenu = true):
                set FullScoresMsg = NewScore
            else:
                set FullScoresMsg = ConcatenateMessages(CurrentScore, NewScore)
            
            UIInfo.TextPlayerScore.SetText(ConcatenateMessages(PlayerName, FullScoresMsg))

     # ----------------------------------------------------------------------------------------------------

    UpdateRoomRankingText(Player:player):void =
        if (UIInfo := PlayerButtonUIMap[Player]):
            RoomRankingTxt:= RoomHighScoreText
            RankingMsg := GetRoomRankingMessage()
            UIInfo.RoomHighScore.SetText(ConcatenateThreeMessages(RoomRankingTxt, CreateMessage("\n"), RankingMsg))

    # ----------------------------------------------------------------------------------------------------
    HandlePressForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)

        if (State.InMenu = true):
            return
        if (State.RoundActive = false):
            return

        Token := State.RoundToken

        if (Goal := State.CurrentGoal?):
            Goal.OnPress(State.Ctx)

            if (State.RoundActive = false or State.RoundToken <> Token):
                return

            # Ask goal if we should end early
            Outcome := Goal.GetEarlyOutcome(State.Ctx)

            if (Outcome <> goal_outcome.Continue):
                FinishRoundFromOutcome(Player, Token, Outcome)
            else:
                spawn{ UpdateButtonImageOnPressed(Player) }
    # ----------------------------------------------------------------------------------------------------

    HandleStartForPlayer(Player:player):void =
        State := EnsurePlayerState(Player)

        # If already in-game, ignore
        if (State.InMenu = false):
            return

        # exit menu + show HUD
        set State.InMenu = false
        ShowGameHUD(Player)

        # reset run and start round
        set State.RoundActive = false
        set State.RoundToken += 1
        set State.PauseToken += 1

        State.ResetProgress()
        set State.InMenu = false # ResetProgress sets true, so force false after reset

        StartRoundForPlayer(Player)
    # ----------------------------------------------------------------------------------------------------

    FinishRoundFromOutcome(Player:player, Token:int, Outcome:goal_outcome):void =
        State := EnsurePlayerState(Player)

        # stale guard
        if (State.RoundToken <> Token):
            return
        if (State.RoundActive = false):
            return

        set State.RoundActive = false

        # invalidate any running round coroutines immediately
        set State.RoundToken += 1

        var GoalSatisfied:logic = false
        var Action:next_round_action = next_round_action.Reset

        if (Outcome = goal_outcome.Succeed):
            set GoalSatisfied = true
            set Action = next_round_action.Advance
            #Print("jcarrero - ✅ Goal Satisfied (EARLY/TIME)")
        else:
            set GoalSatisfied = false
            set Action = next_round_action.Reset
            #Print("jcarrero - ❌ Goal Failed (EARLY/TIME)")

        # Persistent total score (+1 per satisfied goal)
        if (GoalSatisfied?):
            IncreasePlayerScore(Player)

        set State.PendingRoundSatisfied = GoalSatisfied
        IncreaseRoundNumber(Player, GoalSatisfied)

        # start intermission
        set State.PauseToken += 1
        PauseTok := State.PauseToken
        spawn { BetweenRoundsPauseAndContinue(Player, PauseTok, Action, GoalSatisfied) }
    # ----------------------------------------------------------------------------------------------------

    # This is the UI click event handler.
    # IMPORTANT: button_regular.OnClick sends a widget_message with the clicking Player.
    OnPressButtonClicked(Msg:widget_message):void =
        Player := Msg.Player
        HandlePressForPlayer(Player)
    # ----------------------------------------------------------------------------------------------------

    OnStartButtonClicked(Msg:widget_message):void =
        Player := Msg.Player
        HandleStartForPlayer(Player)

    # ----------------------------------------------------------------------------------------------------
    UpdateButtonImageOnPressed(Player:player)<suspends>:void =
        if (UIInfo := PlayerButtonUIMap[Player]):
            UIInfo.ImageButton.SetImage(Assets.Buttons.ButtonPressed)
            Sleep(0.1)
            UIInfo.ImageButton.SetImage(Assets.Buttons.ButtonPress)

    # ----------------------------------------------------------------------------------------------------
    UpdateBackgroundImage(Player:player, BackgroundImage:?texture):void =
        if (UIInfo := PlayerButtonUIMap[Player]):
            if (Image := BackgroundImage?):
                UIInfo.ImageBackground.SetImage(Image)
            else:
                UIInfo.ImageBackground.SetImage(Assets.Background.Background)

    # ----------------------------------------------------------------------------------------------------
    UpdateGoalTextDescription(Player:player, Text:string):void =
        if (UIInfo := PlayerButtonUIMap[Player]):
            UIInfo.TextGoal.SetText(CreateMessage(Text))

    # ----------------------------------------------------------------------------------------------------
    UpdateButtonImageOnRoundOver(Player:player, PauseTok:int, GoalSatisfied:logic, WaitTime:float)<suspends>:void =
        State := EnsurePlayerState(Player)

        if (State.PauseToken <> PauseTok):
            return

        if (UIInfo := PlayerButtonUIMap[Player]):
            if (GoalSatisfied?):
                UIInfo.ImageButton.SetImage(Assets.Buttons.ButtonGreen)
            else:
                UIInfo.ImageButton.SetImage(Assets.Buttons.ButtonRed)

            UIInfo.ImageButtonRing.SetImage(Assets.ButtonRing.ButtonRingPressed)
            UIInfo.ImageBackground.SetImage(Assets.Background.BackgroundDisabled)

            # Hide current goal info during intermission
            UIInfo.TextGoal.SetVisibility(widget_visibility.Collapsed)
            UIInfo.ImageGoal.SetVisibility(widget_visibility.Collapsed)

            Sleep(WaitTime)

            # If a new pause/round already started, do not overwrite new UI state
            if (State.PauseToken <> PauseTok):
                return

            UIInfo.ImageButton.SetImage(Assets.Buttons.ButtonPress)
            UIInfo.ImageButtonRing.SetImage(Assets.ButtonRing.ButtonRingPress)
            #UpdateBackgroundImage(Player, false)
    # ----------------------------------------------------------------------------------------------------

    ShowMenu(Player:player):void =
        State := EnsurePlayerState(Player)
        set State.RoundActive = false
        set State.InMenu = true

        UpdatePlayerScoreText(Player, 0)
        UpdateBackgroundImage(Player, false)

        if (UIInfo := PlayerButtonUIMap[Player]):
            UIInfo.StartButton.SetVisibility(widget_visibility.Visible) 
            UIInfo.RoomHighScore.SetVisibility(widget_visibility.Visible)
            UIInfo.PressButton.SetVisibility(widget_visibility.Collapsed)
            UIInfo.TextRoundNumber.SetVisibility(widget_visibility.Collapsed)
            UIInfo.TextPlayerScore.SetVisibility(widget_visibility.Visible)
            UIInfo.TextGoal.SetVisibility(widget_visibility.Collapsed)
            UIInfo.ImageGoal.SetVisibility(widget_visibility.Collapsed)

            UIInfo.StartLogo.SetImage(Assets.Logos.Logo)
    # ----------------------------------------------------------------------------------------------------

    ShowGameHUD(Player:player):void =
        State := EnsurePlayerState(Player)
        set State.InMenu = false

        UpdatePlayerScoreText(Player, 0)

        if (UIInfo := PlayerButtonUIMap[Player]):
            UIInfo.StartButton.SetVisibility(widget_visibility.Collapsed)
            UIInfo.RoomHighScore.SetVisibility(widget_visibility.Collapsed)
            UIInfo.PressButton.SetVisibility(widget_visibility.Visible)
            UIInfo.TextRoundNumber.SetVisibility(widget_visibility.Visible)
            UIInfo.TextPlayerScore.SetVisibility(widget_visibility.Visible)
            UIInfo.TextGoal.SetVisibility(widget_visibility.Visible)

            UIInfo.StartLogo.SetImage(Assets.Logos.LogoOpaque)
    # ----------------------------------------------------------------------------------------------------

    UIScale: float = 787.0

    CreateButtoCanvas(Player:player):void=
        StartLogo :=texture_block{DefaultImage:=Assets.Logos.Logo, DefaultDesiredSize:=vector2{X:=UIScale, Y:=UIScale}}
        StartButton : button_loud = button_loud{DefaultText := StartText }
        PressButton : button_quiet = button_quiet{DefaultText := PressText }
        ImageBackground :=texture_block{DefaultImage:=Assets.Background.Background, DefaultDesiredSize:=vector2{X:=1920.0, Y:=1080.0}}
        ImageButtonPress :=texture_block{DefaultImage:=Assets.Buttons.ButtonPress, DefaultDesiredSize:=vector2{X:=UIScale, Y:=UIScale}}
        ImageButtonRingPress :=texture_block{DefaultImage:=Assets.ButtonRing.ButtonRingPress, DefaultDesiredSize:=vector2{X:=UIScale, Y:=UIScale}}
        ImageTimerDots :=texture_block{DefaultImage:=Assets.TimerDots.Timer_0, DefaultDesiredSize:=vector2{X:=UIScale, Y:=UIScale}}
        TextGoal:= text_block{DefaultText := CreateMessage("Goal Text"), DefaultTextColor := NamedColors.White, DefaultShadowColor:= NamedColors.Black, DefaultShadowOpacity := 1.0, DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}}}
        TextGoal.SetJustification(text_justification.Center)
        ImageGoal:= texture_block{DefaultImage:=Assets.Buttons.ButtonRed, DefaultDesiredSize:=vector2{X:=128.0, Y:=128.0}}
        TextRoundNumber:= text_block{DefaultText := CreateMessage("Round 0"), DefaultTextColor := NamedColors.White, DefaultShadowColor:= NamedColors.Black, DefaultShadowOpacity := 1.0, DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}}}
        TextPlayerScore:= text_block{DefaultText := CreateMessage("Player\nHigh Score: 1"), DefaultTextColor := NamedColors.White, DefaultShadowColor:= NamedColors.Black, DefaultShadowOpacity := 1.0, DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}}}
        RoomHighScore:= text_block{DefaultText := CreateMessage("ROOM HIGHSCORE:\nPlayer 1: 10\nPlayer 1: 10\nPlayer 2: 9\nPlayer 3: 8\nPlayer 4: 7\nPlayer 5: 6\nPlayer 6: 5\nPlayer 7: 4\nPlayer 8: 3\nPlayer 9: 2\nPlayer 10: 1"), DefaultTextColor := NamedColors.White, DefaultShadowColor:= NamedColors.Black, DefaultShadowOpacity := 1.0, DefaultShadowOffset := option{vector2{X := 2.0, Y := 2.0}}}

        # Subscribe ONCE for this button instance
        StartButton.OnClick().Subscribe(OnStartButtonClicked)
        PressButton.OnClick().Subscribe(OnPressButtonClicked)

        PressButtonOverlay:=overlay:
            Slots:=array:
                overlay_slot:
                    HorizontalAlignment:=horizontal_alignment.Center
                    VerticalAlignment:=vertical_alignment.Center
                    Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=325.0, Left:=0.0}
                    Widget:= StartLogo
                overlay_slot:
                    HorizontalAlignment:=horizontal_alignment.Center
                    VerticalAlignment:=vertical_alignment.Center
                    Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                    Widget:= ImageButtonPress
                overlay_slot:
                    HorizontalAlignment:=horizontal_alignment.Center
                    VerticalAlignment:=vertical_alignment.Center
                    Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                     Widget:=overlay:
                        Slots:=array:
                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Center
                                VerticalAlignment:=vertical_alignment.Center
                                Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                Widget:= ImageButtonRingPress
                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Center
                                VerticalAlignment:=vertical_alignment.Center
                                Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                Widget:= ImageTimerDots
                
                overlay_slot:
                    HorizontalAlignment:=horizontal_alignment.Center
                    VerticalAlignment:=vertical_alignment.Center
                    Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                    Widget:=overlay:
                        Slots:=array:
                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Center
                                VerticalAlignment:=vertical_alignment.Center
                                Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=40.0, Left:=0.0}
                                Widget:=stack_box:
                                    Orientation:=orientation.Vertical
                                    Slots:=array:
                                        stack_box_slot:
                                            HorizontalAlignment:=horizontal_alignment.Center
                                            VerticalAlignment:=vertical_alignment.Center
                                            Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                            Widget:= TextGoal
                                        stack_box_slot:
                                            HorizontalAlignment:=horizontal_alignment.Center
                                            VerticalAlignment:=vertical_alignment.Center
                                            Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                            Widget:= ImageGoal
                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Center
                                VerticalAlignment:=vertical_alignment.Center
                                Padding:=margin{Top:=100.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                Widget:=overlay:
                                    Slots:=array:
                                        overlay_slot:
                                            HorizontalAlignment:=horizontal_alignment.Center
                                            VerticalAlignment:=vertical_alignment.Center
                                            Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=100.0, Left:=0.0}
                                            Widget:= StartButton
                                        overlay_slot:
                                            HorizontalAlignment:=horizontal_alignment.Center
                                            VerticalAlignment:=vertical_alignment.Center
                                            Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                            Widget:= PressButton

                    


        ButonInfoCanvas:=canvas:
            Slots:=array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    Widget:=overlay:
                        Slots:=array:
                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Center
                                VerticalAlignment:=vertical_alignment.Center
                                Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=0.0, Left:=0.0}
                                Widget:= ImageBackground

                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Left
                                VerticalAlignment:=vertical_alignment.Top
                                Padding:=margin{Top:=100.0, Right:=0.0, Bottom:=0.0, Left:=100.0}
                                Widget:= TextRoundNumber

                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Right
                                VerticalAlignment:=vertical_alignment.Bottom
                                Padding:=margin{Top:=0.0, Right:=100.0, Bottom:=100.0, Left:=0.0}
                                Widget:= TextPlayerScore

                            overlay_slot:
                                HorizontalAlignment:=horizontal_alignment.Left
                                VerticalAlignment:=vertical_alignment.Bottom
                                Padding:=margin{Top:=0.0, Right:=0.0, Bottom:=100.0, Left:=100.0}
                                Widget:= RoomHighScore

                            overlay_slot:
                                VerticalAlignment:=vertical_alignment.Fill
                                HorizontalAlignment:=horizontal_alignment.Fill
                                Widget:= PressButtonOverlay

        ButtonUIInfo:= button_canvas_ui_info:
            StartLogo:= StartLogo
            StartButton:= StartButton
            PressButton:= PressButton
            TextGoal:= TextGoal
            ImageGoal:= ImageGoal
            TextRoundNumber:= TextRoundNumber
            TextPlayerScore:= TextPlayerScore
            RoomHighScore:= RoomHighScore
            ImageTimerDots:= ImageTimerDots
            ImageButton:= ImageButtonPress
            ImageButtonRing:= ImageButtonRingPress
            ImageBackground:= ImageBackground
            ButonInfoCanvas:= ButonInfoCanvas

        if(set PlayerButtonUIMap[Player] = ButtonUIInfo): 
            if(PlayerUI:=GetPlayerUI[Player]):
                if (UpdatedPlayerButtonUIMap := PlayerButtonUIMap[Player]):
                    PlayerUI.AddWidget(UpdatedPlayerButtonUIMap.ButonInfoCanvas, player_ui_slot{ZOrder:=10, InputMode:=ui_input_mode.All})
                    UpdateRoomRankingText(Player)
                    UpdateRoundNumberText(Player)
                    UpdatePlayerScoreText(Player, 0)
                    ShowMenu(Player)
