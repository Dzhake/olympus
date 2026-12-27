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

---@type Color
local doomColor = Color(0, 0.5, 0, 1) --Color(0.5, 0, 0, 1)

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
    local data = mod:GetEntityData(ent).OlympusDoomEffects
    if not data then return end

    local minFramesRemaining = -1
    local minDuration = -1
    for i, effect in ipairs(data) do
        effect.framesRemaining = effect.framesRemaining - 1
        if effect.framesRemaining <= 0 then
            mod.ApplyingDoomDamage = true
            ent:TakeDamage(effect.damage, effect.damageFlags, effect.source, effect.damageCountdown)
            mod.ApplyingDoomDamage = false
            table.remove(data, i)
        elseif minFramesRemaining == -1 or effect.framesRemaining < minFramesRemaining then
            minFramesRemaining = effect.framesRemaining
            minDuration = effect.duration
        end
    end

    if minFramesRemaining ~= -1 then
        local lerp = minFramesRemaining / minDuration / 10 + 0.9
        ent:SetColor(Color.Lerp(doomColor, ent:GetSprite().Color, lerp), 2, 1, false, false)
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
