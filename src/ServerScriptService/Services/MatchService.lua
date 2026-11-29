--!strict
-- Serviço inicial de partidas. Matchmaking distribuído entre servidores será
-- conectado posteriormente usando MemoryStoreService/TeleportService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local MatchService = {}
MatchService.__index = MatchService

function MatchService.new()
  local self = setmetatable({}, MatchService)
  self.state = GameConfig.MATCH_STATES.WAITING
  self.modeQueues = {
    [GameConfig.MODES.BUILD] = {},
    [GameConfig.MODES.ZERO_BUILD] = {},
  }
  return self
end

function MatchService:GetState(): string
  return self.state
end

function MatchService:GetQueueCount(mode: string): number
  local queue = self.modeQueues[mode]
  if not queue then
    return 0
  end
  return #queue
end

function MatchService:Enqueue(player: Player, mode: string): (boolean, string?)
  local queue = self.modeQueues[mode]
  if not queue then
    return false, "Modo de jogo inválido."
  end
  if player.Parent ~= Players then
    return false, "Jogador não está mais conectado."
  end
  if #queue >= GameConfig.MAX_PLAYERS then
    return false, "A fila está cheia."
  end

  for _, queuedPlayer in ipairs(queue) do
    if queuedPlayer == player then
      return false, "Jogador já está nesta fila."
    end
  end

  table.insert(queue, player)
  return true, nil
end

function MatchService:Remove(player: Player)
  for _, queue in pairs(self.modeQueues) do
    for index = #queue, 1, -1 do
      if queue[index] == player then
        table.remove(queue, index)
      end
    end
  end
end

function MatchService:TakeReadyGroup(mode: string): {Player}
  local queue = self.modeQueues[mode]
  if not queue or #queue < GameConfig.MIN_PLAYERS_TO_START then
    return {}
  end

  local group = {}
  while #queue > 0 and #group < GameConfig.MAX_PLAYERS do
    local player = table.remove(queue, 1)
    if player and player.Parent == Players then
      table.insert(group, player)
    end
  end
  return group
end

return MatchService
