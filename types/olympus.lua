---@meta olympus
-- this file is not included anywhere, it's used automatically by the language server

--- 1st return: the value to replace with
--- 2nd return: whether to run {<name>Pluralize} replacement
---@alias EIDVarCallback fun(descObj: EID_DescObj) : any, boolean?
---@alias EIDVars table<string, EIDVarCallback>?

---@class EIDInfo
---@field vars EIDVars
---@field ifNotOwned EIDVarCallback?

---@type EntityPlayer
EID.player = EID.player

---@class EntityData
---@field OlympusDoomEffects DoomEffect[]
