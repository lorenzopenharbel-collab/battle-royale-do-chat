--!strict
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local MatchService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("MatchService"))
local matchService = MatchService.new()

Players.PlayerRemoving:Connect(function(player)
  matchService:Remove(player)
end)

print("[BattleRoyale] Servidor inicializado. Limite por partida:", 50)
