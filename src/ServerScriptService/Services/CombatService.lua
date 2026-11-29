--!strict
-- Combate server-authoritative: cliente envia apenas direção da mira.
-- Origem, alcance, cadência, munição e dano são validados no servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CombatService = {}
CombatService.__index = CombatService

local MAGAZINE_SIZE = 24
local MAX_AMMO = 144
local DAMAGE_BODY = 25
local DAMAGE_HEAD = 40
local MAX_RANGE = 450
local FIRE_INTERVAL = 0.18
local RELOAD_SECONDS = 1.8

function CombatService.new(statusRemote: RemoteEvent)
  local self = setmetatable({}, CombatService)
  self.statusRemote = statusRemote
  self.lastShot = {} :: {[Player]: number}
  self.reloading = {} :: {[Player]: boolean}

  local remotes = ReplicatedStorage:WaitForChild("Remotes")
  local fireRemote = remotes:FindFirstChild("FireWeapon") :: RemoteEvent?
  if not fireRemote then
    fireRemote = Instance.new("RemoteEvent")
    fireRemote.Name = "FireWeapon"
    fireRemote.Parent = remotes
  end

  local reloadRemote = remotes:FindFirstChild("ReloadWeapon") :: RemoteEvent?
  if not reloadRemote then
    reloadRemote = Instance.new("RemoteEvent")
    reloadRemote.Name = "ReloadWeapon"
    reloadRemote.Parent = remotes
  end

  self.fireRemote = fireRemote
  self.reloadRemote = reloadRemote

  fireRemote.OnServerEvent:Connect(function(player: Player, direction: any)
    self:Fire(player, direction)
  end)
  reloadRemote.OnServerEvent:Connect(function(player: Player)
    self:Reload(player)
  end)

  Players.PlayerAdded:Connect(function(player)
    self:WatchPlayer(player)
  end)
  for _, player in ipairs(Players:GetPlayers()) do
    self:WatchPlayer(player)
  end
  Players.PlayerRemoving:Connect(function(player)
    self.lastShot[player] = nil
    self.reloading[player] = nil
  end)

  return self
end

function CombatService:WatchPlayer(player: Player)
  player:SetAttribute("WeaponName", "Rifle")
  player:SetAttribute("AmmoInMagazine", MAGAZINE_SIZE)
  player:SetAttribute("ReserveAmmo", MAX_AMMO)

  player:GetAttributeChangedSignal("MatchActive"):Connect(function()
    if player:GetAttribute("MatchActive") == true then
      player:SetAttribute("AmmoInMagazine", MAGAZINE_SIZE)
      player:SetAttribute("ReserveAmmo", MAX_AMMO)
      player:SetAttribute("WeaponReloading", false)
    else
      player:SetAttribute("WeaponReloading", false)
    end
  end)
end

function CombatService:Send(player: Player, message: string)
  self.statusRemote:FireClient(player, {
    state = "Combat",
    message = message,
    ammo = player:GetAttribute("AmmoInMagazine") or 0,
    reserve = player:GetAttribute("ReserveAmmo") or 0,
  })
end

function CombatService:Reload(player: Player)
  if player:GetAttribute("MatchActive") ~= true or self.reloading[player] then
    return
  end

  local current = player:GetAttribute("AmmoInMagazine") or 0
  local reserve = player:GetAttribute("ReserveAmmo") or 0
  if current >= MAGAZINE_SIZE or reserve <= 0 then
    self:Send(player, "Não é possível recarregar.")
    return
  end

  self.reloading[player] = true
  player:SetAttribute("WeaponReloading", true)
  self:Send(player, "Recarregando...")

  task.delay(RELOAD_SECONDS, function()
    if player.Parent ~= Players then
      return
    end
    local ammoNow = player:GetAttribute("AmmoInMagazine") or 0
    local reserveNow = player:GetAttribute("ReserveAmmo") or 0
    local needed = MAGAZINE_SIZE - ammoNow
    local loaded = math.min(needed, reserveNow)
    player:SetAttribute("AmmoInMagazine", ammoNow + loaded)
    player:SetAttribute("ReserveAmmo", reserveNow - loaded)
    player:SetAttribute("WeaponReloading", false)
    self.reloading[player] = nil
    self:Send(player, "Arma recarregada.")
  end)
end

function CombatService:Fire(player: Player, direction: any)
  if player:GetAttribute("MatchActive") ~= true or self.reloading[player] then
    return
  end
  if typeof(direction) ~= "Vector3" or direction.Magnitude < 0.9 or direction.Magnitude > 1.1 then
    return
  end

  local now = os.clock()
  if now - (self.lastShot[player] or 0) < FIRE_INTERVAL then
    return
  end
  self.lastShot[player] = now

  local ammo = player:GetAttribute("AmmoInMagazine") or 0
  if ammo <= 0 then
    self:Send(player, "Sem munição. Pressione R para recarregar.")
    return
  end
  player:SetAttribute("AmmoInMagazine", ammo - 1)

  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  local head = character and character:FindFirstChild("Head")
  if not character or not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart") then
    return
  end

  local aim = direction.Unit
  local look = head.CFrame.LookVector
  if look:Dot(aim) < -0.15 then
    self:Send(player, "Mira inválida.")
    return
  end

  local origin = head.Position
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances = {character}
  params.IgnoreWater = true

  local result = Workspace:Raycast(origin, aim * MAX_RANGE, params)
  if result then
    local targetModel = result.Instance:FindFirstAncestorOfClass("Model")
    local targetHumanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
    local targetPlayer = targetModel and Players:GetPlayerFromCharacter(targetModel)

    if targetHumanoid and targetHumanoid.Health > 0 and targetPlayer ~= player
      and targetPlayer and targetPlayer:GetAttribute("MatchActive") == true then
      local damage = if result.Instance.Name == "Head" then DAMAGE_HEAD else DAMAGE_BODY
      targetHumanoid:TakeDamage(damage)
      self:Send(player, "Acerto! -" .. tostring(damage) .. " HP")
    end
  end

  self:Send(player, "Disparo")
end

return CombatService
