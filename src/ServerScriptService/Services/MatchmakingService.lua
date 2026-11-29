--!strict
-- Matchmaking local por servidor. Próxima etapa: MemoryStoreService + TeleportService
-- para reunir jogadores de servidores diferentes em partidas dedicadas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local MatchService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("MatchService"))

type ModeSession = {
  countdownEndsAt: number?,
  starting: boolean,
}

local MatchmakingService = {}
MatchmakingService.__index = MatchmakingService

local VALID_MODES = {
  [GameConfig.MODES.BUILD] = true,
  [GameConfig.MODES.ZERO_BUILD] = true,
}

function MatchmakingService.new()
  local self = setmetatable({}, MatchmakingService)
  self.matchService = MatchService.new()
  self.sessions = {
    [GameConfig.MODES.BUILD] = { countdownEndsAt = nil, starting = false },
    [GameConfig.MODES.ZERO_BUILD] = { countdownEndsAt = nil, starting = false },
  } :: {[string]: ModeSession}

  local remotes = ReplicatedStorage:FindFirstChild("Remotes")
  if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "Remotes"
    remotes.Parent = ReplicatedStorage
  end

  local request = remotes:FindFirstChild("QueueRequest") :: RemoteEvent?
  if not request then
    request = Instance.new("RemoteEvent")
    request.Name = "QueueRequest"
    request.Parent = remotes
  end

  local status = remotes:FindFirstChild("MatchStatus") :: RemoteEvent?
  if not status then
    status = Instance.new("RemoteEvent")
    status.Name = "MatchStatus"
    status.Parent = remotes
  end

  self.statusRemote = status
  request.OnServerEvent:Connect(function(player: Player, action: any, mode: any)
    self:HandleRequest(player, action, mode)
  end)

  Players.PlayerRemoving:Connect(function(player)
    self.matchService:Remove(player)
    self:BroadcastAll("Um jogador saiu da fila.")
  end)

  task.spawn(function()
    self:RunLoop()
  end)

  return self
end

function MatchmakingService:SendStatus(player: Player, message: string?)
  local mode = player:GetAttribute("QueueMode")
  local count = if typeof(mode) == "string" then self.matchService:GetQueueCount(mode) else 0
  self.statusRemote:FireClient(player, {
    queued = mode ~= nil,
    mode = mode,
    count = count,
    maxPlayers = GameConfig.MAX_PLAYERS,
    state = "Waiting",
    message = message or "",
  })
end

function MatchmakingService:BroadcastAll(message: string?)
  for _, player in ipairs(Players:GetPlayers()) do
    self:SendStatus(player, message)
  end
end

function MatchmakingService:HandleRequest(player: Player, action: any, mode: any)
  if action == "Leave" then
    self.matchService:Remove(player)
    player:SetAttribute("QueueMode", nil)
    self:SendStatus(player, "Você saiu da fila.")
    return
  end

  if action ~= "Join" or typeof(mode) ~= "string" or not VALID_MODES[mode] then
    self:SendStatus(player, "Solicitação inválida.")
    return
  end

  if player:GetAttribute("MatchActive") == true then
    self:SendStatus(player, "Você já está em uma partida.")
    return
  end

  self.matchService:Remove(player)
  local ok, reason = self.matchService:Enqueue(player, mode)
  if not ok then
    self:SendStatus(player, reason)
    return
  end

  player:SetAttribute("QueueMode", mode)
  self:SendStatus(player, "Você entrou na fila.")
  self:BroadcastAll()
end

function MatchmakingService:RunLoop()
  while true do
    task.wait(1)

    for mode, session in pairs(self.sessions) do
      local count = self.matchService:GetQueueCount(mode)

      if count >= GameConfig.MIN_PLAYERS_TO_START and not session.countdownEndsAt and not session.starting then
        session.countdownEndsAt = os.clock() + GameConfig.LOBBY_COUNTDOWN_SECONDS
      elseif count < GameConfig.MIN_PLAYERS_TO_START then
        session.countdownEndsAt = nil
      end

      if session.countdownEndsAt then
        local remaining = math.max(0, math.ceil(session.countdownEndsAt - os.clock()))
        for _, player in ipairs(Players:GetPlayers()) do
          if player:GetAttribute("QueueMode") == mode then
            self.statusRemote:FireClient(player, {
              queued = true,
              mode = mode,
              count = count,
              maxPlayers = GameConfig.MAX_PLAYERS,
              state = "Countdown",
              seconds = remaining,
              message = "Partida começando em " .. tostring(remaining) .. "s",
            })
          end
        end

        if remaining <= 0 then
          session.starting = true
          local group = self.matchService:TakeReadyGroup(mode)
          for _, player in ipairs(group) do
            player:SetAttribute("QueueMode", nil)
            player:SetAttribute("MatchActive", true)
            player:SetAttribute("MatchMode", mode)
            self.statusRemote:FireClient(player, {
              queued = false,
              mode = mode,
              count = #group,
              maxPlayers = GameConfig.MAX_PLAYERS,
              state = "Starting",
              message = "Partida encontrada! Preparando a arena...",
            })
          end

          -- Placeholder seguro: ainda não há mapa/teleporte de arena.
          -- Não marcamos MatchActive como jogável até a arena estar implementada.
          for _, player in ipairs(group) do
            player:SetAttribute("MatchActive", false)
            player:SetAttribute("MatchMode", nil)
          end

          session.countdownEndsAt = nil
          session.starting = false
          self:BroadcastAll("Fila pronta. Arena ainda em desenvolvimento.")
        end
      else
        self:BroadcastAll()
      end
    end
  end
end

return MatchmakingService
