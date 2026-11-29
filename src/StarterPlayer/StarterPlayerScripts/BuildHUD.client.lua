--!strict
-- 1 parede, 2 piso, 3 rampa; Q gira peça nova; F constrói.
-- G gira a construção própria apontada; X destrói a construção própria apontada.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = remotes:WaitForChild("BuildRequest") :: RemoteEvent
local actionRemote = remotes:WaitForChild("BuildActionRequest") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "BuildHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(430, 76)
label.Position = UDim2.new(0.5, -215, 1, -145)
label.BackgroundColor3 = Color3.fromRGB(24, 30, 38)
label.BackgroundTransparency = 0.12
label.BorderSizePixel = 0
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 13
label.TextWrapped = true
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = label
local selected, rotation = "Wall", 0
local resources = {Wood = 0, Stone = 0, Metal = 0}
local function readResources()
  for material in pairs(resources) do resources[material] = player:GetAttribute(material) or 0 end
end
local function refresh()
  readResources()
  label.Text = string.format("PEÇA: %s | MADEIRA: %d  PEDRA: %d  METAL: %d\n1 Parede  2 Piso  3 Rampa | Q Girar | F Construir | G Editar/Girar | X Destruir", selected, resources.Wood, resources.Stone, resources.Metal)
end
remote.OnClientEvent:Connect(function(action, message)
  if action == "Status" then
    refresh()
    if typeof(message) == "string" then
      label.Text = message .. string.format("\nMadeira: %d | Pedra: %d | Metal: %d", resources.Wood, resources.Stone, resources.Metal)
      task.delay(1.5, refresh)
    end
  end
end)
for material in pairs(resources) do
  player:GetAttributeChangedSignal(material):Connect(refresh)
end
local function getTarget()
  local camera = Workspace.CurrentCamera
  if not camera then return nil, nil end
  local viewport = camera.ViewportSize
  local ray = camera:ViewportPointToRay(viewport.X / 2, viewport.Y / 2)
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances = {player.Character}
  local result = Workspace:Raycast(ray.Origin, ray.Direction * 42, params)
  return result, ray
end
local function place()
  if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchMode") ~= "Build" then return end
  local result, ray = getTarget()
  if not ray then return end
  local position = if result then result.Position else ray.Origin + ray.Direction * 24
  remote:FireServer(selected, position, rotation)
end
local function act(action)
  if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchMode") ~= "Build" then return end
  local result = getTarget()
  if result and result.Instance then actionRemote:FireServer(action, result.Instance) end
end
UserInputService.InputBegan:Connect(function(input, processed)
  if processed then return end
  if input.KeyCode == Enum.KeyCode.One then selected = "Wall"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Two then selected = "Floor"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Three then selected = "Ramp"; refresh()
  elseif input.KeyCode == Enum.KeyCode.Q then rotation = (rotation + 1) % 4; refresh()
  elseif input.KeyCode == Enum.KeyCode.F then place()
  elseif input.KeyCode == Enum.KeyCode.G then act("Rotate")
  elseif input.KeyCode == Enum.KeyCode.X then act("Destroy") end
end)
refresh()
