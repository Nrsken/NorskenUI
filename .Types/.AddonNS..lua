---@meta

---@class NRSKNUI.MySpecData
---@field id number
---@field role string
---@field position string
---@field talents string

---@class NRSKNUI.Libraries : NorskenCore.Libraries
---@field AceDB AceDB-3.0
---@field LRC LibRangeCheck-3.0
---@field AS AceSerializer-3.0
---@field AL table<string, string>
---@field LD LibDeflate
---@field LDB LibDataBroker-1.1
---@field LDS LibDualSpec-1.0
---@field DRL DRList-1.0

---@class LibDualSpec-1.0
---@field currentSpec number 0 until the character has a specialization

---@class DRList-1.0
local DRList = {}

---Every debuff with a DR, its category or a list of them for a shared DR
---@return table<number, string|string[]>
function DRList:GetSpells() end

---@class NRSKNUI.AuraModule
---@field ApplyFilter fun(self: NRSKNUI.AuraModule)
