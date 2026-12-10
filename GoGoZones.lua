local _

function GoGo_ZoneMapIDMigration()
	local iMapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0
	if not iMapID or iMapID == 0 then return end
	
	local iZoneID = GoGo_Variables.ZoneMapID[iMapID] or 0
	
	if not GoGo_Prefs.MapIDs then
		GoGo_Prefs.MapIDs = {}
	end

	if not GoGo_Prefs.MapIDs[iMapID] then
		if GoGo_Prefs.Zones and GoGo_Prefs.Zones[iZoneID] then
			GoGo_Prefs.MapIDs[iMapID] = GoGo_Prefs.Zones[iZoneID]
		else
			GoGo_Prefs.MapIDs[iMapID] = {}
			GoGo_Prefs.MapIDs[iMapID]["Preferred"] = {}
			GoGo_Prefs.MapIDs[iMapID]["Excluded"] = {}
		end
	end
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
	GoGo_Variables.Player.MapID = (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or 0

	if not IsFlyableArea then
		GoGo_Variables.ZoneExclude.CanFly = false
		GoGo_Variables.NoFlying = true
		GoGo_Variables.ZoneExclude.RestrictedIndoorMounts = IsIndoors()
		return
	end

	local mapID = GoGo_Variables.Player.MapID

	-- Особые старые зоны
	if mapID == 64 then -- Thousand Needles
		GoGo_Variables.ZoneExclude.CanFly = true
		GoGo_Variables.ZoneExclude.ThousandNeedles = false
	elseif mapID == 118 or mapID == 119 or mapID == 120 then -- Icecrown, Sholazar, Storm Peaks
		GoGo_Variables.ZoneExclude.NorthrendLoanedMounts = false
		GoGo_Variables.ZoneExclude.CanFly = true
	elseif mapID == 142 or mapID == 143 or mapID == 144 or mapID == 145 or mapID == 146 then -- The Oculus
		GoGo_Variables.ZoneExclude.TheOculus = false
		GoGo_Variables.ZoneExclude.CanFly = false
	elseif mapID == 244 then -- Tol Barad Peninsula
		GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 601)
		GoGo_Variables.ZoneExclude.CanFly = false
	elseif mapID == 245 then -- Tol Barad
		GoGo_Variables.FilteredMounts = GoGo_FilterMountsOut(GoGo_Variables.FilteredMounts, 600)
		GoGo_Variables.ZoneExclude.CanFly = false
	elseif mapID == 319 or mapID == 320 or mapID == 321 then -- AQ40
		GoGo_Variables.ZoneExclude.CanFly = false
		GoGo_Variables.ZoneExclude.AQ40 = false
	elseif mapID == 325 then -- The Vortex Pinnacle
		GoGo_Variables.ZoneExclude.CanFly = false
		GoGo_Variables.ZoneExclude.UseMountGroup = 500
	elseif mapID == 550 or mapID == 551 or mapID == 552 or mapID == 553 then -- Draenor Nagrand
		GoGo_Variables.ZoneExclude.Draenor_Nagrand = false
		GoGo_Variables.ZoneExclude.CanFly = IsFlyableArea()
	elseif mapID == 628 then -- Legion Dalaran Underbelly
		GoGo_Variables.ZoneExclude.CanFly = false
		if GoGo_Variables.MountDB[220124] then
			GoGo_Variables.MountDB[220124][10002] = 200
			GoGo_Variables.MountDB[220124][7] = true
			GoGo_Variables.MountDB[220124][8] = true
		end
	else
		-- Для всех остальных и современных локаций (Dragonflight, TWW, Midnight и т.д.)
		if IsFlyableArea() then
			GoGo_Variables.ZoneExclude.CanFly = true
		else
			GoGo_Variables.ZoneExclude.CanFly = false
		end
	end

	if IsIndoors() then
		GoGo_Variables.ZoneExclude.RestrictedIndoorMounts = true
	else
		GoGo_Variables.ZoneExclude.RestrictedIndoorMounts = false
	end
end
