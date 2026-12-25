---@type OlympusMod
OlympusMod = RegisterMod("Olympus", 1)
local mod = OlympusMod
local game = Game()

mod.Version = "1.0.0"

function mod:Log(obj)
    print("[Olympus] " .. tostring(obj))
end

include("includes")


if mod.FileLoadError then
    mod:Log("MOD FAILED TO LOAD with FileLoadError!!!!!!!!!!!")
elseif mod.InvalidPathError then
    mod:Log("MOD FAILED TO LOAD with InvalidPathError!!!!!!!!!!!")
else
    mod:Log("v" .. mod.Version .. " successfully loaded!")
end
