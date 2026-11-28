/*
	885th Bloodpack Division - AT-RT Sensor Suite - init (postInit, every client)

	Legion Studios AT-RTs are ridden: the trooper stays "player" and
	remoteControls the walker (see fn_atrtSensorGetATRT). So the menu sits on
	the trooper (any CAManBase) and only appears while riding an 885th AT-RT,
	and charges are stored on the AT-RT itself (5 per walker, whoever rides it).

	Modes (each costs 1 charge, BPD_ATRT_sensorMaxCharges per AT-RT):
	  SCAN   - 360 sweep around the AT-RT, enemy infantry.
	  SEARCH - longer sweep, enemy armor + mines.
	  FOCUS  - sweep a small area where the pilot is looking: infantry, armor,
	           mines and emplacements.

	Settings come from CBA (fn_atrtSensorSettings.sqf, Addon Options >
	"885th AT-RT Sensors"). The defaults below only apply if CBA has not set
	them (no CBA loaded).
*/
if (!hasInterface) exitWith {};

{
	_x params ["_name", "_value"];
	if (isNil _name) then { missionNamespace setVariable [_name, _value]; };
} forEach [
	["BPD_ATRT_sensorMaxCharges", 5],	// charges per AT-RT
	["BPD_ATRT_sensorRecharge", 180],	// seconds to restore 1 charge; 0 = never recharge
	["BPD_ATRT_scanRange", 300],		// SCAN radius (m)
	["BPD_ATRT_searchRange", 500],		// SEARCH radius (m)
	["BPD_ATRT_focusRadius", 100],		// FOCUS area radius (m)
	["BPD_ATRT_focusMaxDist", 800],		// how far away a FOCUS point can be designated (m)
	["BPD_ATRT_contactTime", 60],		// how long marked contacts stay on HUD/radar (s)
	["BPD_ATRT_maxContacts", 60],		// cap per sweep, nearest first
	["BPD_ATRT_shareMode", 1],			// 0 pilot only, 1 pilot's squad, 2 pilot's whole side (BLUFOR)
	["BPD_ATRT_shareRadius", 1000],		// only players this close to the AT-RT get shared contacts; 0 = no limit
	["BPD_ATRT_radarRange", 500],		// radar display range (m)
	["BPD_ATRT_radarOn", true],			// client: show window on mount
	["BPD_ATRT_windowScale", 1],		// client: window size
	["BPD_ATRT_soundVolume", 1],		// client: sensor sound volume
	["BPD_ATRT_shareMessages", true],	// client: chat line for shared contacts
	// ARC rangefinder low-level scan
	["BPD_ARC_items", "885th_ARC_Rangefinder"],	// NVG-slot items that enable it (child classes count)
	["BPD_ARC_scanRange", 100],			// forward scan distance (m)
	["BPD_ARC_scanAngle", 30],			// half-angle of the forward cone (deg) - 30 = 60 degree cone
	["BPD_ARC_scanMaxCharges", 3],		// charges per ARC
	["BPD_ARC_scanRecharge", 90],		// seconds per charge; 0 = never recharge
	["BPD_ARC_requireDown", true],		// rangefinder must be flipped down to scan
	["BPD_ARC_radarRange", 150]			// sensor window radar range while the finder is down (m)
];

BPD_ATRT_contacts = [];		// [object, type, expiryTime]
BPD_ATRT_busy = false;
BPD_ATRT_mode = "";
BPD_ATRT_status = "STANDBY";	// STANDBY / SWEEPING / COMPLETE / FAILED
BPD_ATRT_lastMsg = "Sensors online";
BPD_ATRT_pulseStart = -10;
BPD_ATRT_focus = [];			// [posASL, radius, untilTime]
BPD_ATRT_cone = [];				// ARC scan cone: [originASL, dir, halfAngle, range, untilTime]

call BPD_fnc_atrtSensorIcons;
diag_log "885th AT-RT Sensors: init";

// Everyone draws marked contacts (the AT-RT shares them with its squad).
addMissionEventHandler ["Draw3D", { call BPD_fnc_atrtSensorDraw; }];
addMissionEventHandler ["EachFrame", { ["UPDATE"] call BPD_fnc_atrtSensorRadar; }];

private _riding = { !isNull (call BPD_fnc_atrtSensorGetATRT) };

// ---- ACE self-interaction ---------------------------------------------------
// On CAManBase so it shows whether ACE treats the rider or the walker as the
// interacting unit; the condition hides it unless riding an 885th AT-RT.
private _hasACE = isClass (configFile >> "CfgPatches" >> "ace_interact_menu");
if (_hasACE) then {
	private _root = [
		"BPD_ATRT_Sensors", "AT-RT Sensor Suite", "\A3\ui_f\data\IGUI\Cfg\Actions\RadarOn_ca.paa",
		{}, _riding
	] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions"], _root, true] call ace_interact_menu_fnc_addActionToClass;

	{
		_x params ["_id", "_label", "_icon", "_code"];
		private _action = [_id, _label, _icon, _code, { true }] call ace_interact_menu_fnc_createAction;
		["CAManBase", 1, ["ACE_SelfActions", "BPD_ATRT_Sensors"], _action, true] call ace_interact_menu_fnc_addActionToClass;
	} forEach [
		["BPD_ATRT_Scan",   "Scan Mode (Infantry)",        "\A3\ui_f\data\IGUI\Cfg\Radar\radar_ca.paa",            { ["SCAN"] call BPD_fnc_atrtSensorUse; }],
		["BPD_ATRT_Search", "Search Mode (Armor + Mines)", "\A3\ui_f\data\IGUI\Cfg\simpleTasks\types\mine_ca.paa", { ["SEARCH"] call BPD_fnc_atrtSensorUse; }],
		["BPD_ATRT_Focus",  "Focus Mode (Aimed Area)",     "\A3\ui_f\data\IGUI\Cfg\Radar\targeting_ca.paa",        { ["FOCUS"] call BPD_fnc_atrtSensorUse; }],
		["BPD_ATRT_Radar",  "Toggle Sensor Window",        "\A3\ui_f\data\IGUI\Cfg\Actions\RadarOff_ca.paa",       { ["TOGGLE"] call BPD_fnc_atrtSensorRadar; }],
		["BPD_ATRT_Clear",  "Clear Contacts",              "\A3\ui_f\data\IGUI\Cfg\Radar\danger_ca.paa",           { BPD_ATRT_contacts = []; BPD_ATRT_focus = []; ["NONE", "Contacts cleared"] call BPD_fnc_atrtSensorFeedback; }]
	];

	// ARC rangefinder: one self-action, only while wearing an ARC rangefinder on foot.
	private _arc = [
		"BPD_ARC_RangeScan", "Rangefinder Scan (Forward)", "\A3\ui_f\data\IGUI\Cfg\Radar\radar_ca.paa",
		{ ["RANGE"] call BPD_fnc_atrtSensorUse; },
		{ !isNull (call BPD_fnc_arcRangefinderGet) },
		{}, [], [0, 0, 0], 2, [false, false, false, false, false],
		{
			// Show charges in the label.
			params ["", "", "", "_actionData"];
			_actionData set [1, format ["Rangefinder Scan (%1/%2)", player getVariable ["BPD_arcScanCharges", round BPD_ARC_scanMaxCharges], round BPD_ARC_scanMaxCharges]];
		}
	] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions"], _arc, true] call ace_interact_menu_fnc_addActionToClass;
};

// ---- CBA keybinds: Ctrl+Shift+1..4 by default (Options > Controls > Addon Controls)
if (!isNil "CBA_fnc_addKeybind") then {
	{
		_x params ["_id", "_label", "_tip", "_code", "_dik"];
		["885th AT-RT Sensors", _id, [_label, _tip], _code, {}, [_dik, [true, true, false]]] call CBA_fnc_addKeybind;
	} forEach [
		["BPD_ATRT_key_scan",   "Scan Mode",     "Sweep for enemy infantry (1 charge)",         { if (!isNull (call BPD_fnc_atrtSensorGetATRT)) then { ["SCAN"] call BPD_fnc_atrtSensorUse; true } else { false } },   2],
		["BPD_ATRT_key_search", "Search Mode",   "Sweep for enemy armor and mines (1 charge)",  { if (!isNull (call BPD_fnc_atrtSensorGetATRT)) then { ["SEARCH"] call BPD_fnc_atrtSensorUse; true } else { false } }, 3],
		["BPD_ATRT_key_focus",  "Focus Mode",    "Sweep the area you are aiming at (1 charge)", { if (!isNull (call BPD_fnc_atrtSensorGetATRT)) then { ["FOCUS"] call BPD_fnc_atrtSensorUse; true } else { false } },  4],
		["BPD_ATRT_key_radar",  "Sensor Window", "Show / hide the sensor window (AT-RT, or ARC rangefinder down)", { if (!isNull ((call BPD_fnc_sensorSource) select 0)) then { ["TOGGLE"] call BPD_fnc_atrtSensorRadar; true } else { false } }, 5],
		["BPD_ARC_key_scan",    "ARC Rangefinder Scan", "Forward low-level scan while wearing an ARC rangefinder (1 charge)", { if (!isNull (call BPD_fnc_arcRangefinderGet)) then { ["RANGE"] call BPD_fnc_atrtSensorUse; true } else { false } }, 6]
	];
};

// ---- No ACE: scroll-wheel actions on the trooper, shown only while riding.
if (!_hasACE) then {
	[] spawn {
		private _owner = objNull;
		while {true} do {
			if (player != _owner && {!isNull player}) then {
				_owner = player;
				private _cond = "!isNull (call BPD_fnc_atrtSensorGetATRT)";
				{
					_x params ["_label", "_code", "_prio"];
					_owner addAction [format ["<t color='#40c8ff'>%1</t>", _label], _code, nil, _prio, false, true, "", _cond];
				} forEach [
					["Sensor: Scan Mode",     { ["SCAN"] call BPD_fnc_atrtSensorUse; },     0.5],
					["Sensor: Search Mode",   { ["SEARCH"] call BPD_fnc_atrtSensorUse; },   0.5],
					["Sensor: Focus Mode",    { ["FOCUS"] call BPD_fnc_atrtSensorUse; },    0.5],
					["Sensor: Toggle Window", { ["TOGGLE"] call BPD_fnc_atrtSensorRadar; }, 0.4]
				];
				_owner addAction ["<t color='#40c8ff'>Rangefinder Scan (Forward)</t>", { ["RANGE"] call BPD_fnc_atrtSensorUse; }, nil, 0.5, false, true, "", "!isNull (call BPD_fnc_arcRangefinderGet)"];
			};
			sleep 2;
		};
	};
};

// ---- Watch for mounting / dismounting an 885th AT-RT --------------------------
[] spawn {
	waitUntil { sleep 0.5; !isNull player };
	private _lastSrc = objNull;
	private _lastKind = "";

	while {true} do {
		// Window follows the sensor source: ridden AT-RT, or ARC rangefinder flipped down.
		(call BPD_fnc_sensorSource) params ["_src", "_kind"];
		private _atrt = [objNull, _src] select (_kind == "ATRT");

		if (_src != _lastSrc || {_kind != _lastKind}) then {
			if (!isNull _src) then {
				if (_kind == "ATRT" && {isNil {_atrt getVariable "BPD_atrtSensorCharges"}}) then {
					_atrt setVariable ["BPD_atrtSensorCharges", BPD_ATRT_sensorMaxCharges, true];
				};
				diag_log format ["885th Sensors: source %1 %2 (%3)", _kind, _src, typeOf _src];
				if (!BPD_ATRT_busy) then {
					BPD_ATRT_status = "STANDBY";
					BPD_ATRT_lastMsg = ["Sensors online", "Rangefinder down - scan ready"] select (_kind == "ARC");
				};
				call BPD_fnc_atrtSensorIcons;
				if (BPD_ATRT_radarOn) then { ["OPEN"] call BPD_fnc_atrtSensorRadar; };
			} else {
				["CLOSE"] call BPD_fnc_atrtSensorRadar;
			};
			_lastSrc = _src;
			_lastKind = _kind;
		};

		if (!isNull _src) then {
			// Something else may have cleared our layer - put the window back.
			if (BPD_ATRT_radarOn && {isNull (uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull])}) then {
				["OPEN"] call BPD_fnc_atrtSensorRadar;
			};
		};

		if (!isNull _atrt) then {

			// Recharge one charge at a time up to the cap (only while ridden).
			private _max = BPD_ATRT_sensorMaxCharges;
			private _charges = _atrt getVariable ["BPD_atrtSensorCharges", _max];
			if (BPD_ATRT_sensorRecharge > 0 && {_charges < _max}) then {
				private _next = _atrt getVariable ["BPD_atrtSensorNextCharge", -1];
				if (_next < 0) then {
					_atrt setVariable ["BPD_atrtSensorNextCharge", time + BPD_ATRT_sensorRecharge];
				} else {
					if (time >= _next) then {
						_charges = _charges + 1;
						_atrt setVariable ["BPD_atrtSensorCharges", _charges, true];
						_atrt setVariable ["BPD_atrtSensorNextCharge", [-1, time + BPD_ATRT_sensorRecharge] select (_charges < _max)];
						["NONE", format ["Sensor charge restored (%1/%2)", _charges, _max]] call BPD_fnc_atrtSensorFeedback;
					};
				};
			};
		};

		// ARC rangefinder charges live on the trooper and recharge while alive.
		if (alive player) then {
			private _max = round BPD_ARC_scanMaxCharges;
			private _charges = player getVariable ["BPD_arcScanCharges", -1];
			if (_charges < 0) then { _charges = _max; player setVariable ["BPD_arcScanCharges", _max, true]; };
			if (BPD_ARC_scanRecharge > 0 && {_charges < _max}) then {
				private _next = player getVariable ["BPD_arcScanNextCharge", -1];
				if (_next < 0) then {
					player setVariable ["BPD_arcScanNextCharge", time + BPD_ARC_scanRecharge];
				} else {
					if (time >= _next) then {
						_charges = _charges + 1;
						player setVariable ["BPD_arcScanCharges", _charges, true];
						player setVariable ["BPD_arcScanNextCharge", [-1, time + BPD_ARC_scanRecharge] select (_charges < _max)];
						if (!isNull (call BPD_fnc_arcRangefinderGet)) then {
							["NONE", format ["Rangefinder scan charge restored (%1/%2)", _charges, _max]] call BPD_fnc_atrtSensorFeedback;
						};
					};
				};
			};
		};

		sleep 0.25;	// quick enough that the window pops up as the finder comes down
	};
};
