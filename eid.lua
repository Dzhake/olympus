---@class OlympusMod
local mod = OlympusMod
local game = Game()

---@type table<string, EIDInfo>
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

-- Function for handling colors that fade between multiple different colors (rainbow, gold, tarot cloth purple)
local function SwagColors(colors, maxAnimTime)
    maxAnimTime = maxAnimTime or 80
    local animTime = game:GetFrameCount() % maxAnimTime
    local colorFractions = (maxAnimTime - 1) / #colors
    local subAnm = math.floor(animTime / (colorFractions + 1)) + 1
    local primaryColorIndex = subAnm % (#colors + 1)
    if primaryColorIndex == 0 then
        primaryColorIndex = 1
    end
    local secondaryColorIndex = (subAnm + 1) % (#colors + 1)
    if secondaryColorIndex == 0 then
        secondaryColorIndex = 1
    end
    return EID:interpolateColors(
        colors[primaryColorIndex],
        colors[secondaryColorIndex],
        (animTime % (colorFractions + 1)) / colorFractions
    )
end

if EID then
    EID:setModIndicatorName("Olympus") --prevents issues with lib mods (that use RegisterMod) being added to the mod indicator

    function mod.AddCollectible(collectibleType, name, desc, lang)
        if not lang then lang = "en_us" end
        EID:addCollectible(collectibleType, desc, name, lang)
    end

    EID:addDescriptionModifier("OlympusVars", mod.EIDModifierCondition, mod.EIDModifierCallback)

    EID:addColor("ColorOlympusPink", KColor(0.89, 0.425, 0.793, 1))
end
