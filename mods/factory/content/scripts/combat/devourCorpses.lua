-- Adapted from HotA PR #655 for the Battle Events API.
local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script
local BANK = "hotaOlgoiDevourStrikes"
local function bankedStrikes(unit)
    return unit:getBonuses({type="ADDITIONAL_ATTACK"}):filter(function(bonus)
        return bonus:getStacking() == BANK
    end)
end
function Script:setStrikes(server, battle, unit, count)
    server:removeUnitBonuses(battle, unit, bankedStrikes(unit))
    if count > 0 then
        server:addUnitBonus(battle, unit, {
            duration=ENUM.BonusDuration.oneBattle, type="ADDITIONAL_ATTACK",
            sourceType=ENUM.BonusSource.other, stacking=BANK,
            effectRange=ENUM.BonusLimitEffect.onlyMeleeFight,
            val=count
        }, false)
    end
end
function Script:onAfterMove(server, battle, unit, other, payload)
    if not unit:isAlive() then return end
    local headHex=unit:getPosition()
    local corpses=battle:getUnitsIf(function(target)
        return target:isDead() and not target:isGhost() and target:coversPos(headHex)
    end)
    if #corpses == 0 then return end
    for _, corpse in ipairs(corpses) do server:removeUnit(battle, corpse) end
    self:setStrikes(server,battle,unit,bankedStrikes(unit):totalValue()+#corpses)
    server:refreshBattleUnits(battle)
end
function Script:onAfterAttack(server,battle,unit,other,payload)
    if payload.isCounter or payload.ranged then return end
    -- Ordinary additional attacks take precedence over stored corpse strikes.
    local ordinary=unit:getBonuses({type="ADDITIONAL_ATTACK"}):filter(function(bonus)
        return bonus:getStacking() ~= BANK and bonus:getEffectRange() ~= ENUM.BonusLimitEffect.onlyDistanceFight
    end):totalValue()
    if payload.attackIndex <= math.max(0, ordinary) then return end
    local banked=bankedStrikes(unit):totalValue()
    if banked>0 then self:setStrikes(server,battle,unit,banked-1) end
end
return Script
