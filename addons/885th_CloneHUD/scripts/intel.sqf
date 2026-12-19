/*
	885th Bloodpack Division - Clone HUD - Intel (spotting pings + broadcasts)
	---------------------------------------------------------------
	SPOTTING PINGS (keybind "Spot / Ping Target", default Shift+T)
	  Aim at something and press the key. Whoever is in scope (own squad,
	  or friendlies in range - "8. Intel" settings) gets:
	    - a HUD line, e.g. "CONTACT  3x Infantry - 320m NE - Red Team 2"
	      (distance / bearing worked out from EACH receiver's position)
	    - a 3D marker where it was spotted, fading after a few seconds.
	  The marker stays where the target WAS - it doesn't follow it, so it
	  is a callout, not a wallhack. Aim at ground/structures for a plain
	  "MARK" ping. One active ping per sender; pinging again replaces it.
	  Sender needs a booted Clone HUD; receivers see pings on their HUD.

	INTEL BROADCASTS (ACE self-interaction "Clone HUD > Send Intel",
	  ZEN Zeus module "885th Clone HUD > Send HUD Intel")
	  A short typed message (INTEL / PRIORITY / OBJECTIVE) to your squad
	  or all friendlies - from Zeus: a side, everyone, or one unit's
	  squad - with an optional marker (your aim point, or where the Zeus
	  module was placed). Shown as a priority HUD line; players without a
	  booted HUD get it in chat + a hint instead. Who may send: squad
	  leaders + Zeus (or everyone - server setting). Yellow fireteam
	  troopers can send too, to every player squad in the mission
	  (BPD_CloneHUD_INTEL_YELLOW). Zeus can pick any single player squad,
	  and any sender can narrow it to one fireteam colour (each receiver
	  checks its own assignedTeam).
	- Complete / clear: Zeus with the "Complete HUD Objective" module (any
	  active intel), squad leads with "Clone HUD > Complete / Clear
	  Intel..." (intel that reached them). Same window, same result.

	  "Clone HUD > Intel Log" lists the last 10 pings / intel received.

	Everything is sent with remoteExec to the clients in scope only and
	carries plain data (no code). Receivers filter by range themselves.
*/

BPD_CloneHUD_intelMarkers = createHashMap; // key -> [posASL, icon, rgba, label, expiry(diag_tickTime)]
BPD_CloneHUD_intelLog = [];
BPD_CloneHUD_pingNext = 0;

BPD_CloneHUD_intelTypes = [
	// label, color hex, rgba, icon, sound
	["INTEL",     "#6ec6ff", [0.43, 0.78, 1, 0.95],   "\A3\ui_f\data\map\markers\military\unknown_CA.paa",   "typing_1"],
	["PRIORITY",  "#ff8c1a", [1, 0.55, 0.1, 0.95],    "\A3\ui_f\data\map\markers\military\warning_CA.paa",   "threat_detector"],
	["OBJECTIVE", "#3cb371", [0.24, 0.7, 0.44, 0.95], "\A3\ui_f\data\map\markers\military\objective_CA.paa", "typing_1"],
	// added last so the type index other clients send stays the same
	["ENEMY",     "#ff3b30", [1, 0.23, 0.19, 0.95],   "\A3\ui_f\data\map\markers\military\destroy_CA.paa",   "threat_detector"]
];

BPD_CloneHUD_fnc_hudUp = {
	(missionNamespace getVariable ["HUD_hasHelmet", false])
	&& {player getVariable ["HUD_bootComplete", false]}
	&& {missionNamespace getVariable ["HUD_systemMessageAllowed", false]}
};

// Make user text safe for structured text.
BPD_CloneHUD_fnc_intelEscape = {
	params ["_t"];
	((((_t select [0, 160]) regexReplace ["&", "&amp;"]) regexReplace ["<", "&lt;"]) regexReplace [">", "&gt;"])
};

BPD_CloneHUD_fnc_bearingText = {
	params ["_posASL"];
	private _d = round ((getPosASL player) distance2D _posASL);
	private _card = ["N","NE","E","SE","S","SW","W","NW"] select (round ((player getDir (ASLToAGL _posASL)) / 45) mod 8);
	format ["%1m %2", _d, _card]
};

BPD_CloneHUD_fnc_intelLogAdd = {
	params ["_line"];
	BPD_CloneHUD_intelLog pushBack [daytime, _line];
	if (count BPD_CloneHUD_intelLog > 10) then { BPD_CloneHUD_intelLog deleteAt 0; };
	if (!isNil "BPD_CloneHUD_fnc_intelLogRender") then { call BPD_CloneHUD_fnc_intelLogRender; };
};

// ---- Intel Log panel (HUD element, layout key INTEL) ----
// Opened from the ACE menu or its keybind; stays up for "Intel Log Time"
// seconds (0 = until opened again), refreshes when new intel arrives.
BPD_CloneHUD_intelLogUntil = -1;

BPD_CloneHUD_fnc_intelLogCreate = {
	private _disp = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _disp) exitWith {};
	private _c = _disp ctrlCreate ["RscStructuredText", 27710];
	_c ctrlSetBackgroundColor [0.02, 0.05, 0.07, 0.55];
	_c ctrlShow false;
	_c ctrlCommit 0;
	uiNamespace setVariable ["BPD_CloneHUD_intelLogCtrl", _c];
	call BPD_CloneHUD_fnc_intelLogLayout;
};

BPD_CloneHUD_fnc_intelLogLayout = {
	private _c = uiNamespace getVariable ["BPD_CloneHUD_intelLogCtrl", controlNull];
	if (isNull _c) exitWith {};
	private _s = ["INTEL"] call BPD_CloneHUD_fnc_layoutScale;
	private _w = 0.3 * safezoneW * _s;
	private _h = 0.26 * safezoneH * _s;
	(["INTEL", _w, _h] call BPD_CloneHUD_fnc_layoutPos) params ["_px", "_py"];
	_c ctrlSetPosition [_px, _py, _w, _h];
	_c ctrlSetFontHeight (0.022 * safezoneH * _s);
	_c ctrlCommit 0;
};

BPD_CloneHUD_fnc_intelLogRender = {
	private _c = uiNamespace getVariable ["BPD_CloneHUD_intelLogCtrl", controlNull];
	if (isNull _c) exitWith {};
	private _open = BPD_CloneHUD_intelLogUntil > diag_tickTime && {call BPD_CloneHUD_fnc_hudUp};
	if (!_open) exitWith { _c ctrlShow false; };
	private _lines = BPD_CloneHUD_intelLog apply {
		format ["<t color='#8aa0a8'>%1</t>  %2", [_x select 0, "HH:MM"] call BIS_fnc_timeToString, _x select 1]
	};
	reverse _lines;
	if (count _lines == 0) then { _lines = ["<t color='#8aa0a8'>No intel received yet.</t>"]; };
	_c ctrlSetStructuredText parseText format [
		"<t font='PuristaBold' color='#6ec6ff'>INTEL LOG</t><br/><t align='left' font='PuristaMedium'>%1</t>",
		_lines joinString "<br/>"
	];
	_c ctrlShow true;
};

// ACE "Intel Log" / keybind: open, or close if it's already open.
BPD_CloneHUD_fnc_intelShowLog = {
	if (BPD_CloneHUD_intelLogUntil > diag_tickTime) then {
		BPD_CloneHUD_intelLogUntil = -1;
	} else {
		private _t = missionNamespace getVariable ["BPD_CloneHUD_INTEL_LOG_TIME", 15];
		BPD_CloneHUD_intelLogUntil = diag_tickTime + ([_t, 1e9] select (_t <= 0));
		if !(call BPD_CloneHUD_fnc_hudUp) then { systemChat "[Clone HUD] Intel Log needs the HUD up."; };
	};
	call BPD_CloneHUD_fnc_intelLogRender;
	true
};

// Label the receiver uses for the sender: fireteam label for own squad
// ("Red Team 2"), otherwise "Name (Group)".
BPD_CloneHUD_fnc_senderLabel = {
	params ["_sender", "_name", "_groupId"];
	if (!isNull _sender && {group _sender == group player}) then {
		private _tl = _sender getVariable ["BPD_CloneHUD_teamLabel", []];
		if (count _tl == 2) exitWith { _tl select 0 };
		_name
	} else {
		format ["%1 (%2)", _name, _groupId]
	};
};

// How far a ping / Send Intel aim ray reaches (server setting, engine cap 5 km).
BPD_CloneHUD_fnc_markRange = {
	(missionNamespace getVariable ["BPD_CloneHUD_MARK_RANGE", 5000]) min 5000 max 100
};
// Second object the aim ray skips: the drone you're looking through (UAV
// terminal), so the ray doesn't stop on the drone's own hull.
BPD_CloneHUD_fnc_markIgnore2 = {
	[objNull, cameraOn] select (cameraOn != vehicle player)
};

// ------------------------------------------------------------
//  Spotting pings
// ------------------------------------------------------------
BPD_CloneHUD_fnc_pingSend = {
	if !(missionNamespace getVariable ["BPD_CloneHUD_PING_ENABLED", true]) exitWith { systemChat "[Clone HUD] Pings are turned off (8. Intel settings)."; true };
	if !(call BPD_CloneHUD_fnc_hudUp) exitWith { systemChat "[Clone HUD] Ping needs the HUD up."; true };
	if (diag_tickTime < BPD_CloneHUD_pingNext) exitWith {true};
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {
		["<t color='#ff3b30'>DATALINK JAMMED</t> - ping not sent", "bpdPingFail", 3] call HUD_fnc_addSystemMessage;
		playSound "glitch_short";
		true
	};
	BPD_CloneHUD_pingNext = diag_tickTime + 1.5;

	private _range = call BPD_CloneHUD_fnc_markRange;
	private _start = AGLToASL (positionCameraToWorld [0, 0, 0]);
	private _end = AGLToASL (positionCameraToWorld [0, 0, _range]);
	private _hits = lineIntersectsSurfaces [_start, _end, vehicle player, call BPD_CloneHUD_fnc_markIgnore2, true, 1, "VIEW", "FIRE"];
	private _obj = objNull;
	private _pos = [];
	if (count _hits > 0) then {
		(_hits select 0) params ["_hPos", "", "_hObj", "_hParent"];
		_pos = _hPos;
		_obj = [_hObj, _hParent] select (!isNull _hParent);
	};
	// aiming close to a unit counts even if the ray slipped past it
	private _ct = cursorTarget;
	if (!isNull _ct && {alive _ct} && {_ct isKindOf "AllVehicles"} && {(isNull _obj) || {!(_obj isKindOf "AllVehicles")}} && {(positionCameraToWorld [0, 0, 0]) distance _ct < _range}) then {
		_obj = _ct;
		_pos = AGLToASL (_ct modelToWorld [0, 0, 1]);
	};
	if (_pos isEqualTo []) exitWith { ["Nothing to ping (out of range).", "bpdPingFail", 2] call HUD_fnc_addSystemMessage; true };

	private _kind = "MARK";
	private _desc = "Position";
	if (!isNull _obj && {alive _obj} && {_obj isKindOf "AllVehicles"}) then {
		_obj = vehicle _obj;
		private _sideObj = side group _obj;
		if (_obj isKindOf "CAManBase") then {
			private _n = { alive _x && {side group _x == _sideObj} } count (_obj nearEntities ["CAManBase", 20]);
			_desc = if (_n > 1) then { format ["%1x Infantry", _n] } else { "Infantry" };
		} else {
			_desc = getText (configOf _obj >> "displayName");
			if (count crew _obj == 0) then { _sideObj = civilian; _desc = _desc + " (empty)"; };
		};
		_kind = switch (true) do {
			case (_sideObj == civilian): { "CIVILIAN" };
			case ((side group player) getFriend _sideObj < 0.6): { "CONTACT" };
			default { "FRIENDLY" };
		};
		_pos = AGLToASL (_obj modelToWorld [0, 0, [1.2, 2] select !(_obj isKindOf "CAManBase")]);
	};

	private _scope = missionNamespace getVariable ["BPD_CloneHUD_PING_SCOPE", 0];
	private _target = [group player, side group player] select (_scope == 1);
	[[player, name player, groupId group player, _kind, _desc, _pos]] remoteExec ["BPD_CloneHUD_fnc_pingReceive", _target];
	true
};

BPD_CloneHUD_fnc_pingReceive = {
	params ["_data"];
	if (!hasInterface) exitWith {};
	_data params ["_sender", "_name", "_groupId", "_kind", "_desc", "_pos"];
	if !(call BPD_CloneHUD_fnc_hudUp) exitWith {};
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {}; // datalink jammed
	// "All friendlies in range": own squad always gets it; everyone else by
	// distance to the sender (default) or to the pinged spot (old behaviour).
	if ((missionNamespace getVariable ["BPD_CloneHUD_PING_SCOPE", 0]) == 1
		&& {_sender != player}
		&& {isNull _sender || {group _sender != group player}}
		&& {
			private _ref = if ((missionNamespace getVariable ["BPD_CloneHUD_PING_RANGE_FROM", 0]) == 0 && {!isNull _sender}) then { getPosASL _sender } else { _pos };
			(getPosASL player) distance _ref > (missionNamespace getVariable ["BPD_CloneHUD_PING_RANGE", 800])
		}) exitWith {};

	private _style = switch (_kind) do {
		case "CONTACT":  { ["#ff5a4a", [1, 0.35, 0.29, 0.95], "\A3\ui_f\data\map\markers\military\destroy_CA.paa"] };
		case "FRIENDLY": { ["#6ec6ff", [0.43, 0.78, 1, 0.95],  "\A3\ui_f\data\map\markers\military\dot_CA.paa"] };
		case "CIVILIAN": { ["#ffd23f", [1, 0.82, 0.25, 0.95],  "\A3\ui_f\data\map\markers\military\dot_CA.paa"] };
		default          { ["#ebf0f2", [0.92, 0.94, 0.95, 0.95], "\A3\ui_f\data\map\markers\military\flag_CA.paa"] };
	};
	_style params ["_hex", "_rgba", "_icon"];
	private _who = [_sender, _name, _groupId] call BPD_CloneHUD_fnc_senderLabel;
	private _line = format ["<t color='%1'>%2</t>  %3 - %4 - %5", _hex, _kind, _desc, [_pos] call BPD_CloneHUD_fnc_bearingText, _who];
	[_line, "bpdPing_" + _name, 8] call HUD_fnc_addSystemMessage;
	[_line] call BPD_CloneHUD_fnc_intelLogAdd;
	playSound (["click", "threat_detector"] select (_kind == "CONTACT"));

	private _dur = missionNamespace getVariable ["BPD_CloneHUD_PING_DURATION", 20];
	BPD_CloneHUD_intelMarkers set ["ping_" + _name, [_pos, _icon, _rgba, format ["%1 %2", _kind, _desc], diag_tickTime + _dur]];

	// main map marker (per player), one per sender - a new ping replaces it.
	// Cleared by the map-marker expiry loop below.
	if (missionNamespace getVariable ["BPD_CloneHUD_PING_MAP", true]) then {
		private _key = "ping_" + _name;
		private _old = BPD_CloneHUD_intelMapMarkers getOrDefault [_key, []];
		if (_old isNotEqualTo []) then { deleteMarkerLocal (_old select 0); };
		(switch (_kind) do {
			case "CONTACT":  { ["hd_destroy", "ColorRed"] };
			case "FRIENDLY": { ["hd_dot", "ColorBlue"] };
			case "CIVILIAN": { ["hd_dot", "ColorYellow"] };
			default          { ["hd_flag", "ColorWhite"] };
		}) params ["_mType", "_mCol"];
		private _mk = createMarkerLocal ["bpdPing_" + _name, ASLToAGL _pos];
		_mk setMarkerTypeLocal _mType;
		_mk setMarkerColorLocal _mCol;
		_mk setMarkerTextLocal format ["%1 %2 (%3, %4)", _kind, _desc select [0, 32], _name, [daytime, "HH:MM"] call BIS_fnc_timeToString];
		BPD_CloneHUD_intelMapMarkers set [_key, [_mk, diag_tickTime + (missionNamespace getVariable ["BPD_CloneHUD_PING_MAP_TIME", 90])]];
	};
};

// ------------------------------------------------------------
//  Intel broadcasts
// ------------------------------------------------------------
// Yellow fireteam = intel relay: mission-wide sending (server setting)
BPD_CloneHUD_fnc_isIntelRelay = {
	(missionNamespace getVariable ["BPD_CloneHUD_INTEL_YELLOW", true]) && {assignedTeam player == "YELLOW"}
};

BPD_CloneHUD_fnc_canSendIntel = {
	if ((missionNamespace getVariable ["BPD_CloneHUD_INTEL_SENDERS", 0]) == 1) exitWith {true};
	(leader group player == player) || {!isNull (getAssignedCuratorLogic player)} || {call BPD_CloneHUD_fnc_isIntelRelay}
};

// Every group with at least one player in it, optionally only sides
// friendly to _side.
BPD_CloneHUD_fnc_playerGroups = {
	params [["_side", sideUnknown]];
	allGroups select {
		private _g = _x;
		(units _g) findIf { isPlayer _x } > -1
		&& {_side isEqualTo sideUnknown || {_side getFriend (side _g) >= 0.6}}
	}
};

// Shared clock for marker lifetimes / the active-intel list (server time
// in MP so every machine agrees, mission time in SP).
BPD_CloneHUD_fnc_intelNow = { [time, serverTime] select isMultiplayer };

// Marker lifetimes the send window offers (seconds). -1 = the server
// default (Intel Marker Time), 0 = until Zeus completes / removes it.
BPD_CloneHUD_intelDurations = [
	["Default", -1], ["1 min", 60], ["5 min", 300], ["15 min", 900],
	["30 min", 1800], ["1 hour", 3600], ["Until completed / removed", 0]
];

// Map marker look per intel type: [marker type, colour]
BPD_CloneHUD_intelMapStyle = [
	["hd_unknown", "ColorBlue"],
	["hd_warning", "ColorOrange"],
	["hd_objective", "ColorGreen"],
	["hd_destroy", "ColorRed"]
];

BPD_CloneHUD_intelReceived = createHashMap;	// id -> [type, text, label, markPos] (what this client got)
BPD_CloneHUD_intelMapMarkers = createHashMap;	// id -> [marker name, local expiry (diag_tickTime, -1 = none)]

// Active intel with a marker, shared with everyone (Zeus lists it in the
// Complete / Remove module): [id, type, text, markPos, expiresAt (intelNow, -1 none), fromName]
BPD_CloneHUD_fnc_intelActive = {
	private _now = call BPD_CloneHUD_fnc_intelNow;
	(missionNamespace getVariable ["BPD_CloneHUD_intelActiveList", []]) select { (_x select 4) < 0 || {(_x select 4) > _now} }
};
BPD_CloneHUD_fnc_intelActiveSet = {
	params ["_add", "_removeId"];
	private _list = call BPD_CloneHUD_fnc_intelActive;	// also drops expired entries
	if (_removeId isNotEqualTo "") then { _list = _list select { (_x select 0) != _removeId }; };
	if (_add isNotEqualTo []) then { _list pushBack _add; };
	missionNamespace setVariable ["BPD_CloneHUD_intelActiveList", _list, true];
};

// _team: "" = everyone reached, or "RED" / "GREEN" / "BLUE" / "YELLOW" /
// "MAIN" (white) = only that fireteam (each receiver checks its own team).
// _duration: marker lifetime in s (-1 default, 0 until completed / removed).
// _onMap: also put it on the map.
BPD_CloneHUD_fnc_intelSend = {
	params ["_type", "_text", "_target", "_markPos", "_fromName", "_fromGroup", ["_team", ""], ["_duration", -1], ["_onMap", true]];
	if (_text isEqualTo "") exitWith { hint "Type a message first."; };
	if (_target isEqualTo []) exitWith { hint "Nobody to send it to."; };
	private _id = format ["%1_%2", _fromName, round (diag_tickTime * 100)];
	if (_duration < 0) then { _duration = missionNamespace getVariable ["BPD_CloneHUD_INTEL_MARKER_TIME", 120]; };
	_text = _text select [0, 160];
	if !(_markPos isEqualTo []) then {
		private _exp = if (_duration == 0) then {-1} else { (call BPD_CloneHUD_fnc_intelNow) + _duration };
		[[_id, _type, _text, _markPos, _exp, _fromName], ""] call BPD_CloneHUD_fnc_intelActiveSet;
	};
	[[_type, _text, _fromName, _fromGroup, _markPos, _id, _team, _duration, _onMap]] remoteExec ["BPD_CloneHUD_fnc_intelReceive", _target];
};

BPD_CloneHUD_fnc_intelReceive = {
	params ["_data"];
	if (!hasInterface) exitWith {};
	_data params ["_type", "_text", "_fromName", "_fromGroup", "_markPos", "_id", ["_team", ""], ["_duration", -1], ["_onMap", true]];
	if (_team isNotEqualTo "" && {assignedTeam player != _team}) exitWith {};
	// datalink jammed: the broadcast never arrives (a short note says so)
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {
		if (call BPD_CloneHUD_fnc_hudUp) then {
			["<t color='#ff3b30'>INCOMING INTEL LOST</t> - jamming", "bpdIntelLost", 5] call HUD_fnc_addSystemMessage;
		};
	};
	if (_duration < 0) then { _duration = missionNamespace getVariable ["BPD_CloneHUD_INTEL_MARKER_TIME", 120]; };
	(BPD_CloneHUD_intelTypes param [_type, BPD_CloneHUD_intelTypes select 0]) params ["_label", "_hex", "_rgba", "_icon", "_sound"];
	private _safe = [_text] call BPD_CloneHUD_fnc_intelEscape;
	private _from = if (_fromGroup isEqualTo "") then {_fromName} else { format ["%1 (%2)", _fromName, _fromGroup] };
	private _where = if (_markPos isEqualTo []) then {""} else {
		format [" - grid %1, %2", mapGridPosition (ASLToAGL _markPos), [_markPos] call BPD_CloneHUD_fnc_bearingText]
	};
	if (_team isNotEqualTo "") then {
		_label = _label + " " + (["WHITE", _team] select (_team != "MAIN")) + " TEAM";
	};
	private _line = format ["<t color='%1' font='PuristaBold'>%2</t>  %3<t color='#8aa0a8'>%4 - %5</t>", _hex, _label, _safe, _where, _from];
	[_line] call BPD_CloneHUD_fnc_intelLogAdd;
	playSound _sound;
	BPD_CloneHUD_intelReceived set [_id, [_type, _text, _label, _markPos]];

	if !(_markPos isEqualTo []) then {
		private _exp = if (_duration == 0) then {1e10} else { diag_tickTime + _duration };
		// 3D marker (drawn while the HUD is up, so it's there once you boot)
		BPD_CloneHUD_intelMarkers set ["intel_" + _id, [_markPos, _icon, _rgba, _label, _exp]];
		// map marker
		if (_onMap && {missionNamespace getVariable ["BPD_CloneHUD_INTEL_MAP", true]}) then {
			(BPD_CloneHUD_intelMapStyle param [_type, BPD_CloneHUD_intelMapStyle select 0]) params ["_mType", "_mCol"];
			private _mk = createMarkerLocal ["bpdIntel_" + _id, ASLToAGL _markPos];
			_mk setMarkerTypeLocal _mType;
			_mk setMarkerColorLocal _mCol;
			_mk setMarkerTextLocal format ["%1: %2", _label, _text select [0, 48]];
			BPD_CloneHUD_intelMapMarkers set [_id, [_mk, [diag_tickTime + _duration, -1] select (_duration == 0)]];
		};
	};

	if (call BPD_CloneHUD_fnc_hudUp) then {
		[_line, "bpdIntel_" + _id, missionNamespace getVariable ["BPD_CloneHUD_INTEL_MSG_TIME", 20]] call HUD_fnc_addSystemMessage;
	} else {
		// no visor HUD: still get the intel
		systemChat format ["[%1] %2%3 - %4", _label, _text, _where, _from];
		hint parseText _line;
	};
};

// Objective complete / intel removed - sent to everyone; only clients that
// got that intel react. _complete: true = OBJECTIVE COMPLETE fanfare,
// false = just clear it quietly.
BPD_CloneHUD_fnc_intelResolve = {
	params ["_id", ["_complete", true], ["_by", ""]];
	if (!hasInterface) exitWith {};
	private _got = BPD_CloneHUD_intelReceived getOrDefault [_id, []];
	if (_got isEqualTo []) exitWith {};
	_got params ["_type", "_text", "_label", "_markPos"];
	BPD_CloneHUD_intelReceived deleteAt _id;
	private _keep = missionNamespace getVariable ["BPD_CloneHUD_OBJ_DONE_TIME", 60];
	private _mm = BPD_CloneHUD_intelMapMarkers getOrDefault [_id, []];

	if (!_complete) exitWith {
		BPD_CloneHUD_intelMarkers deleteAt ("intel_" + _id);
		if (_mm isNotEqualTo []) then { deleteMarkerLocal (_mm select 0); BPD_CloneHUD_intelMapMarkers deleteAt _id; };
		if (call BPD_CloneHUD_fnc_hudUp) then {
			[format ["<t color='#8aa0a8'>%1 CLEARED</t>  %2", _label, [_text select [0, 60]] call BPD_CloneHUD_fnc_intelEscape], "bpdIntelClr_" + _id, 8] call HUD_fnc_addSystemMessage;
		};
	};

	private _safe = [_text] call BPD_CloneHUD_fnc_intelEscape;
	private _what = switch (_type) do { case 2: {"OBJECTIVE COMPLETE"}; case 3: {"THREAT NEUTRALISED"}; default {"INTEL RESOLVED"}; };
	private _line = format ["<t color='#3cb371' font='PuristaBold'>%1</t>  %2%3", _what, _safe, (if (_by isEqualTo "") then {""} else { format ["<t color='#8aa0a8'> - %1</t>", _by] })];
	[_line] call BPD_CloneHUD_fnc_intelLogAdd;
	// the 3D marker turns green and reads COMPLETE for a while
	if !(_markPos isEqualTo []) then {
		BPD_CloneHUD_intelMarkers set ["intel_" + _id, [_markPos, "\A3\ui_f\data\map\markers\military\objective_CA.paa", [0.24, 0.85, 0.44, 0.95], "COMPLETE", diag_tickTime + (_keep min 30)]];
	};
	// the map marker goes grey with a tick, then clears
	if (_mm isNotEqualTo []) then {
		private _mk = _mm select 0;
		_mk setMarkerColorLocal "ColorGrey";
		_mk setMarkerTextLocal format ["COMPLETE: %1", _text select [0, 44]];
		_mm set [1, [diag_tickTime + _keep, -1] select (_keep <= 0)];
	};
	if (call BPD_CloneHUD_fnc_hudUp) then {
		[_line, "bpdIntelDone_" + _id, missionNamespace getVariable ["BPD_CloneHUD_INTEL_MSG_TIME", 20]] call HUD_fnc_addSystemMessage;
	};
	// the game's own task-complete card + sound
	if (missionNamespace getVariable ["BPD_CloneHUD_OBJ_NOTIFY", true]) then {
		["TaskSucceeded", ["", ((switch (_type) do { case 2: {""}; case 3: {"Threat neutralised: "}; default {"Intel resolved: "}; })) + (_text select [0, 80])]] call BIS_fnc_showNotification;
	} else {
		playSound "BPD_CloneHUD_logBell";
	};
};

// Squad leads can complete / clear intel too, from the Clone HUD ACE menu -
// the same window, but only intel that reached them (not other squads').
BPD_CloneHUD_fnc_canResolveIntel = {
	(leader group player == player) || {!isNull (getAssignedCuratorLogic player)}
};
BPD_CloneHUD_fnc_intelResolvable = {
	private _all = call BPD_CloneHUD_fnc_intelActive;
	if (!isNull (getAssignedCuratorLogic player)) exitWith {_all};
	_all select { (_x select 0) in BPD_CloneHUD_intelReceived }
};

// Zeus (ZEN module) or a squad lead (_lead): complete or remove an active
// objective / intel. Lists it nearest to _pos first (module position, or
// the lead's own position).
BPD_CloneHUD_fnc_intelResolveDialog = {
	params [["_pos", []], ["_lead", false]];
	private _list = if (_lead) then { call BPD_CloneHUD_fnc_intelResolvable } else { call BPD_CloneHUD_fnc_intelActive };
	if (_list isEqualTo []) exitWith { ["No active objectives or intel markers.", "bpdResolveNone", 4] call HUD_fnc_addSystemMessage; systemChat "[Clone HUD] No active objectives or intel markers."; };
	if (_pos isNotEqualTo []) then {
		_list = _list apply { [(_x select 3) distance2D _pos, _x] };
		_list sort true;
		_list = _list apply { _x select 1 };
	};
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
	private _x0 = 0.18; private _w = 0.64;
	(["RscText", [_x0, 0.3, _w, 0.34]] call _mk) ctrlSetBackgroundColor [0.04, 0.07, 0.09, 0.94];
	(["RscText", [_x0, 0.3, _w, 0.06], format ["COMPLETE OBJECTIVE / CLEAR INTEL (%1)", ["ZEUS", "SQUAD LEAD"] select _lead]] call _mk) ctrlSetBackgroundColor [0.1, 0.4, 0.22, 1];
	["RscText", [_x0 + 0.02, 0.38, 0.4, 0.04], "Objective / intel (nearest first)"] call _mk;
	private _combo = ["RscCombo", [_x0 + 0.02, 0.42, _w - 0.04, 0.045]] call _mk;
	private _now = call BPD_CloneHUD_fnc_intelNow;
	{
		_x params ["", "_type", "_text", "_mpos", "_exp"];
		private _left = if (_exp < 0) then {"no time limit"} else { format ["%1 min left", ceil ((_exp - _now) / 60)] };
		_combo lbAdd format ["%1: %2  (grid %3, %4)", (BPD_CloneHUD_intelTypes param [_type, ["INTEL"]]) select 0, _text select [0, 50], mapGridPosition (ASLToAGL _mpos), _left];
	} forEach _list;
	_combo lbSetCurSel 0;
	["RscText", [_x0 + 0.02, 0.48, _w - 0.04, 0.05], "Complete: green COMPLETE marker + task card for everyone who got it. Clear: just remove it."] call _mk;
	private _done = ["RscButton", [_x0 + 0.02, 0.57, 0.18, 0.05], "COMPLETE"] call _mk;
	private _clear = ["RscButton", [_x0 + 0.22, 0.57, 0.18, 0.05], "CLEAR"] call _mk;
	private _cancel = ["RscButton", [_x0 + _w - 0.16, 0.57, 0.14, 0.05], "CANCEL"] call _mk;
	// credited as COMMAND for Zeus, by name + squad for a lead
	_d setVariable ["bpd", [_combo, _list, ["COMMAND", format ["%1 (%2)", name player, groupId group player]] select _lead]];
	private _act = {
		params ["_btn", "_complete"];
		private _d = ctrlParent _btn;
		(_d getVariable "bpd") params ["_combo", "_list", "_by"];
		private _e = _list param [0 max lbCurSel _combo, []];
		if (_e isEqualTo []) exitWith {};
		[[], _e select 0] call BPD_CloneHUD_fnc_intelActiveSet;
		[_e select 0, _complete, _by] remoteExec ["BPD_CloneHUD_fnc_intelResolve", 0];
		_d closeDisplay 1;
	};
	_d setVariable ["bpdAct", _act];
	_done ctrlAddEventHandler ["ButtonClick", { params ["_b"]; [_b, true] call ((ctrlParent _b) getVariable "bpdAct"); }];
	_clear ctrlAddEventHandler ["ButtonClick", { params ["_b"]; [_b, false] call ((ctrlParent _b) getVariable "bpdAct"); }];
	_cancel ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this select 0)) closeDisplay 2; }];
};

// Send-intel window. _markPos: ASL position for the optional marker
// (aim point for players, module position for Zeus). _zeusObj: the
// unit the Zeus module was placed on, if any.
BPD_CloneHUD_fnc_intelDialog = {
	params [["_markPos", []], ["_zeus", false], ["_zeusObj", objNull]];
	private _parent = findDisplay ([46, 312] select (!isNull findDisplay 312));
	private _d = _parent createDisplay "RscDisplayEmpty";
	if (isNull _d) exitWith {};

	private _mk = {
		params ["_cls", "_pos", ["_text", ""]];
		private _c = _d ctrlCreate [_cls, -1];
		_c ctrlSetPosition _pos;
		if (_text != "") then { _c ctrlSetText _text; };
		_c ctrlCommit 0;
		_c
	};
	private _x0 = 0.18; private _w = 0.64;
	private _bg = ["RscText", [_x0, 0.16, _w, 0.7]] call _mk;
	_bg ctrlSetBackgroundColor [0.04, 0.07, 0.09, 0.94];
	private _title = ["RscText", [_x0, 0.16, _w, 0.06], (["SEND INTEL", "SEND INTEL (ZEUS)"] select _zeus)] call _mk;
	_title ctrlSetBackgroundColor [0.1, 0.32, 0.4, 1];
	["RscText", [_x0 + 0.02, 0.24, 0.3, 0.04], "Message"] call _mk;
	private _edit = ["RscEdit", [_x0 + 0.02, 0.28, _w - 0.04, 0.05]] call _mk;
	["RscText", [_x0 + 0.02, 0.35, 0.3, 0.04], "Send to"] call _mk;
	private _toCombo = ["RscCombo", [_x0 + 0.02, 0.39, 0.29, 0.045]] call _mk;
	["RscText", [_x0 + 0.33, 0.35, 0.3, 0.04], "Type"] call _mk;
	private _typeCombo = ["RscCombo", [_x0 + 0.33, 0.39, 0.29, 0.045]] call _mk;
	["RscText", [_x0 + 0.02, 0.45, 0.3, 0.04], "Fireteam"] call _mk;
	private _teamCombo = ["RscCombo", [_x0 + 0.02, 0.49, 0.29, 0.045]] call _mk;
	["RscText", [_x0 + 0.33, 0.45, 0.3, 0.04], "Marker stays"] call _mk;
	private _durCombo = ["RscCombo", [_x0 + 0.33, 0.49, 0.29, 0.045]] call _mk;
	private _cb = ["RscCheckBox", [_x0 + 0.02, 0.56, 0.04, 0.05]] call _mk;
	["RscText", [_x0 + 0.07, 0.56, 0.55, 0.05], (if (_markPos isEqualTo []) then {"No marker position available"} else {
		format ["Place a marker at %1 (grid %2)", ["my aim point", "the module position"] select _zeus, mapGridPosition (ASLToAGL _markPos)]
	})] call _mk;
	private _cbMap = ["RscCheckBox", [_x0 + 0.02, 0.62, 0.04, 0.05]] call _mk;
	["RscText", [_x0 + 0.07, 0.62, 0.55, 0.05], "Also mark it on the map"] call _mk;
	["RscText", [_x0 + 0.02, 0.69, _w - 0.04, 0.05], "Objectives stay until Zeus completes them with 'Complete HUD Objective' when set to Until completed."] call _mk;
	private _send = ["RscButton", [_x0 + _w - 0.32, 0.78, 0.14, 0.05], "SEND"] call _mk;
	private _cancel = ["RscButton", [_x0 + _w - 0.16, 0.78, 0.14, 0.05], "CANCEL"] call _mk;

	private _targets = [];
	private _add = { params ["_n", "_t"]; _toCombo lbAdd _n; _targets pushBack _t; };
	if (_zeus) then {
		{ _x call _add; } forEach [["BLUFOR", west], ["OPFOR", east], ["Independent", resistance], ["Everyone", 0], ["All player squads", [] call BPD_CloneHUD_fnc_playerGroups]];
		// every player squad on its own, so Zeus can give each team its own intel
		private _sel = 0;
		{
			private _g = _x;
			[format ["Squad: %1 (%2, %3 players)", groupId _g, side _g, { isPlayer _x } count units _g], _g] call _add;
			if (!isNull _zeusObj && {group _zeusObj == _g}) then { _sel = count _targets - 1; };
		} forEach ([] call BPD_CloneHUD_fnc_playerGroups);
		// placed on an AI unit's squad that isn't a player squad
		if (_sel == 0 && {!isNull _zeusObj} && {_zeusObj isKindOf "CAManBase"}) then {
			[format ["%1's squad (%2)", name _zeusObj, groupId group _zeusObj], group _zeusObj] call _add;
			_sel = count _targets - 1;
		};
		_toCombo lbSetCurSel _sel;
	} else {
		[format ["My squad (%1)", groupId group player], group player] call _add;
		if (call BPD_CloneHUD_fnc_isIntelRelay) then {
			["All squads in the mission (Yellow relay)", [side group player] call BPD_CloneHUD_fnc_playerGroups] call _add;
		};
		if (leader group player == player || {!isNull (getAssignedCuratorLogic player)} || {(missionNamespace getVariable ["BPD_CloneHUD_INTEL_SENDERS", 0]) == 1}) then {
			["All friendlies", side group player] call _add;
		};
		_toCombo lbSetCurSel 0;
	};
	private _teams = ["", "RED", "GREEN", "BLUE", "YELLOW", "MAIN"];
	{ _teamCombo lbAdd _x; } forEach ["Everyone in it", "Red", "Green", "Blue", "Yellow", "White"];
	_teamCombo lbSetCurSel 0;
	{ _typeCombo lbAdd (_x select 0); } forEach BPD_CloneHUD_intelTypes;
	_typeCombo lbSetCurSel 0;
	{ _durCombo lbAdd (_x select 0); } forEach BPD_CloneHUD_intelDurations;
	_durCombo lbSetCurSel 0;
	// picking OBJECTIVE defaults the marker to "until completed"
	_typeCombo setVariable ["bpdDur", _durCombo];
	_typeCombo ctrlAddEventHandler ["LBSelChanged", {
		params ["_c", "_i"];
		if (_i == 2) then { (_c getVariable "bpdDur") lbSetCurSel (count BPD_CloneHUD_intelDurations - 1); };
	}];
	_cb cbSetChecked !(_markPos isEqualTo []);
	_cbMap cbSetChecked !(_markPos isEqualTo []);
	if (_markPos isEqualTo []) then { _cb ctrlEnable false; _cbMap ctrlEnable false; };

	_d setVariable ["bpd", [_edit, _toCombo, _typeCombo, _cb, _targets, _markPos, _zeus, _teamCombo, _teams, _durCombo, _cbMap]];
	_send ctrlAddEventHandler ["ButtonClick", {
		params ["_btn"];
		private _d = ctrlParent _btn;
		(_d getVariable "bpd") params ["_edit", "_toCombo", "_typeCombo", "_cb", "_targets", "_markPos", "_zeus", "_teamCombo", "_teams", "_durCombo", "_cbMap"];
		private _text = ctrlText _edit;
		if (_text isEqualTo "") exitWith { hint "Type a message first."; };
		private _from = if (_zeus) then {["COMMAND", ""]} else {[name player, groupId group player]};
		[
			0 max lbCurSel _typeCombo,
			_text,
			_targets select (0 max lbCurSel _toCombo),
			[[], _markPos] select (cbChecked _cb),
			_from select 0,
			_from select 1,
			_teams select (0 max lbCurSel _teamCombo),
			(BPD_CloneHUD_intelDurations select (0 max lbCurSel _durCombo)) select 1,
			cbChecked _cbMap
		] call BPD_CloneHUD_fnc_intelSend;
		_d closeDisplay 1;
	}];
	_cancel ctrlAddEventHandler ["ButtonClick", { (ctrlParent (_this select 0)) closeDisplay 2; }];
	ctrlSetFocus _edit;
};

// Opened from the ACE menu: marker defaults to where you're aiming.
BPD_CloneHUD_fnc_intelDialogPlayer = {
	private _hits = lineIntersectsSurfaces [AGLToASL (positionCameraToWorld [0,0,0]), AGLToASL (positionCameraToWorld [0,0,call BPD_CloneHUD_fnc_markRange]), vehicle player, call BPD_CloneHUD_fnc_markIgnore2, true, 1, "VIEW", "FIRE"];
	private _pos = if (count _hits > 0) then { (_hits select 0) select 0 } else { [] };
	[_pos, false] call BPD_CloneHUD_fnc_intelDialog;
};

// ------------------------------------------------------------
//  3D markers (pings + intel), drawn for anyone with a booted HUD
// ------------------------------------------------------------
// Intel Log panel timeout / HUD-down hide
[] spawn {
	while {true} do {
		sleep 0.5;
		private _c = uiNamespace getVariable ["BPD_CloneHUD_intelLogCtrl", controlNull];
		if (!isNull _c && {ctrlShown _c} && {BPD_CloneHUD_intelLogUntil <= diag_tickTime || {!(call BPD_CloneHUD_fnc_hudUp)}}) then {
			_c ctrlShow false;
		};
		// intel / objective map markers past their time
		private _now = diag_tickTime;
		private _gone = [];
		{
			_y params ["_mk", "_exp"];
			if (_exp >= 0 && {_now > _exp}) then { deleteMarkerLocal _mk; _gone pushBack _x; };
		} forEach BPD_CloneHUD_intelMapMarkers;
		{ BPD_CloneHUD_intelMapMarkers deleteAt _x; BPD_CloneHUD_intelReceived deleteAt _x; } forEach _gone;
	};
};

[] spawn {
	waitUntil { sleep 1; !isNull player };
	// Drawn as 2D controls on the HUD indicator layer (projected with
	// worldToScreen), NOT drawIcon3D: the engine hides drawIcon3D while
	// showHUD "cursors" is off, which the HUD does to hide Arma's crosshair.
	addMissionEventHandler ["Draw3D", {
		private _pool = uiNamespace getVariable ["BPD_CloneHUD_intelMarkerCtrls", []];
		if (count _pool > 0 && {isNull ((_pool select 0) select 0)}) then { _pool = []; uiNamespace setVariable ["BPD_CloneHUD_intelMarkerCtrls", _pool]; }; // layer was recreated
		private _used = 0;
		if (call BPD_CloneHUD_fnc_hudUp) then {
			private _disp = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
			private _now = diag_tickTime;
			private _dead = [];
			// [posASL, icon, rgba, label, seconds left]
			private _items = [];
			{
				_y params ["_pos", "_icon", "_rgba", "_label", "_expiry"];
				if (_now > _expiry) then { _dead pushBack _x; } else { _items pushBack [_pos, _icon, _rgba, _label, _expiry - _now]; };
			} forEach BPD_CloneHUD_intelMarkers;
			{ BPD_CloneHUD_intelMarkers deleteAt _x; } forEach _dead;
			// Custom waypoint (Shift+click on the map). Arma's own marker sits in
			// the showHUD "cursors" layer, which Smart / Hide crosshair turns off.
			// 1 = only while that layer is off, 2 = always (on foot), 0 = off.
			private _wm = missionNamespace getVariable ["BPD_CloneHUD_HUD_WAYPOINT", 1];
			if (_wm > 0 && {vehicle player == player} && {_wm == 2 || {!(shownHUD param [7, true])}}) then {
				private _w = customWaypointPosition;
				if (count _w >= 2 && {!(_w isEqualTo [0, 0, 0])}) then {
					_items pushBack [AGLToASL [_w select 0, _w select 1, 1.5], "\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", [0.95, 0.85, 0.35, 0.95], "WPT", 1e9];
				};
			};
			{
				_x params ["_pos", "_icon", "_rgba", "_label", "_left"];
				private _scr = worldToScreen (ASLToAGL _pos);
				if (!isNull _disp && {_scr isNotEqualTo []}) then {
						private _col = +_rgba;
						if (_left < 3) then { _col set [3, (_col select 3) * (_left / 3)]; }; // fade out
						if (_used >= count _pool) then {
							private _p = _disp ctrlCreate ["RscPicture", -1];
							private _t = _disp ctrlCreate ["RscStructuredText", -1];
							_pool pushBack [_p, _t];
							uiNamespace setVariable ["BPD_CloneHUD_intelMarkerCtrls", _pool];
						};
						(_pool select _used) params ["_p", "_t"];
						_used = _used + 1;
						private _h = 0.035 * safezoneH;
						private _w = _h / pixelH * pixelW;
						_scr params ["_sx", "_sy"];
						_p ctrlSetText _icon;
						_p ctrlSetTextColor _col;
						_p ctrlSetPosition [_sx - _w / 2, _sy - _h / 2, _w, _h];
						_p ctrlCommit 0;
						_p ctrlShow true;
						private _hex = (_col select [0, 3]) call BIS_fnc_colorRGBtoHTML;
						_t ctrlSetStructuredText parseText format [
							"<t align='center' font='RobotoCondensedBold' size='0.8' color='%1'>%2  %3m</t>",
							_hex, _label, round ((getPosASL player) distance _pos)];
						_t ctrlSetFade (1 - (_col select 3));
						_t ctrlSetPosition [_sx - 0.15 * safezoneW, _sy + _h / 2, 0.3 * safezoneW, 0.03 * safezoneH];
						_t ctrlCommit 0;
						_t ctrlShow true;
				};
			} forEach _items;
		};
		// hide unused controls from the pool
		for "_i" from _used to (count _pool - 1) do {
			(_pool select _i) params ["_p", "_t"];
			if (ctrlShown _p) then { _p ctrlShow false; _t ctrlShow false; };
		};
	}];
};

// ZEN (Zeus Enhanced) module, when ZEN is loaded.
if (hasInterface && {!isNil "zen_custom_modules_fnc_register"} && {isNil "BPD_CloneHUD_zenIntelAdded"}) then {
	BPD_CloneHUD_zenIntelAdded = true;
	["885th Clone HUD", "Send HUD Intel", {
		params ["_posASL", "_obj"]; // ZEN passes the module position as ASL
		[_posASL, true, _obj] call BPD_CloneHUD_fnc_intelDialog;
	}] call zen_custom_modules_fnc_register;
	// place it on / near an objective marker: lists active objectives and
	// intel, nearest first - Complete (fanfare) or Clear (remove quietly)
	["885th Clone HUD", "Complete HUD Objective", {
		params ["_posASL"];
		[_posASL] call BPD_CloneHUD_fnc_intelResolveDialog;
	}] call zen_custom_modules_fnc_register;
};
