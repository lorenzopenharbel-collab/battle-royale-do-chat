--!strict
-- Nós de madeira, pedra e metal gerados dentro de cada arena.
local ResourceService = {}
ResourceService.__index = ResourceService
local Workspace = game:GetService("Workspace")
local DEFINITIONS = {
  Wood = {amount = 25, count = 18, color = Color3.fromRGB(104, 70, 42), material = Enum.Material.Wood},
  Stone = {amount = 20, count = 14, color = Color3.fromRGB(115, 119, 124), material = Enum.Material.Rock},
  Metal = {amount = 15, count = 12, color = Color3.fromRGB(91, 112, 125), material = Enum.Material.Metal},
}
local function makeNode(parent: Instance, matchId: string, kind: string, definition, position: Vector3)
  local model = Instance.new("Model")
  model.Name = "Resource_" .. kind
  model:SetAttribute("MatchId", matchId)
  model.Parent = parent
  local core = Instance.new("Part")
  core.Name = "ResourceNode"
  core.Anchored = true
  core.Size = if kind == "Wood" then Vector3.new(4, 9, 4) else Vector3.new(5, 4, 5)
  core.Position = position + Vector3.new(0, core.Size.Y / 2, 0)
  core.Color = definition.color
  core.Material = definition.material
  core.TopSurface = Enum.SurfaceType.Smooth
  core.BottomSurface = Enum.SurfaceType.Smooth
  core:SetAttribute("ResourceType", kind)
  core:SetAttribute("MatchId", matchId)
  core.Parent = model
  if kind == "Wood" then
    local crown = Instance.new("Part")
    crown.Name = "TreeCrown"
    crown.Shape = Enum.PartType.Ball
    crown.Size = Vector3.new(10, 10, 10)
    crown.Position = core.Position + Vector3.new(0, 6, 0)
    crown.Anchored = true
    crown.CanCollide = false
    crown.Color = Color3.fromRGB(48, 116, 62)
    crown.Material = Enum.Material.Grass
    crown.Parent = model
  end
  local prompt = Instance.new("ProximityPrompt")
  prompt.ActionText = "Coletar"
  prompt.ObjectText = if kind == "Wood" then "Árvore" else (if kind == "Stone" then "Rocha" else "Sucata metálica")
  prompt.KeyboardKeyCode = Enum.KeyCode.E
  prompt.HoldDuration = 0.6
  prompt.MaxActivationDistance = 12
  prompt.Parent = core
  prompt.Triggered:Connect(function(player)
    if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchId") ~= matchId then return end
    if model:GetAttribute("Collected") == true then return end
    model:SetAttribute("Collected", true)
    local current = player:GetAttribute(kind) or 0
    player:SetAttribute(kind, current + definition.amount)
    model:Destroy()
  end)
end
function ResourceService.new()
  return setmetatable({}, ResourceService)
end
function ResourceService:Start(matchId: string, arena: Model, center: Vector3)
  local folder = Instance.new("Folder")
  folder.Name = "ResourceNodes"
  folder.Parent = arena
  local random = Random.new()
  for kind, definition in pairs(DEFINITIONS) do
    for _ = 1, definition.count do
      local angle = random:NextNumber(0, math.pi * 2)
      local radius = random:NextNumber(55, 185)
      local position = center + Vector3.new(math.cos(angle) * radius, -9, math.sin(angle) * radius)
      makeNode(folder, matchId, kind, definition, position)
    end
  end
end
return ResourceService
