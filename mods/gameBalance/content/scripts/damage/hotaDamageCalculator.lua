local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local function idiv(dividend, divisor)
	local quotient = dividend / divisor

	if quotient < 0 then return math.ceil(quotient) end

	return math.floor(quotient)
end

function Script:getLuckFactor(info)
	return 0
end

function Script:getUnluckyFactor(info)
	return 0
end

function Script:getHotALuckFactor(info)
	if info.luckyStrike then
		return 2.0
	elseif info.unluckyStrike then
		return 0.5
	else
		return 1.0
	end
end

function Script:getAttack(info)
	local base = info.attacker:getAttack(info.shooting) + self:getAttackFromFrenzy(info)

	return base + self:getAttackFromSlayer(info) + self:getAttackIgnored(info, base)
end

function Script:getAttackFromFrenzy(info)
	local frenzy = self:getBonusValueOfType(info.attacker, info.attackerBonuses, "IN_FRENZY")

	if frenzy == 0 then return 0 end

	local defense = info.attacker:getDefense(info.shooting)

	return idiv(frenzy * defense, 100)
end

function Script:calculate(battle, info)
	info.battle = battle

	local baseMin, baseMax = self:getBaseDamage(info)

	local raising = 1.0
	local lowering = 1.0

	for _, method in ipairs(self:getFactors()) do
		local factor = self[method](self, info)

		if factor > 0 then
			raising = raising + factor
		elseif factor < 0 then
			lowering = lowering * (1 + math.max(-1.0, factor))
		end
	end

	local cap = self:getDamageCap(info)
	local hotaLuck = self:getHotALuckFactor(info)

	local function apply(base, factor)
		return math.min(cap, math.max(1, math.floor(base * factor * hotaLuck)))
	end

	local damageMin = apply(baseMin, raising * lowering)
	local damageMax = apply(baseMax, raising * lowering)

	local killsMin, killsMax = self:getCasualties(info, damageMin, damageMax)

	return {
		damage = { min = damageMin, max = damageMax },
		kills = { min = killsMin, max = killsMax },
		damageBeforeDefense = { min = apply(baseMin, raising), max = apply(baseMax, raising) }
	}
end

-- A stack's reported health may temporarily exceed its nominal maximum
-- after Poison/Aging or a health bonus change. Never take sqrt of a negative value.
function Script:getRevengeFactor(info)
	if not self:hasBonusOfType(info.attackerBonuses, "REVENGE") then return 0 end
	local attacker = info.attacker
	local creatureHealth = attacker:getMaxHealth()
	if creatureHealth <= 0 then return 0 end
	local radicand = (attacker:getBaseAmount() + 1) * creatureHealth / (attacker:getAvailableHealth() + creatureHealth) - 1
	return math.sqrt(math.max(0, radicand))
end

Script:declareBonus("IN_FRENZY")

return Script