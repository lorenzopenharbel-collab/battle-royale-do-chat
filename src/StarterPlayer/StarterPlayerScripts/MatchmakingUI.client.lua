--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local queueRequest = remotes:WaitForChild("QueueRequest") :: RemoteEvent
local matchStatus = remotes:WaitForChild("MatchStatus") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "BattleRoyaleLobby"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(340, 250)
panel.Position = UDim2.new(0, 24, 0.5, -125)
panel.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 42)
title.Position = UDim2.fromOffset(12, 8)
title.BackgroundTransparency = 1
title.Text = "BATTLE ROYALE"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = panel

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 48)
statusLabel.Position = UDim2.fromOffset(12, 45)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Escolha um modo para jogar"
statusLabel.TextColor3 = Color3.fromRGB(210, 215, 225)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 13
statusLabel.TextWrapped = true
statusLabel.Parent = panel

local function makeButton(text: string, y: number, color: Color3, callback: () -> ())
  local button = Instance.new("TextButton")
  button.Size = UDim2.new(1, -32, 0, 42)
  button.Position = UDim2.fromOffset(16, y)
  button.BackgroundColor3 = color
  button.BorderSizePixel = 0
  button.Text = text
  button.TextColor3 = Color3.new(1, 1, 1)
  button.Font = Enum.Font.GothamBold
  button.TextSize = 14
  button.AutoButtonColor = true
  button.Parent = panel

  local buttonCorner = Instance.new("UICorner")
  buttonCorner.CornerRadius = UDim.new(0, 8)
  buttonCorner.Parent = button
  button.Activated:Connect(callback)
  return button
end

makeButton("MODO CONSTRUÇÃO", 102, Color3.fromRGB(42, 105, 190), function()
  queueRequest:FireServer("Join", "Build")
end)

makeButton("MODO ZERO CONSTRUÇÃO", 152, Color3.fromRGB(30, 145, 110), function()
  queueRequest:FireServer("Join", "ZeroBuild")
end)

makeButton("SAIR DA FILA", 202, Color3.fromRGB(150, 55, 55), function()
  queueRequest:FireServer("Leave")
end)

matchStatus.OnClientEvent:Connect(function(data)
  if typeof(data) ~= "table" then
    return
  end

  if data.state == "Countdown" then
    statusLabel.Text = string.format("%s | %d/%d jogadores | %ss", data.mode, data.count, data.maxPlayers, data.seconds)
  elseif data.state == "InProgress" then
    statusLabel.Text = "PARTIDA INICIADA! Sobreviva na arena."
  elseif data.state == "Eliminated" or data.state == "Ended" or data.state == "Cancelled" then
    statusLabel.Text = tostring(data.message or "Partida encerrada.")
  elseif data.queued then
    statusLabel.Text = string.format("%s | %d/%d jogadores", tostring(data.mode), data.count, data.maxPlayers)
  else
    statusLabel.Text = tostring(data.message or "Escolha um modo para jogar.")
  end
end)

print("[BattleRoyale] Interface de lobby e partida carregada.")
