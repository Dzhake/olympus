local mod = OlympusMod
local c = {}
local ITEM_NAME = "Aphrodite's Blessing"
local item = Isaac.GetItemIdByName(ITEM_NAME)
local itemCurse = Isaac.GetItemIdByName("Aphrodite's Curse")

local function InitEID()
    mod.AddCollectible(
        item,
        "Aphrodite's Blessing",
        "{{Weakness}} Killed enemies have a {{BlinkGreen}}{Chance}%{{CR}} chance to leave a pool of white creep that {{ColorShinyPurple}}weakens{{CR}} enemies" ..
        --"#Weakened enemies are slowed slightly and take 2x damage from all sources. Enemies also have their damage reduced to half a heart" ..
        "#{{Blank}} {{ColorGray}}Chance is calculated as {{HalfHeart}}Half Red Hearts count x 5%" ..
        "#{{Heart}} All hearts dropped on room clear are doubled"
    )
    mod.SetEIDInfo(item, {
        vars = {
            Chance = function(descObj)
                return EID.player:GetHearts() * 5
            end
        },
        ifNotOwned = function(descObj)
            return
                "#!!! If you do {{ColorRed}}NOT{{CR}} take this item:" ..
                "#" .. EID:getDescriptionData(5, 100, itemCurse)[3]
        end
    })
    mod.Helpers.Curses.AddEIDInfo(item, itemCurse)
end
if EID then InitEID() end
mod.Helpers.Audio.SetItemPickupSound(item, ITEM_NAME)

-- double heart pickups
local existing_pickups = {}

function c:PreRoomClear()
    if not PlayerManager.AnyoneHasCollectible(item) then return end
    for _, entity in pairs(Isaac.GetRoomEntities()) do
        if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_HEART then
            existing_pickups[GetPtrHash(entity)] = true
        end
    end
end

local spawnedColor = Color(1, 0, 1, 1)
spawnedColor:SetOffset(0.3, 0.3, 0.3)
function c:PostRoomClear()
    if not PlayerManager.AnyoneHasCollectible(item) then return end
    for _, entity in pairs(Isaac.GetRoomEntities()) do
        if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_HEART and not existing_pickups[GetPtrHash(entity)] then
            local spawned = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, entity.SubType,
                entity.Position + Vector(20, 0), Vector.Zero, entity.SpawnerEntity)
            spawned:SetColor(spawnedColor, 60, 15, true, true)
        end
    end
    existing_pickups = {}
end

mod:AddCallback(ModCallbacks.MC_PRE_ROOM_TRIGGER_CLEAR, c.PreRoomClear)
mod:AddCallback(ModCallbacks.MC_POST_ROOM_TRIGGER_CLEAR, c.PostRoomClear)


-- weakness creeps
---@param entity Entity
---@param source EntityRef
function c:OnEntityKill(entity, source)
    if not entity:IsActiveEnemy(true) then return end
    local player = mod.Helpers.Sources.GetPlayerFromKill(entity, source)
    if player == nil or not player:HasCollectible(item) then return end
    local halfHearts = player:GetHearts()

    if math.random(100) <= halfHearts * 5 then
        local creep = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.PLAYER_CREEP_RED, 0, entity.Position,
            Vector.Zero, player)

        ---@class EntityData
        local entityData = mod:GetEntityData(creep)
        entityData.OlympusWeakenCreep = true
        creep.SpriteScale = Vector(5, 5)
        creep:Update()
        creep:ToEffect():SetTimeout(300)
        local creep_color = Color(1, 1, 1, 1)
        creep_color:SetOffset(1, 1, 1)
        creep_color:SetColorize(1, 1, 1, 1) -- without this, when the creep fades out it looks red
        creep:ToEffect():SetColor(creep_color, 1000000, 2, false, false)
    end
end

mod:AddCallback(ModCallbacks.MC_POST_ENTITY_KILL, c.OnEntityKill)

function c:UpdateEffect(creep)
    if not mod:GetEntityData(creep).OlympusWeakenCreep then return end
    local enemies = Isaac.FindInRadius(creep.Position, 80, EntityPartition.ENEMY)

    for _, enemy in ipairs(enemies) do
        if enemy:IsActiveEnemy(false) then
            if enemy:GetWeaknessCountdown() > 0 then
                enemy:SetWeaknessCountdown(90)
            else
                enemy:AddWeakness(EntityRef(creep.SpawnerEntity), 90)
            end
        end
    end
end

mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, c.UpdateEffect, EffectVariant.PLAYER_CREEP_RED)
