local mod = OlympusMod
local c = {}
local ITEM_NAME = "Ares' Blessing"
local item = Isaac.GetItemIdByName(ITEM_NAME)
local itemCurse = Isaac.GetItemIdByName("Ares' Curse")

local function InitEID()
    mod.AddCollectible(
        item,
        "Ares' Blessing", --todo doom icon in eid
        "{{Damage}} Your tears have a {{BlinkGreen}}{Chance}%{{CR}} chance to inflict Doom." ..
        "#{{Blank}} {{ColorGray}}Chance is calculated as {{Damage}}Damage x 4%" ..
        "#{{Damage}} Doom deals x2 tear's damage after 3 seconds" ..
        "#{{ArrowUp}} +5{{Damage}} if you revived have this run, does not stack"
    )
    mod.SetEIDInfo(item, {
        vars = {
            Chance = function()
                return EID.player.Damage * 4
            end
        },
        ifNotOwned = function()
            return
                "#!!! If you do {{ColorRed}}NOT{{CR}} take this item:" ..
                "#" .. EID:getDescriptionData(5, 100, itemCurse)[3]
        end
    })
    mod.Helpers.Curses.AddEIDInfo(item, itemCurse)
end
if EID then InitEID() end
mod.Helpers.Audio.SetItemPickupSound(item, ITEM_NAME)

-- doom ----------------

function c:EntityTakeDmg(entity, amount, damageFlags, source, countdownFrames)
    if mod.ApplyingDoomDamage then return end

    local player = mod.Helpers.Sources.GetPlayerFromEntity(source.Entity)
    if not player then return end
    if player:HasCollectible(item) and entity:IsVulnerableEnemy() and
        math.random(100) <= player.Damage * 4
    then
        ---@type DoomEffect
        local effect = {
            framesRemaining = 90,
            duration = 90,
            damage = amount * 2,
            damageFlags = damageFlags,
            source = EntityRef(player),
            damageCountdown = countdownFrames,
            visible = true,
        }
        mod:AddDoom(entity, effect)
    end
end

mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, c.EntityTakeDmg)

-- +damage on revive ------

function c:onPlayerRevive(player)
    if not player then return end
    ---@class EntitySaveData
    local data = mod:GetEntitySaveData(player)
    if not data.OlympusRevivesCount then data.OlympusRevivesCount = 0 end
    data.OlympusRevivesCount = data.OlympusRevivesCount + 1

    -- apply ares' blessing's effect
    if data.OlympusRevivesCount == 1 then
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
        player:EvaluateItems()
    end
end

mod:AddCallback(ModCallbacks.MC_POST_PLAYER_REVIVE, c.onPlayerRevive)

function c:evaluateCache(player, cacheFlags)
    if not player:HasCollectible(item) then return end
    local data = mod:GetEntitySaveData(player)
    if not data.OlympusRevivesCount or data.OlympusRevivesCount < 1 then return end
    player.Damage = player.Damage + 5
end

mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, c.evaluateCache, CacheFlag.CACHE_DAMAGE)
