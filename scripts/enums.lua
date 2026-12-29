---@class OlympusMod
local mod = OlympusMod

---@class CollectibleInfo
---@field Name string
---@field Id CollectibleType

---@param name string
---@return CollectibleInfo
local function getCollectible(name)
    return {
        Name = name,
        Id = Isaac.GetItemIdByName(name),
    }
end

---@param infos CollectibleInfo[]
---@return CollectibleType[]
local function collectibleInfosToIds(infos)
    ---@cast infos (CollectibleInfo|CollectibleType)[]
    for k, v in pairs(infos) do
        infos[k] = v.Id
    end
    return infos
end

---@type table<string, CollectibleInfo>
mod.Items = {
    APHRODITES_BLESSING = getCollectible("Aphrodite's Blessing"),
    APHRODITES_CURSE = getCollectible("Aphrodite's Curse"),
    ARES_BLESSING = getCollectible("Ares' Blessing"),
    ARES_CURSE = getCollectible("Ares' Curse"),
}

local i = mod.Items
---@type table<string, CollectibleType[]>
mod.Pools = {
    Olympus = collectibleInfosToIds({
        i.APHRODITES_BLESSING, i.ARES_BLESSING
    })
}

---@type RoomConfigRoom[]
---@diagnostic disable-next-line bug in the tboi extension
mod.Rooms = RoomConfig.LoadStb(StbType.SPECIAL_ROOMS, 0, "olympus/00.special rooms.stb")
if #mod.Rooms == 0 then
    mod:Log("No olympus rooms loaded!")
else
    mod:Log("Succesfully loaded " .. #mod.Rooms .. " rooms!")
end
