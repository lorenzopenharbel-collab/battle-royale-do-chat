--!strict
-- Configurações compartilhadas. O servidor continua sendo a autoridade da partida.

local GameConfig = {
  MAX_PLAYERS = 50,
  MIN_PLAYERS_TO_START = 2,
  MODES = {
    BUILD = "Build",
    ZERO_BUILD = "ZeroBuild",
  },
  MATCH_STATES = {
    WAITING = "Waiting",
    COUNTDOWN = "Countdown",
    IN_PROGRESS = "InProgress",
    ENDING = "Ending",
  },
  LOBBY_COUNTDOWN_SECONDS = 20,
  INTERMISSION_SECONDS = 10,
}

return table.freeze(GameConfig)
