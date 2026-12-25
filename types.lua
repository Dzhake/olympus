-- this file is not included anywhere, it's used automatically by the language server

---@class _G
---@field EID { player: EntityPlayer }

---@alias EIDVarCallback fun(descObj: EID_DescObj) : any

--todo: change to class, and add "not self dep", which execs only when the item is not owned
---@alias EIDVarCallbacks table<string, EIDVarCallback>

---@class OlympusMod : ModReference
---@field Version string
---@field Log fun(obj: any)
---@field EIDVarsCallbacks table<string, EIDVarCallbacks>
---@field EIDModifierCondition fun(descObj: EID_DescObj) : boolean
---@field EIDModifierCallback fun(descObj: EID_DescObj) : EID_DescObj
---@field AddCollectible fun(collectibleType: CollectibleType, name: string, desc: string, lang: EID_LanguageCode?)
---@field FileLoadError boolean
---@field InvalidPathError boolean
---@field helpers OlympusModHelpers
---@field Include fun(path: string)
---@field LoopInclude fun(tab:table, path:string)
---@field SetEIDVarsCallbacks fun(item: CollectibleType, value: EIDVarCallbacks)

---@class OlympusModHelpers
---@field Sources OlympusModSourceHelpers
---@field GetPlayerFromEntity fun(entity: Entity?) EntityPlayer?
---@field GetPlayerFromDamage fun(source: EntityRef, extraSource: Entity?) : EntityPlayer?
---@field FullCollectibleItemString fun(item: CollectibleType) : string

---@class OlympusModSourceHelpers
---@field GetPlayerFromKill fun(entity: Entity, killSource: EntityRef) : EntityPlayer?
