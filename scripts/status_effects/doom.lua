---@class OlympusMod
local mod = OlympusMod
local c = {}

---@alias DoomEffects DoomEffect[]

---@class DoomEffect
---@field framesRemaining integer
---@field duration integer
---@field damage number
---@field damageCountdown integer
---@field damageFlags DamageFlag | integer
---@field source EntityRef
---@field visible boolean

---@type Color
local doomColor = Color(0.51212121, 0, 0, 1)

---@param target Entity
---@param effect DoomEffect
function mod:AddDoom(target, effect)
    ---@class EntityData
    local entData = mod:GetEntityData(target)
    if not entData.OlympusDoomEffects then entData.OlympusDoomEffects = {} end
    table.insert(entData.OlympusDoomEffects, effect)
end

mod.ApplyingDoomDamage = false

function c:OnStatusEffectUpdate(ent)
    ---@class EntityData
    local data = mod:GetEntityData(ent)
    if not data then return end
    local effects = data.OlympusDoomEffects
    if not effects then return end

    local minFramesRemaining = -1
    local minDuration = -1
    for i, effect in ipairs(effects) do
        effect.framesRemaining = effect.framesRemaining - 1
        if effect.framesRemaining <= 0 then
            mod.ApplyingDoomDamage = true
            ent:TakeDamage(effect.damage, effect.damageFlags, effect.source, effect.damageCountdown)
            mod.ApplyingDoomDamage = false
            table.remove(effects, i)
        end

        if effect.visible and (minFramesRemaining == -1 or effect.framesRemaining < minFramesRemaining) then
            minFramesRemaining = effect.framesRemaining
            minDuration = effect.duration
        end
    end

    if minFramesRemaining ~= -1 then
        local colorParams = ent:GetColorParams()
        for i, v in ipairs(colorParams) do
            -- ik this is horrible and might break some mods, but i don't think there's a better way (apart from also using some custom priority and checking for it but i hope current implementation is enough)
            if mod.Helpers.Utils.colors_equal(v:GetColor(), doomColor) then
                table.remove(colorParams, i)
            end
        end

        if minFramesRemaining > 0 then
            local colorParam = ColorParams(doomColor, 1, minDuration, true, false)
            local lerp = minFramesRemaining / minDuration
            colorParam:SetLifespan(minDuration - minFramesRemaining)
            table.insert(colorParams, colorParam)
        end
        ent:SetColorParams(colorParams)
    end
end

mod:AddPriorityCallback(ModCallbacks.MC_PRE_NPC_UPDATE, CallbackPriority.IMPORTANT,
    c.OnStatusEffectUpdate)

--[[
--todo sword icon
---@param ent Entity
---@param offset Vector
function c:OnStatusEffectRender(ent, offset)
    ---@type DoomEffects
    local data = ent:GetData().OlympusDoomEffects
    if not data then return end
end

mod:AddCallback(ModCallbacks.MC_POST_NPC_RENDER, c.OnStatusEffectRender)
]]
