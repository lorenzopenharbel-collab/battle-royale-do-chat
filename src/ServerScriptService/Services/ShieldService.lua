--!strict
-- Escudo absorve dano antes da vida. O servidor é a autoridade.
local ShieldService = {}

ShieldService.MAX_SHIELD = 100

function ShieldService.Initialize(player: Player)
  player:SetAttribute("Shield", ShieldService.MAX_SHIELD)
end

function ShieldService.ApplyDamage(player: Player, damage: number): number
  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  if not humanoid or humanoid.Health <= 0 or damage <= 0 then
    return 0
  end

  local shield = math.max(0, player:GetAttribute("Shield") or 0)
  local absorbed = math.min(shield, damage)
  player:SetAttribute("Shield", shield - absorbed)
  local healthDamage = damage - absorbed
  if healthDamage > 0 then
    humanoid:TakeDamage(healthDamage)
  end
  return absorbed
end

return ShieldService
