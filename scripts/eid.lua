---@class OlympusMod
local mod = OlympusMod

---@type table<string, EIDInfo>
mod.EIDInfos = {}

-- for some reason EID calls modifiers before replacement pairs? anyway just implement our own replacement pairs system uhh
---@type table<string, string>
mod.EIDReplacements = {}

---@param item CollectibleType
---@param value EIDInfo
function mod.SetEIDInfo(item, value)
    mod.EIDInfos[mod.Helpers.Utils.FullCollectibleItemString(item)] = value
end

---@param item CollectibleType
function mod.GetEIDInfo(item)
    local str = mod.Helpers.Utils.FullCollectibleItemString(item)
    if mod.EIDInfos[str] == nil then mod.EIDInfos[str] = {} end
    return mod.EIDInfos[str]
end

---@param descObj EID_DescObj
function mod.EIDModifierCondition(descObj)
    return mod.EIDInfos[descObj.fullItemString] ~= nil
end

---Replaces shorthand-representations of a character with the internal reference
---@param text string
---@return string
local function replaceShortMarkupStrings(text)
    for k, v in pairs(mod.EIDReplacements) do
        text = string.gsub(text, k, v)
    end
    return text
end


---@param descObj EID_DescObj
function mod.EIDModifierCallback(descObj)
    local info = mod.EIDInfos[descObj.fullItemString]
    ---@type EntityPlayer
    local player = EID.player

    if info.ifNotOwned and not player:HasCollectible(descObj.ObjSubType) then
        descObj.Description = descObj.Description .. info.ifNotOwned(descObj)
    end

    descObj.Description = replaceShortMarkupStrings(descObj.Description)

    for var, callback in pairs(info.vars) do
        local result, pluralize = callback(descObj)
        descObj.Description = EID:ReplaceVariableStr(descObj.Description, var, result)
        if type(result) == "number" and pluralize then
            local pluralize_text = result > 1 and "s" or ""
            descObj.Description = EID:ReplaceVariableStr(descObj.Description, var .. "Pluralize", pluralize_text)
        end
    end

    return descObj
end

-- Function for handling colors that fade between multiple different colors (rainbow, gold, tarot cloth purple)
local function SwagColors(colors, maxAnimTime)
    maxAnimTime = maxAnimTime or 80
    local animTime = mod.Game:GetFrameCount() % maxAnimTime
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

    ---@param collectibleType CollectibleType
    ---@param name string
    ---@param desc string
    ---@param lang string?
    function mod.AddCollectible(collectibleType, name, desc, lang)
        if not lang then lang = "en_us" end
        EID:addCollectible(collectibleType, desc, name, lang)
    end

    EID:addDescriptionModifier("OlympusVars", mod.EIDModifierCondition, mod.EIDModifierCallback)

    EID:addColor("ColorOlympusPink", KColor(0.89, 0.425, 0.793, 1))

    mod.EIDReplacements["{OlympusCurseTimer}"] =
    "Until you clear {{BlinkYellowRed}}{CurseRoomsCount}{{CR}} room{CurseRoomsCountPluralize}:"
end
