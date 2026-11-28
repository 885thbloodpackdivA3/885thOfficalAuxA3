/*
	885th AT-RT Sensor Suite - Draw3D: marked contacts in the world.

	Same icons/colors as the Clone HUD scanner (see fn_atrtSensorIcons).
	Contacts follow the real object until they expire, fade out over the last
	5 seconds, and switch to the "dead" icon if killed. A FOCUS sweep also
	draws a ring around the designated area.
*/
if (isNil "BPD_ATRT_contacts") exitWith {};
if (!isNull (findDisplay 312)) exitWith {};	// Zeus

private _now = time;

if (BPD_ATRT_contacts isNotEqualTo []) then {
	BPD_ATRT_contacts = BPD_ATRT_contacts select { !isNull (_x select 0) && {_now < (_x select 2)} };
};

private _camPos = positionCameraToWorld [0, 0, 0];
private _icons = BPD_ATRT_icons;
private _colors = BPD_ATRT_colors;

{
	_x params ["_obj", "_type", "_expiry"];
	private _dist = _camPos distance _obj;
	if (_dist < 1500) then {
		private _alive = _type == "MINE" || {alive _obj};
		private _key = [_type, "DEAD"] select !_alive;
		private _c = _colors getOrDefault [_key, [1, 0, 0, 1]];
		private _a = ((_expiry - _now) / 5) min 1;
		private _height = switch (_type) do {
			case "INF":  { 1.3 };
			case "MINE": { 0.4 };
			default      { 2.5 };
		};
		private _size = switch (_type) do {
			case "ARM":  { 1.2 };
			case "MINE": { 0.7 };
			default      { 0.8 };
		};
		drawIcon3D [
			_icons getOrDefault [_key, ""],
			[_c select 0, _c select 1, _c select 2, (_c select 3) * _a],
			_obj modelToWorldVisual [0, 0, _height],
			_size, _size, 0,
			format ["%1m", round _dist], 2, 0.03, "RobotoCondensed", "center",
			_type == "ARM"
		];
	};
} forEach BPD_ATRT_contacts;

// ARC rangefinder scan cone (shown for a few seconds after the scan starts)
if (BPD_ATRT_cone isNotEqualTo []) then {
	BPD_ATRT_cone params ["_originASL", "_dir", "_half", "_range", "_until"];
	if (_now > _until) exitWith { BPD_ATRT_cone = []; };
	private _a = (((_until - _now) / 1.5) min 1) * 0.7;
	private _col = [0.25, 0.78, 1, _a];
	private _o = ASLToAGL _originASL;
	_o set [2, 0.3];
	private _steps = 8;
	private _prev = [];
	for "_i" from 0 to _steps do {
		private _ang = _dir - _half + (2 * _half * _i / _steps);
		private _p = (ASLToAGL _originASL) vectorAdd [_range * sin _ang, _range * cos _ang, 0];
		_p set [2, 0.3];
		if (_i == 0 || {_i == _steps}) then { drawLine3D [_o, _p, _col]; };
		if (_prev isNotEqualTo []) then { drawLine3D [_prev, _p, _col]; };
		_prev = _p;
	};
};

// FOCUS area ring
if (BPD_ATRT_focus isNotEqualTo []) then {
	BPD_ATRT_focus params ["_posASL", "_radius", "_until"];
	if (_now > _until) exitWith { BPD_ATRT_focus = []; };
	private _a = (((_until - _now) / 5) min 1) * 0.8;
	private _col = [0.25, 0.78, 1, _a];
	private _centre = ASLToAGL _posASL;
	private _prev = [];
	for "_i" from 0 to 36 do {
		private _ang = _i * 10;
		private _p = _centre vectorAdd [_radius * sin _ang, _radius * cos _ang, 0];
		_p set [2, 0.5];	// AGL: hug the ground
		if (_prev isNotEqualTo []) then { drawLine3D [_prev, _p, _col]; };
		_prev = _p;
	};
	drawIcon3D ["\A3\ui_f\data\IGUI\Cfg\Radar\targeting_ca.paa", _col, _centre vectorAdd [0, 0, 1], 1, 1, 0, "FOCUS", 2, 0.03, "RobotoCondensed", "center", false];
};
