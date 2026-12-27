---@class OlympusMod
local mod = OlympusMod
local game = Game()
---@class OlympusModHelpers
local helpers = {}
---@class OlympusModSourceHelpers
helpers.Sources = {}
mod.helpers = helpers

---@param source Entity | EntityRef | nil
---@return Entity | nil
local function getSourceEntity(source)
    if not source then return nil end
    if source.Entity then return source.Entity end
    ---@cast source Entity
    if type(source.ToPlayer) == "function" then return source end
    return nil
end

---@param entity Entity | nil
---@return EntityPlayer?
function helpers.GetPlayerFromEntity(entity)
    local visited = {}

    ---@param current Entity | nil
    ---@param depth integer
    ---@return EntityPlayer | nil
    local function findPlayer(current, depth)
        if not current or depth > 4 or type(current.ToPlayer) ~= "function" then return nil end
        local hash = GetPtrHash(current)
        if visited[hash] then return nil end
        visited[hash] = true

        local player = current:ToPlayer()
        if player then return player end

        player = findPlayer(current.SpawnerEntity, depth + 1)
        if player then return player end
        return findPlayer(current.Parent, depth + 1)
    end

    return findPlayer(entity, 0)
end

---@param source EntityRef
---@param extraSource Entity | nil
---@return EntityPlayer | nil
function helpers.GetPlayerFromDamage(source, extraSource)
    local player = helpers.GetPlayerFromEntity(getSourceEntity(source))
    if player then return player end
    return helpers.GetPlayerFromEntity(getSourceEntity(extraSource))
end

--[[local function getKeywordOwnerPlayer(entity)
    local data = entity:GetData()
    if not data.BM_Keywords then return nil end

    -- Fixed config order avoids relying on pairs() if an enemy has several keywords.
    for _, config in ipairs(ownerConfigs) do
        local state = data.BM_Keywords[config.KeywordId]
        if state and state.OwnerPlayerIndex ~= nil then
            local player = game:GetPlayer(state.OwnerPlayerIndex)
            if player then return player end
        end
    end
    return nil
end]]

---@param entity Entity
---@param killSource EntityRef
---@return EntityPlayer | nil
function helpers.Sources.GetPlayerFromKill(entity, killSource)
    return helpers.GetPlayerFromDamage(killSource, nil) -- or getKeywordOwnerPlayer(entity)
end

---@param item CollectibleType
function helpers.FullCollectibleItemString(item)
    return "5.100." .. item
end

---@param c1 Color
---@param c2 Color
function helpers.colors_equal(c1, c2)
    local clrz1 = c1:GetColorize()
    local clrz2 = c2:GetColorize()
    return c1.R == c2.R and c1.G == c2.G and c1.B == c2.B and c1.A == c2.A
        and c1.RO == c2.RO and c1.GO == c2.GO and c1.BO == c2.BO
        and clrz1.R == clrz2.R and clrz1.G == clrz2.G and clrz1.B == clrz2.B and clrz1.A == clrz2.A
end
