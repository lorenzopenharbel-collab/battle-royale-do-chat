--!strict
-- Tempestade independente por partida. Dano calculado no servidor.
local Players = game:GetService("Players")
local ShieldService = require(script.Parent:WaitForChild("ShieldService"))

local StormService = {}
StormService.__index = StormService

local PHASES = {
  {wait = 45, shrink = 35, radius = 95, damage = 2},
  {wait = 25, shrink = 30, radius = 55, damage = 4},
  {wait = 18, shrink = 25, radius = 25, damage = 6},
  {wait = 12, shrink = 20, radius = 8, damage = 8},
}

function StormService.new()
  local self = setmetatable({}, StormService)
  self.running = {}
  return self
end

function StormService:CreateVisual(matchId: string, center: Vector3, radius: number, parent: Instance): Part
  local visual = Instance.new("Part")
  visual.Name = "SafeZone_" .. matchId
  visual.Shape = Enum.PartType.Cylinder
  visual.Size = Vector3.new(2, radius * 2, radius * 2)
  visual.CFrame = CFrame.new(center.X, center.Y + 1, center.Z) * CFrame.Angles(0, 0, math.rad(90))
  visual.Anchored = true
  visual.CanCollide = false
  visual.CanTouch = false
  visual.CanQuery = false
  visual.Material = Enum.Material.Neon
  visual.Color = Color3.fromRGB(75, 190, 255)
  visual.Transparency = 0.78
  visual.Parent = parent
  return visual
end

function StormService:Start(matchId: string, participants: {[Player]: boolean}, center: Vector3, arena: Model)
  self:Stop(matchId)
  local state = {active = true, center = center, radius = 145}
  self.running[matchId] = state
  local visual = self:CreateVisual(matchId, center, state.radius, arena)

  -- A zona encolhe em fases; o dano roda em paralelo e continua entre as fases.
  task.spawn(function()
    for _, phase in ipairs(PHASES) do
      if not state.active then break end
      task.wait(phase.wait)
      if not state.active then break end
      local startRadius = state.radius
      local startedAt = os.clock()
      while state.active and os.clock() - startedAt < phase.shrink do
        local alpha = math.clamp((os.clock() - startedAt) / phase.shrink, 0, 1)
        state.radius = startRadius + (phase.radius - startRadius) * alpha
        visual.Size = Vector3.new(2, state.radius * 2, state.radius * 2)
        task.wait(0.25)
      end
      if state.active then
        state.radius = phase.radius
        visual.Size = Vector3.new(2, state.radius * 2, state.radius * 2)
      end
    end
  end)

  task.spawn(function()
    local damagePerSecond = 2
    local phaseIndex = 1
    local nextPhaseAt = os.clock() + PHASES[1].wait + PHASES[1].shrink
    while state.active do
      if phaseIndex < #PHASES and os.clock() >= nextPhaseAt then
        phaseIndex += 1
        damagePerSecond = PHASES[phaseIndex].damage
        nextPhaseAt = os.clock() + PHASES[phaseIndex].wait + PHASES[phaseIndex].shrink
      end

      for player in pairs(participants) do
        if player.Parent == Players and player:GetAttribute("MatchId") == matchId then
          local character = player.Character
          local root = character and character:FindFirstChild("HumanoidRootPart")
          local humanoid = character and character:FindFirstChildOfClass("Humanoid")
          if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
            local offset = Vector3.new(root.Position.X - center.X, 0, root.Position.Z - center.Z)
            if offset.Magnitude > state.radius then
              ShieldService.ApplyDamage(player, damagePerSecond)
            end
          end
        end
      end
      task.wait(1)
    end
  end)
end

function StormService:Stop(matchId: string)
  local state = self.running[matchId]
  if state then
    state.active = false
    self.running[matchId] = nil
  end
end

return StormService
