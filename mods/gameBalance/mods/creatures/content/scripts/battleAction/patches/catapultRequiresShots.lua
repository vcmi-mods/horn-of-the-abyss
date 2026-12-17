local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:isAvailable(battle, unit, option)
	return battle:getTacticDistance() == 0 and battle:hasFortifications() and unit:getShotsLeft() > 0
end

return Script
