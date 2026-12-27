local mod = OlympusMod
---@class ModHelpers
local helpers = mod.Helpers
---@class OlympusModUtilHelpers
helpers.Utils = {}
---@class OlympusModUtilHelpers
local Utils = mod.Helpers.Utils

---@param item CollectibleType
function Utils.FullCollectibleItemString(item)
    return "5.100." .. item
end

---@param c1 Color
---@param c2 Color
function Utils.colors_equal(c1, c2)
    local clrz1 = c1:GetColorize()
    local clrz2 = c2:GetColorize()
    return c1.R == c2.R and c1.G == c2.G and c1.B == c2.B and c1.A == c2.A
        and c1.RO == c2.RO and c1.GO == c2.GO and c1.BO == c2.BO
        and clrz1.R == clrz2.R and clrz1.G == clrz2.G and clrz1.B == clrz2.B and clrz1.A == clrz2.A
end
