---@class OlympusMod
local mod = OlympusMod

---@param name string
local function getCollectible(name)
    return {
        Name = name,
        Id = Isaac.GetItemIdByName(name),
    }
end

mod.Items = {
    APHRODITES_BLESSING = getCollectible("Aphrodite's Blessing"),
    APHRODITES_CURSE = getCollectible("Aphrodite's Curse"),
    ARES_BLESSING = getCollectible("Ares' Blessing"),
    ARES_CURSE = getCollectible("Ares' Curse"),
}

---@type RoomConfigRoom[]
---@diagnostic disable-next-line bug in the tboi extension
mod.Rooms = RoomConfig.LoadStb(StbType.SPECIAL_ROOMS, 0, "olympus/00.special rooms.stb")
if #mod.Rooms == 0 then
    mod:Log("No olympus rooms loaded!")
else
    mod:Log("Succesfully loaded " .. #mod.Rooms .. " rooms!")
end
