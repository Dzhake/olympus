---@type OlympusMod
OlympusMod = RegisterMod("Olympus", 1)
local mod = OlympusMod
local game = Game()

mod.Version = "1.0.0"

function mod:Log(obj)
    print("[Olympus] " .. tostring(obj))
end

mod.EIDVarsCallbacks = {}

---@param item CollectibleType
---@param value EIDVarCallbacks
function mod.SetEIDVarsCallbacks(item, value)
    mod.EIDVarsCallbacks[mod.helpers.FullCollectibleItemString(item)] = value
end

---@param descObj EID_DescObj
function mod.EIDModifierCondition(descObj)
    return mod.EIDVarsCallbacks[descObj.fullItemString] ~= nil
end

---@param descObj EID_DescObj
function mod.EIDModifierCallback(descObj)
    local callbacks = mod.EIDVarsCallbacks[descObj.fullItemString]
    for var, callback in pairs(callbacks) do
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

include("includes")


if mod.FileLoadError then
    mod:Log("MOD FAILED TO LOAD with FileLoadError!!!!!!!!!!!")
elseif mod.InvalidPathError then
    mod:Log("MOD FAILED TO LOAD with InvalidPathError!!!!!!!!!!!")
else
    mod:Log("v" .. mod.Version .. " successfully loaded!")
end
