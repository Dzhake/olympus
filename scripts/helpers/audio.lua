local mod = OlympusMod
---@class ModHelpers
local helpers = mod.Helpers
---@class OlympusModAudioHelpers
helpers.Audio = {}
---@class OlympusModAudioHelpers
local Audio = mod.Helpers.Audio

Audio.Sfx = SFXManager()
--Audio.Music = MusicManager()

---@type table<CollectibleType, SoundEffect>
local itemPickupSounds = {}

---@param itemId CollectibleType
---@param sound string
function Audio.SetItemPickupSound(itemId, sound)
    itemPickupSounds[itemId] = Isaac.GetSoundIdByName(sound)
end

local function onAddCollectible(_, itemId)
    local soundId = itemPickupSounds[itemId]
    if not soundId then return end
    Audio.Sfx:Play(soundId, 10)
end

mod:AddCallback(ModCallbacks.MC_PRE_ADD_COLLECTIBLE, onAddCollectible)
