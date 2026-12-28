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
