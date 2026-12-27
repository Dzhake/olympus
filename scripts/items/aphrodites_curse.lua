local mod = OlympusMod
local c = {}
local item = Isaac.GetItemIdByName("Aphrodite's Curse")
local function InitEID()
    mod.AddCollectible(
        item,
        "Aphrodite's Curse",
        "{OlympusCurseTimer}" ..
        "#{{ArrowDown}} Your tears have no knockback {{ColorOlympusPink}}<3{{CR}}"
    )
end
if EID then InitEID() end

mod.Helpers.Curses.RegisterCurse(item, 10)

---@param tear EntityTear
function c:onTearUpdate(tear)
    local player = mod.Helpers.Sources.GetPlayerFromEntity(tear)
    if not player or not player:HasCollectible(item) then return end
    ---@class EntityData
    local data = mod:GetEntityData(tear)
    if data.OlympusAphoritesCurseApplied then
        return
    else
        tear.Mass = 0
        data.OlympusAphoritesCurseApplied = true
    end
end

mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, c.onTearUpdate)
