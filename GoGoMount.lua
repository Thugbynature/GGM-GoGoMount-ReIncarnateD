local GetAddOnMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local GetSpellInfo = C_Spell and function(id) local info = C_Spell.GetSpellInfo(id); if info then return info.name, nil, info.iconID, info.castTime, info.minRange, info.maxRange, info.spellID end end or GetSpellInfo
local IsUsableSpell = C_Spell and C_Spell.IsSpellUsable or IsUsableSpell
local IsEquippedItem = C_Item and C_Item.IsEquippedItem or IsEquippedItem
local IsUsableItem = C_Item and C_Item.IsUsableItem or IsUsableItem
local GetItemInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
local GetItemCooldown = C_Container and C_Container.GetItemCooldown or GetItemCooldown

local function GoGo_FindAuraByName(name, unit)
	if not name then return nil end
	if AuraUtil and AuraUtil.FindAuraByName then
		return AuraUtil.FindAuraByName(name, unit)
	elseif C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
		local aura = C_UnitAuras.GetAuraDataBySpellName(unit, name)
		return aura and aura.name or nil
	end
	return nil
end

function GoGo_ZonePrefMount(SpellID)
if not SpellID then return end
SpellID = tonumber(SpellID)
local mapID = GoGo_Variables.Player.MapID
if not mapID or not GoGo_Prefs.MapIDs[mapID] then return end
local list = GoGo_Prefs.MapIDs[mapID]["Preferred"]
for i = 1, #list do
if list[i] == SpellID then
table.remove(list, i)
return
end
end
table.insert(list, SpellID)
end

function GoGo_ZoneExcludeMount(SpellID)
if not SpellID then return end
SpellID = tonumber(SpellID)
local mapID = GoGo_Variables.Player.MapID
if not mapID or not GoGo_Prefs.MapIDs[mapID] then return end
local list = GoGo_Prefs.MapIDs[mapID]["Excluded"]
for i = 1, #list do
if list[i] == SpellID then
table.remove(list, i)
return
end
end
table.insert(list, SpellID)
end

function GoGo_ExtraPassengerMounts(SpellID)
if not SpellID then return end
SpellID = tonumber(SpellID)
if not GoGo_Prefs.ExtraPassengerMounts then GoGo_Prefs.ExtraPassengerMounts = {} end
for i = 1, #GoGo_Prefs.ExtraPassengerMounts do
if GoGo_Prefs.ExtraPassengerMounts[i] == SpellID then
table.remove(GoGo_Prefs.ExtraPassengerMounts, i)
return
end
end
table.insert(GoGo_Prefs.ExtraPassengerMounts, SpellID)
end

function GoGo_GlobalPrefMount(SpellID)
if not SpellID then return end
SpellID = tonumber(SpellID)
if not GoGo_Prefs.GlobalPrefMounts then
GoGo_Prefs.GlobalPrefMounts = {}
else
for i = 1, #GoGo_Prefs.GlobalPrefMounts do
if GoGo_Prefs.GlobalPrefMounts[i] == SpellID then
table.remove(GoGo_Prefs.GlobalPrefMounts, i)
if #GoGo_Prefs.GlobalPrefMounts == 0 then
GoGo_Prefs.GlobalPrefMounts = nil
end
return
end
end
end
table.insert(GoGo_Prefs.GlobalPrefMounts, SpellID)
end

function GoGo_GlobalExcludeMount(SpellID)
if not SpellID then return end
SpellID = tonumber(SpellID)
if not GoGo_Prefs.GlobalExclude then
GoGo_Prefs.GlobalExclude = {SpellID}
else
for i = 1, #GoGo_Prefs.GlobalExclude do
if GoGo_Prefs.GlobalExclude[i] == SpellID then
table.remove(GoGo_Prefs.GlobalExclude, i)
if #GoGo_Prefs.GlobalExclude == 0 then
GoGo_Prefs.GlobalExclude = nil
end
return
end
end
table.insert(GoGo_Prefs.GlobalExclude, SpellID)
end
end


function GoGo_RemoveUnusableMounts(MountList)
if not MountList or #MountList == 0 then
return {}
end
local GoGo_NewTable = {}
for a = 1, #MountList do
local GoGo_SpellID = MountList[a]
if GoGo_Variables.MountDB and GoGo_Variables.MountDB[GoGo_SpellID] then
if GoGo_Variables.MountDB[GoGo_SpellID][50000] then
local GoGo_ItemID = GoGo_Variables.MountDB[GoGo_SpellID][50000]
if GoGo_InBags(GoGo_ItemID) or (C_Item and C_Item.IsEquippedItem(GoGo_ItemID)) then
table.insert(GoGo_NewTable, GoGo_SpellID)
end
else
local usable = C_Spell and C_Spell.IsSpellUsable(GoGo_SpellID) or (IsUsableSpell and IsUsableSpell(GoGo_SpellID))
if usable then
table.insert(GoGo_NewTable, GoGo_SpellID)
end
end
end
end
return GoGo_NewTable
end

function GoGo_RemoveBuffs(GoGo_Buff)
if not GoGo_Prefs or not GoGo_Prefs.RemoveBuffs then
return ""
end
local GoGo_Macro = ""
if GoGo_Buff then
local name = GoGo_GetSpellName(GoGo_Buff)
if name and AuraUtil and GoGo_FindAuraByName(name, "player") then
GoGo_Macro = GoGo_Macro .. "/cancelaura " .. name .. "\n"
end
return GoGo_Macro
end
if GoGo_Variables.DebuffDB then
for i = 1, #GoGo_Variables.DebuffDB do
local name = GoGo_GetSpellName(GoGo_Variables.DebuffDB[i])
if name and AuraUtil and GoGo_FindAuraByName(name, "player") then
GoGo_Macro = GoGo_Macro .. "/cancelaura " .. name .. "\n"
end
end
end
return GoGo_Macro
end

function GoGo_InBook(spell)
if type(spell) == "function" then
return spell()
elseif type(spell) == "number" then
if IsPlayerSpell(spell) or IsSpellKnown(spell) then
return GoGo_GetSpellName(spell)
end
elseif type(spell) == "string" then
local spellID
if C_Spell and C_Spell.GetSpellInfo then
local info = C_Spell.GetSpellInfo(spell)
spellID = info and info.spellID
elseif GetSpellInfo then
spellID = select(7, GetSpellInfo(spell))
end
if spellID and (IsPlayerSpell(spellID) or IsSpellKnown(spellID)) then
return spell
end
end
return nil
end


function GoGo_IsShifted()
for i = 1, GetNumShapeshiftForms() do
local _, _, active = GetShapeshiftFormInfo(i)
if active then
local _, name = GetShapeshiftFormInfo(i)
return name
end
end
return nil
end


function GoGo_SearchTable(GoGo_Table, GoGo_Value)
if type(GoGo_Table) == "table" and #GoGo_Table > 0 then
for a = 1, #GoGo_Table do
if GoGo_Table[a] == GoGo_Value then
return true
end
end
end
return false
end

function GoGo_TableAddUnique(GoGo_Table, GoGo_Value)
if GoGo_Value == nil or type(GoGo_Table) ~= "table" then return end
if #GoGo_Table == 0 then
table.insert(GoGo_Table, GoGo_Value)
return
end
if not GoGo_SearchTable(GoGo_Table, GoGo_Value) then
table.insert(GoGo_Table, GoGo_Value)
table.sort(GoGo_Table, function(a, b) return a > b end)
end
end

function GoGo_FilterMountsOut(PlayerMounts, FilterID)
local GoGo_FilteringMounts = {}
if not PlayerMounts or #PlayerMounts == 0 then return GoGo_FilteringMounts end
if not GoGo_Variables.MountDB then GoGo_GetMountDB() end
for a = 1, #PlayerMounts do
local MountID = PlayerMounts[a]
if GoGo_Variables.MountDB[MountID] and not GoGo_Variables.MountDB[MountID][FilterID] then
table.insert(GoGo_FilteringMounts, MountID)
end
end
return GoGo_FilteringMounts
end

function GoGo_FilterMountsIn(PlayerMounts, FilterID, Value)
local GoGo_FilteringMounts = {}
if not PlayerMounts or #PlayerMounts == 0 then return GoGo_FilteringMounts end
if not GoGo_Variables.MountDB then GoGo_GetMountDB() end
for a = 1, #PlayerMounts do
local MountID = PlayerMounts[a]
if GoGo_Variables.MountDB[MountID] and GoGo_Variables.MountDB[MountID][FilterID] then
if Value ~= nil then
if GoGo_Variables.MountDB[MountID][FilterID] == Value then
table.insert(GoGo_FilteringMounts, MountID)
end
else
table.insert(GoGo_FilteringMounts, MountID)
end
end
end
return GoGo_FilteringMounts
end

function GoGo_UpdateMountSpeedDB(PlayerMounts, FilterID, SpeedID, Value)
local GoGo_TempMountDB = GoGo_FilterMountsIn(PlayerMounts, FilterID)
for i = 1, #GoGo_TempMountDB do
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][SpeedID] = Value
end
end

function GoGo_CheckForUnknownMounts(MountList)
MountList = MountList or {}
if not GoGo_Variables.MountDB then GoGo_GetMountDB() end
for a = 1, #MountList do
local MountID = MountList[a]
if not GoGo_Variables.MountDB[MountID] then
-- Автоматически регистрируем нового маунта через API журнала
local entry = {[38] = true, [330] = true, [400] = true, [402] = true, [405] = true, [701] = true, [10001] = 67, [10002] = 160, [10004] = 67}
if C_MountJournal and C_MountJournal.GetMountFromSpell then
local mountID = C_MountJournal.GetMountFromSpell(MountID)
if mountID then
local _, _, _, _, mountTypeID = C_MountJournal.GetMountInfoExtraByID(mountID)
-- 247, 248, 402, 424 — летающие / высший пилотаж
if mountTypeID == 247 or mountTypeID == 248 or mountTypeID == 402 or mountTypeID == 424 then
entry[9] = true
entry[300] = true
entry[301] = true
entry[403] = true
entry[10003] = 250
-- 231, 232, 254 — подводные
elseif mountTypeID == 231 or mountTypeID == 232 or mountTypeID == 254 then
entry[36] = true
entry[53] = true
entry[404] = true
entry[10001] = 108
entry[10004] = 108
-- 269 — ходящие по воде
elseif mountTypeID == 269 then
entry[10004] = 200
end
end
end
GoGo_Variables.MountDB[MountID] = entry
end
end
end

function GoGo_RemoveExcluded()
if GoGo_Prefs.GlobalExclude and #GoGo_Variables.FilteredMounts > 0 then
for a = 1, #GoGo_Prefs.GlobalExclude do
for b = #GoGo_Variables.FilteredMounts, 1, -1 do
if GoGo_Variables.FilteredMounts[b] == GoGo_Prefs.GlobalExclude[a] then
table.remove(GoGo_Variables.FilteredMounts, b)
end
end
end
end
local mapID = GoGo_Variables.Player.MapID
if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Excluded"] then
for a = 1, #GoGo_Prefs.MapIDs[mapID]["Excluded"] do
for b = #GoGo_Variables.FilteredMounts, 1, -1 do
if GoGo_Variables.FilteredMounts[b] == GoGo_Prefs.MapIDs[mapID]["Excluded"][a] then
table.remove(GoGo_Variables.FilteredMounts, b)
end
end
end
end
end


function FindSpellBookSlotBySpellID(spellID)
if C_SpellBook and C_SpellBook.FindSpellBookSlotForSpell then
return C_SpellBook.FindSpellBookSlotForSpell(spellID)
end
return nil
end

function GetSpellBookItemName(slot, bookType)
if C_SpellBook and C_SpellBook.GetSpellBookItemName then
local bank = (bookType == "pet") and Enum.SpellBookSpellBank.Pet or Enum.SpellBookSpellBank.Player
return C_SpellBook.GetSpellBookItemName(slot, bank)
end
return nil
end

function GoGo_GetSpellName(spellID)
if type(spellID) == "string" then return spellID end
if not spellID then return nil end
if C_Spell and C_Spell.GetSpellInfo then
local info = C_Spell.GetSpellInfo(spellID)
return info and info.name
elseif GetSpellInfo then
return GetSpellInfo(spellID)
end
return nil
end

function GoGo_IsSpellUsable(spellID)
if not spellID then return false end
if C_Spell and C_Spell.IsSpellUsable then
return C_Spell.IsSpellUsable(spellID)
elseif IsUsableSpell then
return IsUsableSpell(spellID)
end
return false
end

function GoGo_StartStopDebug(level)
if level then
GoGo_Variables.Debug = level
else
GoGo_Variables.Debug = 10
end
if GoGo_Variables.Debug >= 6 then
GoGoFrame:RegisterEvent("UNIT_TARGET")
else
GoGoFrame:UnregisterEvent("UNIT_TARGET")
end
end

function GoGo_UpdateZonePrefs()
GoGo_Variables.Player.Zone = GetRealZoneText()
GoGo_Variables.Player.MapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0
if GoGo_Variables.Player.MapID then
GoGo_Variables.Player.ZoneID = GoGo_Variables.ZoneMapID[GoGo_Variables.Player.MapID]
end
if not GoGo_Prefs then return end
if GoGo_ZoneMapIDMigration then
GoGo_ZoneMapIDMigration()
end
end

function GoGo_InBags(item)
if not item then return nil end
local maxBags = NUM_BAG_FRAMES or 4
for bag = 0, maxBags do
local numSlots = C_Container and C_Container.GetContainerNumSlots(bag) or (GetContainerNumSlots and GetContainerNumSlots(bag) or 0)
for slot = 1, numSlots do
local link = C_Container and C_Container.GetContainerItemLink(bag, slot) or (GetContainerItemLink and GetContainerItemLink(bag, slot))
if link then
local _, itemid = strsplit(":", link, 3)
if tonumber(itemid) == item then
return GetItemInfo(link)
end
end
end
end
return nil
end
function GoGo_ZoneCheck()
GoGo_Variables.ZoneExclude.NorthrendLoanedMounts = true
GoGo_Variables.ZoneExclude.TheOculus = true
GoGo_Variables.ZoneExclude.AQ40 = true
GoGo_Variables.ZoneExclude.ThousandNeedles = true
GoGo_Variables.ZoneExclude.Draenor_Nagrand = true
GoGo_Variables.ZoneExclude.CanFly = false
GoGo_Variables.ZoneExclude.UseMountGroup = nil
GoGo_Variables.InBattleground = false
GoGo_Variables.ZoneExclude.LegionZones = true
GoGo_Variables.Player.MapID = C_Map and C_Map.GetBestMapForUnit("player")

-- Если это классический клиент (WoW: Forever), полеты отключены
if not IsFlyableArea then
GoGo_Variables.ZoneExclude.CanFly = false
GoGo_Variables.NoFlying = true
GoGo_Variables.ZoneExclude.RestrictedIndoorMounts = IsIndoors()
return
end

local mapID = GoGo_Variables.Player.MapID

if mapID == 64 then
GoGo_Variables.ZoneExclude.CanFly = true
GoGo_Variables.ZoneExclude.ThousandNeedles = false
elseif mapID == 118 or mapID == 119 or mapID == 120 then
GoGo_Variables.ZoneExclude.NorthrendLoanedMounts = false
GoGo_Variables.ZoneExclude.CanFly = true
elseif mapID == 142 or mapID == 143 or mapID == 144 or mapID == 145 or mapID == 146 then
GoGo_Variables.ZoneExclude.TheOculus = false
GoGo_Variables.ZoneExclude.CanFly = false
elseif mapID == 319 or mapID == 320 or mapID == 321 then
GoGo_Variables.ZoneExclude.CanFly = false
GoGo_Variables.ZoneExclude.AQ40 = false
elseif mapID == 325 then
GoGo_Variables.ZoneExclude.CanFly = false
GoGo_Variables.ZoneExclude.UseMountGroup = 500
elseif mapID == 550 or mapID == 551 or mapID == 552 or mapID == 553 then
GoGo_Variables.ZoneExclude.Draenor_Nagrand = false
GoGo_Variables.ZoneExclude.CanFly = IsFlyableArea()
else
GoGo_Variables.ZoneExclude.CanFly = IsFlyableArea()
end

GoGo_Variables.ZoneExclude.RestrictedIndoorMounts = IsIndoors()
end

local _

local function GoGo_GetSpellInfo(spell)
if not spell then return nil end
if C_Spell and C_Spell.GetSpellInfo then
local info = C_Spell.GetSpellInfo(spell)
if info then
return info.name, nil, info.iconID, info.castTime, info.minRange, info.maxRange, info.spellID
end
return nil
elseif GetSpellInfo then
return GetSpellInfo(spell)
end
return nil
end

local function GoGo_IsEquippedItem(itemID)
if C_Item and C_Item.IsEquippedItem then
return C_Item.IsEquippedItem(itemID)
elseif IsEquippedItem then
return IsEquippedItem(itemID)
end
return false
end

---------
function GoGo_OnLoad()
---------
SLASH_GOGOMOUNT1 = "/ggm"
SLASH_GOGOMOUNT2 = "/gogo"
SlashCmdList["GOGOMOUNT"] = function(msg) GoGo_OnSlash(msg) end

GoGoFrame:RegisterEvent("ADDON_LOADED")
GoGoFrame:RegisterEvent("UPDATE_BINDINGS")
GoGoFrame:RegisterEvent("TAXIMAP_OPENED")
GoGoFrame:RegisterEvent("CHAT_MSG_ADDON")
GoGoFrame:RegisterEvent("COMPANION_LEARNED")
GoGoFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
GoGoFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
GoGoFrame:RegisterEvent("ZONE_CHANGED_INDOORS")
GoGoFrame:RegisterEvent("ZONE_CHANGED")
end

---------
function GoGo_OnEvent(self, event, ...)
---------
local arg1, arg2, arg3, arg4 = ...
if event == "ADDON_LOADED" and arg1 == "GoGoMount" then
GoGo_DebugLog = {}
if not GoGo_Prefs then
GoGo_Settings_Default()
end
GoGo_Prefs.UnknownMounts = {}
GoGoFrame:UnregisterEvent("ADDON_LOADED")
if not GoGo_Prefs_Template then
GoGo_Prefs_Template = {}
end
local ver = GetAddOnMetadata("GoGoMount", "Version") or ""
if not GoGo_Prefs.version then
	GoGo_Settings_Default()
elseif GoGo_Prefs.version ~= ver then
	GoGo_Settings_SetUpdates()
end
GoGo_Variables.VerMajor, GoGo_Variables.VerMinor, GoGo_Variables.VerBuild = strsplit(".", ver)
GoGo_Variables.VerMajor = tonumber(GoGo_Variables.VerMajor) or 0
GoGo_Variables.VerMinor = tonumber(GoGo_Variables.VerMinor) or 0
GoGo_Variables.VerBuild = tonumber(GoGo_Variables.VerBuild) or 0

_, GoGo_Variables.Player.Class = UnitClass("player")
_, GoGo_Variables.Player.Race = UnitRace("player")
GoGo_Variables.Player.Faction, _ = UnitFactionGroup("player")
GoGoFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
GoGo_UpdateZonePrefs()
if (GoGo_Variables.Player.Class == "DRUID") then
GoGo_Variables.Druid = {}
GoGo_Druid_Panel()
elseif (GoGo_Variables.Player.Class == "SHAMAN") then
GoGo_Variables.Shaman = {}
GoGo_Shaman_Panel()
elseif (GoGo_Variables.Player.Class == "HUNTER") then
GoGo_Hunter_Panel()
end
GoGo_Panel_Options()
GoGo_ZoneFavorites_Panel()
GoGo_GlobalFavorites_Panel()
GoGo_ExtraPassengerMounts_Panel()
GoGo_ServiceMounts_Panel()
GoGo_ZoneExclusions_Panel()
GoGo_GlobalExclusions_Panel()
GoGo_CheckBindings()
if GoGo_Prefs.autodismount then
GoGo_SetOptionAutoDismount(1)
end
elseif event == "PLAYER_REGEN_DISABLED" then
GoGo_Variables.Player.MapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0
GoGo_Variables.Player.ZoneID = GoGo_Variables.Player.MapID and GoGo_Variables.ZoneMapID[GoGo_Variables.Player.MapID]
for i, button in ipairs({GoGoButton, GoGoButton2, GoGoButton3}) do
if GoGo_Variables.Player.Class == "SHAMAN" then
GoGo_FillButton(button, GoGo_InBook(GOGO_SPELLS["SHAMAN"]))
elseif GoGo_Variables.Player.Class == "DRUID" then
if not GoGo_Prefs.DruidDisableInCombat then
GoGo_ZoneCheck()
GoGo_FillButton(button, GoGo_InBook(GOGO_SPELLS["DRUID"]))
else
GoGo_FillButton(button)
end
elseif GoGo_Variables.Player.ZoneID == 950 then
local name = GoGo_GetSpellInfo(161691)
local _, _, _, _, _, _, spellID = GoGo_GetSpellInfo(name)
if spellID == 165803 or spellID == 164222 then
if GoGo_Variables.Player.Faction == "Alliance" then
GoGo_FillButton(button, GoGo_GetIDName(165803))
elseif GoGo_Variables.Player.Faction == "Horde" then
GoGo_FillButton(button, GoGo_GetIDName(164222))
end
end
end
end
elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED" then
GoGo_Variables.Player.Zone = GetRealZoneText()
GoGo_Variables.Player.MapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0
GoGo_Variables.Player.ZoneID = GoGo_Variables.Player.MapID and GoGo_Variables.ZoneMapID[GoGo_Variables.Player.MapID]
if GoGo_Variables.Debug >= 5 then GoGo_ZoneCheck() end
GoGo_UpdateZonePrefs()
if _G["GoGo_ZoneFavorites_ContentFrame"] and _G["GoGo_ZoneFavorites_ContentFrame"]:IsShown() then
GoGo_AddOptionCheckboxes("GoGo_ZoneFavorites_ContentFrame")
end
if _G["GoGo_ZoneExclusions_ContentFrame"] and _G["GoGo_ZoneExclusions_ContentFrame"]:IsShown() then
GoGo_AddOptionCheckboxes("GoGo_ZoneExclusions_ContentFrame")
end
elseif event == "TAXIMAP_OPENED" then
GoGo_Dismount()
elseif event == "UPDATE_BINDINGS" then
if not InCombatLockdown() then
GoGo_CheckBindings()
end
elseif event == "UI_ERROR_MESSAGE" then
if GOGO_ERRORS[arg1] and not IsFlying() then
GoGo_Dismount()
end
elseif (event == "PLAYER_ENTERING_WORLD") then
GoGo_StartStopDebug(0)
GoGo_Variables.Player.Zone = GetRealZoneText()
GoGo_Variables.Player.MapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0
if GoGo_Variables.Player.MapID then
GoGo_Variables.Player.ZoneID = GoGo_Variables.ZoneMapID[GoGo_Variables.Player.MapID]
end
GoGo_UpdateZonePrefs()
GoGo_Variables.ExpansionAccount = GetAccountExpansionLevel and GetAccountExpansionLevel() or 10
GoGo_Variables.ExpansionGame = GetExpansionLevel and GetExpansionLevel() or 10
elseif (event == "CHAT_MSG_ADDON") and (arg1 == "GoGoMountVER") and not GoGo_Prefs.DisableUpdateNotice then
local major, minor, build = strsplit(".", arg2)
major, minor, build = tonumber(major) or 0, tonumber(minor) or 0, tonumber(build) or 0
if not GoGo_Variables.UpdateShown then
local GoGo_ShowUpdate = false
if major > GoGo_Variables.VerMajor then
GoGo_ShowUpdate = true
elseif (major == GoGo_Variables.VerMajor) and (minor > GoGo_Variables.VerMinor) then
GoGo_ShowUpdate = true
elseif (major == GoGo_Variables.VerMajor) and (minor == GoGo_Variables.VerMinor) and (build > GoGo_Variables.VerBuild) then
GoGo_ShowUpdate = true
end
if GoGo_ShowUpdate then
GoGo_Variables.UpdateShown = true
GoGo_Msg(GoGo_Variables.Localize.String.NewVersionFound)
end
end
end
end

---------
function GoGo_OnSlash(msg)
	local cmd = string.lower(strtrim(msg or ""))
	if cmd == "help" or cmd == "" then
		local isRu = (GetLocale() == "ruRU")
		GoGoMount_ThugPrint(isRu and "Доступные команды:" or "Available commands:")
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm options|r — " .. (isRu and "открыть настройки аддона" or "open addon options"))
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm keys|r — " .. (isRu and "назначить клавиши [GGM]" or "open [GGM] keybindings"))
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm minimap|r — " .. (isRu and "показать/скрыть кнопку у миникарты" or "toggle minimap button"))
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm reset|r — " .. (isRu and "сбросить позицию кнопки у миникарты" or "reset minimap button position"))
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm repair|r (|cffffd700vendor|r) — " .. (isRu and "призвать ремонтного/торгового маунта" or "summon repair/vendor mount"))
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm auto|r — " .. (isRu and "вкл/выкл авто-спешивание" or "toggle auto-dismount"))
		if GoGo_Variables.Player.Class == "DRUID" then
			DEFAULT_CHAT_FRAME:AddMessage("  |cffffd700/ggm druidclickform|r / |cffffd700druidflightform|r — " .. (isRu and "настройки форм друида" or "druid form options"))
		end
	elseif GOGO_COMMANDS[cmd] then
		GOGO_COMMANDS[cmd]()
	elseif string.find(msg, "spell:%d+") or string.find(msg, "item:%d+") then
		GoGo_CmdLineLinkProcessing(msg)
	else
		GoGo_OnSlash("")
	end
end


---------
function GoGo_PreClick(button)
---------
if GoGo_Variables.Debug >= 10 then
_ = GoGo_DebugCollectInformation()
GoGo_DebugAddLine("GoGo_PreClick: Starts")
end

if not InCombatLockdown() then
GoGo_FillButton(button)
end

if IsMounted() or CanExitVehicle() then
GoGo_Dismount()
elseif GoGo_Variables.Player.Class == "DRUID" and GoGo_IsShifted() and not InCombatLockdown() then
GoGo_Dismount(button)
elseif GoGo_Variables.Player.Class == "SHAMAN" and GoGo_FindAuraByName(GoGo_GetSpellInfo(GoGo_Variables.Localize.GhostWolf), "player") then
GoGo_Dismount(button)
elseif not InCombatLockdown() then
GoGo_FillButton(button, GoGo_GetMount())
end

if GoGo_Variables.Debug >= 10 and not GoGo_Variables.TestVersion then
GoGo_Variables.Debug = 0
end
end

---------
function GoGo_GetMount()
---------
local GoGo_Mount = GoGo_ChooseMount()
local GoGo_Macro = ""
if GoGo_Variables.Player.Class == "DRUID" and GoGo_Mount == (GoGo_GetIDName(GoGo_Variables.Localize.RunningWild) or "") .. "()" then
GoGo_Macro = GoGo_Macro .. GoGo_RemoveBuffs(24858)
end

if GoGo_Mount then
GoGo_Macro = GoGo_Macro .. GoGo_RemoveBuffs()
end
if GoGo_Macro ~= "" then
GoGo_Mount = GoGo_Macro .. "/use " .. GoGo_Mount
end
return GoGo_Mount
end

---------
function GoGo_ChooseMount()
---------
GoGo_Variables.CanRide = true
GoGo_Variables.NoFlying = false

local mounts = {}
GoGo_Variables.FilteredMounts = {}
if not GoGo_Variables.MountDB then
GoGo_GetMountDB()
end

GoGo_Variables.Player.Zone = GetRealZoneText()
GoGo_Variables.Player.SubZone = GetSubZoneText()
GoGo_Variables.Player.MiniSubZone = GetMinimapZoneText()
GoGo_Variables.EngineeringLevel = GoGo_GetProfSkillLevel(GoGo_Variables.Localize.Skill.Engineering)
GoGo_Variables.TailoringLevel = GoGo_GetProfSkillLevel(GoGo_Variables.Localize.Skill.Tailoring)
GoGo_Variables.RidingLevel = GoGo_GetRidingSkillLevel() or 0
GoGo_Variables.Player.Level = UnitLevel("player")

GoGo_UpdateZonePrefs()

if (GoGo_Variables.Player.Class == "DRUID") then
GoGo_TableAddUnique(GoGo_Variables.WaterSpeed, 101)
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 101)
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 125)
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 140)
elseif (GoGo_Variables.Player.Class == "SHAMAN") then
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 130)
elseif (GoGo_Variables.Player.Class == "HUNTER") then
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 138)
elseif (GoGo_Variables.Player.Class == "MONK") then
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 160)
end

local mapID = GoGo_Variables.Player.MapID
if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Preferred"] and (#GoGo_Prefs.MapIDs[mapID]["Preferred"] > 0) then
GoGo_Variables.FilteredMounts = GoGo_Prefs.MapIDs[mapID]["Preferred"] or {}
GoGo_CheckForUnknownMounts(GoGo_Variables.FilteredMounts)
GoGo_Variables.FilteredMounts = GoGo_RemoveUnusableMounts(GoGo_Variables.FilteredMounts)
end

if (#mounts == 0) and (#GoGo_Variables.FilteredMounts == 0) then
if GoGo_Prefs.GlobalPrefMounts and #GoGo_Prefs.GlobalPrefMounts > 0 then
GoGo_Variables.FilteredMounts = GoGo_Prefs.GlobalPrefMounts or {}
GoGo_CheckForUnknownMounts(GoGo_Variables.FilteredMounts)
GoGo_Variables.FilteredMounts = GoGo_RemoveUnusableMounts(GoGo_Variables.FilteredMounts)
end
end

if (#mounts == 0) and (#GoGo_Variables.FilteredMounts == 0) then
GoGo_Variables.FilteredMounts = GoGo_BuildMountList() or {}
GoGo_CheckForUnknownMounts(GoGo_Variables.FilteredMounts)
GoGo_Variables.FilteredMounts = GoGo_RemoveUnusableMounts(GoGo_Variables.FilteredMounts)
end

if (GoGo_Variables.SelectPassengerMount) and GoGo_Prefs.ExtraPassengerMounts and (#GoGo_Prefs.ExtraPassengerMounts > 0) then
GoGo_Variables.FilteredMounts = {}
for i = 1, #GoGo_Prefs.ExtraPassengerMounts do
GoGo_TableAddUnique(GoGo_Variables.FilteredMounts, GoGo_Prefs.ExtraPassengerMounts[i])
end
GoGo_CheckForUnknownMounts(GoGo_Variables.FilteredMounts)
GoGo_Variables.FilteredMounts = GoGo_RemoveUnusableMounts(GoGo_Variables.FilteredMounts)
end
if (GoGo_Variables.SelectServiceMount) then
    GoGo_FilteredMounts = {}
    local serviceList = (GoGo_Prefs.ServiceMounts and #GoGo_Prefs.ServiceMounts > 0)
        and GoGo_Prefs.ServiceMounts
        or GoGo_GetAvailableServiceMounts()
    for i = 1, #serviceList do
        GoGo_TableAddUnique(GoGo_FilteredMounts, serviceList[i])
    end
    GoGo_CheckForUnknownMounts(GoGo_FilteredMounts)
    GoGo_Variables.FilteredMounts = GoGo_RemoveUnusableMounts(GoGo_FilteredMounts)
end

GoGo_ZoneCheck()

if GoGo_Prefs.AutoExcludeFlyingMounts and not GoGo_Variables.ZoneExclude.CanFly then
GoGo_Variables.SkipFlyingMount = true
end

GoGo_UpdateMountData()

if IsSubmerged() then
GoGo_CheckSwimSurface()
else
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 53)
end

if GoGo_FindAuraByName(GoGo_GetSpellInfo(GoGo_Variables.Localize.SeaLegs), "player") then
if IsSubmerged() then
GoGo_Variables.NoFlying = true
end
else
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 401)
end

if (GoGo_Variables.Player.Class == "DRUID" and GoGo_Prefs.DruidFormNotRandomize and not GoGo_IsMoving() and not IsFalling()) then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 9998)
end

if GoGo_Variables.SelectPassengerMount then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 2) or {}
end

if GoGo_Variables.SkipFlyingMount then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 10003) or {}
end

if GoGo_Variables.ZoneExclude.NorthrendLoanedMounts then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 52) or {}
end

if GoGo_Variables.ZoneExclude.TheOculus then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 54)
end

if GoGo_Variables.ZoneExclude.Draenor_Nagrand then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 202) or {}
end

if GoGo_Variables.ZoneExclude.AQ40 then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 201) or {}
end

if GoGo_Variables.ZoneExclude.ThousandNeedles then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 200) or {}
end

if GoGo_Variables.ZoneExclude.LegionZones then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 203) or {}
end

if not GoGo_Variables.SwimSurface then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 55) or {}
end

if IsFalling() or GoGo_IsMoving() then
local GoGo_TempMounts = GoGo_GetInstantMounts(GoGo_Variables.FilteredMounts) or {}
if #GoGo_TempMounts == 0 then
GoGo_TempMounts = GoGo_GetMountsWhileMoving(GoGo_Variables.FilteredMounts) or {}
end
GoGo_Variables.FilteredMounts = GoGo_TempMounts or {}
end

if GoGo_Variables.ZoneExclude.RestrictedIndoorMounts then
GoGo_Variables.FilteredMounts = GoGo_GetIndoorMounts(GoGo_Variables.FilteredMounts) or {}
end

GoGo_RemoveExcluded()

if GoGo_Variables.ZoneExclude.UseMountGroup then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, GoGo_Variables.ZoneExclude.UseMountGroup) or {}
end

if GoGo_Variables.ZoneExclude.CanFly and not GoGo_Variables.SkipFlyingMount and not GoGo_Variables.NoFlying then
if GoGo_Prefs.PreferFlyingInFlyZones == false then
GoGo_Variables.CanFly = false
else
GoGo_Variables.CanFly = true
end
else
GoGo_Variables.CanFly = false
end

if IsSubmerged() and not GoGo_Variables.CanFly then
mounts = GoGo_GetBestWaterMounts(GoGo_Variables.FilteredMounts) or {}
elseif IsSubmerged() and GoGo_Variables.CanFly then
mounts = GoGo_GetBestAirMounts(GoGo_Variables.FilteredMounts) or {}
if #mounts == 0 then
mounts = GoGo_GetBestWaterMounts(GoGo_Variables.FilteredMounts) or {}
end
end

GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 53)

if (#mounts == 0) and GoGo_Variables.CanFly then
mounts = GoGo_GetBestAirMounts(GoGo_Variables.FilteredMounts)
elseif (#mounts == 0) and GoGo_FindAuraByName(GoGo_GetSpellInfo(168796), "player") then
mounts = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 501) or {}
end

if (#mounts == 0) and (#GoGo_Variables.FilteredMounts > 0) and not GoGo_Variables.ZoneExclude.TheOculus and not GoGo_Variables.SkipFlyingMount then
mounts = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 54) or {}
end

if (#GoGo_Variables.FilteredMounts >= 1) then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, "FlightOnly")
end

if (#mounts == 0) and GoGo_Variables.CanRide then
mounts = GoGo_GetBestGroundMounts(GoGo_Variables.FilteredMounts) or {}
end

if #GoGo_Variables.FilteredMounts >= 1 then
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 37)
GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 38)
end

if (#mounts >= 1) then
local selected = mounts[math.random(#mounts)]

if type(selected) == "string" then
return selected
else
local GoGo_SpellTemp = {selected}
GoGo_SpellTemp = GoGo_FilterMountsIn(GoGo_SpellTemp, 50000)
selected = GoGo_GetIDName(selected)
if selected and #GoGo_SpellTemp == 0 then
selected = selected .. "()"
end
return selected
end
end
end

---------
function GoGo_FilterMountsOut(PlayerMounts, FilterID)
---------
local GoGo_FilteringMounts = {}
if not PlayerMounts then PlayerMounts = {} end
if #PlayerMounts == 0 then
return GoGo_FilteringMounts
end
if not GoGo_Variables.MountDB then
GoGo_GetMountDB()
end
for a = 1, #PlayerMounts do
local MountID = PlayerMounts[a]
if GoGo_Variables.MountDB[MountID] and not GoGo_Variables.MountDB[MountID][FilterID] then
table.insert(GoGo_FilteringMounts, MountID)
end
end
return GoGo_FilteringMounts
end

---------
function GoGo_FilterMountsIn(PlayerMounts, FilterID, Value)
---------
local GoGo_FilteringMounts = {}
if not PlayerMounts then PlayerMounts = {} end
if #PlayerMounts == 0 then
return GoGo_FilteringMounts
end
if not GoGo_Variables.MountDB then
GoGo_GetMountDB()
end

for a = 1, #PlayerMounts do
local MountID = PlayerMounts[a]
if GoGo_Variables.MountDB[MountID] then
if GoGo_Variables.MountDB[MountID][FilterID] then
if Value ~= nil and GoGo_Variables.MountDB[MountID][FilterID] == Value then
table.insert(GoGo_FilteringMounts, MountID)
elseif Value == nil then
table.insert(GoGo_FilteringMounts, MountID)
end
end
end
end
return GoGo_FilteringMounts
end

---------
function GoGo_UpdateMountSpeedDB(PlayerMounts, FilterID, SpeedID, Value)
---------
local GoGo_TempMountDB = GoGo_FilterMountsIn(PlayerMounts, FilterID)
for i = 1, #GoGo_TempMountDB do
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][SpeedID] = Value
end
end

---------
function GoGo_Dismount(button)
---------
if IsMounted() then
Dismount()
elseif CanExitVehicle() then
VehicleExit()
elseif GoGo_Variables.Player.Class == "DRUID" then
if GoGo_IsShifted() and button then
if GoGo_Prefs.DruidClickForm and not IsFlying() then
GoGo_FillButton(button, GoGo_GetMount())
else
GoGo_FillButton(button, GoGo_IsShifted())
end
end
elseif GoGo_Variables.Player.Class == "SHAMAN" then
if GoGo_FindAuraByName(GoGo_GetSpellInfo(GoGo_Variables.Localize.GhostWolf), "player") and button then
if GoGo_Prefs.ShamanClickForm then
GoGo_FillButton(button, GoGo_GetMount())
else
GoGo_FillButton(button, GoGo_InBook(GoGo_Variables.Localize.GhostWolf))
end
end
else
return nil
end
return true
end

---------
function GoGo_RegisterDynamicMount(mountID, spellID)
---------
if not GoGo_Variables.MountDB then
GoGo_GetMountDB()
end
if GoGo_Variables.MountDB[spellID] then
return
end

local _, _, _, _, mountTypeID = C_MountJournal.GetMountInfoExtraByID(mountID)
-- Base template: standard ground/flying capable
local entry = {
[38] = true, [330] = true, [400] = true, [402] = true, [405] = true, [701] = true,
[10001] = 67, [10002] = 160, [10004] = 67
}

if mountTypeID == 231 or mountTypeID == 232 or mountTypeID == 254 or mountTypeID == 407 or mountTypeID == 412 then
-- Aquatic / Underwater / Dual aquatic-flying
entry[53] = true
entry[404] = true
entry[10001] = 108
entry[10004] = 108
if mountTypeID == 407 or mountTypeID == 412 then
entry[9] = true
entry[300] = true
entry[301] = true
entry[403] = true
entry[10003] = 250
end
elseif mountTypeID == 269 then
-- Water strider
entry[10004] = 200
elseif mountTypeID == 247 or mountTypeID == 248 or mountTypeID == 402 or mountTypeID == 424 or mountTypeID == 436 then
-- Flying & Dragonriding / Skyriding
entry[9] = true
entry[300] = true
entry[301] = true
entry[403] = true
entry[10003] = 250
end

GoGo_Variables.MountDB[spellID] = entry
end

---------
function GoGo_BuildMountList()
local GoGo_MountList = {}
if not GoGo_Variables.MountDB then
GoGo_GetMountDB()
end

-- Ветка 1: Для Retail (берем маунтов из журнала транспорта)
	local isRetail = ((select(4, GetBuildInfo()) or 0) >= 100000)
	if isRetail and C_MountJournal and C_MountJournal.GetMountIDs then
local mountIDs = C_MountJournal.GetMountIDs()
for _, id in pairs(mountIDs) do
local _, SpellID, _, _, isUsable, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(id)
if isCollected and isUsable and SpellID then
GoGo_RegisterDynamicMount(id, SpellID)
table.insert(GoGo_MountList, SpellID)
end
end
else
-- Ветка 2: Для WoW: Forever (сканируем сумки и книгу заклинаний)
local maxBags = NUM_BAG_FRAMES or 4
for bag = 0, maxBags do
local numSlots = C_Container and C_Container.GetContainerNumSlots(bag) or (GetContainerNumSlots and GetContainerNumSlots(bag) or 0)
for slot = 1, numSlots do
local itemID = C_Container and C_Container.GetContainerItemID(bag, slot) or (GetContainerItemID and GetContainerItemID(bag, slot))
if itemID then
local _, _, _, _, _, _, itemSubType = GetItemInfo(itemID)
local isKnownMountItem = GoGo_Variables.MountItemIDs and GoGo_Variables.MountItemIDs[itemID]
if isKnownMountItem or itemSubType == "Верховое животное" or itemSubType == "Mount" then
local _, spellID = GetItemSpell(itemID)
if spellID then
if not GoGo_Variables.MountDB[spellID] then
local entry = {}
rawset(entry, 38, true)
rawset(entry, 330, true)
rawset(entry, 10002, 160)
rawset(entry, 50000, itemID)
GoGo_Variables.MountDB[spellID] = entry
end
table.insert(GoGo_MountList, spellID)
end
end
end
end
end

-- Классовые маунты Паладина и Чернокнижника в книге заклинаний
local classicMounts = { 13819, 23214, 34769, 34767, 5784, 23161 }
for _, spellID in ipairs(classicMounts) do
if IsSpellKnown(spellID) then
if not GoGo_Variables.MountDB[spellID] then
local entry = {}
rawset(entry, 38, true)
rawset(entry, 330, true)
rawset(entry, 10002, 160)
GoGo_Variables.MountDB[spellID] = entry
end
table.insert(GoGo_MountList, spellID)
end
end
end

-- Общая часть: классовые облики и способности (работает в обеих версиях)
if GoGo_Variables.Player.Class == "DRUID" then
if GoGo_InBook(GoGo_Variables.Localize.AquaForm) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.AquaForm)
end
if GoGo_InBook(GoGo_Variables.Localize.CatForm) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.CatForm)
end
if GoGo_InBook(165962) then
table.insert(GoGo_MountList, 165962)
end
if GoGo_InBook(GoGo_Variables.Localize.TravelForm) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.TravelForm)
end
elseif GoGo_Variables.Player.Class == "SHAMAN" then
if GoGo_InBook(GoGo_Variables.Localize.GhostWolf) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.GhostWolf)
end
elseif GoGo_Variables.Player.Class == "HUNTER" then
if GoGo_InBook(GoGo_Variables.Localize.AspectPack) and GoGo_Prefs.AspectPack then
table.insert(GoGo_MountList, GoGo_Variables.Localize.AspectPack)
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 138)
elseif GoGo_InBook(GoGo_Variables.Localize.AspectCheetah) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.AspectCheetah)
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 138)
end
elseif GoGo_Variables.Player.Class == "MONK" then
if GoGo_InBook(GoGo_Variables.Localize.ZenFlight) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.ZenFlight)
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 160)
end
end

if GoGo_Variables.Player.Race == "Worgen" then
if GoGo_InBook(GoGo_Variables.Localize.RunningWild) then
table.insert(GoGo_MountList, GoGo_Variables.Localize.RunningWild)
end
end

if GoGo_Variables.MountItemIDs then
for MountItemID, MountItemData in pairs(GoGo_Variables.MountItemIDs) do
local GoGo_SpellId = rawget(MountItemData, 50000)
if GoGo_SpellId then
if rawget(MountItemData, 51000) then
if GoGo_InBags(MountItemID) then
table.insert(GoGo_MountList, GoGo_SpellId)
end
elseif rawget(MountItemData, 51001) then
if GoGo_IsEquippedItem(MountItemID) or GoGo_InBags(MountItemID) then
table.insert(GoGo_MountList, GoGo_SpellId)
end
end
end
end
end

GoGo_Variables.Player.MapID = C_Map and C_Map.GetBestMapForUnit("player")
if GoGo_Variables.Player.MapID == 550 then
local name = GoGo_GetSpellInfo(161691)
local _, _, _, _, _, _, spellID = GoGo_GetSpellInfo(name)
if spellID == 165803 or spellID == 164222 then
table.insert(GoGo_MountList, spellID)
end
end

return GoGo_MountList
end

---------
function GoGo_GetMountID(mountid)
---------
return mountid
end --function

---------
function GoGo_GetIDName(itemid)
---------
local function ResolveName(id)
if type(id) == "string" then return id end
if type(id) ~= "number" then return "Unknown Mount" end
if GoGo_Variables.MountDB and GoGo_Variables.MountDB[id] and GoGo_Variables.MountDB[id][50000] then
local itemID = GoGo_Variables.MountDB[id][50000]
local name = C_Item and C_Item.GetItemInfo(itemID) or (GetItemInfo and GetItemInfo(itemID))
return name or "Unknown Mount"
else
if C_Spell and C_Spell.GetSpellName then
return C_Spell.GetSpellName(id) or "Unknown Mount"
elseif C_Spell and C_Spell.GetSpellInfo then
local info = C_Spell.GetSpellInfo(id)
return (info and info.name) or "Unknown Mount"
elseif GetSpellInfo then
return GetSpellInfo(id) or "Unknown Mount"
end
end
return "Unknown Mount"
end

if type(itemid) == "number" or type(itemid) == "string" then
return ResolveName(itemid)
elseif type(itemid) == "table" then
local ItemName = ""
for i = 1, #itemid do
ItemName = ItemName .. ResolveName(itemid[i]) .. ", "
end
return ItemName
end
return "Unknown Mount"
end


---------
function GoGo_FillButton(button, mount)
---------
if InCombatLockdown() then
if GoGo_Variables.Debug >= 10 then
GoGo_DebugAddLine("GoGo_FillButton: In combat. Casting pre-assigned mount")
end --if
elseif mount then
if GoGo_Variables.Debug >= 10 then
GoGo_DebugAddLine("GoGo_FillButton: Casting " .. mount)
end --if
if string.find(mount, "/use ", 1, true) then
button:SetAttribute("macrotext", mount)
else
button:SetAttribute("macrotext", "/use "..mount)
end --if
else
button:SetAttribute("macrotext", nil)
end --if
end --function

---------
function GoGo_CheckBindings()
    for binding, button in pairs({
        GOGOBINDING = GoGoButton,
        GOGOBINDING2 = GoGoButton2,
        GOGOBINDING3 = GoGoButton3,
        GOGOBINDING4 = GoGoButton4,
        GOGOBINDING5 = GoGoButton5,
    }) do
        if button then
            ClearOverrideBindings(button)
            local key1, key2 = GetBindingKey(binding)
            if key1 then
                SetOverrideBindingClick(button, true, key1, button:GetName())
            end
            if key2 then
                SetOverrideBindingClick(button, true, key2, button:GetName())
            end
        end
    end
end


---------
function GoGo_IsInBattleGround()
---------
for GoGo_TempCount = 1, MAX_BATTLEFIELD_QUEUES do
local Status, MapName = GetBattlefieldStatus(GoGo_TempCount)
if (Status == "active") then
return MapName
end --if
end --for
end --function

---------
function GoGo_CanRide()
---------
if GoGo_Variables.Player.Level >= 10 then
return true
end --if
end --function

---------
function GoGo_IsMoving()
---------
return GetUnitSpeed("player") ~= 0
end --function

---------
function GoGo_GetProfSkillLevel(searchname)
	if not GetProfessions then return 0 end
---------
local prof1, prof2 = GetProfessions()
if prof1 then
local name, _, rank = GetProfessionInfo(prof1)
if (name == searchname) then
return rank
end --if
end --if

if prof2 then
local name, _, rank = GetProfessionInfo(prof2)
if (name == searchname) then
return rank
end --if
end --if

return 0
end --function

---------
function GoGo_CheckSwimSurface()
---------
GoGo_Variables.SwimSurface = true

if GoGo_Prefs.DisableWaterFlight then
GoGo_Variables.NoFlying = true
GoGo_Variables.SwimSurface = false
return
end --if

for GoGo_TempCount = 1, (MIRRORTIMER_NUMTIMERS or 3) do
local timer, value, maxvalue, scale = GetMirrorTimerInfo(GoGo_TempCount)
if timer == "BREATH" then
if (scale == -1) then
GoGo_Variables.NoFlying = true
GoGo_Variables.SwimSurface = false
end --if
end --if
end --for
end --function

---------
function GoGo_GetRidingSkillLevel()
---------
if IsPlayerSpell(90265) or IsSpellKnown(90265) then
return 325
elseif IsPlayerSpell(34091) or IsSpellKnown(34091) then
return 300
elseif IsPlayerSpell(34090) or IsSpellKnown(34090) then
return 225
elseif IsPlayerSpell(33391) or IsSpellKnown(33391) then
return 150
elseif IsPlayerSpell(33388) or IsSpellKnown(33388) then
return 75
else
return 325
end
end

---------
function GoGo_Msg(msg)
---------
if msg then
if GOGO_MESSAGES[msg] then
GoGo_Msg(GOGO_MESSAGES[msg]())
else
msg = string.gsub(msg, "<", LIGHTYELLOW_FONT_COLOR_CODE)
msg = string.gsub(msg, ">", "|r")
GoGoMount_ThugPrint(msg)
end --if
end --if
end --function

---------
function GoGo_Id(link)
---------
local s, e = string.find(link, "|H(.-):([-0-9]+)")
if s and e then
link = string.sub(link, s+2, e)
end
return link
end --function

---------
---------
function GoGo_GetInstantMounts(GoGo_FilteredMounts)
---------
GoGo_FilteredMounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 7) or {}
return GoGo_FilteredMounts
end

---------
function GoGo_GetMountsWhileMoving(GoGo_FilteredMounts)
---------
GoGo_FilteredMounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 5) or {}
return GoGo_FilteredMounts
end

---------
function GoGo_GetIndoorMounts(GoGo_FilteredMounts)
---------
GoGo_FilteredMounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 8) or {}
return GoGo_FilteredMounts
end

---------
function GoGo_GetOculusMounts280(GoGo_FilteredMounts)
---------
GoGo_FilteredMounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 54) or {}
return GoGo_FilteredMounts
end

---------
function GoGo_GetBestAirMounts(GoGo_FilteredMounts)
---------
local mounts = {}
local GoGo_TempLoopCount = 1
local GoGo_SearchString = table.concat(GoGo_FilteredMounts, ":")
if GoGo_Variables.Player.Class == "DRUID" and GoGo_Prefs.DruidFlightForm then
if string.find(GoGo_SearchString, "165962", 1, true) then
table.insert(mounts, 165962)
elseif string.find(GoGo_SearchString, tostring(GoGo_Variables.Localize.TravelForm), 1, true) then
table.insert(mounts, GoGo_Variables.Localize.TravelForm)
end
end

while (#mounts == 0) and (GoGo_TempLoopCount <= #GoGo_Variables.AirSpeed) do
mounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 10003, GoGo_Variables.AirSpeed[GoGo_TempLoopCount])
GoGo_TempLoopCount = GoGo_TempLoopCount + 1
end

return mounts
end

---------
function GoGo_GetBestGroundMounts(GoGo_FilteredMounts)
---------
local mounts = {}
local GoGo_TempLoopCount = 1
while (#mounts == 0) and (GoGo_TempLoopCount <= #GoGo_Variables.GroundSpeed) do
mounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 10002, GoGo_Variables.GroundSpeed[GoGo_TempLoopCount])
GoGo_TempLoopCount = GoGo_TempLoopCount + 1
end
return mounts
end

---------
function GoGo_GetBestWaterMounts(GoGo_FilteredMounts)
---------
local mounts = {}
local GoGo_TempLoopCount = 1
if not GoGo_Variables.SwimSurface then
while (#mounts == 0) and (GoGo_TempLoopCount <= #GoGo_Variables.WaterSpeed) do
mounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 10001, GoGo_Variables.WaterSpeed[GoGo_TempLoopCount])
GoGo_TempLoopCount = GoGo_TempLoopCount + 1
end
else
while (#mounts == 0) and (GoGo_TempLoopCount <= #GoGo_Variables.WaterSurfaceSpeed) do
mounts = GoGo_FilterMountsIn(GoGo_FilteredMounts, 10004, GoGo_Variables.WaterSurfaceSpeed[GoGo_TempLoopCount])
GoGo_TempLoopCount = GoGo_TempLoopCount + 1
end
end
return mounts
end

---------
function GoGo_UpdateMountData()
---------
if (GoGo_Variables.Player.Class == "DRUID") and GoGo_InBook(GoGo_Variables.Localize.FelineSwiftness) then
if GoGo_Variables.MountDB[GoGo_Variables.Localize.CatForm] then
GoGo_Variables.MountDB[GoGo_Variables.Localize.CatForm][10002] = 144
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 144)
end
if GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm] then
GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm][10002] = 161
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 161)
end
end

if (GoGo_Variables.Player.Class == "DRUID" and (IsSwimming() or IsSubmerged())) then
if GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm] and GoGo_Variables.MountDB[GoGo_Variables.Localize.AquaForm] then
GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm][10001] = GoGo_Variables.MountDB[GoGo_Variables.Localize.AquaForm][10001]
GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm][10004] = GoGo_Variables.MountDB[GoGo_Variables.Localize.AquaForm][10004]
if IsIndoors() then
GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm][8] = true
GoGo_Variables.MountDB[GoGo_Variables.Localize.TravelForm][53] = true
end
end
end

if not GoGo_Variables.ZoneExclude.ThousandNeedles then
local buffName = GoGo_GetSpellName(75627)
if buffName and GoGo_FindAuraByName(buffName, "player") and IsSwimming() then
local GoGo_TempMountDB = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 400)
for i = 1, #GoGo_TempMountDB do
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][10001] = 108
GoGo_TableAddUnique(GoGo_Variables.WaterSpeed, 108)
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][10004] = 108
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 108)
end
end
end

local glideBuff = GoGo_GetSpellName(80610)
if glideBuff and GoGo_FindAuraByName(glideBuff, "player") and IsSwimming() then
local GoGo_TempMountDB = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 405)
for i = 1, #GoGo_TempMountDB do
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][10001] = 101
GoGo_TableAddUnique(GoGo_Variables.WaterSpeed, 101)
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][10004] = 101
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 101)
end
end

if (GoGo_Variables.Player.ZoneID == 610) or (GoGo_Variables.Player.ZoneID == 614) or (GoGo_Variables.Player.ZoneID == 615) then
local seaLegsName = GoGo_GetSpellName(GoGo_Variables.Localize.SeaLegs)
if seaLegsName and GoGo_FindAuraByName(seaLegsName, "player") then
GoGo_UpdateMountSpeedDB(GoGo_Variables.FilteredMounts, 404, 10001, 270)
GoGo_TableAddUnique(GoGo_Variables.WaterSpeed, 270)
GoGo_UpdateMountSpeedDB(GoGo_Variables.FilteredMounts, 404, 10004, 270)
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 270)
end
end

local cropBuff = GoGo_GetSpellName(170495)
if (GoGo_Variables.Player.ZoneID == 978) and cropBuff and (GoGo_FindAuraByName(cropBuff, "player")) then
local GoGo_TempMountDB = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 701) or {}
for i = 1, #GoGo_TempMountDB do
GoGo_Variables.MountDB[GoGo_TempMountDB[i]][6] = true
end
end

if GoGo_GetRidingSkillLevel() == 325 then
GoGo_UpdateMountSpeedDB(GoGo_Variables.FilteredMounts, 300, 10003, 410)
elseif GoGo_GetRidingSkillLevel() == 300 then
GoGo_UpdateMountSpeedDB(GoGo_Variables.FilteredMounts, 301, 10003, 380)
end

if GoGo_GetRidingSkillLevel() >= 150 then
GoGo_UpdateMountSpeedDB(GoGo_Variables.FilteredMounts, 330, 10002, 200)
end

if IsInGuild() and IsSpellKnown(78633) then
if not UnitInBattleground("player") then
local GoGo_TempMountDB = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 402) or {}
for i = 1, #GoGo_TempMountDB do
local m = GoGo_Variables.MountDB[GoGo_TempMountDB[i]]
if m[10002] == 200 then
m[10002] = 220
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 220)
elseif m[10002] == 160 then
m[10002] = 170
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 170)
elseif m[10002] == 100 then
m[10002] = 110
GoGo_TableAddUnique(GoGo_Variables.GroundSpeed, 110)
end
if m[10004] == 200 then
m[10004] = 220
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 220)
elseif m[10004] == 160 then
m[10004] = 176
GoGo_TableAddUnique(GoGo_Variables.WaterSurfaceSpeed, 176)
end
end
GoGo_TempMountDB = GoGo_FilterMountsIn(GoGo_Variables.FilteredMounts, 403) or {}
for i = 1, #GoGo_TempMountDB do
local m = GoGo_Variables.MountDB[GoGo_TempMountDB[i]]
if m[10003] == 250 then
m[10003] = 275
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 275)
elseif m[10003] == 380 then
m[10003] = 418
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 418)
elseif m[10003] == 410 then
m[10003] = 451
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 451)
elseif m[10003] == 160 then
m[10003] = 176
GoGo_TableAddUnique(GoGo_Variables.AirSpeed, 176)
end
end
end
end
end

GOGO_ERRORS = {
[SPELL_FAILED_NOT_MOUNTED] = true,
[SPELL_FAILED_NOT_SHAPESHIFT] = true,
[ERR_ATTACK_MOUNTED] = true,
[SPELL_FAILED_NO_ACTIONS] = true,
}

GOGO_SPELLS = {
["DRUID"] = function()
local GoGo_CastString = ""
local UseSeperator = false
if GoGo_Prefs.DruidClickForm then
GoGo_CastString = "/cancelform [flying]\n"
end
local travelForm = GoGo_InBook(GoGo_Variables.Localize.TravelForm)
local catForm = GoGo_InBook(GoGo_Variables.Localize.CatForm)
local flightFormStag = GoGo_InBook(165962)

if travelForm or catForm then
GoGo_CastString = GoGo_CastString .. "/use "
end
if travelForm then
GoGo_CastString = GoGo_CastString .. "[swimming] " .. travelForm
UseSeperator = true
end
if catForm then
if UseSeperator then
GoGo_CastString = GoGo_CastString .. ";"
end
GoGo_CastString = GoGo_CastString .. "[indoors] " .. catForm
UseSeperator = true
end
if not GoGo_Variables.SkipFlyingMount and flightFormStag and GoGo_Variables.CanFly then
if UseSeperator then
GoGo_CastString = GoGo_CastString .. ";"
end
if travelForm then
GoGo_CastString = GoGo_CastString .. "[combat] " .. travelForm
UseSeperator = true
end
if UseSeperator then
GoGo_CastString = GoGo_CastString .. ";"
end
GoGo_CastString = GoGo_CastString .. flightFormStag
else
if UseSeperator then
GoGo_CastString = GoGo_CastString .. ";"
end
if travelForm then
GoGo_CastString = GoGo_CastString .. travelForm
end
end
return GoGo_CastString
end,

["SHAMAN"] = function()
return GoGo_InBook(GoGo_Variables.Localize.GhostWolf)
end,
}

---------
function GoGo_SetOptionAutoDismount(GoGo_Value)
---------
if GoGo_Value == 1 then
GoGoFrame:RegisterEvent("UI_ERROR_MESSAGE")
if _G["GoGo_Panel_AutoDismount"] then
GoGo_Panel_AutoDismount:SetChecked(true)
end
GoGo_Prefs.autodismount = true
elseif GoGo_Value == 0 then
GoGoFrame:UnregisterEvent("UI_ERROR_MESSAGE")
if _G["GoGo_Panel_AutoDismount"] then
GoGo_Panel_AutoDismount:SetChecked(false)
end
GoGo_Prefs.autodismount = false
end
end

GOGO_COMMANDS = {
["auto"] = function()
GoGo_Prefs.autodismount = not GoGo_Prefs.autodismount
GoGo_Msg("auto")
if GoGo_Prefs.autodismount then
GoGo_SetOptionAutoDismount(1)
else
GoGo_SetOptionAutoDismount(0)
end
end,
["clear"] = function()
if GoGo_Prefs.GlobalPrefMount then
GoGo_Prefs.GlobalPrefMounts = nil
if not InCombatLockdown() then
for i, button in ipairs({GoGoButton, GoGoButton2}) do
GoGo_FillButton(button)
end
end
else
if GoGo_Variables.Player.MapID then
GoGo_Prefs.MapIDs[GoGo_Variables.Player.MapID] = nil
end
if not InCombatLockdown() then
for i, button in ipairs({GoGoButton, GoGoButton2}) do
GoGo_FillButton(button)
end
end
end
GoGo_Msg("pref")
end,
["debug"] = function()
GoGo_StartStopDebug(10)
GoGo_Msg("debug")
end,
["debug 6"] = function()
GoGo_StartStopDebug(6)
GoGo_Msg("debug")
end,
["debug 5"] = function()
GoGo_StartStopDebug(5)
GoGo_Msg("debug")
end,
["updatenotice"] = function()
GoGo_Prefs.DisableUpdateNotice = not GoGo_Prefs.DisableUpdateNotice
GoGo_Msg("updatenotice")
if _G["GoGo_Panel_DisableUpdateNotice"] then
GoGo_Panel_DisableUpdateNotice:SetChecked(GoGo_Prefs.DisableUpdateNotice)
end
end,
["mountnotice"] = function()
GoGo_Prefs.DisableMountNotice = not GoGo_Prefs.DisableMountNotice
GoGo_Msg("mountnotice")
if _G["GoGo_Panel_DisableMountNotice"] then
GoGo_Panel_DisableMountNotice:SetChecked(GoGo_Prefs.DisableMountNotice)
end
end,
["druidclickform"] = function()
GoGo_SetPref("DruidClickForm", not GoGo_Prefs.DruidClickForm)
GoGo_Msg("druidclickform")
end,
["druidflightform"] = function()
GoGo_SetPref("DruidFlightForm", not GoGo_Prefs.DruidFlightForm)
GoGo_Msg("druidflightform")
end,
["options"] = function()
if Settings and Settings.OpenToCategory and GoGo_Variables.SettingsCategoryID then
Settings.OpenToCategory(GoGo_Variables.SettingsCategoryID)
elseif InterfaceOptionsFrame_OpenToCategory then
InterfaceOptionsFrame_OpenToCategory(GoGo_Panel)
end
end,
}
GOGO_MESSAGES = {
    ["auto"] = function()
        if GoGo_Prefs.autodismount then
            return "Autodismount active - </ggm auto> to toggle"
        else
            return "Autodismount inactive - </ggm auto> to toggle"
        end
    end,
    ["pref"] = function()
        local msg = ""
        local mapID = GoGo_Variables.Player.MapID
        if not GoGo_Prefs.GlobalPrefMount then
            local list = ""
            if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Preferred"] then
                list = list .. GoGo_GetIDName(GoGo_Prefs.MapIDs[mapID]["Preferred"])
                msg = (GoGo_Variables.Player.Zone or "Zone")..": "..list.." - </ggm clear> to clear"
            else
                msg = (GoGo_Variables.Player.Zone or "Zone")..": ?".." - </ggm ItemLink> or </ggm SpellName> to add"
            end
            if GoGo_Prefs.GlobalPrefMounts then
                local listb = GoGo_GetIDName(GoGo_Prefs.GlobalPrefMounts)
                msg = msg .. "\nGlobal Preferred Mounts: "..listb.." - Enable global mount preferences to change."
            end
            return msg
        else
            local list = ""
            if GoGo_Prefs.GlobalPrefMounts then
                list = list .. GoGo_GetIDName(GoGo_Prefs.GlobalPrefMounts)
                msg = "Global Preferred Mounts: "..list.." - </ggm clear> to clear"
            else
                msg = "Global Preferred Mounts: ?".." - </ggm ItemLink> or </ggm SpellName> to add"
            end
            if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Preferred"] then
                local listb = GoGo_GetIDName(GoGo_Prefs.MapIDs[mapID]["Preferred"])
                msg = msg .. "\n" .. (GoGo_Variables.Player.Zone or "Zone") ..": "..listb.." - Disable global mount preferences to change."
            end
            return msg
        end
    end,
    ["debug"] = function()
        if GoGo_Variables.Debug >= 10 then
            return "GoGoMount debugging enabled for 1 GoGoButton click."
        elseif GoGo_Variables.Debug == 6 then
            return "GoGoMount debugging level 6 set"
        elseif GoGo_Variables.Debug == 5 then
            return "GoGoMount debugging level 5 set"
        end
    end,
    ["globalexclude"] = function()
        local msg = ""
        if not GoGo_Prefs.GlobalExclude or #GoGo_Prefs.GlobalExclude == 0 then
            msg = "Excluded Mounts: ?".." - </ggm exclude [ItemLink]> or </ggm exclude [SpellName]> to add / remove"
            return msg
        else
            local list = GoGo_GetIDName(GoGo_Prefs.GlobalExclude)
            msg = "Excluded Mounts: "..list.." - </ggm exclude [ItemLink]> or </ggm exclude [SpellName]> to add / remove"
            return msg
        end
    end,
    ["updatenotice"] = function()
        if GoGo_Prefs.DisableUpdateNotice then
            return "Update notices from other players disabled - </ggm updatenotice> to toggle"
        else
            return "Update notices from other players enabled - </ggm updatenotice> to toggle"
        end
    end,
    ["mountnotice"] = function()
        if GoGo_Prefs.DisableMountNotice then
            return "Update notices about unknown mounts are disabled - </ggm mountnotice> to toggle"
        else
            return "Update notices about unknown mounts are enabled - </ggm mountnotice> to toggle"
        end
    end,
    ["druidclickform"] = function()
        if GoGo_Prefs.DruidClickForm then
            return "Single click form changes enabled - </ggm druidclickform> to toggle"
        else
            return "Single click form changes disabled - </ggm druidclickform> to toggle"
        end
    end,
    ["druidflightform"] = function()
        if GoGo_Prefs.DruidFlightForm then
            return "Flight Forms always used over flying mounts - </ggm druidflightform> to toggle"
        else
            return "Flighing mounts selected, flight forms if moving - </ggm druidflightform> to toggle"
        end
    end,
    ["UnknownMount"] = function() return GoGo_Variables.Localize.String.UnknownMountFound end,
    ["optiongui"] = function() return "To open the GUI options window - </ggm options>" end,
    ["repair"] = function()
        if GetLocale() == "ruRU" then
            return "Призвать ремонтного / торгового маунта - </ggm repair> или </ggm vendor>"
        else
            return "Summon repair / vendor mount - </ggm repair> or </ggm vendor>"
        end
    end,
}


function GoGo_DebugAddLine(LogLine)

if not GoGo_Variables.DebugLine then GoGo_Variables.DebugLine = 1 end
GoGo_DebugLog[GoGo_Variables.DebugLine] = (debugprofilestop()-GoGo_Variables.DebugTimer) .. " " .. tostring(LogLine)
GoGo_Msg(LogLine)
GoGo_Variables.DebugLine = GoGo_Variables.DebugLine + 1
end
local function GoGo_RegisterCategory(panel, name, parentCategory)
if Settings and Settings.RegisterCanvasLayoutCategory then
if parentCategory then
local sub = Settings.RegisterCanvasLayoutSubcategory(parentCategory, panel, name)
return sub
else
local cat = Settings.RegisterCanvasLayoutCategory(panel, name)
Settings.RegisterAddOnCategory(cat)
GoGo_Variables.SettingsCategory = cat
GoGo_Variables.SettingsCategoryID = cat:GetID()
return cat
end
elseif InterfaceOptions_AddCategory then
InterfaceOptions_AddCategory(panel)
end
end

function GoGo_Panel_OnLoad(GoGo_Panel)

GoGo_Panel.name = "GoGoMount"
GoGo_Panel.default = function (self) GoGo_Settings_Default("MAIN"); end
GoGo_Panel.OnDefault = GoGo_Panel.default
GoGo_RegisterCategory(GoGo_Panel, "GoGoMount")
end

local function GoGo_AttachTooltip(checkButton, title, text)
checkButton:SetScript("OnEnter", function(self)
GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
GameTooltip:SetText(title or "", 1, 1, 1, 1, true)
if text then
GameTooltip:AddLine(text, nil, nil, nil, true)
end
GameTooltip:Show()
end)
checkButton:SetScript("OnLeave", function()
GameTooltip:Hide()
end)
end

function GoGo_Panel_Options()

GoGo_Panel_AutoDismount = CreateFrame("CheckButton", "GoGo_Panel_AutoDismount", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_AutoDismount:SetPoint("TOPLEFT", 16, -16)
_G["GoGo_Panel_AutoDismountText"]:SetText(GoGo_Variables.Localize.String.EnableAutoDismount)
GoGo_Panel_AutoDismount:SetScript("OnClick", function(self)
GoGo_SetOptionAutoDismount(self:GetChecked() and 1 or 0)
end)
GoGo_Panel_AutoDismount:SetScript("OnShow", function(self)
self:SetChecked(GoGo_Prefs.autodismount and true or false)
end)
GoGo_Panel_GlobalPrefMount = CreateFrame("CheckButton", "GoGo_Panel_GlobalPrefMount", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_GlobalPrefMount:SetPoint("TOPLEFT", "GoGo_Panel_AutoDismount", "BOTTOMLEFT", 0, -4)
_G["GoGo_Panel_GlobalPrefMountText"]:SetText("Preferred mount changes apply to global setting")
GoGo_Panel_GlobalPrefMount:SetScript("OnClick", function(self)
GoGo_Prefs.GlobalPrefMount = self:GetChecked() and true or false
end)
GoGo_Panel_GlobalPrefMount:SetScript("OnShow", function(self)
self:SetChecked(GoGo_Prefs.GlobalPrefMount and true or false)
end)
GoGo_Panel_DisableWaterFlight = CreateFrame("CheckButton", "GoGo_Panel_DisableWaterFlight", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_DisableWaterFlight:SetPoint("TOPLEFT", "GoGo_Panel_GlobalPrefMount", "BOTTOMLEFT", 0, -4)
_G["GoGo_Panel_DisableWaterFlightText"]:SetText(GoGo_Variables.Localize.String.DisableFlyingFromWater)
GoGo_Panel_DisableWaterFlight:SetScript("OnClick", function(self)
GoGo_Prefs.DisableWaterFlight = self:GetChecked() and true or false
end)
GoGo_Panel_DisableWaterFlight:SetScript("OnShow", function(self)
self:SetChecked(GoGo_Prefs.DisableWaterFlight and true or false)
end)
GoGo_Panel_RemoveBuffs = CreateFrame("CheckButton", "GoGo_Panel_RemoveBuffs", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_RemoveBuffs:SetPoint("TOPLEFT", "GoGo_Panel_DisableWaterFlight", "BOTTOMLEFT", 0, -4)
_G["GoGo_Panel_RemoveBuffsText"]:SetText(GoGo_Variables.Localize.String.RemoveBuffs)
GoGo_Panel_RemoveBuffs.tooltipText = GoGo_Variables.Localize.String.RemoveBuffs_Long
GoGo_AttachTooltip(GoGo_Panel_RemoveBuffs, GoGo_Variables.Localize.String.RemoveBuffs, GoGo_Variables.Localize.String.RemoveBuffs_Long)
if GoGo_Prefs.RemoveBuffs then
GoGo_Panel_RemoveBuffs:SetChecked(true)
end
GoGo_Panel_RemoveBuffs:SetScript("OnClick", function(self)
GoGo_SetPref("RemoveBuffs", self:GetChecked())
end)
GoGo_Panel_AutoExcludeFlyingMounts = CreateFrame("CheckButton", "GoGo_Panel_AutoExcludeFlyingMounts", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_AutoExcludeFlyingMounts:SetPoint("TOPLEFT", "GoGo_Panel_RemoveBuffs", "BOTTOMLEFT", 0, -4)
_G["GoGo_Panel_AutoExcludeFlyingMountsText"]:SetText(GoGo_Variables.Localize.String.AutoExcludeFlyingMountsInNoFlyAreas)
GoGo_Panel_AutoExcludeFlyingMounts.tooltipText = GoGo_Variables.Localize.String.AutoExcludeFlyingMountsInNoFlyAreas_Long
GoGo_AttachTooltip(GoGo_Panel_AutoExcludeFlyingMounts, GoGo_Variables.Localize.String.AutoExcludeFlyingMountsInNoFlyAreas, GoGo_Variables.Localize.String.AutoExcludeFlyingMountsInNoFlyAreas_Long)
if GoGo_Prefs.AutoExcludeFlyingMounts then
GoGo_Panel_AutoExcludeFlyingMounts:SetChecked(true)
end
GoGo_Panel_AutoExcludeFlyingMounts:SetScript("OnClick", function(self)
GoGo_SetPref("AutoExcludeFlyingMounts", self:GetChecked())
end)
GoGo_Panel_PreferFlying = CreateFrame("CheckButton", "GoGo_Panel_PreferFlying", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Panel_PreferFlying:SetPoint("TOPLEFT", "GoGo_Panel_AutoExcludeFlyingMounts", "BOTTOMLEFT", 0, -4)
_G["GoGo_Panel_PreferFlyingText"]:SetText(GoGo_Variables.Localize.String.PrioritizeFlyingMountsInFlyableZones)
GoGo_Panel_PreferFlying.tooltipText = GoGo_Variables.Localize.String.PrioritizeFlyingMountsInFlyableZones_Long
GoGo_AttachTooltip(GoGo_Panel_PreferFlying, GoGo_Variables.Localize.String.PrioritizeFlyingMountsInFlyableZones, GoGo_Variables.Localize.String.PrioritizeFlyingMountsInFlyableZones_Long)
GoGo_Panel_PreferFlying:SetScript("OnClick", function(self)
GoGo_Prefs.PreferFlyingInFlyZones = self:GetChecked() and true or false
end)
GoGo_Panel_PreferFlying:SetScript("OnShow", function(self)
self:SetChecked(GoGo_Prefs.PreferFlyingInFlyZones and true or false)
end)
end


function GoGo_Druid_Panel()

GoGo_Druid_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_Druid_Panel.name = GoGo_Variables.Localize.String.DruidOptions
GoGo_Druid_Panel.parent = "GoGoMount"
GoGo_Druid_Panel.default = function (self) GoGo_Settings_Default("DRUID"); end
GoGo_Druid_Panel.OnDefault = GoGo_Druid_Panel.default
GoGo_RegisterCategory(GoGo_Druid_Panel, GoGo_Druid_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_Druid_Panel_ClickForm = CreateFrame("CheckButton", "GoGo_Druid_Panel_ClickForm", GoGo_Druid_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Druid_Panel_ClickForm:SetPoint("TOPLEFT", 16, -16)
_G["GoGo_Druid_Panel_ClickFormText"]:SetText(GoGo_Variables.Localize.String.DruidSingleClick)
if GoGo_Prefs.DruidClickForm then
GoGo_Druid_Panel_ClickForm:SetChecked(true)
end
GoGo_Druid_Panel_ClickForm:SetScript("OnClick", function(self)
GoGo_SetPref("DruidClickForm", self:GetChecked())
end)
GoGo_Druid_Panel_FlightForm = CreateFrame("CheckButton", "GoGo_Druid_Panel_FlightForm", GoGo_Druid_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Druid_Panel_FlightForm:SetPoint("TOPLEFT", "GoGo_Druid_Panel_ClickForm", "BOTTOMLEFT", 0, -4)
_G["GoGo_Druid_Panel_FlightFormText"]:SetText(GoGo_Variables.Localize.String.DruidFlightPreference)
if GoGo_Prefs.DruidFlightForm then
GoGo_Druid_Panel_FlightForm:SetChecked(true)
end
GoGo_Druid_Panel_FlightForm:SetScript("OnClick", function(self)
GoGo_SetPref("DruidFlightForm", self:GetChecked())
end)
GoGo_Druid_Panel_NoShapeInRandom = CreateFrame("CheckButton", "GoGo_Druid_Panel_NoShapeInRandom", GoGo_Druid_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Druid_Panel_NoShapeInRandom:SetPoint("TOPLEFT", "GoGo_Druid_Panel_FlightForm", "BOTTOMLEFT", 0, -4)
_G["GoGo_Druid_Panel_NoShapeInRandomText"]:SetText(GoGo_Variables.Localize.String.NoShapeInRandom)
if GoGo_Prefs.DruidFormNotRandomize then
GoGo_Druid_Panel_NoShapeInRandom:SetChecked(true)
end
GoGo_Druid_Panel_NoShapeInRandom:SetScript("OnClick", function(self)
GoGo_SetPref("DruidFormNotRandomize", self:GetChecked())
end)
GoGo_Druid_Panel_DisableInCombat = CreateFrame("CheckButton", "GoGo_Druid_Panel_DisableInCombat", GoGo_Druid_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Druid_Panel_DisableInCombat:SetPoint("TOPLEFT", "GoGo_Druid_Panel_NoShapeInRandom", "BOTTOMLEFT", 0, -4)
_G["GoGo_Druid_Panel_DisableInCombatText"]:SetText(GoGo_Variables.Localize.String.DisableInCombat)
GoGo_Druid_Panel_DisableInCombat.tooltipText = GoGo_Variables.Localize.String.DisableInCombat_Long
GoGo_AttachTooltip(GoGo_Druid_Panel_DisableInCombat, GoGo_Variables.Localize.String.DisableInCombat, GoGo_Variables.Localize.String.DisableInCombat_Long)
GoGo_Druid_Panel_DisableInCombat:SetScript("OnClick", function(self)
GoGo_SetPref("DruidDisableInCombat", self:GetChecked())
end)
GoGo_Druid_Panel_DisableInCombat:SetScript("OnShow", function(self)
self:SetChecked(GoGo_Prefs.DruidDisableInCombat and true or false)
end)
end

function GoGo_Hunter_Panel()

GoGo_Hunter_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_Hunter_Panel.name = GoGo_Variables.Localize.String.HunterOptions
GoGo_Hunter_Panel.parent = "GoGoMount"
GoGo_Hunter_Panel.default = function (self) GoGo_Settings_Default("HUNTER"); end
GoGo_Hunter_Panel.OnDefault = GoGo_Hunter_Panel.default
GoGo_RegisterCategory(GoGo_Hunter_Panel, GoGo_Hunter_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_Hunter_Panel_AspectOfPack = CreateFrame("CheckButton", "GoGo_Hunter_Panel_AspectOfPack", GoGo_Hunter_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Hunter_Panel_AspectOfPack:SetPoint("TOPLEFT", 16, -16)
_G["GoGo_Hunter_Panel_AspectOfPackText"]:SetText(GoGo_Variables.Localize.String.UseAspectOfThePackInstead)
GoGo_Hunter_Panel_AspectOfPack.tooltipText = GoGo_Variables.Localize.String.UseAspectOfThePackInstead_Long
GoGo_AttachTooltip(GoGo_Hunter_Panel_AspectOfPack, GoGo_Variables.Localize.String.UseAspectOfThePackInstead, GoGo_Variables.Localize.String.UseAspectOfThePackInstead_Long)
if GoGo_Prefs.AspectPack then
GoGo_Hunter_Panel_AspectOfPack:SetChecked(true)
end
GoGo_Hunter_Panel_AspectOfPack:SetScript("OnClick", function(self)
GoGo_SetPref("AspectPack", self:GetChecked())
end)

end

function GoGo_Shaman_Panel()

GoGo_Shaman_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_Shaman_Panel.name = GoGo_Variables.Localize.String.ShamanOptions
GoGo_Shaman_Panel.parent = "GoGoMount"
GoGo_Shaman_Panel.default = function (self) GoGo_Settings_Default("SHAMAN"); end
GoGo_Shaman_Panel.OnDefault = GoGo_Shaman_Panel.default
GoGo_RegisterCategory(GoGo_Shaman_Panel, GoGo_Shaman_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_Shaman_Panel_ClickForm = CreateFrame("CheckButton", "GoGo_Shaman_Panel_ClickForm", GoGo_Shaman_Panel, "InterfaceOptionsCheckButtonTemplate")
GoGo_Shaman_Panel_ClickForm:SetPoint("TOPLEFT", 16, -16)
_G["GoGo_Shaman_Panel_ClickFormText"]:SetText(GoGo_Variables.Localize.String.ShamanSingleClick)
if GoGo_Prefs.ShamanClickForm then
GoGo_Shaman_Panel_ClickForm:SetChecked(true)
end
GoGo_Shaman_Panel_ClickForm:SetScript("OnClick", function(self)
GoGo_SetPref("ShamanClickForm", self:GetChecked())
end)
end

function GoGo_ZoneFavorites_Panel()

GoGo_ZoneFavorites_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_ZoneFavorites_Panel.name = GoGo_Variables.Localize.String.CurrentZoneFavorites
GoGo_ZoneFavorites_Panel.parent = "GoGoMount"
GoGo_ZoneFavorites_Panel.default = function (self)
if GoGo_Variables.Player.MapID and GoGo_Prefs.MapIDs[GoGo_Variables.Player.MapID] then
GoGo_Prefs.MapIDs[GoGo_Variables.Player.MapID]["Preferred"]={}
end
GoGo_AddOptionCheckboxes("GoGo_ZoneFavorites_ContentFrame")
end
GoGo_ZoneFavorites_Panel.OnDefault = GoGo_ZoneFavorites_Panel.default
GoGo_RegisterCategory(GoGo_ZoneFavorites_Panel, GoGo_ZoneFavorites_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_ZoneFavorites_ScrollFrame = CreateFrame("ScrollFrame", "GoGo_ZoneFavorites_ScrollFrame", GoGo_ZoneFavorites_Panel, "UIPanelScrollFrameTemplate")
GoGo_ZoneFavorites_ScrollFrame:SetPoint("TOPLEFT", "GoGo_ZoneFavorites_Panel", "TOPLEFT", 0, -5)
GoGo_ZoneFavorites_ScrollFrame:SetPoint("BOTTOMLEFT", "GoGo_ZoneFavorites_Panel", "BOTTOMLEFT", 0, 5)
GoGo_ZoneFavorites_ScrollFrame:SetPoint("RIGHT", "GoGo_ZoneFavorites_Panel", "RIGHT", -30, 0)
GoGo_ZoneFavorites_Panel.ScrollFrame = GoGo_ZoneFavorites_ScrollFrame
GoGo_ZoneFavorites_ContentFrame = CreateFrame("Frame", "GoGo_ZoneFavorites_ContentFrame")
GoGo_ZoneFavorites_ContentFrame:SetWidth(600)
GoGo_ZoneFavorites_ContentFrame:SetHeight(1)
GoGo_ZoneFavorites_ContentFrame:SetPoint("TOPLEFT", "GoGo_ZoneFavorites_Panel", "TOPLEFT", 0, 0)
GoGo_ZoneFavorites_ScrollFrame:SetScrollChild(GoGo_ZoneFavorites_ContentFrame)
GoGo_ZoneFavorites_ContentFrameTitle = GoGo_ZoneFavorites_ContentFrame:CreateFontString("GoGo_ZoneFavorites_ContentFrameTitle", 'ARTWORK', 'GameFontHighlightMedium')
GoGo_ZoneFavorites_ContentFrameTitle:SetPoint('TOPLEFT', "GoGo_ZoneFavorites_ContentFrame", 'TOPLEFT', 16, -8)
GoGo_ZoneFavorites_ContentFrameTitle:SetJustifyH('LEFT')
GoGo_ZoneFavorites_ContentFrameTitle:SetJustifyV('TOP')
local GoGo_ZoneFavorites_ContentFrameDescription = GoGo_ZoneFavorites_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
GoGo_ZoneFavorites_ContentFrameDescription:SetHeight(32)
GoGo_ZoneFavorites_ContentFrameDescription:SetPoint('TOPLEFT', "GoGo_ZoneFavorites_ContentFrame", 'TOPLEFT', 16, -24)
GoGo_ZoneFavorites_ContentFrameDescription:SetPoint('RIGHT', "GoGo_ZoneFavorites_ScrollFrame", -32, 0)
GoGo_ZoneFavorites_ContentFrameDescription:SetWordWrap(true)
GoGo_ZoneFavorites_ContentFrameDescription:SetJustifyH('LEFT')
GoGo_ZoneFavorites_ContentFrameDescription:SetJustifyV('TOP')
GoGo_ZoneFavorites_ContentFrameDescription:SetText(GoGo_Variables.Localize.String.CurrentZoneDescription)
GoGo_AddOptionCheckboxes("GoGo_ZoneFavorites_ContentFrame")
GoGo_ZoneFavorites_ContentFrame:SetScript("OnShow", function(self) GoGo_AddOptionCheckboxes("GoGo_ZoneFavorites_ContentFrame") end)
end

function GoGo_GlobalFavorites_Panel()

GoGo_GlobalFavorites_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_GlobalFavorites_Panel.name = GoGo_Variables.Localize.String.GlobalFavorites
GoGo_GlobalFavorites_Panel.parent = "GoGoMount"
GoGo_GlobalFavorites_Panel.default = function (self) GoGo_Prefs.GlobalPrefMounts = nil; GoGo_AddOptionCheckboxes("GoGo_GlobalFavorites_ContentFrame"); end
GoGo_GlobalFavorites_Panel.OnDefault = GoGo_GlobalFavorites_Panel.default
GoGo_RegisterCategory(GoGo_GlobalFavorites_Panel, GoGo_GlobalFavorites_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_GlobalFavorites_ScrollFrame = CreateFrame("ScrollFrame", "GoGo_GlobalFavorites_ScrollFrame", GoGo_GlobalFavorites_Panel, "UIPanelScrollFrameTemplate")
GoGo_GlobalFavorites_ScrollFrame:SetPoint("TOPLEFT", "GoGo_GlobalFavorites_Panel", "TOPLEFT", 0, -5)
GoGo_GlobalFavorites_ScrollFrame:SetPoint("BOTTOMLEFT", "GoGo_GlobalFavorites_Panel", "BOTTOMLEFT", 0, 5)
GoGo_GlobalFavorites_ScrollFrame:SetPoint("RIGHT", "GoGo_GlobalFavorites_Panel", "RIGHT", -30, 0)
GoGo_GlobalFavorites_Panel.ScrollFrame = GoGo_GlobalFavorites_ScrollFrame
GoGo_GlobalFavorites_ContentFrame = CreateFrame("Frame", "GoGo_GlobalFavorites_ContentFrame")
GoGo_GlobalFavorites_ContentFrame:SetWidth(600)
GoGo_GlobalFavorites_ContentFrame:SetHeight(1)
GoGo_GlobalFavorites_ContentFrame:SetPoint("TOPLEFT", "GoGo_GlobalFavorites_Panel", "TOPLEFT", 0, 0)
GoGo_GlobalFavorites_ContentFrame:SetScript("OnShow", function(self) GoGo_AddOptionCheckboxes("GoGo_GlobalFavorites_ContentFrame") end)
GoGo_AddOptionCheckboxes("GoGo_GlobalFavorites_ContentFrame")
GoGo_GlobalFavorites_ScrollFrame:SetScrollChild(GoGo_GlobalFavorites_ContentFrame)
local GoGo_GlobalFavorites_ContentFrameTitle = GoGo_GlobalFavorites_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMedium')
GoGo_GlobalFavorites_ContentFrameTitle:SetPoint('TOPLEFT', "GoGo_GlobalFavorites_ContentFrame", 'TOPLEFT', 16, -8)
GoGo_GlobalFavorites_ContentFrameTitle:SetJustifyH('LEFT')
GoGo_GlobalFavorites_ContentFrameTitle:SetJustifyV('TOP')
GoGo_GlobalFavorites_ContentFrameTitle:SetText(GoGo_Variables.Localize.String.GlobalFavorites)
local GoGo_GlobalFavorites_ContentFrameDescription = GoGo_GlobalFavorites_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
GoGo_GlobalFavorites_ContentFrameDescription:SetHeight(32)
GoGo_GlobalFavorites_ContentFrameDescription:SetPoint('TOPLEFT', "GoGo_GlobalFavorites_ContentFrame", 'TOPLEFT', 16, -24)
GoGo_GlobalFavorites_ContentFrameDescription:SetPoint('RIGHT', "GoGo_GlobalFavorites_ScrollFrame", -32, 0)
GoGo_GlobalFavorites_ContentFrameDescription:SetWordWrap(true)
GoGo_GlobalFavorites_ContentFrameDescription:SetJustifyH('LEFT')
GoGo_GlobalFavorites_ContentFrameDescription:SetJustifyV('TOP')
GoGo_GlobalFavorites_ContentFrameDescription:SetText(GoGo_Variables.Localize.String.GlobalZoneDescription)
end

function GoGo_ExtraPassengerMounts_Panel()

GoGo_ExtraPassengerMounts_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_ExtraPassengerMounts_Panel.name = GoGo_Variables.Localize.String.ExtraPassengerMounts
GoGo_ExtraPassengerMounts_Panel.parent = "GoGoMount"
GoGo_ExtraPassengerMounts_Panel.default = function (self) GoGo_Prefs.ExtraPassengerMounts={}; GoGo_AddOptionCheckboxes("GoGo_ExtraPassengerMounts_ContentFrame"); end
GoGo_ExtraPassengerMounts_Panel.OnDefault = GoGo_ExtraPassengerMounts_Panel.default
GoGo_RegisterCategory(GoGo_ExtraPassengerMounts_Panel, GoGo_ExtraPassengerMounts_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_ExtraPassengerMounts_ScrollFrame = CreateFrame("ScrollFrame", "GoGo_ExtraPassengerMounts_ScrollFrame", GoGo_ExtraPassengerMounts_Panel, "UIPanelScrollFrameTemplate")
GoGo_ExtraPassengerMounts_ScrollFrame:SetPoint("TOPLEFT", "GoGo_ExtraPassengerMounts_Panel", "TOPLEFT", 0, -5)
GoGo_ExtraPassengerMounts_ScrollFrame:SetPoint("BOTTOMLEFT", "GoGo_ExtraPassengerMounts_Panel", "BOTTOMLEFT", 0, 5)
GoGo_ExtraPassengerMounts_ScrollFrame:SetPoint("RIGHT", "GoGo_ExtraPassengerMounts_Panel", "RIGHT", -30, 0)
GoGo_ExtraPassengerMounts_Panel.ScrollFrame = GoGo_ExtraPassengerMounts_ScrollFrame
GoGo_ExtraPassengerMounts_ContentFrame = CreateFrame("Frame", "GoGo_ExtraPassengerMounts_ContentFrame")
GoGo_ExtraPassengerMounts_ContentFrame:SetWidth(600)
GoGo_ExtraPassengerMounts_ContentFrame:SetHeight(1)
GoGo_ExtraPassengerMounts_ContentFrame:SetPoint("TOPLEFT", "GoGo_ExtraPassengerMounts_Panel", "TOPLEFT", 0, 0)
GoGo_ExtraPassengerMounts_ScrollFrame:SetScrollChild(GoGo_ExtraPassengerMounts_ContentFrame)
GoGo_ExtraPassengerMounts_ContentFrameTitle = GoGo_ExtraPassengerMounts_ContentFrame:CreateFontString("GoGo_ExtraPassengerMounts_ContentFrameTitle", 'ARTWORK', 'GameFontHighlightMedium')
GoGo_ExtraPassengerMounts_ContentFrameTitle:SetPoint('TOPLEFT', "GoGo_ExtraPassengerMounts_ContentFrame", 'TOPLEFT', 16, -8)
GoGo_ExtraPassengerMounts_ContentFrameTitle:SetJustifyH('LEFT')
GoGo_ExtraPassengerMounts_ContentFrameTitle:SetJustifyV('TOP')
GoGo_ExtraPassengerMounts_ContentFrameTitle:SetText(GoGo_Variables.Localize.String.ExtraPassengerMounts)
local GoGo_ExtraPassengerMounts_ContentFrameDescription = GoGo_ExtraPassengerMounts_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetHeight(32)
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetPoint('TOPLEFT', "GoGo_ExtraPassengerMounts_ContentFrame", 'TOPLEFT', 16, -24)
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetPoint('RIGHT', "GoGo_ExtraPassengerMounts_ScrollFrame", -32, 0)
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetWordWrap(true)
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetJustifyH('LEFT')
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetJustifyV('TOP')
GoGo_ExtraPassengerMounts_ContentFrameDescription:SetText(GoGo_Variables.Localize.String.ExtraPassengerMountsDescription)
GoGo_AddOptionCheckboxes("GoGo_ExtraPassengerMounts_ContentFrame")
GoGo_ExtraPassengerMounts_ContentFrame:SetScript("OnShow", function(self) GoGo_AddOptionCheckboxes("GoGo_ExtraPassengerMounts_ContentFrame") end)
end

function GoGo_GlobalExclusions_Panel()

GoGo_GlobalExclusions_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_GlobalExclusions_Panel.name = GoGo_Variables.Localize.String.GlobalExclusions
GoGo_GlobalExclusions_Panel.parent = "GoGoMount"
GoGo_GlobalExclusions_Panel.default = function (self) GoGo_Prefs.GlobalExclude = nil; GoGo_AddOptionCheckboxes("GoGo_GlobalExclusions_ContentFrame"); end
GoGo_GlobalExclusions_Panel.OnDefault = GoGo_GlobalExclusions_Panel.default
GoGo_RegisterCategory(GoGo_GlobalExclusions_Panel, GoGo_GlobalExclusions_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_GlobalExclusions_ScrollFrame = CreateFrame("ScrollFrame", "GoGo_GlobalExclusions_ScrollFrame", GoGo_GlobalExclusions_Panel, "UIPanelScrollFrameTemplate")
GoGo_GlobalExclusions_ScrollFrame:SetPoint("TOPLEFT", "GoGo_GlobalExclusions_Panel", "TOPLEFT", 0, -5)
GoGo_GlobalExclusions_ScrollFrame:SetPoint("BOTTOMLEFT", "GoGo_GlobalExclusions_Panel", "BOTTOMLEFT", 0, 5)
GoGo_GlobalExclusions_ScrollFrame:SetPoint("RIGHT", "GoGo_GlobalExclusions_Panel", "RIGHT", -30, 0)
GoGo_GlobalExclusions_Panel.ScrollFrame = GoGo_GlobalExclusions_ScrollFrame
GoGo_GlobalExclusions_ContentFrame = CreateFrame("Frame", "GoGo_GlobalExclusions_ContentFrame")
GoGo_GlobalExclusions_ContentFrame:SetWidth(600)
GoGo_GlobalExclusions_ContentFrame:SetHeight(1)
GoGo_GlobalExclusions_ContentFrame:SetPoint("TOPLEFT", "GoGo_GlobalExclusions_Panel", "TOPLEFT", 0, 0)
GoGo_GlobalExclusions_ContentFrame:SetScript("OnShow", function(self) GoGo_AddOptionCheckboxes("GoGo_GlobalExclusions_ContentFrame") end)
GoGo_AddOptionCheckboxes("GoGo_GlobalExclusions_ContentFrame")
GoGo_GlobalExclusions_ScrollFrame:SetScrollChild(GoGo_GlobalExclusions_ContentFrame)
local GoGo_GlobalExclusions_ContentFrameTitle = GoGo_GlobalExclusions_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightMedium')
GoGo_GlobalExclusions_ContentFrameTitle:SetPoint('TOPLEFT', "GoGo_GlobalExclusions_ContentFrame", 'TOPLEFT', 16, -8)
GoGo_GlobalExclusions_ContentFrameTitle:SetJustifyH('LEFT')
GoGo_GlobalExclusions_ContentFrameTitle:SetJustifyV('TOP')
GoGo_GlobalExclusions_ContentFrameTitle:SetText(GoGo_Variables.Localize.String.GlobalExclusions)
local GoGo_GlobalExclusions_ContentFrameDescription = GoGo_GlobalExclusions_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
GoGo_GlobalExclusions_ContentFrameDescription:SetHeight(32)
GoGo_GlobalExclusions_ContentFrameDescription:SetPoint('TOPLEFT', "GoGo_GlobalExclusions_ContentFrame", 'TOPLEFT', 16, -24)
GoGo_GlobalExclusions_ContentFrameDescription:SetPoint('RIGHT', "GoGo_GlobalExclusions_ScrollFrame", -32, 0)
GoGo_GlobalExclusions_ContentFrameDescription:SetWordWrap(true)
GoGo_GlobalExclusions_ContentFrameDescription:SetJustifyH('LEFT')
GoGo_GlobalExclusions_ContentFrameDescription:SetJustifyV('TOP')
GoGo_GlobalExclusions_ContentFrameDescription:SetText(GoGo_Variables.Localize.String.GlobalExclusionsDescription)
end

function GoGo_ZoneExclusions_Panel()

GoGo_ZoneExclusions_Panel = CreateFrame("Frame", nil, UIParent)
GoGo_ZoneExclusions_Panel.name = GoGo_Variables.Localize.String.CurrentZoneExclusions
GoGo_ZoneExclusions_Panel.parent = "GoGoMount"
GoGo_ZoneExclusions_Panel.default = function (self)
if GoGo_Variables.Player.MapID and GoGo_Prefs.MapIDs[GoGo_Variables.Player.MapID] then
GoGo_Prefs.MapIDs[GoGo_Variables.Player.MapID]["Excluded"]={}
end
GoGo_AddOptionCheckboxes("GoGo_ZoneExclusions_ContentFrame")
end
GoGo_ZoneExclusions_Panel.OnDefault = GoGo_ZoneExclusions_Panel.default
GoGo_RegisterCategory(GoGo_ZoneExclusions_Panel, GoGo_ZoneExclusions_Panel.name, GoGo_Variables.SettingsCategory)
GoGo_ZoneExclusions_ScrollFrame = CreateFrame("ScrollFrame", "GoGo_ZoneExclusions_ScrollFrame", GoGo_ZoneExclusions_Panel, "UIPanelScrollFrameTemplate")
GoGo_ZoneExclusions_ScrollFrame:SetPoint("TOPLEFT", "GoGo_ZoneExclusions_Panel", "TOPLEFT", 0, -5)
GoGo_ZoneExclusions_ScrollFrame:SetPoint("BOTTOMLEFT", "GoGo_ZoneExclusions_Panel", "BOTTOMLEFT", 0, 5)
GoGo_ZoneExclusions_ScrollFrame:SetPoint("RIGHT", "GoGo_ZoneExclusions_Panel", "RIGHT", -30, 0)
GoGo_ZoneExclusions_Panel.ScrollFrame = GoGo_ZoneExclusions_ScrollFrame
GoGo_ZoneExclusions_ContentFrame = CreateFrame("Frame", "GoGo_ZoneExclusions_ContentFrame")
GoGo_ZoneExclusions_ContentFrame:SetWidth(600)
GoGo_ZoneExclusions_ContentFrame:SetHeight(1)
GoGo_ZoneExclusions_ContentFrame:SetPoint("TOPLEFT", "GoGo_ZoneExclusions_Panel", "TOPLEFT", 0, 0)
GoGo_ZoneExclusions_ScrollFrame:SetScrollChild(GoGo_ZoneExclusions_ContentFrame)
GoGo_ZoneExclusions_ContentFrameTitle = GoGo_ZoneExclusions_ContentFrame:CreateFontString("GoGo_ZoneExclusions_ContentFrameTitle", 'ARTWORK', 'GameFontHighlightMedium')
GoGo_ZoneExclusions_ContentFrameTitle:SetPoint('TOPLEFT', "GoGo_ZoneExclusions_ContentFrame", 'TOPLEFT', 16, -8)
GoGo_ZoneExclusions_ContentFrameTitle:SetJustifyH('LEFT')
GoGo_ZoneExclusions_ContentFrameTitle:SetJustifyV('TOP')
local GoGo_ZoneExclusions_ContentFrameDescription = GoGo_ZoneExclusions_ContentFrame:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
GoGo_ZoneExclusions_ContentFrameDescription:SetHeight(32)
GoGo_ZoneExclusions_ContentFrameDescription:SetPoint('TOPLEFT', "GoGo_ZoneExclusions_ContentFrame", 'TOPLEFT', 16, -24)
GoGo_ZoneExclusions_ContentFrameDescription:SetPoint('RIGHT', "GoGo_ZoneExclusions_ScrollFrame", -32, 0)
GoGo_ZoneExclusions_ContentFrameDescription:SetWordWrap(true)
GoGo_ZoneExclusions_ContentFrameDescription:SetJustifyH('LEFT')
GoGo_ZoneExclusions_ContentFrameDescription:SetJustifyV('TOP')
GoGo_ZoneExclusions_ContentFrameDescription:SetText(GoGo_Variables.Localize.String.ZoneExclusionsDescription)
GoGo_AddOptionCheckboxes("GoGo_ZoneExclusions_ContentFrame")
GoGo_ZoneExclusions_ContentFrame:SetScript("OnShow", function(self) GoGo_AddOptionCheckboxes("GoGo_ZoneExclusions_ContentFrame") end)
end

function GoGo_SetPref(strPref, intValue, boolNoPanel)

if (not strPref) then return end
if strPref == "DruidClickForm" then
GoGo_Prefs.DruidClickForm = intValue
if (not boolNoPanel) and GoGo_Druid_Panel_ClickForm then
GoGo_Druid_Panel_ClickForm:SetChecked(intValue)
end
elseif strPref == "DruidFlightForm" then
GoGo_Prefs.DruidFlightForm = intValue
if (not boolNoPanel) and GoGo_Druid_Panel_FlightForm then
GoGo_Druid_Panel_FlightForm:SetChecked(intValue)
end
elseif strPref == "DruidFormNotRandomize" then
GoGo_Prefs.DruidFormNotRandomize = intValue
if (not boolNoPanel) and GoGo_Druid_Panel_NoShapeInRandom then
GoGo_Druid_Panel_NoShapeInRandom:SetChecked(intValue)
end
elseif strPref == "ShamanClickForm" then
GoGo_Prefs.ShamanClickForm = intValue
if (not boolNoPanel) and GoGo_Shaman_Panel_ClickForm then
GoGo_Shaman_Panel_ClickForm:SetChecked(intValue)
end
elseif strPref == "DruidDisableInCombat" then
GoGo_Prefs.DruidDisableInCombat = intValue
if (not boolNoPanel) and GoGo_Druid_Panel_DisableInCombat then
GoGo_Druid_Panel_DisableInCombat:SetChecked(intValue)
end
elseif strPref == "RemoveBuffs" then
GoGo_Prefs.RemoveBuffs = intValue
if (not boolNoPanel) and GoGo_Panel_RemoveBuffs then
GoGo_Panel_RemoveBuffs:SetChecked(intValue)
end
elseif strPref == "AutoExcludeFlyingMounts" then
GoGo_Prefs.AutoExcludeFlyingMounts = intValue
if (not boolNoPanel) and GoGo_Panel_AutoExcludeFlyingMounts then
GoGo_Panel_AutoExcludeFlyingMounts:SetChecked(intValue)
end
elseif strPref == "AspectPack" then
GoGo_Prefs.AspectPack = intValue
if (not boolNoPanel) and GoGo_Hunter_Panel_AspectOfPack then
GoGo_Hunter_Panel_AspectOfPack:SetChecked(intValue)
end
end
end

function GoGo_Settings_Default(Class)

if Class == "DRUID" then
GoGo_SetPref("DruidClickForm", true)
GoGo_SetPref("DruidFlightForm", false)
GoGo_SetPref("DruidFormNotRandomize", false)
GoGo_SetPref("DruidDisableInCombat", false)
elseif Class == "HUNTER" then
GoGo_SetPref("AspectPack", false)
elseif Class == "SHAMAN" then
GoGo_SetPref("ShamanClickForm", false)
elseif Class == "MAIN" then
GoGo_SetOptionAutoDismount(1)
GoGo_Prefs.DisableUpdateNotice = false
GoGo_Prefs.DisableMountNotice = false
GoGo_Prefs.GlobalPrefMount = false
GoGo_Prefs.DisableWaterFlight = true
GoGo_SetPref("RemoveBuffs", true)
GoGo_SetPref("AutoExcludeFlyingMounts", false)
else
GoGo_Prefs = {}
GoGo_Prefs.MapIDs = {}
GoGo_Prefs.ExtraPassengerMounts = {}
GoGo_Prefs.GlobalExclude = {}
GoGo_Prefs.version = GetAddOnMetadata("GoGoMount", "Version")
GoGo_SetOptionAutoDismount(1)
GoGo_Prefs.DisableUpdateNotice = false
GoGo_Prefs.DisableMountNotice = false
GoGo_SetPref("DruidClickForm", true, true)
GoGo_SetPref("DruidFlightForm", false, true)
GoGo_Prefs.UnknownMounts = {}
GoGo_Prefs.GlobalPrefMounts = {}
GoGo_Prefs.GlobalPrefMount = false
GoGo_SetPref("AspectPack", false, true)
GoGo_SetPref("DruidFormNotRandomize", false, true)
GoGo_Prefs.DisableWaterFlight = true
GoGo_SetPref("RemoveBuffs", true, true)
GoGo_SetPref("AutoExcludeFlyingMounts", false, true)
GoGo_Prefs.PreferFlyingInFlyZones = true
GoGo_SetPref("DruidDisableInCombat", false, true)
GoGo_SetPref("ShamanClickForm", false, true)
GoGo_Prefs.PrefVer = 1
end
end

function GoGo_Settings_SetUpdates()

GoGo_Prefs.version = GetAddOnMetadata("GoGoMount", "Version")
if not GoGo_Prefs.autodismount then GoGo_Prefs.autodismount = false end
if not GoGo_Prefs.DisableUpdateNotice then GoGo_Prefs.DisableUpdateNotice = false end
if not GoGo_Prefs.DisableMountNotice then GoGo_Prefs.DisableMountNotice = false end
if not GoGo_Prefs.DruidClickForm then GoGo_Prefs.DruidClickForm = false end
if not GoGo_Prefs.DruidFlightForm then GoGo_Prefs.DruidFlightForm = false end
if not GoGo_Prefs.GlobalPrefMount then GoGo_Prefs.GlobalPrefMount = false end
if not GoGo_Prefs.AspectPack then GoGo_Prefs.AspectPack = false end
if not GoGo_Prefs.DruidFormNotRandomize then GoGo_Prefs.DruidFormNotRandomize = false end
if not GoGo_Prefs.DisableWaterFlight then GoGo_Prefs.DisableWaterFlight = false end
if not GoGo_Prefs.RemoveBuffs then GoGo_Prefs.RemoveBuffs = false end
if not GoGo_Prefs.AutoExcludeFlyingMounts then GoGo_Prefs.AutoExcludeFlyingMounts = false end
if GoGo_Prefs.PreferFlyingInFlyZones == nil then GoGo_Prefs.PreferFlyingInFlyZones = true end
if not GoGo_Prefs.DruidDisableInCombat then GoGo_Prefs.DruidDisableInCombat = false end
if not GoGo_Prefs.ShamanClickForm then GoGo_Prefs.ShamanClickForm = false end
GoGo_Prefs.UnknownMounts = {}
if not GoGo_Prefs.GlobalExclude then GoGo_Prefs.GlobalExclude = {} end
if not GoGo_Prefs.MapIDs then GoGo_Prefs.MapIDs = {} end
if not GoGo_Prefs.ExtraPassengerMounts then GoGo_Prefs.ExtraPassengerMounts = {} end
GoGo_Prefs.preferflight = nil
GoGo_Prefs.RemoveDebuffs = nil
GoGo_Prefs.checkspells = nil
GoGo_Prefs.PaliUseCrusader = nil
GoGo_Prefs.PaladinUseCrusaderAura = nil
GoGo_Prefs.PrefVer = 1
end

function GoGo_AddOptionCheckboxes(GoGo_FrameParentText)

if not GoGo_Variables.Player.MapID then
return
end
local GoGo_Mounts = GoGo_BuildMountList()
local GoGo_MountCount = #GoGo_Mounts
local GoGo_FrameParent = _G[GoGo_FrameParentText]
if not GoGo_FrameParent then return end
GoGo_UpdateZonePrefs()
if GoGo_FrameParentText == "GoGo_ZoneFavorites_ContentFrame" then
_G["GoGo_ZoneFavorites_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
GoGo_ZoneFavorites_ContentFrameTitle:SetText(GoGo_Variables.Localize.String.CurrentZoneFavorites .. " - "  .. (GoGo_Variables.Player.Zone or ""))
elseif GoGo_FrameParentText == "GoGo_GlobalFavorites_ContentFrame" then
_G["GoGo_GlobalFavorites_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
elseif GoGo_FrameParentText == "GoGo_GlobalExclusions_ContentFrame" then
_G["GoGo_GlobalExclusions_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
elseif GoGo_FrameParentText == "GoGo_ZoneExclusions_ContentFrame" then
_G["GoGo_ZoneExclusions_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
GoGo_ZoneExclusions_ContentFrameTitle:SetText(GoGo_Variables.Localize.String.CurrentZoneExclusions .. " - " .. (GoGo_Variables.Player.Zone or ""))
elseif GoGo_FrameParentText == "GoGo_ExtraPassengerMounts_ContentFrame" then
GoGo_Mounts = GoGo_FilterMountsIn(GoGo_Mounts, 2) or {}
GoGo_MountCount = #GoGo_Mounts
_G["GoGo_ExtraPassengerMounts_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
elseif GoGo_FrameParentText == "GoGo_ServiceMounts_ContentFrame" then
    GoGo_Mounts = GoGo_GetAvailableServiceMounts()
    GoGo_MountCount = #GoGo_Mounts
    _G["GoGo_ServiceMounts_ContentFrame"]:SetHeight((16 * GoGo_MountCount)+44)
end
if GoGo_MountCount == 0 then
return nil
end
local tMountNames = {}
local tMountIDNames = {}
for i=1, GoGo_MountCount do
local sMountName = GoGo_GetIDName(GoGo_Mounts[i])
table.insert(tMountNames, sMountName)
tMountIDNames[sMountName] = GoGo_Mounts[i]
end
table.sort(tMountNames)
local mapID = GoGo_Variables.Player.MapID
for i=1, GoGo_MountCount do
local GoGo_MountID = tMountIDNames[tMountNames[i]]
local GoGo_checkboxrow = (-44 + (-16 * i))
local GoGo_CheckBoxName = GoGo_FrameParentText .. tostring(GoGo_MountID)
if _G[GoGo_CheckBoxName] then
_G[GoGo_CheckBoxName]:SetPoint("TOPLEFT", 16, GoGo_checkboxrow)
_G[GoGo_CheckBoxName]:SetChecked(false)
else
local GoGo_CheckButton = CreateFrame("CheckButton", GoGo_CheckBoxName, GoGo_FrameParent, "ChatConfigCheckButtonTemplate")
GoGo_CheckButton:SetPoint("TOPLEFT", 16, GoGo_checkboxrow)
_G[GoGo_CheckButton:GetName() .. 'Text']:SetText(GoGo_GetIDName(GoGo_MountID))
end
if GoGo_Variables.Player.Class == "HUNTER" then
if GoGo_MountID == GoGo_Variables.Localize.AspectPack and _G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectCheetah)] then
_G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectCheetah)]:Hide()
_G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectPack)]:Show()
elseif GoGo_MountID == GoGo_Variables.Localize.AspectCheetah and _G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectPack)] then
_G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectCheetah)]:Show()
_G[GoGo_FrameParentText .. tostring(GoGo_Variables.Localize.AspectPack)]:Hide()
end
end
if GoGo_FrameParentText == "GoGo_ZoneFavorites_ContentFrame" then
if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Preferred"] then
for _, favID in ipairs(GoGo_Prefs.MapIDs[mapID]["Preferred"]) do
if favID == GoGo_MountID then
_G[GoGo_CheckBoxName]:SetChecked(true)
end
end
end
_G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
GoGo_ZonePrefMount(GoGo_MountID)
end)
elseif GoGo_FrameParentText == "GoGo_GlobalFavorites_ContentFrame" then
if GoGo_Prefs.GlobalPrefMounts then
for _, favID in ipairs(GoGo_Prefs.GlobalPrefMounts) do
if favID == GoGo_MountID then
_G[GoGo_CheckBoxName]:SetChecked(true)
end
end
end
_G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
GoGo_GlobalPrefMount(GoGo_MountID)
end)
elseif GoGo_FrameParentText == "GoGo_ExtraPassengerMounts_ContentFrame" then
if GoGo_Prefs.ExtraPassengerMounts then
for _, favID in ipairs(GoGo_Prefs.ExtraPassengerMounts) do
if favID == GoGo_MountID then
_G[GoGo_CheckBoxName]:SetChecked(true)
end
end
end
_G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
GoGo_ExtraPassengerMounts(GoGo_MountID)
end)
elseif GoGo_FrameParentText == "GoGo_GlobalExclusions_ContentFrame" then
if GoGo_Prefs.GlobalExclude then
for _, favID in ipairs(GoGo_Prefs.GlobalExclude) do
if favID == GoGo_MountID then
_G[GoGo_CheckBoxName]:SetChecked(true)
end
end
end
_G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
GoGo_GlobalExcludeMount(GoGo_MountID)
end)
elseif GoGo_FrameParentText == "GoGo_ZoneExclusions_ContentFrame" then
if mapID and GoGo_Prefs.MapIDs[mapID] and GoGo_Prefs.MapIDs[mapID]["Excluded"] then
for _, favID in ipairs(GoGo_Prefs.MapIDs[mapID]["Excluded"]) do
if favID == GoGo_MountID then
_G[GoGo_CheckBoxName]:SetChecked(true)
end
end
end
_G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
GoGo_ZoneExcludeMount(GoGo_MountID)
end)
elseif GoGo_FrameParentText == "GoGo_ServiceMounts_ContentFrame" then
    if GoGo_Prefs.ServiceMounts then
        for _, favID in ipairs(GoGo_Prefs.ServiceMounts) do
            if favID == GoGo_MountID then
                _G[GoGo_CheckBoxName]:SetChecked(true)
            end
        end
    end
    _G[GoGo_CheckBoxName]:SetScript("OnClick", function(self)
        GoGo_ToggleServiceMount(GoGo_MountID)
end)
end
end
end

function GoGo_DebugCollectInformation()

GoGo_DebugAddLine("Information: GoGoMount Version " .. (GetAddOnMetadata("GoGoMount", "Version") or "unknown"))
GoGo_DebugAddLine("Information: World of Warcraft build version:  " .. select(4, _G.GetBuildInfo()))
GoGo_DebugAddLine("Information: Client locale is " .. GetLocale())
GoGo_DebugAddLine("Information: Location = " .. (GetRealZoneText() or "") .. " - " .. (GetZoneText() or "") .. " - " .. (GetSubZoneText() or "") .. " - " .. (GetMinimapZoneText() or ""))
GoGo_DebugAddLine("Information: Current zone area ID: " .. tostring((C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0))
GoGo_DebugAddLine("Information: Current unit speed is " .. tostring(GetUnitSpeed("player")))
GoGo_DebugAddLine("Information: We are level " .. tostring(UnitLevel("player")))
GoGo_DebugAddLine("Information: We are a " .. tostring(GoGo_Variables.Player.Race) .. " " .. tostring(GoGo_Variables.Player.Class))
GoGo_DebugAddLine("Information: End of information.")
end

-- ============================================================================
-- Service / Repair / Transmog / Auction Mounts
-- ============================================================================
local GOGO_KNOWN_SERVICE_MOUNTS = {
    61425,  -- Traveler's Tundra Mammoth (Alliance)
    61447,  -- Traveler's Tundra Mammoth (Horde)
    122708, -- Grand Expedition Yak
    264058, -- Mighty Caravan Brutosaur
    465235, -- Trader's Gilded Brutosaur
    457485, -- Grizzly Hills Packmaster
}

function GoGo_GetAvailableServiceMounts()
    local available = {}
    local allCollected = GoGo_BuildMountList() or {}
    local knownSet = {}
    for _, id in ipairs(GOGO_KNOWN_SERVICE_MOUNTS) do
        knownSet[id] = true
    end
    for _, spellID in ipairs(allCollected) do
        if knownSet[spellID] then
            table.insert(available, spellID)
        end
    end
    return available
end

function GoGo_ToggleServiceMount(SpellID)
    if not SpellID then return end
    SpellID = tonumber(SpellID)
    if not GoGo_Prefs.ServiceMounts then GoGo_Prefs.ServiceMounts = {} end
    for i = 1, #GoGo_Prefs.ServiceMounts do
        if GoGo_Prefs.ServiceMounts[i] == SpellID then
            table.remove(GoGo_Prefs.ServiceMounts, i)
            return
        end
    end
    table.insert(GoGo_Prefs.ServiceMounts, SpellID)
end

function GoGo_ServiceMounts_Panel()
    local isRu = (GetLocale() == "ruRU")
    GoGo_ServiceMounts_Panel = CreateFrame("Frame", nil, UIParent)
    GoGo_ServiceMounts_Panel.name = isRu and "Ремонт / Трансмог / Аукцион" or "Repair / Transmog / Auction"
    GoGo_ServiceMounts_Panel.parent = "GoGoMount"
    GoGo_ServiceMounts_Panel.default = function(self)
        GoGo_Prefs.ServiceMounts = {}
        GoGo_AddOptionCheckboxes("GoGo_ServiceMounts_ContentFrame")
    end
    GoGo_ServiceMounts_Panel.OnDefault = GoGo_ServiceMounts_Panel.default
    GoGo_RegisterCategory(GoGo_ServiceMounts_Panel, GoGo_ServiceMounts_Panel.name, GoGo_Variables.SettingsCategory)

    local scrollFrame = CreateFrame("ScrollFrame", "GoGo_ServiceMounts_ScrollFrame", GoGo_ServiceMounts_Panel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", GoGo_ServiceMounts_Panel, "TOPLEFT", 0, -5)
    scrollFrame:SetPoint("BOTTOMLEFT", GoGo_ServiceMounts_Panel, "BOTTOMLEFT", 0, 5)
    scrollFrame:SetPoint("RIGHT", GoGo_ServiceMounts_Panel, "RIGHT", -30, 0)

    local contentFrame = CreateFrame("Frame", "GoGo_ServiceMounts_ContentFrame")
    contentFrame:SetWidth(600)
    contentFrame:SetHeight(1)
    contentFrame:SetPoint("TOPLEFT", GoGo_ServiceMounts_Panel, "TOPLEFT", 0, 0)
    scrollFrame:SetScrollChild(contentFrame)

    local title = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightMedium")
    title:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 16, -8)
    title:SetText(isRu and "Ремонт, трансмогрификация и аукцион" or "Repair, Transmog & Auction Mounts")

    local desc = contentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetHeight(36)
    desc:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 16, -26)
    desc:SetPoint("RIGHT", scrollFrame, -32, 0)
    desc:SetWordWrap(true)
    desc:SetJustifyH("LEFT")
    desc:SetText(isRu
        and "Отметьте сервисных маунтов для вызова отдельной клавишей [GGM]. Если ничего не отмечено, аддон выберет случайного доступного из вашей коллекции."
        or "Check service mounts to summon via the dedicated [GGM] keybind. If none are checked, a random available service mount will be used.")

    GoGo_AddOptionCheckboxes("GoGo_ServiceMounts_ContentFrame")
    contentFrame:SetScript("OnShow", function()
        GoGo_AddOptionCheckboxes("GoGo_ServiceMounts_ContentFrame")
    end)
end

-- ============================================================================
-- Brand Chat Print, Keybindings, Minimap Button, LDB & Links (The Notorious T.H.U.G. [R:ID])
-- ============================================================================
local ADDON_ICON = "Interface\\AddOns\\GoGoMount\\Media\\icon"
local STUDIO_LOGO = "Interface\\AddOns\\GoGoMount\\Media\\logo"

function GoGoMount_ThugPrint(msg)
    print("|cffffd700[T.H.U.G.]|r |cff00ccff[GGM]:|r " .. tostring(msg))
end

function GoGoMount_PreClickRandomFavorite(self)
    if InCombatLockdown() then return end

    if IsMounted() or CanExitVehicle() then
        GoGo_Dismount()
        self:SetAttribute("macrotext", "")
        return
    end

    if C_MountJournal and C_MountJournal.SummonByID then
        self:SetAttribute("macrotext", "/run C_MountJournal.SummonByID(0)")
    else
        GoGo_PreClick(self)
    end
end

local function GoGoMount_OpenKeybindings()
	if InCombatLockdown() then
		GoGoMount_ThugPrint(GetLocale() == "ruRU" and "Нельзя открыть назначение клавиш в бою." or "Cannot open keybindings in combat.")
		return
	end
	local isRetail = ((select(4, GetBuildInfo()) or 0) >= 100000)
	if Settings and Settings.OpenToCategory and Settings.KEYBINDINGS_CATEGORY_ID then
		if not isRetail and SettingsPanel and SettingsPanel.SearchBox and SettingsPanel.SearchBox:GetText() ~= "" then
			SettingsPanel.SearchBox:SetText("")
			local onTextChanged = SettingsPanel.SearchBox:GetScript("OnTextChanged")
			if onTextChanged then
				onTextChanged(SettingsPanel.SearchBox, true)
			end
		end
		Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID)
		C_Timer.After(0.1, function()
			if isRetail then
				if SettingsPanel and SettingsPanel.SearchBox then
					SettingsPanel.SearchBox:SetText("GGM")
					local onTextChanged = SettingsPanel.SearchBox:GetScript("OnTextChanged")
					if onTextChanged then
						onTextChanged(SettingsPanel.SearchBox, true)
					end
				end
			else
				local layout = SettingsPanel and SettingsPanel.Container and SettingsPanel.Container.SettingsList and SettingsPanel.Container.SettingsList.ScrollBox
				if layout and layout.ScrollToEnd then
					layout:ScrollToEnd()
				end
			end
		end)
	elseif KeyBindingFrame_LoadUI then
		KeyBindingFrame_LoadUI()
		if KeyBindingFrame then
			ShowUIPanel(KeyBindingFrame)
		end
	end
end

local function GoGoMount_ShowCopyPopup(url)
	local isRu = (GetLocale() == "ruRU")
	if not StaticPopupDialogs["GOGOMOUNT_COPY_URL"] then
		StaticPopupDialogs["GOGOMOUNT_COPY_URL"] = {
			text = isRu and "Нажмите Ctrl+C, чтобы скопировать ссылку:" or "Press Ctrl+C to copy the link:",
			button1 = OKAY,
			hasEditBox = true,
			editBoxWidth = 320,
			OnShow = function(self, data)
				local editBox = self.EditBox or self.editBox
				if editBox then
					editBox:SetText(data or "")
					editBox:SetFocus()
					editBox:HighlightText()
				end
			end,
			EditBoxOnEscapePressed = function(self)
				self:GetParent():Hide()
			end,
			timeout = 0,
			whileDead = true,
			hideOnEscape = true,
		}
	end
	StaticPopup_Show("GOGOMOUNT_COPY_URL", nil, nil, url)
end

local GoGoMount_MinimapButton

local function GoGoMount_UpdateMinimapButtonPosition()
    if not GoGoMount_MinimapButton or not Minimap then return end
    local angle = math.rad((GoGo_Prefs and GoGo_Prefs.MinimapPos) or 225)
    local radius = (Minimap:GetWidth() / 2) + 6
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius
    GoGoMount_MinimapButton:ClearAllPoints()
    GoGoMount_MinimapButton:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function GoGoMount_UpdateMinimapButton()
    if not GoGo_Prefs then return end
    if GoGo_Prefs.ShowMinimapButton == nil then
        GoGo_Prefs.ShowMinimapButton = true
    end
    if GoGo_Prefs.MinimapPos == nil then
        GoGo_Prefs.MinimapPos = 225
    end

    if not GoGoMount_MinimapButton and Minimap then
        local btn = CreateFrame("Button", "GoGoMount_MinimapBtn", Minimap)
        btn:SetSize(31, 31)
        btn:SetFrameStrata("MEDIUM")
        btn:SetFrameLevel(8)
        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        btn:RegisterForDrag("LeftButton")
        btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

        local overlay = btn:CreateTexture(nil, "OVERLAY")
        overlay:SetSize(53, 53)
        overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        overlay:SetPoint("TOPLEFT")

        local mask = btn:CreateMaskTexture()
        mask:SetTexture("Interface\\Masks\\CircleMaskScalable", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetSize(21, 21)
        mask:SetPoint("TOPLEFT", 6, -5)

        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetSize(21, 21)
        bg:SetColorTexture(0, 0, 0, 1)
        bg:SetPoint("TOPLEFT", 6, -5)
        bg:AddMaskTexture(mask)

        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetTexture(ADDON_ICON)
        icon:SetPoint("TOPLEFT", 6, -5)
        icon:SetTexCoord(0, 1, 0, 1)
        icon:AddMaskTexture(mask)


        btn:SetScript("OnDragStart", function(self)
            self:LockHighlight()
            self:SetScript("OnUpdate", function()
                local mx, my = Minimap:GetCenter()
                local cx, cy = GetCursorPosition()
                local scale = Minimap:GetEffectiveScale()
                cx, cy = cx / scale, cy / scale
                GoGo_Prefs.MinimapPos = math.deg(math.atan2(cy - my, cx - mx))
                GoGoMount_UpdateMinimapButtonPosition()
            end)
        end)

        btn:SetScript("OnDragStop", function(self)
            self:UnlockHighlight()
            self:SetScript("OnUpdate", nil)
        end)

        btn:SetScript("OnClick", function(_, button)
            GoGoMount_OnAddonCompartmentClick("GoGoMount", button)
        end)

        btn:SetScript("OnEnter", function(self)
            local isRu = (GetLocale() == "ruRU")
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine("|cffffd700[T.H.U.G. [R:ID]]|r |cff00ccffGoGoMount [GGM]|r |cffff9900Re:IncarnateD|r")
            if isRu then
                GameTooltip:AddLine("ЛКМ: Открыть настройки аддона", 1, 1, 1)
                GameTooltip:AddLine("ПКМ: Назначение клавиш [GGM]", 0.8, 0.8, 0.8)
                GameTooltip:AddLine("Перетаскивание: Переместить вдоль миникарты", 0.6, 0.6, 0.6)
            else
                GameTooltip:AddLine("Left-Click: Open addon options", 1, 1, 1)
                GameTooltip:AddLine("Right-Click: Keybindings [GGM]", 0.8, 0.8, 0.8)
                GameTooltip:AddLine("Drag: Move around minimap", 0.6, 0.6, 0.6)
            end
            GameTooltip:Show()
        end)

        btn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        GoGoMount_MinimapButton = btn
    end

    if GoGoMount_MinimapButton then
        GoGoMount_UpdateMinimapButtonPosition()
        GoGoMount_MinimapButton:SetShown(GoGo_Prefs.ShowMinimapButton ~= false)
        if _G["GoGo_Panel_ShowMinimapBtnCheck"] then
            _G["GoGo_Panel_ShowMinimapBtnCheck"]:SetChecked(GoGo_Prefs.ShowMinimapButton ~= false)
        end
    end
end

local function GoGoMount_EnhanceOptionsPanel()
    if not GoGo_Panel or GoGo_Panel.thugEnhanced then return end
    GoGo_Panel.thugEnhanced = true
    local isRu = (GetLocale() == "ruRU")

    local minimapCheck = CreateFrame("CheckButton", "GoGo_Panel_ShowMinimapBtnCheck", GoGo_Panel, "InterfaceOptionsCheckButtonTemplate")
    minimapCheck:SetPoint("BOTTOMLEFT", GoGo_Panel, "BOTTOMLEFT", 16, 126)
    _G["GoGo_Panel_ShowMinimapBtnCheckText"]:SetText(isRu and "Показывать кнопку у миникарты" or "Show Minimap Button")
    minimapCheck:SetChecked(not GoGo_Prefs or GoGo_Prefs.ShowMinimapButton ~= false)
    minimapCheck:SetScript("OnClick", function(self)
		if not GoGo_Prefs then GoGo_Prefs = {} end
        GoGo_Prefs.ShowMinimapButton = self:GetChecked() and true or false
        GoGoMount_UpdateMinimapButton()
    end)

    local keyBtn = CreateFrame("Button", "GoGo_Panel_KeybindingsBtn", GoGo_Panel, "UIPanelButtonTemplate")
    keyBtn:SetSize(220, 26)
    keyBtn:SetPoint("BOTTOMLEFT", GoGo_Panel, "BOTTOMLEFT", 16, 94)
    keyBtn:SetText(isRu and "Назначить клавиши [GGM]" or "Configure [GGM] Keybindings")
    keyBtn:SetScript("OnClick", GoGoMount_OpenKeybindings)

    -- Крупный логотип студии в правом нижнем углу
    	local logo = CreateFrame("Frame", nil, GoGo_Panel)
	logo:SetSize(64, 64)
	logo:SetPoint("BOTTOMRIGHT", GoGo_Panel, "BOTTOMRIGHT", -16, 14)

	local logoTex = logo:CreateTexture(nil, "ARTWORK")
	logoTex:SetAllPoints()
	logoTex:SetTexture(STUDIO_LOGO)

	logo:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
		GameTooltip:AddLine("|cffffd700The Notorious T.H.U.G. [R:ID]|r")
		GameTooltip:AddLine("|cff00ccffThe Notorious Tech Hustler of UI & Gear [R:ID]|r")
		GameTooltip:Show()
	end)
	logo:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	local footerText = GoGo_Panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	footerText:SetPoint("BOTTOMLEFT", GoGo_Panel, "BOTTOMLEFT", 16, 46)
	footerText:SetWidth(520)
	footerText:SetJustifyH("LEFT")
	footerText:SetText(isRu
		and "Нашли баг, есть идея или хотите оставить отзыв? Заходите на нашу страницу CurseForge — мы читаем каждый комментарий и регулярно обновляем аддоны!"
		or "Found a bug, have a feature request, or want to leave feedback? Visit our CurseForge page — we read every comment and keep our addons updated!")

	local cfProjectBtn = CreateFrame("Button", nil, GoGo_Panel, "UIPanelButtonTemplate")
	cfProjectBtn:SetSize(150, 22)
	cfProjectBtn:SetPoint("BOTTOMLEFT", GoGo_Panel, "BOTTOMLEFT", 16, 16)
	cfProjectBtn:SetText(isRu and "Страница аддона" or "Addon Page")
	cfProjectBtn:SetScript("OnClick", function()
		GoGoMount_ShowCopyPopup("https://www.curseforge.com/wow/addons/gogomount-reincarnated")
	end)

	local cfStudioBtn = CreateFrame("Button", nil, GoGo_Panel, "UIPanelButtonTemplate")
	cfStudioBtn:SetSize(165, 22)
	cfStudioBtn:SetPoint("LEFT", cfProjectBtn, "RIGHT", 8, 0)
	cfStudioBtn:SetText(isRu and "Все проекты студии" or "All Studio Projects")
	cfStudioBtn:SetScript("OnClick", function()
		GoGoMount_ShowCopyPopup("https://www.curseforge.com/members/the_notorious_thug/projects")
	end)
end

local function GoGoMount_SummonServiceMount()
local isRu = (GetLocale() == "ruRU")
if InCombatLockdown() then
GoGoMount_ThugPrint(isRu and "Нельзя призвать транспорт в бою." or "Cannot summon mount in combat.")
return
end
if IsMounted() or CanExitVehicle() then
GoGo_Dismount()
return
end
local serviceList = (GoGo_Prefs.ServiceMounts and #GoGo_Prefs.ServiceMounts > 0)
and GoGo_Prefs.ServiceMounts
or GoGo_GetAvailableServiceMounts()
if not serviceList or #serviceList == 0 then
GoGoMount_ThugPrint(isRu and "В коллекции не найдено доступных ремонтных или торговых маунтов." or "No available repair or vendor mounts found.")
return
end
local chosenSpellID = serviceList[math.random(#serviceList)]
if C_MountJournal and C_MountJournal.GetMountFromSpell and C_MountJournal.SummonByID then
local mountID = C_MountJournal.GetMountFromSpell(chosenSpellID)
if mountID then
C_MountJournal.SummonByID(mountID)
return
end
end
GoGoMount_ThugPrint(isRu and "Назначьте клавишу [GGM] для призыва сервисного маунта в настройках управления." or "Please bind the [GGM] service mount key in Keybindings.")
end
if GOGO_COMMANDS then
GOGO_COMMANDS["keys"] = GoGoMount_OpenKeybindings
GOGO_COMMANDS["repair"] = GoGoMount_SummonServiceMount
GOGO_COMMANDS["vendor"] = GoGoMount_SummonServiceMount
GOGO_COMMANDS["minimap"] = function()
GoGo_Prefs.ShowMinimapButton = not (GoGo_Prefs.ShowMinimapButton ~= false)
GoGoMount_UpdateMinimapButton()
local isRu = (GetLocale() == "ruRU")
local state = GoGo_Prefs.ShowMinimapButton
and (isRu and "|cff00ff00показана|r" or "|cff00ff00shown|r")
or (isRu and "|cffff4444скрыта|r" or "|cffff4444hidden|r")
GoGoMount_ThugPrint((isRu and "Кнопка у миникарты: " or "Minimap button: ") .. state)
end
GOGO_COMMANDS["reset"] = function()
GoGo_Prefs.MinimapPos = 225
GoGo_Prefs.ShowMinimapButton = true
GoGoMount_UpdateMinimapButton()
local isRu = (GetLocale() == "ruRU")
GoGoMount_ThugPrint(isRu and "Позиция кнопки у миникарты сброшена." or "Minimap button position reset.")
end
end
local loadFrame = CreateFrame("Frame")
loadFrame:RegisterEvent("ADDON_LOADED")
loadFrame:SetScript("OnEvent", function(self, event, loadedAddon)
	if loadedAddon == "GoGoMount" then
		local ver = (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)("GoGoMount", "Version") or ""
		local isRu = (GetLocale() == "ruRU")
		local buildVersion = select(4, GetBuildInfo()) or 0
		local isRetail = (buildVersion >= 100000)

		if not BINDING_NAME_GOGOBINDING4 then
			BINDING_NAME_GOGOBINDING4 = isRu and "Призыв ремонтного / торгового маунта" or "Mount Repair / Vendor Mount"
		end
		if not BINDING_NAME_GOGOBINDING5 then
			BINDING_NAME_GOGOBINDING5 = isRu and "Призвать случайного избранного транспорта (Журнал)" or "Summon Random Favorite Mount (Journal)"
		end

		for i, key in ipairs({"BINDING_NAME_GOGOBINDING", "BINDING_NAME_GOGOBINDING2", "BINDING_NAME_GOGOBINDING3", "BINDING_NAME_GOGOBINDING4", "BINDING_NAME_GOGOBINDING5"}) do
			if _G[key] then
				if not string.find(_G[key], "GGM", 1, true) then
					_G[key] = "[GGM] " .. _G[key]
				end
				if not isRetail and i >= 2 and not string.find(_G[key], "(Retail)", 1, true) then
					_G[key] = _G[key] .. " (Retail)"
				end
			end
		end
		
		if not GoGo_Prefs and GoGo_Settings_Default then GoGo_Settings_Default() end

		GoGoMount_EnhanceOptionsPanel()
		GoGoMount_UpdateMinimapButton()

		local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
		if ldb then
			ldb:NewDataObject("GoGoMount", {
				type = "launcher",
				text = "GoGoMount [GGM]",
				icon = ADDON_ICON,
				OnClick = function(_, button)
					GoGoMount_OnAddonCompartmentClick("GoGoMount", button)
				end,
				OnTooltipShow = function(tooltip)
					tooltip:AddLine("|cffffd700[T.H.U.G. [R:ID]]|r |cff00ccffGoGoMount [GGM]|r |cffff9900Re:IncarnateD|r")
					if isRu then
						tooltip:AddLine("ЛКМ: Открыть настройки аддона", 1, 1, 1)
						tooltip:AddLine("ПКМ: Назначение клавиш [GGM]", 0.8, 0.8, 0.8)
					else
						tooltip:AddLine("Left-Click: Open addon options", 1, 1, 1)
						tooltip:AddLine("Right-Click: Keybindings [GGM]", 0.8, 0.8, 0.8)
					end
				end,
			})
		end

		if isRu then
			GoGoMount_ThugPrint("загружен, версия |cffffd700" .. ver .. "|r. Команда для списка команд: |cff00ccff/ggm|r")
		else
			GoGoMount_ThugPrint("loaded, version |cffffd700" .. ver .. "|r. Type |cff00ccff/ggm|r for commands.")
		end

		self:UnregisterEvent("ADDON_LOADED")
	end
end)

function GoGoMount_OnAddonCompartmentClick(addonName, buttonName)
	if buttonName == "RightButton" then
		GoGoMount_OpenKeybindings()
	else
		if SlashCmdList["GOGOMOUNT"] then
			SlashCmdList["GOGOMOUNT"]("options")
		elseif SlashCmdList["GOGO"] then
			SlashCmdList["GOGO"]("options")
		end
	end
end

function GoGoMount_OnAddonCompartmentEnter(addonName, menuButton)
	GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
	GameTooltip:AddLine("|cffffd700[T.H.U.G. [R:ID]]|r |cff00ccffGoGoMount [GGM]|r |cffff9900Re:IncarnateD|r")
	if GetLocale() == "ruRU" then
		GameTooltip:AddLine("ЛКМ: Открыть настройки аддона", 1, 1, 1)
		GameTooltip:AddLine("ПКМ: Назначение клавиш [GGM]", 0.8, 0.8, 0.8)
	else
		GameTooltip:AddLine("Left-Click: Open addon options", 1, 1, 1)
		GameTooltip:AddLine("Right-Click: Keybindings [GGM]", 0.8, 0.8, 0.8)
	end
	GameTooltip:Show()
end

function GoGoMount_OnAddonCompartmentLeave(addonName, menuButton)
	GameTooltip:Hide()
end
