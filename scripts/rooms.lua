---@class OlympusMod
local mod = OlympusMod
local c = {}

function c.postNewLevel()
    if #mod.Rooms == 0 then return end
    --stage check (?)
    --random check
    local roomConfig = mod.Rooms[math.random(#mod.Rooms)]
    for _, idx in ipairs(mod.Level:FindValidRoomPlacementLocations(roomConfig, Dimension.CURRENT, false, false)) do
        local roomDesc = mod.Level:TryPlaceRoom(roomConfig, idx)
        if roomDesc then
            ---@class EntitySaveData
            local player_savedata = mod:GetEntitySaveData(Isaac.GetPlayer(0))
            player_savedata.OlympusRoom = {
                Idx = roomDesc.SafeGridIndex,
                Stage = mod.Level:GetStage()
            }
            mod:Log("Succesfully generated olympus room!")

            --[[if MinimapAPI then
                MinimapAPI:AddRoom({
                    ID = "OlympusRoom",
                    Position = Vector(roomDesc.SafeGridIndex % 13, roomDesc.SafeGridIndex // 13),
                    Shape = RoomShape.ROOMSHAPE_1x1,
                    PermanentIcons = { "OlympusRoom" },
                    Descriptor = roomDesc
                })
            end]]

            --reset spawn chance
            break
        end
    end
end

---@param idx integer
---@return boolean
function mod.IsOlympusRoom(idx)
    if not Isaac.IsInGame() then return false end
    local player_savedata = mod:GetEntitySaveData(Isaac.GetPlayer(0))
    if not player_savedata then return false end
    local roomData = player_savedata.OlympusRoom
    if not roomData then return false end
    return roomData.Stage == mod.Level:GetStage() and roomData.Idx == idx
end

mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, c.postNewLevel)


function c:preGetCollectible(itempooltype, decrease, seed)
    local level = mod.Game:GetLevel()
    local desc = level:GetCurrentRoomDesc()

    if itempooltype == ItemPoolType.POOL_PLANETARIUM and mod.IsOlympusRoom(desc.SafeGridIndex) then
        local pool = mod.Pools.Olympus
        mod:Log("Swapping item :3")
        math.randomseed(seed)
        return pool[math.random(#pool)]
    end
end

mod:AddCallback(ModCallbacks.MC_PRE_GET_COLLECTIBLE, c.preGetCollectible)
