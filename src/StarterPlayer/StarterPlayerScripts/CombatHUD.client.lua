--!strict
-- Controles simples de combate: clique/disparo, R para recarregar.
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

local ammoLabel = Instance.new("TextLabel")
ammoLabel.Name = "Ammo"
ammoLabel.Size = UDim2.fromOffset(220, 54)
ammoLabel.Position = UDim2.new(1, -240, 1, -82)
ammoLabel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
ammoLabel.BackgroundTransparency = 0.12
ammoLabel.BorderSizePixel = 0
ammoLabel.Text = "RIFLE  |  24 / 144"
ammoLabel.TextColor3 = Color3.new(1, 1, 1)
ammoLabel.Font = Enum.Font.GothamBold
ammoLabel.TextSize = 17
ammoLabel.Parent = gui
local ammoCorner = Instance.new("UICorner")
ammoCorner.CornerRadius = UDim.new(0, 10)
ammoCorner.Parent = ammoLabel

local messageLabel = Instance.new("TextLabel")
messageLabel.Size = UDim2.fromOffset(360, 34)
messageLabel.Position = UDim2.new(0.5, -180, 0.78, 0)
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

local function updateAmmo()
  local ammo = player:GetAttribute("AmmoInMagazine") or 0
  local reserve = player:GetAttribute("ReserveAmmo") or 0
  local reloading = player:GetAttribute("WeaponReloading") == true
  ammoLabel.Text = if reloading then "RECARREGANDO..." else string.format("RIFLE  |  %d / %d", ammo, reserve)
end

player:GetAttributeChangedSignal("AmmoInMagazine"):Connect(updateAmmo)
player:GetAttributeChangedSignal("ReserveAmmo"):Connect(updateAmmo)
player:GetAttributeChangedSignal("WeaponReloading"):Connect(updateAmmo)
updateAmmo()

local function shoot()
  if player:GetAttribute("MatchActive") ~= true then
    return
  end
  local camera = Workspace.CurrentCamera
  if not camera then
    return
  end
  fireRemote:FireServer(camera.CFrame.LookVector.Unit)
end

UserInputService.InputBegan:Connect(function(input, processed)
  if processed then
    return
  end
  if input.UserInputType == Enum.UserInputType.MouseButton1 then
    shoot()
  elseif input.KeyCode == Enum.KeyCode.R then
    reloadRemote:FireServer()
  end
end)

matchStatus.OnClientEvent:Connect(function(data)
  if typeof(data) == "table" and data.state == "Combat" then
    messageLabel.Text = tostring(data.message or "")
    updateAmmo()
    task.delay(1.4, function()
      if messageLabel.Text == tostring(data.message or "") then
        messageLabel.Text = ""
      end
    end)
  end
end)

print("[BattleRoyale] HUD de combate carregada.")
