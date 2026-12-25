local mod = OlympusMod

---Mimics include() but with a pcall safety wrapper and appropriate error codes if any are found
function mod.Include(path)
    Isaac.DebugString("[Furtherance] Loading " .. path)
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
    "status_effect_library"
}

local items = {
    "aphrodites_blessing"
}


mod.LoopInclude(thirdparty, "scripts.thirdparty")
mod.Include("eid")
mod.Include("helpers")
mod.LoopInclude(items, "scripts.items")
