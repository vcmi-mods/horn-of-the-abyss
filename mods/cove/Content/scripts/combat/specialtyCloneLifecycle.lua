local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:onDeath(server, battle, unit)
    if not unit:hasBonuses({type = "EOVACIUS_CLONE_GROUP"}) then return end
    local origin = unit:unitID() + 1
    for _, clone in ipairs(battle:getUnitsIf(function(u)
        return u:isAlive() and u:isClone() and u:getBonusesValue({type = "EOVACIUS_CLONE_ORIGIN"}) == origin
    end)) do
        server:removeUnit(battle, clone)
    end
end

return Script
