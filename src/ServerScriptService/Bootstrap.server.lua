--!strict
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Matchmaking cria a pasta Remotes e o evento MatchStatus de forma síncrona.
local MatchmakingService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("MatchmakingService"))
local matchmakingService = MatchmakingService.new()

local CombatService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("CombatService"))
local BuildService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("BuildService"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local statusRemote = remotes:WaitForChild("MatchStatus") :: RemoteEvent
local combatService = CombatService.new(statusRemote)
local buildService = BuildService.new()

Players.PlayerRemoving:Connect(function(player)
  player:SetAttribute("QueueMode", nil)
end)

print("[BattleRoyale] Servidor inicializado. Limite por partida:", 50)
print("[BattleRoyale] Matchmaking, combate e construção ativos.")
