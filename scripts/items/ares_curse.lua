local mod = OlympusMod
local c = {}
local item = Isaac.GetItemIdByName("Ares' Curse")
local function InitEID()
    mod.AddCollectible(
        item,
        "Ares' Curse",
        "{OlympusCurseTimer}" ..
        "#{{ArrowDown}} All of the damage dealt to enemies is dealt with {{BlinkYellowRed}}3{{CR}} seconds delay"
    )
end
if EID then InitEID() end

mod.Helpers.Curses.RegisterCurse(item, 10)

function c:EntityTakeDmg(entity, amount, damageFlags, source, countdownFrames)
    if mod.ApplyingDoomDamage then return end

    local player = mod.Helpers.Sources.GetPlayerFromEntity(source.Entity)
    if not player then return end
    if player:HasCollectible(item) and entity:IsVulnerableEnemy() then
        ---@type DoomEffect
        local effect = {
            framesRemaining = 90,
            duration = 90,
            damage = amount,
            damageFlags = damageFlags,
            source = EntityRef(player),
            damageCountdown = countdownFrames,
            visible = true,
        }
        mod:AddDoom(entity, effect)
        return false
    end
end

mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, c.EntityTakeDmg)
