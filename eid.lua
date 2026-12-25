local mod = OlympusMod

mod.EIDInfos = {}

---@param item CollectibleType
---@param value EIDInfo
function mod.SetEIDInfo(item, value)
    mod.EIDInfos[mod.helpers.FullCollectibleItemString(item)] = value
end

---@param descObj EID_DescObj
function mod.EIDModifierCondition(descObj)
    return mod.EIDInfos[descObj.fullItemString] ~= nil
end

---@param descObj EID_DescObj
function mod.EIDModifierCallback(descObj)
    local info = mod.EIDInfos[descObj.fullItemString]

    ---@type EntityPlayer
    local player = EID.player

    if info.ifNotOwned and not player:HasCollectible(descObj.ObjSubType) then
        descObj.Description = descObj.Description .. info.ifNotOwned(descObj)
    end

    for var, callback in pairs(info.vars) do
        local result = callback(descObj)
        if result ~= nil then
            descObj.Description = EID:ReplaceVariableStr(descObj.Description, var, result)
        end
    end
    return descObj
end

if EID then
    function mod.AddCollectible(collectibleType, name, desc, lang)
        if not lang then lang = "en_us" end
        EID:addCollectible(collectibleType, desc, name, lang)
    end

    EID:addDescriptionModifier("OlympusVars", mod.EIDModifierCondition, mod.EIDModifierCallback)
end
