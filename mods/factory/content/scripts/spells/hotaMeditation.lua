local Base = require("spells/timed")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local function getDescriptor(bType, bSubtype, bDuration)
	return {
		type = bType,
		subtype = bSubtype,
		duration = bDuration,
		turns = 1,
		sourceType = "SPELL_EFFECT",
		sourceID = "hota.factory:meditation02"
	}
end

--- Already checked everything
function Script:applicableTarget(mechanics, problem, target)
	return true
end

--- Add the caster, hex does not matter
function Script:transformTarget(mechanics, aimPoint, spellTarget)
	return {{ unit = mechanics:getUnitCaster(), hex = nil }}
end

--- Only for unit-self cast
function Script:applicableGeneral(mechanics, problem)
	local caster = mechanics:getUnitCaster()
	if caster and caster:isAlive() then
		return true
	end

	problem:addStandard(mechanics, ENUM.SpellCastProblem.noAppropriateTarget)
	return false
end

function Script:apply(mechanics, server, target)
	local battle   = mechanics:getBattle()
	local describe = server:describeChanges()
	local unit = mechanics:getUnitCaster()

	if describe then
		self:describeEffect(server, battle, unit)
	end

	if mechanics:getEffectLevel() == 0 then
		local copy = unit:copy()
		copy:setHadMorale(true)
		server:changeUnit(battle, copy)
		server:addUnitBonus(battle, unit, getDescriptor("INVINCIBLE", nil, "STACK_GETS_TURN"), false)
		server:addUnitBonus(battle, unit, getDescriptor("NEGATIVE_EFFECTS_IMMUNITY", "any", "STACK_GETS_TURN"), false)
	else
		local copy = unit:copy()

		server:changeUnit(battle, copy)
		server:addUnitBonus(battle, unit, getDescriptor("INVINCIBLE", nil, "N_TURNS"), false)
		server:addUnitBonus(battle, unit, getDescriptor("NEGATIVE_EFFECTS_IMMUNITY", "any", "N_TURNS"), false)
		server:addUnitBonus(battle, unit, {
			type = "BATTLE_EVENT_TRIGGER",
			subtype = "fixMeditationDuration",
			duration = "N_TURNS",
			turns = 2,
			sourceType = "OTHER"
		}, false)
	end
end

function Script:describeEffect(server, battle, unit)
	if not self.battleLogPlural or self.battleLogPlural == "" then return end
	local count = unit:getCount()
	local textID = (self.battleLogSingular and self.battleLogSingular ~= "" and count == 1) and self.battleLogSingular or self.battleLogPlural
	local nameTextID = unit:getCreature():getNameTextID(count)
	server:appendLog(battle, {
		append         = { textID },
		replaceStrings = { nameTextID }
	})
end

return Script