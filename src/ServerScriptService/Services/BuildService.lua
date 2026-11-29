--!strict
-- Construção validada no servidor. Disponível apenas no modo Build.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BuildService = {}
BuildService.__index = BuildService
local GRID, BUILD_RANGE, BUILD_COOLDOWN = 8, 42, 0.14
local MAX_STRUCTURES_PER_PLAYER, COST = 60, 10
local DEFINITIONS = {
  Wall = {size = Vector3.new(8, 10, 1), offset = Vector3.new(0, 5, 0), tilt = 0, color = Color3.fromRGB(165, 119, 76)},
  Floor = {size = Vector3.new(8, 1, 8), offset = Vector3.new(0, 0.5, 0), tilt = 0, color = Color3.fromRGB(180, 139, 91)},
  Ramp = {size = Vector3.new(8, 1, 12), offset = Vector3.new(0, 2, 0), tilt = -25, color = Color3.fromRGB(170, 128, 82)},
}
local function snap(value: number): number return math.floor(value / GRID + 0.5) * GRID end
function BuildService.new()
  local self = setmetatable({}, BuildService)
  self.lastBuild = {}
  self.counts = {}
  self.countMatch = {}
  local remotes = ReplicatedStorage:WaitForChild("Remotes")
  local remote = remotes:FindFirstChild("BuildRequest") :: RemoteEvent?
  if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "BuildRequest"
    remote.Parent = remotes
  end
  self.remote = remote
  local actionRemote = remotes:FindFirstChild("BuildActionRequest") :: RemoteEvent?
  if not actionRemote then
    actionRemote = Instance.new("RemoteEvent")
    actionRemote.Name = "BuildActionRequest"
    actionRemote.Parent = remotes
  end
  self.actionRemote = actionRemote
  actionRemote.OnServerEvent:Connect(function(player, action, target)
    self:HandleAction(player, action, target)
  end)
  remote.OnServerEvent:Connect(function(player, pieceType, requestedPosition, rotationSteps)
    self:Place(player, pieceType, requestedPosition, rotationSteps)
  end)
  Players.PlayerRemoving:Connect(function(player)
    self.lastBuild[player] = nil
    self.counts[player] = nil
    self.countMatch[player] = nil
  end)
  return self
end
function BuildService:Send(player: Player, message: string)
  self.remote:FireClient(player, "Status", message, player:GetAttribute("Wood") or 0)
end
function BuildService:HandleAction(player: Player, action: any, target: any)
  if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchMode") ~= "Build" then return end
  if (action ~= "Rotate" and action ~= "Destroy") or typeof(target) ~= "Instance" or not target:IsA("BasePart") then return end
  local matchId = player:GetAttribute("MatchId")
  if typeof(matchId) ~= "string" or target:GetAttribute("MatchId") ~= matchId then return end
  local arena = Workspace:FindFirstChild("Arena_" .. matchId)
  if not arena or not target:IsDescendantOf(arena) or not string.match(target.Name, "^Build_") then return end
  if target:GetAttribute("OwnerUserId") ~= player.UserId then
    self:Send(player, "Você só pode editar ou destruir suas próprias construções.")
    return
  end
  local character = player.Character
  local root = character and character:FindFirstChild("HumanoidRootPart")
  if not root or not root:IsA("BasePart") or (target.Position - root.Position).Magnitude > 30 then return end
  if action == "Rotate" then
    target.CFrame = target.CFrame * CFrame.Angles(0, math.rad(90), 0)
    self:Send(player, "Construção girada.")
  else
    target:Destroy()
    self.counts[player] = math.max(0, (self.counts[player] or 1) - 1)
    self:Send(player, "Construção destruída.")
  end
end
function BuildService:Place(player: Player, pieceType: any, requestedPosition: any, rotationSteps: any)
  if player:GetAttribute("MatchActive") ~= true or player:GetAttribute("MatchMode") ~= "Build" then
    self:Send(player, "Construção disponível somente no modo Construção.")
    return
  end
  if typeof(pieceType) ~= "string" or not DEFINITIONS[pieceType] or typeof(requestedPosition) ~= "Vector3" then return end
  if typeof(rotationSteps) ~= "number" or rotationSteps % 1 ~= 0 or math.abs(rotationSteps) > 3 then return end
  local now = os.clock()
  if now - (self.lastBuild[player] or 0) < BUILD_COOLDOWN then return end
  self.lastBuild[player] = now
  local character = player.Character
  local root = character and character:FindFirstChild("HumanoidRootPart")
  if not root or not root:IsA("BasePart") or (requestedPosition - root.Position).Magnitude > BUILD_RANGE then
    self:Send(player, "Local muito distante.")
    return
  end
  local matchId = player:GetAttribute("MatchId")
  if typeof(matchId) ~= "string" then return end
  local arena = Workspace:FindFirstChild("Arena_" .. matchId)
  local island = arena and arena:FindFirstChild("IslandBase")
  if not arena or not island or not island:IsA("BasePart") then return end
  local center = island.Position
  local dx, dz = requestedPosition.X - center.X, requestedPosition.Z - center.Z
  if math.sqrt(dx * dx + dz * dz) > 205 or requestedPosition.Y < center.Y - 8 or requestedPosition.Y > center.Y + 100 then
    self:Send(player, "Não é possível construir fora da ilha.")
    return
  end
  if self.countMatch[player] ~= matchId then
    self.countMatch[player] = matchId
    self.counts[player] = 0
  end
  local count = self.counts[player] or 0
  if count >= MAX_STRUCTURES_PER_PLAYER then self:Send(player, "Limite de estruturas atingido."); return end
  local wood = player:GetAttribute("Wood") or 0
  if wood < COST then self:Send(player, "Madeira insuficiente."); return end
  local definition = DEFINITIONS[pieceType]
  local position = Vector3.new(snap(requestedPosition.X), requestedPosition.Y, snap(requestedPosition.Z)) + definition.offset
  local part = Instance.new("Part")
  part.Name = "Build_" .. pieceType .. "_" .. player.UserId
  part.Size = definition.size
  part.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(rotationSteps * 90), math.rad(definition.tilt))
  part.Anchored = true
  part.Material = Enum.Material.WoodPlanks
  part.Color = definition.color
  part.TopSurface = Enum.SurfaceType.Smooth
  part.BottomSurface = Enum.SurfaceType.Smooth
  part:SetAttribute("OwnerUserId", player.UserId)
  part:SetAttribute("MatchId", matchId)
  part.Parent = arena
  player:SetAttribute("Wood", wood - COST)
  self.counts[player] = count + 1
  self:Send(player, pieceType .. " construído. -" .. COST .. " madeira.")
end
return BuildService
