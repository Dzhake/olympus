local mod = OlympusMod
---@class ModHelpers
local helpers = mod.Helpers
---@class OlympusModSourceHelpers
helpers.Sources = {}
---@class OlympusModSourceHelpers
local Sources = mod.Helpers.Sources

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
function Sources.GetPlayerFromEntity(entity)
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
function Sources.GetPlayerFromDamage(source, extraSource)
    local player = Sources.GetPlayerFromEntity(getSourceEntity(source))
    if player then return player end
    return Sources.GetPlayerFromEntity(getSourceEntity(extraSource))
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
function Sources.GetPlayerFromKill(entity, killSource)
    return Sources.GetPlayerFromDamage(killSource, nil) -- or getKeywordOwnerPlayer(entity)
end
