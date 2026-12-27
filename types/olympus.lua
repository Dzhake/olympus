---@meta olympus
-- this file is not included anywhere, it's used automatically by the language server

---@alias EIDVarCallback fun(descObj: EID_DescObj) : any

---@class EIDInfo
---@field vars table<string, EIDVarCallback>
---@field ifNotOwned EIDVarCallback

---@type EntityPlayer
EID.player = EID.player

---@class EntityData
---@field OlympusDoomEffects DoomEffect[]
