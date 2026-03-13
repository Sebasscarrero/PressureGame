
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

data := class<final><persistable>:
    PlayerScore : int = 0 

MakePlayerData<constructor>(Src : data)<transacts> := data:
    PlayerScore := Src.PlayerScore
# -----------------------------------------------------------------------------------------------

var PlayerDataMap:weak_map(player, data) = map{}
# -----------------------------------------------------------------------------------------------

player_data := class(creative_device):

    OnBegin<override>()<suspends>:void =
        Sleep(0.0)

        # When a player joins the play space, run the OnPlayerJoined method
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerJoined)
        for (Player : GetPlayspace().GetPlayers()) {
            OnPlayerJoined(Player)
        }
    # -------------------------------------------------------------------------------------------

    OnPlayerJoined(Player:player)<transacts>:void =
        # Create player data if it does not exist
        if:
            not PlayerDataMap[Player]
            set PlayerDataMap[Player] = data{}

    # -------------------------------------------------------------------------------------------

    # Returns the player data for a given player, or creates a new one if it does not exist
    GetPlayerData(Player:player)<transacts>:data =
        if (PlayerData := PlayerDataMap[Player]):
            return PlayerData
        else:
            NewPlayerData := data{}
            if (set PlayerDataMap[Player] = NewPlayerData) {}
            Print("Player data created!")
            return NewPlayerData
    # -------------------------------------------------------------------------------------------

    # Updates the player data for a given player
    UpdatePlayerData(Player:player, NewData:data)<transacts>:void =
        if ( set PlayerDataMap[Player] = NewData ):
            Print("Player data updated!")               
        else:
            Print("Failed to update player data!")

    # -------------------------------------------------------------------------------------------
    Update_PlayerScore(Player:player, NewScore:int)<transacts>:void =
        var CurrentScore:int = 0
        # Get current score if player already exists
        if (ExistingData := PlayerDataMap[Player]):
            set CurrentScore = ExistingData.PlayerScore
        # Only update if the new score is greater
        if (NewScore > CurrentScore):
            NewData := data{
                PlayerScore := NewScore
                MakePlayerData<constructor>(GetPlayerData(Player))
            }
            UpdatePlayerData(Player, NewData)
    # -------------------------------------------------------------------------------------------

    ResetPlayerMoxieProgress(Player:player)<transacts>:void =
        NewData := data{
            PlayerScore := 0
            MakePlayerData<constructor>(GetPlayerData(Player))
        }
        UpdatePlayerData(Player, NewData)
        Print("Player data reset!")
