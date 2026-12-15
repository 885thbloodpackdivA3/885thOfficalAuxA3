/*
	885th Bloodpack Division - Clone HUD - Pilot Callsigns
	---------------------------------------------------------------
	A pilot (pilot helmet) sets a callsign from the ACE self-interaction
	"Clone HUD > Pilot Callsign..." - e.g. VIPER 1.

	  - It's stored on the unit (public, so joining players get it too)
	    and put back after a respawn.
	  - Other pilots get "VIPER 1 ONLINE - Name (Group)" on their HUD
	    (all friendly pilots, or own squad - "Callsign Notices"); clearing
	    it sends "VIPER 1 OFFLINE".
	  - Pilot HUD: other callsigned pilots get a name tag over their
	    aircraft with range, like a blue force tracker.
	  - Map: the callsign is written next to the pilot (or their aircraft)
	    on the main map and the Clone HUD Tac Map ("Callsigns on Map":
	    everyone, pilots only or off).
	  - The Pilot Datalink (pilotDatalink.sqf) labels a wingman's shots
	    with their callsign.

	Callsigns are 2-16 characters: letters, numbers, spaces and '-', and
	unique among friendlies. Datalink jamming (tier 2+) hides the tags and
	map names. Settings: 885th Clone HUD > 13. Pilot.
*/

BPD_CloneHUD_myCallsign = "";	// this machine's callsign, re-applied after respawn
BPD_CloneHUD_csList = [];	// friendly players with a callsign: [unit, callsign]

BPD_CloneHUD_fnc_csJammed = { (missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2 };

BPD_CloneHUD_fnc_csCanUse = {
	(missionNamespace getVariable ["BPD_CloneHUD_CS", true]) && {call BPD_CloneHUD_fnc_isPilotHelmet}
};

BPD_CloneHUD_fnc_csClean = {
	params ["_t"];
	_t = (toUpper _t) regexReplace ["[^A-Z0-9 \-]", ""];
	_t = ((_t splitString " ") joinString " ") select [0, 16];
	_t
};

BPD_CloneHUD_fnc_csFriendly = {
	params ["_u"];
	((side group player) getFriend (side group _u)) >= 0.6
};

// Set ("" = clear) and tell the other pilots.
BPD_CloneHUD_fnc_csSet = {
	params ["_cs"];
	_cs = [_cs] call BPD_CloneHUD_fnc_csClean;
	private _old = player getVariable ["BPD_CloneHUD_callsign", ""];
	if (_cs isEqualTo _old) exitWith {};
	if (_cs isNotEqualTo "" && {count _cs < 2}) exitWith { hint "Callsign needs at least 2 characters."; };
	if (_cs isNotEqualTo "" && {(allPlayers findIf { _x != player && {(_x getVariable ["BPD_CloneHUD_callsign", ""]) == _cs} && {[_x] call BPD_CloneHUD_fnc_csFriendly} }) > -1}) exitWith {
		hint format ["%1 is already taken.", _cs];
	};
	BPD_CloneHUD_myCallsign = _cs;
	player setVariable ["BPD_CloneHUD_callsign", _cs, true];
	private _to = if ((missionNamespace getVariable ["BPD_CloneHUD_CS_NOTIFY", 0]) == 1) then { units group player } else { side group player };
	if (_cs isNotEqualTo "") then {
		[[player, name player, groupId group player, _cs, true]] remoteExec ["BPD_CloneHUD_fnc_csNotify", _to];
	} else {
		if (_old isNotEqualTo "") then { [[player, name player, groupId group player, _old, false]] remoteExec ["BPD_CloneHUD_fnc_csNotify", _to]; };
	};
	call BPD_CloneHUD_fnc_csRefresh;
};

// Online / offline notice - pilot helmets only.
BPD_CloneHUD_fnc_csNotify = {
	params ["_data"];
	if (!hasInterface) exitWith {};
	_data params ["_u", "_name", "_gid", "_cs", "_online"];
	if !(call BPD_CloneHUD_fnc_isPilotHelmet) exitWith {};
	if (call BPD_CloneHUD_fnc_csJammed) exitWith {};
	private _safe = [_cs] call BPD_CloneHUD_fnc_intelEscape;
	private _line = if (_u == player) then {
		format ["<t color='#6ec6ff' font='PuristaBold'>CALLSIGN %1</t>  %2", ["CLEARED", "SET"] select _online, _safe]
	} else {
		format ["<t color='%1' font='PuristaBold'>%2 %3</t>  <t color='#8aa0a8'>%4 (%5)</t>",
			["#8aa0a8", "#3cb371"] select _online, _safe, ["OFFLINE", "ONLINE"] select _online, [_name] call BPD_CloneHUD_fnc_intelEscape, _gid]
	};
	if (!isNil "BPD_CloneHUD_fnc_hudUp" && {call BPD_CloneHUD_fnc_hudUp}) then {
		[_line, "bpdCs_" + _name, 10] call HUD_fnc_addSystemMessage;
		if (_u != player) then { playSound "click"; };
	} else {
		systemChat format ["[Pilot] %1 %2 - %3", _cs, ["OFFLINE", "ONLINE"] select _online, _name];
	};
	call BPD_CloneHUD_fnc_csRefresh;
};

BPD_CloneHUD_fnc_csRefresh = {
	BPD_CloneHUD_csList = (allPlayers select {
		alive _x && {(_x getVariable ["BPD_CloneHUD_callsign", ""]) isNotEqualTo ""} && {[_x] call BPD_CloneHUD_fnc_csFriendly}
	}) apply { [_x, _x getVariable ["BPD_CloneHUD_callsign", ""]] };
};

// Callsigns per vehicle (two callsigned pilots in one LAAT read "VIPER 1 / VIPER 2").
BPD_CloneHUD_fnc_csByVehicle = {
	private _out = [];
	{
		_x params ["_u", "_cs"];
		private _v = vehicle _u;
		private _i = _out findIf { (_x select 0) isEqualTo _v };
		if (_i < 0) then { _out pushBack [_v, [_cs]]; } else { ((_out select _i) select 1) pushBack _cs; };
	} forEach BPD_CloneHUD_csList;
	_out
};

// Pilot HUD (called from BPD_CloneHUD_fnc_phudDraw): tags over other
// callsigned pilots' aircraft.
BPD_CloneHUD_fnc_csDraw3D = {
	params ["_veh", "_ts", "_font"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_CS", true]) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_CS_HUD", true]) exitWith {};
	if (BPD_CloneHUD_csList isEqualTo [] || {call BPD_CloneHUD_fnc_csJammed}) exitWith {};
	private _range = missionNamespace getVariable ["BPD_CloneHUD_CS_HUD_RANGE", 6000];
	private _c = [0.43, 0.78, 1, 0.9];
	{
		_x params ["_v", "_names"];
		if (_v != _veh && {_v isKindOf "Air"}) then {
			private _d = _veh distance _v;
			if (_d <= _range) then {
				private _dTxt = if (_d >= 1000) then { format ["%1 km", (round (_d / 100)) / 10] } else { format ["%1 m", round _d] };
				drawIcon3D ["\a3\ui_f\data\map\markers\nato\b_air.paa", _c, ASLToAGL ((getPosASLVisual _v) vectorAdd [0, 0, 4]), 0.6, 0.6, 0,
					format ["%1  %2", _names joinString " / ", _dTxt], 0, _ts * 0.7, _font, "center", false];
			};
		};
	} forEach (call BPD_CloneHUD_fnc_csByVehicle);
};

// Map labels (main map + Tac Map), BFT-style.
BPD_CloneHUD_fnc_csMapVisible = {
	if !(missionNamespace getVariable ["BPD_CloneHUD_CS", true]) exitWith {false};
	if (call BPD_CloneHUD_fnc_csJammed) exitWith {false};
	switch (missionNamespace getVariable ["BPD_CloneHUD_CS_MAP", 2]) do {
		case 2: { true };
		case 1: { call BPD_CloneHUD_fnc_isPilotHelmet };
		default { false };
	}
};

BPD_CloneHUD_fnc_csMapDraw = {
	params ["_map"];
	if (BPD_CloneHUD_csList isEqualTo []) exitWith {};
	if !(call BPD_CloneHUD_fnc_csMapVisible) exitWith {};
	{
		_x params ["_v", "_names"];
		private _air = _v isKindOf "Air";
		_map drawIcon [
			["\a3\ui_f\data\map\markers\nato\b_inf.paa", "\a3\ui_f\data\map\markers\nato\b_air.paa"] select _air,
			[0.43, 0.78, 1, 1], getPosASLVisual _v, 20, 20, 0,
			_names joinString " / ", 1, 0.045, "RobotoCondensedBold", "right"];
	} forEach (call BPD_CloneHUD_fnc_csByVehicle);
};

// Set-callsign window.
BPD_CloneHUD_fnc_csDialog = {
	private _parent = findDisplay ([46, 312] select (!isNull findDisplay 312));
	private _d = _parent createDisplay "RscDisplayEmpty";
	if (isNull _d) exitWith {};
	private _mk = {
		params ["_cls", "_p", ["_text", ""]];
		private _c = _d ctrlCreate [_cls, -1];
		_c ctrlSetPosition _p;
		if (_text != "") then { _c ctrlSetText _text; };
		_c ctrlCommit 0;
		_c
	};
	private _x0 = 0.28; private _w = 0.44;
	(["RscText", [_x0, 0.35, _w, 0.25]] call _mk) ctrlSetBackgroundColor [0.04, 0.07, 0.09, 0.94];
	(["RscText", [_x0, 0.35, _w, 0.06], "PILOT CALLSIGN"] call _mk) ctrlSetBackgroundColor [0.1, 0.32, 0.4, 1];
	["RscText", [_x0 + 0.02, 0.42, _w - 0.04, 0.04], "2-16 letters / numbers, e.g. VIPER 1"] call _mk;
	private _edit = ["RscEdit", [_x0 + 0.02, 0.46, _w - 0.04, 0.05], BPD_CloneHUD_myCallsign] call _mk;
	private _set = ["RscButton", [_x0 + 0.02, 0.53, 0.13, 0.05], "SET"] call _mk;
	private _clr = ["RscButton", [_x0 + 0.16, 0.53, 0.13, 0.05], "CLEAR"] call _mk;
	private _cancel = ["RscButton", [_x0 + _w - 0.15, 0.53, 0.13, 0.05], "CANCEL"] call _mk;
	_d setVariable ["bpdEdit", _edit];
	_set ctrlAddEventHandler ["ButtonClick", {
		private _d = ctrlParent (_this select 0);
		private _t = ctrlText (_d getVariable "bpdEdit");
		if (([_t] call BPD_CloneHUD_fnc_csClean) isEqualTo "") exitWith { hint "Type a callsign first."; };
		_d closeDisplay 1;
		[_t] call BPD_CloneHUD_fnc_csSet;
	}];
	_clr ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this select 0)) closeDisplay 1; [""] call BPD_CloneHUD_fnc_csSet; }];
	_cancel ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this select 0)) closeDisplay 2; }];
	ctrlSetFocus _edit;
};

if (hasInterface) then {
	// keep the list fresh + put the callsign back after a respawn
	[] spawn {
		waitUntil { sleep 1; !isNull player };
		while {true} do {
			if (BPD_CloneHUD_myCallsign isNotEqualTo "" && {alive player} && {(player getVariable ["BPD_CloneHUD_callsign", ""]) isEqualTo ""}) then {
				player setVariable ["BPD_CloneHUD_callsign", BPD_CloneHUD_myCallsign, true];
			};
			call BPD_CloneHUD_fnc_csRefresh;
			sleep 2;
		};
	};
	// main map labels
	[] spawn {
		waitUntil { sleep 1; !isNull (findDisplay 12 displayCtrl 51) };
		(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", { [_this select 0] call BPD_CloneHUD_fnc_csMapDraw; }];
	};
};
