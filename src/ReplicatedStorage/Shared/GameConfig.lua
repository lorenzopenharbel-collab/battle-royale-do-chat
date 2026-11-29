--!strict
local GameConfig = {
  MAX_PLAYERS = 50,
  MIN_PLAYERS_TO_START = 2,
  MODES = {BUILD = "Build", ZERO_BUILD = "ZeroBuild"},
  MATCH_STATES = {WAITING = "Waiting", COUNTDOWN = "Countdown", IN_PROGRESS = "InProgress", ENDING = "Ending"},
  LOBBY_COUNTDOWN_SECONDS = 20,
  INTERMISSION_SECONDS = 10,
  BUILDING = {
    STARTING_WOOD = 500,
    COST_PER_PIECE = 10,
    MAX_STRUCTURES_PER_PLAYER = 60,
    GRID_SIZE = 8,
  },
}
return table.freeze(GameConfig)
