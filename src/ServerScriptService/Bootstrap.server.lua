--!strict
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchmakingService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("MatchmakingService"))
local CombatService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("CombatService"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local statusRemote = remotes:WaitForChild("MatchStatus") :: RemoteEvent

local combatService = CombatService.new(statusRemote)
local matchmakingService = MatchmakingService.new()

Players.PlayerRemoving:Connect(function(player)
  player:SetAttribute("QueueMode", nil)
end)

print("[BattleRoyale] Servidor inicializado. Limite por partida:", 50)
print("[BattleRoyale] Matchmaking e combate ativos.")
