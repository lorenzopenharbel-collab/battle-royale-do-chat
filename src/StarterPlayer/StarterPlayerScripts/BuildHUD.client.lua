--!strict
-- 1 parede, 2 piso, 3 rampa, Q gira, F constrói.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("BuildRequest") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "BuildHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(360, 58)
label.Position = UDim2.new(0.5, -180, 1, -130)
label.BackgroundColor3 = Color3.fromRGB(24, 30, 38)
label.BackgroundTransparency = 0.12
label.BorderSizePixel = 0
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.TextWrapped = true
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = label
local selected, rotation = "Wall", 0
local wood = player:GetAttribute("Wood") or 0
local function refresh()
  label.Text = string.format("PEÇA: %s | MADEIRA: %d\n1 Parede  2 Piso  3 Rampa | Q Girar | F Construir", selected, wood)
end
remote.OnClientEvent:Connect(function(action, message, amount)
  if action == "Status" then
    if typeof(amount) == "number" then wood = amount end
    refresh()
    if typeof(message) == "string" then
      label.Text = message .. string.format(" | Madeira: %d", wood)
      task.delay(1.5, refresh)
    end
  end
end)
player:GetAttributeChangedSignal("Wood"):Connect(function()
  wood = player:GetAttribute("Wood") or 0
  refresh()
end)
local function place()
  if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchMode") ~= "Build" then return end
  local camera = Workspace.CurrentCamera
  if not camera then return end
  local viewport = camera.ViewportSize
  local ray = camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances = {player.Character}
  local result = Workspace:Raycast(ray.Origin, ray.Direction * 42, params)
  local position = if result then result.Position else ray.Origin + ray.Direction * 24
  remote:FireServer(selected, position, rotation)
end
UserInputService.InputBegan:Connect(function(input, processed)
  if processed then return end
  if input.KeyCode == Enum.KeyCode.One then selected = "Wall"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Two then selected = "Floor"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Three then selected = "Ramp"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Q then rotation = (rotation + 1) % 4; refresh()
  elseif input.KeyCode == Enum.KeyCode.F then place() end
end)
refresh()
