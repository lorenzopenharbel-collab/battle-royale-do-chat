--!strict
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local MatchmakingService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("MatchmakingService"))
local matchmakingService = MatchmakingService.new()

Players.PlayerRemoving:Connect(function(player)
  player:SetAttribute("QueueMode", nil)
end)

print("[BattleRoyale] Servidor inicializado. Limite por partida:", 50)
print("[BattleRoyale] Matchmaking local ativo. Modos: Construção e Zero Construção.")
