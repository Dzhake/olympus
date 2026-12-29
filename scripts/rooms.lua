---@class OlympusMod
local mod = OlympusMod
local c = {}

function c.postNewLevel()
    mod:Log("Entered a new level!")
    if #mod.Rooms == 0 then return end
    --stage check (?)
    --random check
    local roomConfig = mod.Rooms[math.random(#mod.Rooms)]
    mod:Log("Trying to generate olympus room....")
    for _, idx in ipairs(mod.Level:FindValidRoomPlacementLocations(roomConfig, Dimension.CURRENT, false, false)) do
        local roomDesc = mod.Level:TryPlaceRoom(roomConfig, idx)
        if roomDesc then
            mod:Log("Succesfully placement olympus room at index " ..
                roomDesc.SafeGridIndex .. " (we're at stage " .. mod.Level:GetStage() .. ")")
            ---@class EntitySaveData
            local player_savedata = mod:GetEntitySaveData(Isaac.GetPlayer(0))
            player_savedata.OlympusRoom = {
                Idx = roomDesc.SafeGridIndex,
                Stage = mod.Level:GetStage()
            }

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
