/*
	885th AT-RT Sensor Suite - CBA settings (preInit).

	Options > Addon Options > "885th AT-RT Sensors".
	Server settings are synced and can be forced by the server/mission;
	client settings (window, volume) are per player.
	Without CBA, fn_atrtSensorInit.sqf falls back to the same defaults.
*/
if (isNil "CBA_fnc_addSetting") exitWith {};

private _cat = "885th AT-RT Sensors";
private _srv = [_cat, "1. Server"];
private _cli = [_cat, "2. Client"];

// --- Server (synced) ---
["BPD_ATRT_sensorMaxCharges", "SLIDER", ["Charges per AT-RT", "Sensor sweeps an AT-RT holds. Each mode costs 1."], _srv, [1, 20, 5, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_sensorRecharge", "SLIDER", ["Recharge time (s)", "Seconds to restore one charge while ridden. 0 = charges never come back."], _srv, [0, 900, 180, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_scanRange", "SLIDER", ["Scan range (m)", "Scan Mode radius around the AT-RT (enemy infantry)."], _srv, [50, 1000, 300, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_searchRange", "SLIDER", ["Search range (m)", "Search Mode radius around the AT-RT (enemy armor + mines)."], _srv, [50, 1500, 500, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_focusRadius", "SLIDER", ["Focus area radius (m)", "Size of the area Focus Mode sweeps."], _srv, [25, 300, 100, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_focusMaxDist", "SLIDER", ["Focus max distance (m)", "How far away a Focus area can be designated."], _srv, [100, 2000, 800, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_contactTime", "SLIDER", ["Contact mark time (s)", "How long spotted contacts stay marked."], _srv, [10, 300, 60, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_maxContacts", "SLIDER", ["Max contacts per sweep", "Nearest contacts are kept first."], _srv, [10, 150, 60, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_shareMode", "LIST", ["Spot enemies for", "Who else sees the contacts an AT-RT spots."], _srv,
	[[0, 1, 2], ["AT-RT pilot only", "Pilot's squad", "All BLUFOR (pilot's side)"], 1], 1] call CBA_fnc_addSetting;
["BPD_ATRT_shareRadius", "SLIDER", ["Spot share radius (m)", "Only players within this distance of the AT-RT receive spotted contacts. 0 = no limit."], _srv, [0, 5000, 1000, 0], 1] call CBA_fnc_addSetting;
["BPD_ATRT_radarRange", "SLIDER", ["Radar range (m)", "Range of the radar in the sensor window."], _srv, [100, 1500, 500, 0], 1] call CBA_fnc_addSetting;

// --- ARC rangefinder low-level scan (synced) ---
private _arc = [_cat, "3. ARC Rangefinder"];
["BPD_ARC_items", "EDITBOX", ["Rangefinder items", "NVG-slot classnames that enable the ARC scan, comma separated. Child classes count."], _arc, "885th_ARC_Rangefinder", 1] call CBA_fnc_addSetting;
["BPD_ARC_scanRange", "SLIDER", ["Scan distance (m)", "How far ahead the rangefinder scan reaches."], _arc, [75, 100, 100, 0], 1] call CBA_fnc_addSetting;
["BPD_ARC_scanAngle", "SLIDER", ["Scan cone half-angle (deg)", "Degrees either side of where the ARC is looking. 30 = a 60 degree cone."], _arc, [10, 60, 30, 0], 1] call CBA_fnc_addSetting;
["BPD_ARC_scanMaxCharges", "SLIDER", ["Charges per ARC", "Rangefinder scans an ARC holds."], _arc, [1, 10, 3, 0], 1] call CBA_fnc_addSetting;
["BPD_ARC_scanRecharge", "SLIDER", ["Recharge time (s)", "Seconds to restore one rangefinder scan charge. 0 = never."], _arc, [0, 600, 90, 0], 1] call CBA_fnc_addSetting;
["BPD_ARC_requireDown", "CHECKBOX", ["Scan only with finder down", "The rangefinder must be flipped down (N) to scan. The sensor window opens when it is down."], _arc, true, 1] call CBA_fnc_addSetting;
["BPD_ARC_radarRange", "SLIDER", ["Radar range (m)", "Sensor window radar range while the rangefinder is down."], _arc, [75, 500, 150, 0], 1] call CBA_fnc_addSetting;

// --- Client ---
["BPD_ATRT_radarOn", "CHECKBOX", ["Show sensor window", "Show the sensor window when you mount an AT-RT (Ctrl+Shift+4 toggles it)."], _cli, true, 0] call CBA_fnc_addSetting;
["BPD_ATRT_windowScale", "SLIDER", ["Sensor window size", "Scale of the sensor window."], _cli, [0.6, 1.6, 1, 2], 0, {
	if (!isNull (uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull])) then { ["OPEN"] call BPD_fnc_atrtSensorRadar; };
}] call CBA_fnc_addSetting;
["BPD_ATRT_soundVolume", "SLIDER", ["Sensor sound volume", "Volume of the pulse / complete / fail sounds."], _cli, [0, 2, 1, 2], 0] call CBA_fnc_addSetting;
["BPD_ATRT_shareMessages", "CHECKBOX", ["Show shared-contact messages", "System chat line when another AT-RT shares contacts with you."], _cli, true, 0] call CBA_fnc_addSetting;
