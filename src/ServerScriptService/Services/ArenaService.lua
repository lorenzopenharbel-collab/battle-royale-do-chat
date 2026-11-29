--!strict
-- Arena original gerada por código; cada partida recebe uma ilha isolada.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local ShieldService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("ShieldService"))
local StormService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("StormService"))
local ResourceService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("ResourceService"))

local ArenaService = {}
ArenaService.__index = ArenaService

local ARENA_SIZE = 420
local MATCH_DURATION = 600
local LOBBY_POSITION = Vector3.new(0, 12, 0)
local ARENA_SPACING = 900

local function makePart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material): Part
  local part = Instance.new("Part")
  part.Name = name
  part.Size = size
  part.Position = position
  part.Anchored = true
  part.TopSurface = Enum.SurfaceType.Smooth
  part.BottomSurface = Enum.SurfaceType.Smooth
  part.Color = color
  part.Material = material
  part.Parent = parent
  return part
end

function ArenaService.new(statusRemote: RemoteEvent)
  local self = setmetatable({}, ArenaService)
  self.statusRemote = statusRemote
  self.activeMatches = {}
  self.nextArenaSlot = 0
  self.stormService = StormService.new()
  self.resourceService = ResourceService.new()
  self:CreateLobby()
  return self
end

function ArenaService:CreateLobby()
  if Workspace:FindFirstChild("BattleRoyaleLobbyWorld") then return end
  local model = Instance.new("Model")
  model.Name = "BattleRoyaleLobbyWorld"
  model.Parent = Workspace
  makePart(model, "LobbyPlatform", Vector3.new(100, 4, 100), LOBBY_POSITION - Vector3.new(0, 8, 0), Color3.fromRGB(35, 42, 58), Enum.Material.Slate)
  makePart(model, "LobbyCenter", Vector3.new(18, 1, 18), LOBBY_POSITION - Vector3.new(0, 5, 0), Color3.fromRGB(35, 135, 190), Enum.Material.Neon)
end

function ArenaService:CreateArena(matchId: string, center: Vector3): (Model, {Vector3})
  local arena = Instance.new("Model")
  arena.Name = "Arena_" .. matchId
  arena.Parent = Workspace
  makePart(arena, "IslandBase", Vector3.new(ARENA_SIZE, 18, ARENA_SIZE), center, Color3.fromRGB(67, 112, 72), Enum.Material.Grass)
  makePart(arena, "CentralPlateau", Vector3.new(100, 8, 100), center + Vector3.new(0, 12, 0), Color3.fromRGB(105, 111, 91), Enum.Material.Rock)
  makePart(arena, "CentralBeacon", Vector3.new(8, 32, 8), center + Vector3.new(0, 32, 0), Color3.fromRGB(40, 180, 220), Enum.Material.Neon)

  for i = 1, 16 do
    local angle = (math.pi * 2) * (i / 16)
    local radius = ARENA_SIZE * 0.43
    local position = center + Vector3.new(math.cos(angle) * radius, 10, math.sin(angle) * radius)
    local rock = makePart(arena, "BoundaryRock_" .. i, Vector3.new(18, 22, 14), position, Color3.fromRGB(83, 88, 82), Enum.Material.Rock)
    rock.Orientation = Vector3.new(0, -math.deg(angle), 8)
  end

  for i = 1, 8 do
    local angle = (math.pi * 2) * (i / 8)
    local position = center + Vector3.new(math.cos(angle) * 115, 13, math.sin(angle) * 115)
    makePart(arena, "Ruins_" .. i, Vector3.new(24, 26, 12), position, Color3.fromRGB(122, 111, 88), Enum.Material.Sandstone)
  end

  local spawnPositions = {}
  for i = 1, GameConfig.MAX_PLAYERS do
    local angle = (math.pi * 2) * (i / GameConfig.MAX_PLAYERS)
    table.insert(spawnPositions, center + Vector3.new(math.cos(angle) * 145, 16, math.sin(angle) * 145))
  end
  return arena, spawnPositions
end

function ArenaService:Send(player: Player, payload: {[string]: any})
  self.statusRemote:FireClient(player, payload)
end

function ArenaService:ReturnToLobby(player: Player)
  if player.Parent ~= Players then return end
  player:SetAttribute("MatchActive", false)
  player:SetAttribute("MatchMode", nil)
  player:SetAttribute("MatchId", nil)
  player:SetAttribute("Shield", 0)
  player:SetAttribute("Wood", 0)
  player:SetAttribute("Stone", 0)
  player:SetAttribute("Metal", 0)
  player:SetAttribute("QueueMode", nil)
  if player.Character then
    player.Character:PivotTo(CFrame.new(LOBBY_POSITION))
  end
end

function ArenaService:EndMatch(matchId: string, winner: Player?)
  local match = self.activeMatches[matchId]
  if not match or match.ended then return end
  match.ended = true
  self.stormService:Stop(matchId)

  for player in pairs(match.participants) do
    if player.Parent == Players then
      local message = if winner and player == winner then "Vitória! Você venceu a partida." else (if winner then winner.DisplayName .. " venceu a partida." else "Partida encerrada.")
      self:Send(player, {queued = false, state = "Ended", winner = if winner then winner.DisplayName else nil, message = message})
      self:ReturnToLobby(player)
    end
  end
  if match.arena and match.arena.Parent then match.arena:Destroy() end
  self.activeMatches[matchId] = nil
end

function ArenaService:StartMatch(playersInMatch: {Player}, mode: string)
  if #playersInMatch < GameConfig.MIN_PLAYERS_TO_START then
    for _, player in ipairs(playersInMatch) do
      self:ReturnToLobby(player)
      self:Send(player, {queued = false, state = "Cancelled", message = "Jogadores insuficientes para iniciar."})
    end
    return
  end

  self.nextArenaSlot += 1
  local slot = self.nextArenaSlot
  local center = Vector3.new(1200 + ((slot - 1) % 8) * ARENA_SPACING, 80, math.floor((slot - 1) / 8) * ARENA_SPACING)
  local matchId = tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))
  local arena, spawnPositions = self:CreateArena(matchId, center)
  local match = {arena = arena, center = center, participants = {}, alive = {}, ended = false, mode = mode}
  self.activeMatches[matchId] = match

  for index, player in ipairs(playersInMatch) do
    if player.Parent == Players then
      match.participants[player] = true
      match.alive[player] = true
      player:SetAttribute("MatchActive", true)
      player:SetAttribute("MatchMode", mode)
      player:SetAttribute("MatchId", matchId)
      ShieldService.Initialize(player)
      player:SetAttribute("Wood", if mode == GameConfig.MODES.BUILD then GameConfig.BUILDING.STARTING_WOOD else 0)
      player:SetAttribute("Stone", 0)
      player:SetAttribute("Metal", 0)

      if not player.Character then player:LoadCharacter() end
      local character = player.Character or player.CharacterAdded:Wait()
      if player.Parent ~= Players or match.ended then continue end
      character:PivotTo(CFrame.new(spawnPositions[((index - 1) % #spawnPositions) + 1]))

      local humanoid = character:FindFirstChildOfClass("Humanoid")
      if humanoid then
        humanoid.Died:Connect(function()
          if match.ended or not match.alive[player] then return end
          match.alive[player] = nil
          self:Send(player, {queued = false, state = "Eliminated", message = "Você foi eliminado."})
          local remaining = {}
          for alivePlayer in pairs(match.alive) do
            if alivePlayer.Parent == Players then table.insert(remaining, alivePlayer) end
          end
          if #remaining <= 1 then self:EndMatch(matchId, remaining[1]) end
        end)
      end

      self:Send(player, {queued = false, state = "InProgress", mode = mode, duration = MATCH_DURATION, count = #playersInMatch, maxPlayers = GameConfig.MAX_PLAYERS, message = "Partida iniciada! A tempestade está se aproximando."})
    end
  end

  self.stormService:Start(matchId, match.participants, center, arena)
  self.resourceService:Start(matchId, arena, center)

  task.spawn(function()
    local endAt = os.clock() + MATCH_DURATION
    while not match.ended and os.clock() < endAt do
      task.wait(5)
      local remaining = {}
      for alivePlayer in pairs(match.alive) do
        if alivePlayer.Parent == Players then table.insert(remaining, alivePlayer) else match.alive[alivePlayer] = nil end
      end
      if #remaining <= 1 then
        self:EndMatch(matchId, remaining[1])
        return
      end
    end
    if not match.ended then
      local lastPlayer = nil
      for alivePlayer in pairs(match.alive) do lastPlayer = alivePlayer end
      self:EndMatch(matchId, lastPlayer)
    end
  end)
end

function ArenaService:OnPlayerRemoving(player: Player)
  for matchId, match in pairs(self.activeMatches) do
    if match.participants[player] then
      match.participants[player] = nil
      match.alive[player] = nil
      local remaining = {}
      for alivePlayer in pairs(match.alive) do
        if alivePlayer.Parent == Players then table.insert(remaining, alivePlayer) end
      end
      if #remaining <= 1 then self:EndMatch(matchId, remaining[1]) end
    end
  end
end

return ArenaService
