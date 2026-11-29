--!strict
-- HUD de combate: munição, vida e escudo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local fireRemote = remotes:WaitForChild("FireWeapon") :: RemoteEvent
local reloadRemote = remotes:WaitForChild("ReloadWeapon") :: RemoteEvent
local matchStatus = remotes:WaitForChild("MatchStatus") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "CombatHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function makeLabel(name: string, size: UDim2, position: UDim2, text: string, color: Color3): TextLabel
  local label = Instance.new("TextLabel")
  label.Name = name
  label.Size = size
  label.Position = position
  label.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
  label.BackgroundTransparency = 0.12
  label.BorderSizePixel = 0
  label.Text = text
  label.TextColor3 = color
  label.Font = Enum.Font.GothamBold
  label.TextSize = 16
  label.Parent = gui
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0, 8)
  corner.Parent = label
  return label
end

local ammoLabel = makeLabel("Ammo", UDim2.fromOffset(220, 48), UDim2.new(1, -240, 1, -66), "RIFLE | 24 / 144", Color3.new(1, 1, 1))
local vitalsLabel = makeLabel("Vitals", UDim2.fromOffset(260, 48), UDim2.new(0, 20, 1, -66), "VIDA 100 | ESCUDO 100", Color3.fromRGB(130, 220, 255))
local messageLabel = Instance.new("TextLabel")
messageLabel.Size = UDim2.fromOffset(420, 34)
messageLabel.Position = UDim2.new(0.5, -210, 0.78, 0)
messageLabel.BackgroundTransparency = 1
messageLabel.Text = ""
messageLabel.TextColor3 = Color3.fromRGB(255, 230, 130)
messageLabel.Font = Enum.Font.GothamBold
messageLabel.TextSize = 16
messageLabel.Parent = gui

local crosshair = Instance.new("TextLabel")
crosshair.Size = UDim2.fromOffset(30, 30)
crosshair.Position = UDim2.new(0.5, -15, 0.5, -15)
crosshair.BackgroundTransparency = 1
crosshair.Text = "+"
crosshair.TextColor3 = Color3.new(1, 1, 1)
crosshair.TextStrokeTransparency = 0.2
crosshair.Font = Enum.Font.GothamBold
crosshair.TextSize = 24
crosshair.Parent = gui

local function updateVitals()
  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  local health = if humanoid then math.ceil(humanoid.Health) else 100
  local shield = math.floor(player:GetAttribute("Shield") or 0)
  vitalsLabel.Text = string.format("VIDA %d | ESCUDO %d", health, shield)
end

local function updateAmmo()
  local ammo = player:GetAttribute("AmmoInMagazine") or 0
  local reserve = player:GetAttribute("ReserveAmmo") or 0
  local reloading = player:GetAttribute("WeaponReloading") == true
  ammoLabel.Text = if reloading then "RECARREGANDO..." else string.format("RIFLE | %d / %d", ammo, reserve)
end

local function watchCharacter(character: Model)
  local humanoid = character:WaitForChild("Humanoid", 5)
  if humanoid and humanoid:IsA("Humanoid") then
    humanoid.HealthChanged:Connect(updateVitals)
    updateVitals()
  end
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end
player:GetAttributeChangedSignal("Shield"):Connect(updateVitals)
player:GetAttributeChangedSignal("AmmoInMagazine"):Connect(updateAmmo)
player:GetAttributeChangedSignal("ReserveAmmo"):Connect(updateAmmo)
player:GetAttributeChangedSignal("WeaponReloading"):Connect(updateAmmo)
updateVitals()
updateAmmo()

local function shoot()
  if player:GetAttribute("MatchActive") ~= true then return end
  local camera = Workspace.CurrentCamera
  if camera then fireRemote:FireServer(camera.CFrame.LookVector.Unit) end
end

UserInputService.InputBegan:Connect(function(input, processed)
  if processed then return end
  if input.UserInputType == Enum.UserInputType.MouseButton1 then shoot()
  elseif input.KeyCode == Enum.KeyCode.R then reloadRemote:FireServer() end
end)

matchStatus.OnClientEvent:Connect(function(data)
  if typeof(data) == "table" and data.state == "Combat" then
    messageLabel.Text = tostring(data.message or "")
    updateAmmo()
    task.delay(1.4, function()
      if messageLabel.Text == tostring(data.message or "") then messageLabel.Text = "" end
    end)
  end
end)

print("[BattleRoyale] HUD de combate, vida e escudo carregada.")
