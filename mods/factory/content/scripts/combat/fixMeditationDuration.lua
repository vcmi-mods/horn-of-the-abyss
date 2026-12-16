local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local function getDescriptor(bType, bSubtype)
	return {
		type = bType,
		subtype = bSubtype,
		duration = "STACK_GETS_TURN",
		sourceType = "SPELL_EFFECT",
		sourceID = "hota.factory:meditation02"
	}
end

function Script:onRoundStart(server, battle, unit, other, payload)
	server:addUnitBonus(battle, unit, getDescriptor("INVINCIBLE", nil), false)
	server:addUnitBonus(battle, unit, getDescriptor("NEGATIVE_EFFECTS_IMMUNITY", "any"), false)
	server:removeUnitBonuses(battle, unit, unit:getBonuses({type = "BATTLE_EVENT_TRIGGER", subtype = "fixMeditationDuration"}))
end

return Script
