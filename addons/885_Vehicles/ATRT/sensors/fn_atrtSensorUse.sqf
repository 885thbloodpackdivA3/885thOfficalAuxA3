/*
	885th AT-RT Sensor Suite - run a sensor sweep.

	["SCAN"]   - enemy infantry around the AT-RT (BPD_ATRT_scanRange)
	["SEARCH"] - enemy armor + mines around the AT-RT (BPD_ATRT_searchRange)
	["FOCUS"]  - infantry, armor, mines and emplacements around the point the
	             pilot is aiming at (BPD_ATRT_focusRadius, up to BPD_ATRT_focusMaxDist away)

	["RANGE"]  - ARC rangefinder low-level scan: enemy infantry, vehicles and
	             emplacements in a forward cone where the ARC is looking
	             (BPD_ARC_scanRange, half-angle BPD_ARC_scanAngle). Own charge pool
	             on the ARC (BPD_ARC_scanMaxCharges). No radar window, no mines.

	Local to the AT-RT pilot / ARC. A failed start (busy, no charges, no focus
	point) costs nothing. Charge is spent when the sweep starts.
*/
params [["_mode", "SCAN", [""]]];
_mode = toUpper _mode;
if (!(_mode in ["SCAN", "SEARCH", "FOCUS", "RANGE"])) exitWith {};

private _isRange = _mode == "RANGE";
// Source of the sweep: the walker (charges live on it), or the ARC himself.
private _getSource = [
	{ call BPD_fnc_atrtSensorGetATRT },
	{
		private _u = call BPD_fnc_arcRangefinderGet;
		// CBA "Scan only with finder down": vision mode 0 = flipped up.
		if (!isNull _u && {BPD_ARC_requireDown} && {(currentVisionMode _u) == 0}) then { objNull } else { _u }
	}
] select _isRange;
private _unit = call _getSource;
if (isNull _unit) exitWith {
	if (_isRange && {!isNull (call BPD_fnc_arcRangefinderGet)}) then {
		["FAIL", "Flip the rangefinder down (N) to scan"] call BPD_fnc_atrtSensorFeedback;
	};
};
private _chargeVar = ["BPD_atrtSensorCharges", "BPD_arcScanCharges"] select _isRange;
private _nextVar = ["BPD_atrtSensorNextCharge", "BPD_arcScanNextCharge"] select _isRange;
private _max = [BPD_ATRT_sensorMaxCharges, BPD_ARC_scanMaxCharges] select _isRange;
private _recharge = [BPD_ATRT_sensorRecharge, BPD_ARC_scanRecharge] select _isRange;

if (BPD_ATRT_busy) exitWith { ["FAIL", "Sensors busy - sweep in progress"] call BPD_fnc_atrtSensorFeedback; };

private _charges = _unit getVariable [_chargeVar, _max];
if (_charges <= 0) exitWith {
	private _next = _unit getVariable [_nextVar, -1];
	private _what = ["No sensor charges", "No rangefinder scan charges"] select _isRange;
	["FAIL", if (_next > 0) then { format ["%1 - next in %2s", _what, ceil (_next - time)] } else { _what }] call BPD_fnc_atrtSensorFeedback;
};

// RANGE: lock the facing (camera view heading) when the scan starts.
private _facing = 0;
if (_isRange) then {
	private _v = (positionCameraToWorld [0, 0, 10]) vectorDiff (positionCameraToWorld [0, 0, 0]);
	_facing = ((_v select 0) atan2 (_v select 1) + 360) mod 360;
};

// FOCUS: find where the pilot is looking.
private _focusPos = [];
if (_mode == "FOCUS") then {
	private _from = AGLToASL (positionCameraToWorld [0, 0, 0]);
	private _to = AGLToASL (positionCameraToWorld [0, 0, BPD_ATRT_focusMaxDist]);
	private _ignore2 = [player, (attachedObjects _unit) param [0, objNull]] select (player == _unit);	// the rider sits on the walker
	private _hits = lineIntersectsSurfaces [_from, _to, _unit, _ignore2, true, 1, "VIEW", "GEOM"];
	if (_hits isNotEqualTo []) then {
		_focusPos = (_hits select 0) select 0;
	} else {
		private _ground = terrainIntersectAtASL [_from, _to];
		if (_ground isNotEqualTo [0, 0, 0]) then { _focusPos = _ground; };
	};
};
if (_mode == "FOCUS" && {_focusPos isEqualTo []}) exitWith {
	["FAIL", format ["No focus point - aim at ground within %1m", BPD_ATRT_focusMaxDist]] call BPD_fnc_atrtSensorFeedback;
};

// Spend the charge and start.
_charges = _charges - 1;
_unit setVariable [_chargeVar, _charges, true];
if (_recharge > 0 && {(_unit getVariable [_nextVar, -1]) < 0}) then {
	_unit setVariable [_nextVar, time + _recharge];
};

BPD_ATRT_busy = true;
BPD_ATRT_mode = _mode;
BPD_ATRT_status = "SWEEPING";
BPD_ATRT_lastMsg = switch (_mode) do {
	case "SCAN":   { format ["Scanning %1m for infantry...", BPD_ATRT_scanRange] };
	case "SEARCH": { format ["Searching %1m for armor and mines...", BPD_ATRT_searchRange] };
	case "RANGE":  { format ["Rangefinder scan %1m ahead...", round BPD_ARC_scanRange] };
	default        { format ["Focus sweep %1m from you...", round (_unit distance2D _focusPos)] };
};
if (_mode == "FOCUS") then { BPD_ATRT_focus = [_focusPos, BPD_ATRT_focusRadius, time + BPD_ATRT_contactTime]; };
if (_isRange) then {
	BPD_ATRT_cone = [getPosASL _unit, _facing, BPD_ARC_scanAngle, BPD_ARC_scanRange, time + 4];
	["NONE", BPD_ATRT_lastMsg] call BPD_fnc_atrtSensorFeedback;
};
call BPD_fnc_atrtSensorIcons;
if (!_isRange && {isNull (uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull])}) then { ["OPEN"] call BPD_fnc_atrtSensorRadar; };

[_unit, _mode, _focusPos, _getSource, _facing] spawn {
	params ["_unit", "_mode", "_focusPos", "_getSource", "_facing"];
	private _isRange = _mode == "RANGE";

	private _pulses = [3, 3, 4, 2] select (["SCAN", "SEARCH", "FOCUS", "RANGE"] find _mode);
	private _pitch = [1, 1.3] select _isRange;	// rangefinder: lighter, quicker ping
	private _aborted = false;
	for "_i" from 1 to _pulses do {
		if ((call _getSource) != _unit) exitWith { _aborted = true; };
		if (BPD_ATRT_soundVolume > 0) then { playSoundUI ["BPD_ATRT_SensorPulse", BPD_ATRT_soundVolume, _pitch]; };
		BPD_ATRT_pulseStart = time;
		sleep ([0.9, 0.6] select _isRange);
	};
	if (_aborted || {(call _getSource) != _unit}) exitWith {
		BPD_ATRT_busy = false;
		["FAIL", ["Sweep interrupted", "Rangefinder scan interrupted"] select _isRange] call BPD_fnc_atrtSensorFeedback;
	};

	private _center = if (_mode == "FOCUS") then { _focusPos } else { getPosASL _unit };
	private _centerAGL = ASLToAGL _center;
	private _radius = switch (_mode) do {
		case "SCAN":   { BPD_ATRT_scanRange };
		case "SEARCH": { BPD_ATRT_searchRange };
		case "RANGE":  { BPD_ARC_scanRange };
		default        { BPD_ATRT_focusRadius };
	};
	// RANGE: only what is inside the forward cone.
	private _half = BPD_ARC_scanAngle;
	private _inCone = {
		!_isRange || { abs ((((_unit getDir _this) - _facing) + 540) mod 360 - 180) <= _half }
	};
	private _mySide = side group player;	// the rider's side (LS sets the walker captive when empty)
	private _isEnemy = {
		private _s = side group _this;
		if (!(_this isKindOf "CAManBase")) then { _s = side _this; };
		_s != civilian && {_s != sideEmpty} && {(_mySide getFriend _s) < 0.6}
	};
	private _isArmor = {
		!(_this isKindOf "StaticWeapon") && {
			_this isKindOf "Tank" || {_this isKindOf "Wheeled_APC_F"} || {getNumber (configOf _this >> "armor") >= 300}
		}
	};

	private _found = [];	// [object, type, distance]
	if (_mode in ["SCAN", "FOCUS", "RANGE"]) then {
		{
			if (alive _x && {_x != _unit} && {_x call _isEnemy} && {_x call _inCone}) then { _found pushBack [_x, "INF", _x distance2D _center]; };
		} forEach (_centerAGL nearEntities [["CAManBase"], _radius]);
	};
	if (_isRange) then {
		// Any crewed enemy vehicle (armor gets the armor icon either way) + emplacements.
		{
			if (alive _x && {_x call _isEnemy} && {_x call _inCone}) then {
				_found pushBack [_x, ["ARM", "STATIC"] select (_x isKindOf "StaticWeapon"), _x distance2D _center];
			};
		} forEach (_centerAGL nearEntities [["LandVehicle", "Air", "Ship"], _radius]);
	};
	if (_mode in ["SEARCH", "FOCUS"]) then {
		{
			if (alive _x && {_x call _isArmor} && {_x call _isEnemy}) then { _found pushBack [_x, "ARM", _x distance2D _center]; };
		} forEach (_centerAGL nearEntities [["LandVehicle"], _radius]);
		{
			private _d = _x distance2D _center;
			if (_d <= _radius && {mineActive _x}) then {
				_found pushBack [_x, "MINE", _d];
				_mySide revealMine _x;
			};
		} forEach allMines;
	};
	if (_mode == "FOCUS") then {
		{
			if (alive _x && {_x call _isEnemy}) then { _found pushBack [_x, "STATIC", _x distance2D _center]; };
		} forEach (_centerAGL nearEntities [["StaticWeapon"], _radius]);
	};

	_found = [_found, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy;	// nearest to the sweep centre first
	private _cap = round BPD_ATRT_maxContacts;
	if (count _found > _cap) then { _found resize _cap; };

	{
		if ((_x select 1) != "MINE") then { player reveal [_x select 0, 2.5]; _unit reveal [_x select 0, 2.5]; };
	} forEach _found;

	private _contacts = _found apply { [_x select 0, _x select 1] };
	[_contacts] call BPD_fnc_atrtSensorAddContacts;

	// Spot for others (CBA "Spot enemies for"): 1 = pilot's squad, 2 = pilot's whole side.
	// Only players within BPD_ATRT_shareRadius of the AT-RT get it (0 = no limit),
	// so troopers across the map don't - scouts relay it by marking the map.
	private _shareMode = round BPD_ATRT_shareMode;
	private _shareRadius = BPD_ATRT_shareRadius;
	private _sharedTo = "";
	if (_shareMode > 0 && {_contacts isNotEqualTo []}) then {
		private _pool = if (_shareMode == 1) then { units group player } else { allPlayers };
		private _recipients = _pool select {
			isPlayer _x && {_x != player} && {alive _x}
			&& {(side group _x) == _mySide}
			&& {_shareRadius <= 0 || {(_x distance _unit) <= _shareRadius}}
		};
		private _who = ["squadmates", format ["%1 players", [str _mySide, "BLUFOR"] select (_mySide == west)]] select (_shareMode == 2);
		private _within = ["", format [" within %1m", round _shareRadius]] select (_shareRadius > 0);
		if (_recipients isNotEqualTo []) then {
			[_contacts, player] remoteExecCall ["BPD_fnc_atrtSensorAddContacts", _recipients];
			_sharedTo = format [" | sent to %1 %2%3", count _recipients, _who, _within];
		} else {
			_sharedTo = format [" | no %1%2 to share with", _who, _within];
		};
	};

	// Feedback: counts + the nearest contact from the AT-RT.
	private _counts = createHashMapFromArray [["INF", 0], ["ARM", 0], ["MINE", 0], ["STATIC", 0]];
	{ _counts set [_x select 1, (_counts get (_x select 1)) + 1]; } forEach _found;
	private _parts = [];
	{
		_x params ["_key", "_label"];
		if ((_counts get _key) > 0) then { _parts pushBack format ["%1 %2", _counts get _key, _label]; };
	} forEach [["INF", "INF"], ["ARM", "ARMOR"], ["MINE", "MINES"], ["STATIC", "EMPL"]];

	private _modeName = switch (_mode) do { case "SCAN": {"Scan"}; case "SEARCH": {"Search"}; case "RANGE": {"Rangefinder scan"}; default {"Focus"}; };
	private _msg = "";
	if (_found isEqualTo []) then {
		_msg = format ["%1 complete - no contacts", _modeName];
	} else {
		private _near = (_found select 0) select 0;
		{ if ((_unit distance2D (_x select 0)) < (_unit distance2D _near)) then { _near = _x select 0; }; } forEach _found;
		private _brg = str ((round (_unit getDir _near)) mod 360);
		while {count _brg < 3} do { _brg = "0" + _brg; };
		_msg = format ["%1 complete - %2 | nearest %3m @ %4%5",
			_modeName, _parts joinString ", ", round (_unit distance2D _near), _brg, _sharedTo];
	};

	if (_isRange) then {
		_msg = _msg + format [" | charges %1/%2", _unit getVariable ["BPD_arcScanCharges", 0], round BPD_ARC_scanMaxCharges];
	};

	BPD_ATRT_busy = false;
	["COMPLETE", _msg] call BPD_fnc_atrtSensorFeedback;
};
