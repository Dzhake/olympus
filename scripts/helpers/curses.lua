local mod = OlympusMod
---@class ModHelpers
local helpers = mod.Helpers
---@class OlympusModCurseHelpers
helpers.Curses = {}
---@class OlympusModCurseHelpers
local Curses = mod.Helpers.Curses

--- Holds data used for creation of the curse
---@class CurseInfo
---@field collectibleType CollectibleType
---@field duration integer
---
--- Holds data stored on the player entity
---@class CurseData
---@field duration integer

---@type table<CollectibleType, CurseInfo>
local RegisteredCurses = {}
---maps blessings to curses to find the default duration correctly
---@type table<CollectibleType, CollectibleType>
Curses.ItemToRespectiveCurse = {}

---@param descObj EID_DescObj
---@return integer?, boolean @-1 if the player doesn't have the curse, amount of clears left otherwise
function Curses.GetCurseRoomsCount(descObj)
    local itemId = descObj.ObjSubType
    if Curses.ItemToRespectiveCurse[itemId] then itemId = Curses.ItemToRespectiveCurse[itemId] end
    local curseInfo = RegisteredCurses[itemId]
    if not curseInfo then return -1, true end
    local defaultDuration = curseInfo.duration

    local player = Isaac.GetPlayer(0) --todo i'm not sure, maybe i should do this for each player?
    local data = mod:GetEntitySaveData(player)
    if not data.OlympusCurses then
        return defaultDuration, true
    end
    local curses = data.OlympusCurses
    if not curses[itemId] then
        return defaultDuration, true
    end
    return curses[itemId].duration, true
end

---@param collectibleType CollectibleType
---@param curseCollectibleType CollectibleType
function Curses.SetCurseForItem(collectibleType, curseCollectibleType)
    Curses.ItemToRespectiveCurse[collectibleType] = curseCollectibleType
end

--- add curse variables for the specified item. Can add variables to the other items, and use curse's (curseCollectibleType) data for info like default curse duration.
---@param collectibleType CollectibleType
function Curses.AddEIDInfo(collectibleType)
    local eidInfo = mod.GetEIDInfo(collectibleType)
    if eidInfo.vars == nil then eidInfo.vars = {} end
    eidInfo.vars.CurseRoomsCount = Curses.GetCurseRoomsCount
    mod.SetEIDInfo(collectibleType, eidInfo)
end

---@param collectibleType CollectibleType item that corresponds to the curse
---@param duration integer amount of rooms until the curse deplets
function Curses.RegisterCurse(collectibleType, duration)
    RegisteredCurses[collectibleType] = {
        collectibleType = collectibleType,
        duration = duration,
    }

    if EID then
        Curses.AddEIDInfo(collectibleType)
    end
end

local function onPostAddCollectible(_, itemId, charge, firstTime, activeSlot, varData, player)
    if not RegisteredCurses[itemId] then return end
    ---@class EntitySaveData
    local data = mod:GetEntitySaveData(player)
    if not data.OlympusCurses then
        ---@type table<CollectibleType, CurseData>
        data.OlympusCurses = {}
    end

    local curseInfo = RegisteredCurses[itemId]
    data.OlympusCurses[itemId] = {
        duration = curseInfo.duration
    }
end

mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, onPostAddCollectible)

local function onRoomClear()
    local player = Isaac.GetPlayer(0) --todo i'm not sure, maybe i should do this for each player?
    local data = mod:GetEntitySaveData(player)
    if not data.OlympusCurses then return end
    for itemId, curseData in pairs(data.OlympusCurses) do
        curseData.duration = curseData.duration - 1
        if curseData.duration <= 0 then
            player:RemoveCollectible(itemId, true)
            data.OlympusCurses[itemId] = nil
        end
    end
end

mod:AddCallback(ModCallbacks.MC_POST_ROOM_TRIGGER_CLEAR, onRoomClear)
