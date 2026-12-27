---@class OlympusMod : ModReference
OlympusMod = RegisterMod("Olympus", 1)
---@class OlympusMod
local mod = OlympusMod

mod.Version = "1.0.0"

---@class ModHelpers
mod.Helpers = {}

function mod:Log(obj)
    print("[Olympus] " .. tostring(obj))
end

function mod:DebugLog(obj)
    Isaac.DebugString("[Olympus] " .. tostring(obj))
end

include("includes")


if mod.FileLoadError then
    mod:Log("MOD FAILED TO LOAD with FileLoadError!!!!!!!!!!!")
elseif mod.InvalidPathError then
    mod:Log("MOD FAILED TO LOAD with InvalidPathError!!!!!!!!!!!")
else
    mod:Log("v" .. mod.Version .. " successfully loaded!")
end
