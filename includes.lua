---@class OlympusMod
local mod = OlympusMod

---Mimics include() but with a pcall safety wrapper and appropriate error codes if any are found
function mod.Include(path)
    mod:DebugLog("Loading " .. path)
    local wasLoaded, result = pcall(include, path)
    local errMsg = ""
    local foundError = false
    if not wasLoaded then
        mod.FileLoadError = true
        foundError = true
        errMsg = 'Error in path "' .. path .. '":\n' .. result
    elseif result and type(result) == "string" and string.find(result, "no file '") then
        foundError = true
        mod.InvalidPathError = true
        errMsg = 'Unable to locate file in path "' .. path
    end
    if foundError then
        mod:Log(errMsg)
    end
    return result
end

function mod.LoopInclude(tab, path)
    for _, fileName in pairs(tab) do
        mod.Include(path .. "." .. fileName)
    end
end

local thirdparty = {
    --keeping it as a ref but i'll do my own impl to have multiple stacks
    --"status_effect_library",
    "getdatacache",
}

local helpers = {
    "sources", "util", "curses", "audio"
}

local status_effects = {
    "doom",
}

local items = {
    "aphrodites_blessing",
    "aphrodites_curse",
    "ares_blessing",
    "ares_curse",
}

--mod.Include("scripts.thirdparty.tearflagslib.main")
mod.LoopInclude(thirdparty, "scripts.thirdparty")

---@param entity Entity
---@return EntityData
function mod:GetEntityData(entity)
    -- Please access via the `GetDataCache` GLOBAL, don't put `GetDataCache` directly into your mod table.
    return GetDataCache.GetEntityData(entity)
end

---@param entity Entity
---@return EntitySaveData, boolean
function mod:GetEntitySaveData(entity)
    return EntitySaveStateManager.GetEntityData(mod, entity)
end

mod.Include("scripts.enums")
mod.Include("scripts.eid")
mod.Include("scripts.rooms")
mod.LoopInclude(helpers, "scripts.helpers")
mod.LoopInclude(status_effects, "scripts.status_effects")
mod.LoopInclude(items, "scripts.items")
