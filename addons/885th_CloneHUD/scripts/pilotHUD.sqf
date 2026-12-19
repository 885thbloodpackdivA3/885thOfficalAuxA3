/*
	885th Bloodpack Division - Clone HUD - Pilot HUD
	---------------------------------------------------------------
	The pilot-helmet upgrade: a full flight HUD on the visor while a pilot
	sits in an aircraft (pilotMode.sqf decides when that is - pilot helmet,
	in an Air vehicle, HUD up). First person only unless "Pilot HUD in 3rd
	Person" is on.

	Two layers, both drawn every frame from one Draw3D handler:

	  Conformal - locked to the world, so it lines up with what you see
	  through the canopy:
	    - horizon line and pitch ladder (5 deg steps, dashed below the horizon)
	    - flight path marker - where the aircraft is actually going
	    - waterline "W" - where the nose points
	    - your custom waypoint (Shift+click on the map) with range and ETA
	    - incoming missiles, marked with an edge arrow when off screen

	  Helmet-fixed - moves with your head, like a helmet display:
	    - heading tape (top) with a waypoint bug
	    - speed tape (left) with ground speed, G, AoA, Mach / throttle
	    - altitude tape (right, sea level) with radar altitude, V/S and a
	      ground bar when you're low
	    - bank scale (bottom arc)
	    - hover / drift cue for helicopters, VTOL and LAATs at low speed
	    - warnings: PULL UP, STALL, MISSILE, LOW FUEL, ENGINE, HULL
	    - status line: fuel, weapon + ammo, auto-hover, LAAT jump light

	Helmet-fixed graphics are placed in camera space (positionCameraToWorld)
	and sized from worldToScreen, so they're the same size on any screen,
	FOV or zoom. Conformal ones are drawn as directions from the eye, so
	they stay true while you look around the cockpit.

	Settings: Addon Options > 885th Clone HUD > 13. Pilot.
*/

BPD_CloneHUD_phudG = 1;
BPD_CloneHUD_phudPrevV = [0, 0, 0];
BPD_CloneHUD_phudVeh = objNull;
BPD_CloneHUD_phudThreats = [];	// [object, time, isMissile]

// ---- Pilot waypoint. In the cockpit the "cursors" HUD layer has to stay on
// (lock brackets, target boxes), and Arma draws its own custom waypoint
// marker in that layer - so it kept turning up over the HUD's. While the
// Pilot HUD is on, Shift+click on the map sets the HUD's OWN waypoint
// instead (Arma's is left alone); Shift+click on it again clears it, as in
// vanilla. Shift+click on an old Arma waypoint (with no pilot one set)
// still lets Arma remove it. Local to you, like Arma's. ----
BPD_CloneHUD_pilotWpt = [];
BPD_CloneHUD_fnc_wptPos = {
	if (BPD_CloneHUD_pilotWpt isNotEqualTo []) exitWith { BPD_CloneHUD_pilotWpt };
	customWaypointPosition
};
BPD_CloneHUD_fnc_wptMapDraw = {
	params ["_mc"];
	if (BPD_CloneHUD_pilotWpt isEqualTo []) exitWith {};
	_mc drawIcon ["\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", [0.95, 0.85, 0.35, 1], BPD_CloneHUD_pilotWpt, 26, 26, 0, "PILOT WPT", 2, 0.05, "PuristaMedium", "right"];
};
if (hasInterface) then {
	["BPD_CloneHUD_pilotWptClick", "onMapSingleClick", {
		params [["_units", []], ["_pos", [0, 0, 0]], ["_alt", false], ["_shift", false]];
		if (!_shift || {_alt} || {!(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false])}) exitWith { false };
		private _mc = (findDisplay 12) displayCtrl 51;
		if (isNull _mc) exitWith { false };
		if !(_mc getVariable ["bpdWptDraw", false]) then {
			_mc setVariable ["bpdWptDraw", true];
			_mc ctrlAddEventHandler ["Draw", { [_this select 0] call BPD_CloneHUD_fnc_wptMapDraw; }];
		};
		// close to a waypoint on screen? (2% of the screen)
		private _near = {
			params ["_wp"];
			if (count _wp < 2 || {_wp isEqualTo [0, 0, 0]}) exitWith { false };
			((_mc ctrlMapWorldToScreen _wp) distance2D (_mc ctrlMapWorldToScreen _pos)) < 0.02
		};
		if (BPD_CloneHUD_pilotWpt isNotEqualTo [] && {[BPD_CloneHUD_pilotWpt] call _near}) exitWith {
			BPD_CloneHUD_pilotWpt = [];
			true
		};
		if (BPD_CloneHUD_pilotWpt isEqualTo [] && {[customWaypointPosition] call _near}) exitWith { false };
		BPD_CloneHUD_pilotWpt = [_pos select 0, _pos select 1, 0];
		true
	}] call BIS_fnc_addStackedEventHandler;
};
BPD_CloneHUD_phudShownAt = -1;	// diag_tickTime of the last frame drawn (the flight readout trims itself while the HUD is up)

BPD_CloneHUD_fnc_phudColor = {
	private _a = missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_ALPHA", 0.85];
	private _c = switch (missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_COLOR", 0]) do {
		case 1: { [0.25, 1, 0.4] };
		case 2: { [1, 0.72, 0.2] };
		case 3: { [0.95, 0.97, 1] };
		case 4: { [0.35, 0.95, 1] };
		default { (missionNamespace getVariable ["INTERIOR_OVERLAY_COLOR", [0, 0.6, 1, 1]]) select [0, 3] };
	};
	_c + [_a]
};

// Incoming missiles. IncomingMissile fires where the aircraft is local -
// that's the pilot's machine.
BPD_CloneHUD_fnc_phudWatch = {
	params ["_veh"];
	if ((_veh getVariable ["bpdPhudMslEH", -1]) >= 0) exitWith {};
	_veh setVariable ["bpdPhudMslEH", _veh addEventHandler ["IncomingMissile", {
		params ["_target", "", "_shooter", "", ["_missile", objNull]];
		if (objectParent player != _target) exitWith {};
		if (isNull _missile) then {
			BPD_CloneHUD_phudThreats pushBack [_shooter, time, false];
		} else {
			BPD_CloneHUD_phudThreats pushBack [_missile, time, true];
		};
	}]];
};

// Any LAAT (LAAT/i, LAAT/c, 885th variants): class name has "laat" in it
BPD_CloneHUD_fnc_isLAAT = {
	params ["_veh"];
	private _t = typeOf _veh;
	private _cache = missionNamespace getVariable ["BPD_CloneHUD_laatCache", ["", false]];
	if (_t isEqualTo (_cache select 0)) exitWith { _cache select 1 };
	private _is = ((toLower _t) find "laat") >= 0;
	BPD_CloneHUD_laatCache = [_t, _is];
	_is
};

// Active warnings, most urgent first: [[text, level], ...]
// level 2 = PULL UP / MISSILE (red, fast tone), 1 = the rest (amber, soft tone)
BPD_CloneHUD_fnc_phudWarnings = {
	params ["_veh"];
	private _out = [];
	private _v = velocity _veh;
	private _vs = _v select 2;
	private _agl = (getPos _veh) select 2;
	private _air = !isTouchingGround _veh;
	// PULL UP: under 3 s to the ground, or nose well down and low and fast.
	// Not on LAATs - they drop fast into hover / landing all the time.
	private _pitch = asin ((((vectorDir _veh) select 2) max -1) min 1);
	if (!([_veh] call BPD_CloneHUD_fnc_isLAAT) && {_air} && {_vs < -8} && {_agl < 300} && {(_agl / (-_vs)) < 3 || {_pitch < -25 && {_agl < 120}}}) then {
		_out pushBack ["PULL UP", 2];
	};
	// MISSILE: tracked by the IncomingMissile watcher, with a clock bearing
	BPD_CloneHUD_phudThreats = BPD_CloneHUD_phudThreats select {
		!isNull (_x select 0) && {time - (_x select 1) < ([6, 20] select (_x select 2))}
	};
	private _msl = BPD_CloneHUD_phudThreats select { _x select 2 };
	if (_msl isNotEqualTo []) then {
		private _near = (_msl apply { [_veh distance (_x select 0), _x select 0] });
		_near sort true;
		private _m = (_near select 0) select 1;
		private _clock = round ((_veh getRelDir _m) / 30) mod 12;
		if (_clock == 0) then { _clock = 12; };
		_out pushBack [format ["MISSILE  %1 O'CLOCK  %2 m", _clock, round (_veh distance _m)], 2];
	} else {
		if (BPD_CloneHUD_phudThreats isNotEqualTo []) then { _out pushBack ["LAUNCH", 2]; };
	};
	if (_veh isKindOf "Plane" && {_air} && {speed _veh < getNumber (configOf _veh >> "stallSpeed")}) then { _out pushBack ["STALL", 1]; };
	private _engD = _veh getHitPointDamage "HitEngine";
	if (!isNil "_engD" && {_engD > 0.7}) then { _out pushBack ["ENGINE FAILURE", 1]; };
	if (damage _veh > 0.7) then { _out pushBack ["HULL CRITICAL", 1]; };
	if (fuel _veh < 0.1) then { _out pushBack ["LOW FUEL", 1]; };
	_out
};

// Big flashing warning banner + tones, run from the pilot-mode loop (10 Hz)
// so it works with the Pilot HUD off and in 3rd person too.
BPD_CloneHUD_phudWarnNextTone = 0;
BPD_CloneHUD_fnc_phudWarnTick = {
	params ["_on"];
	private _d = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _d) exitWith {};
	private _c = _d displayCtrl 27771;
	if (isNull _c) then {
		_c = _d ctrlCreate ["RscStructuredText", 27771];
		_c ctrlShow false;
		_c ctrlCommit 0;
	};
	// size (Warning Banner Size): width and text scale together, centred
	private _sz = 0.5 max ((missionNamespace getVariable ["BPD_CloneHUD_PILOT_WARN_SIZE", 1]) min 2);
	if !(_sz isEqualTo (_c getVariable ["bpdSize", -1])) then {
		_c setVariable ["bpdSize", _sz];
		private _w = 0.24 * safezoneW * _sz;
		_c ctrlSetPosition [safezoneX + (safezoneW - _w) / 2, safezoneY + 0.62 * safezoneH, _w, 0.05 * safezoneH];
		_c ctrlSetFontHeight (0.026 * safezoneH * _sz);
		_c ctrlCommit 0;
	};
	private _veh = objectParent player;
	private _list = if (_on && {!isNull _veh} && {missionNamespace getVariable ["BPD_CloneHUD_PILOT_WARN_BANNER", true]} && {!visibleMap} && {isNull curatorCamera}) then {
		if !(_veh isEqualTo (missionNamespace getVariable ["BPD_CloneHUD_phudWarnVeh", objNull])) then {
			BPD_CloneHUD_phudWarnVeh = _veh;
			[_veh] call BPD_CloneHUD_fnc_phudWatch;
		};
		[_veh] call BPD_CloneHUD_fnc_phudWarnings
	} else { [] };
	if (_list isEqualTo []) exitWith { if (ctrlShown _c) then { _c ctrlShow false; }; };

	(_list select 0) params ["_top", "_lvl"];
	private _flash = (diag_tickTime % 0.6) < 0.38;
	private _bg = if (_lvl == 2) then { [[0.55, 0.03, 0.02, 0.55], [0.85, 0.06, 0.04, 0.85]] select _flash } else { [[0.45, 0.28, 0.02, 0.5], [0.7, 0.45, 0.05, 0.75]] select _flash };
	_c ctrlSetBackgroundColor _bg;
	private _rest = (_list select [1]) apply { _x select 0 };
	_c ctrlSetStructuredText parseText format [
		"<t align='center' valign='middle' font='PuristaBold' size='%1' color='#ffffff' shadow='2'>%2</t>%3",
		1,
		_top,
		(if (_rest isEqualTo []) then {""} else { format ["<br/><t align='center' font='PuristaMedium' size='0.7' color='#ffe0d0'>%1</t>", _rest joinString "  ·  "] })
	];
	private _p = ctrlPosition _c;
	_c ctrlSetPosition [_p select 0, _p select 1, _p select 2, (ctrlTextHeight _c) + 0.006 * safezoneH];
	_c ctrlCommit 0;
	if (!ctrlShown _c) then { _c ctrlShow true; };

	if ((missionNamespace getVariable ["BPD_CloneHUD_PILOT_WARN_SOUND", true]) && {diag_tickTime > BPD_CloneHUD_phudWarnNextTone}) then {
		playSound (["BPD_CloneHUD_pilotWarnLow", "BPD_CloneHUD_pilotWarnHigh"] select (_lvl == 2));
		BPD_CloneHUD_phudWarnNextTone = diag_tickTime + ([2.2, 0.75] select (_lvl == 2));
	};
};

BPD_CloneHUD_fnc_phudDraw = {
	if !(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false]) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD", true]) exitWith {};
	if (visibleMap || {!isNull curatorCamera}) exitWith {};
	if (cameraView != "INTERNAL" && {!(cameraView == "EXTERNAL" && {missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_3RD", false]})}) exitWith {};
	if ((missionNamespace getVariable ["BPD_CloneHUD_empOffline", false]) || {(missionNamespace getVariable ["BPD_CloneHUD_downState", 0]) != 0}) exitWith {};
	private _veh = objectParent player;
	if (isNull _veh) exitWith {};

	// ---- screen scale ----
	private _Z = 4;
	private _c0 = worldToScreen positionCameraToWorld [0, 0, _Z];
	private _c1 = worldToScreen positionCameraToWorld [0, 0.1, _Z];
	private _c2 = worldToScreen positionCameraToWorld [0.1, 0, _Z];
	if (_c0 isEqualTo [] || {_c1 isEqualTo []} || {_c2 isEqualTo []}) exitWith {};
	private _ky = ((_c0 select 1) - (_c1 select 1)) / 0.1;	// screen units per camera metre, up
	private _kx = ((_c2 select 0) - (_c0 select 0)) / 0.1;	// and across
	if (_ky <= 0 || {_kx <= 0}) exitWith {};
	private _sc = missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_SCALE", 1];
	// 1 HUD unit = 90% of half the screen height
	private _u = (0.45 * safezoneH / _ky) * _sc;
	private _halfW = (0.5 * safezoneW / _kx) / _u;	// screen half-width in HUD units
	BPD_CloneHUD_phudShownAt = diag_tickTime;

	private _col = call BPD_CloneHUD_fnc_phudColor;
	private _red = [1, 0.25, 0.2, (_col select 3) max 0.7];
	private _amber = [1, 0.72, 0.2, (_col select 3) max 0.6];
	private _lw = missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_WIDTH", 2];
	private _ts = 0.03 * _sc;
	private _lh = (_ts * 1.15) / (0.45 * safezoneH * _sc);	// one text line in HUD units
	private _font = "PuristaMedium";

	// helmet-fixed: [x, y] in HUD units (y up) -> world AGL
	private _P = { positionCameraToWorld [(_this select 0) * _u, (_this select 1) * _u, _Z] };
	private _L = { params ["_a", "_b", ["_cc", _col]]; drawLine3D [_a call _P, _b call _P, _cc, _lw]; };
	private _T = {
		params ["_at", "_txt", ["_k", 1], ["_cc", _col]];
		drawIcon3D ["", _cc, _at call _P, 0, 0, 0, _txt, 0, _ts * _k, _font, "center"];
	};
	private _box = {
		params ["_xa", "_ya", "_xb", "_yb", ["_cc", _col]];
		[[_xa, _ya], [_xb, _ya], _cc] call _L;
		[[_xb, _ya], [_xb, _yb], _cc] call _L;
		[[_xb, _yb], [_xa, _yb], _cc] call _L;
		[[_xa, _yb], [_xa, _ya], _cc] call _L;
	};

	// conformal: a world direction -> a point along it from the eye
	private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
	private _fwd = vectorNormalized ((AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _eye);
	private _W = { ASLToAGL (_eye vectorAdd ((vectorNormalized _this) vectorMultiply 60)) };
	private _seen = { (_fwd vectorDotProduct (vectorNormalized _this)) > 0.3 };
	private _WL = { params ["_a", "_b", ["_cc", _col]]; drawLine3D [_a call _W, _b call _W, _cc, _lw]; };

	// ---- flight data ----
	private _vd = vectorDir _veh;
	private _vu = vectorUp _veh;
	private _rt = _vd vectorCrossProduct _vu;	// right wing
	private _hdg = getDir _veh;
	private _pitch = asin (((_vd select 2) max -1) min 1);
	private _bank = (-(_rt select 2)) atan2 (_vu select 2);
	private _v = velocity _veh;
	private _vb = _veh vectorWorldToModel _v;	// [right, forward, up] m/s
	private _spd = speed _veh;
	private _gsMs = sqrt (((_v select 0) ^ 2) + ((_v select 1) ^ 2));
	private _alt = (getPosASL _veh) select 2;
	private _agl = (getPos _veh) select 2;
	private _vs = _v select 2;
	private _air = !isTouchingGround _veh;
	private _isPlane = _veh isKindOf "Plane";
	private _isRotor = _veh isKindOf "Helicopter" || {getNumber (configOf _veh >> "vtol") > 0};
	private _hover = _isRotor && {abs _spd < 60};

	// G (load factor), smoothed
	private _dt = diag_deltaTime;
	if !(_veh isEqualTo BPD_CloneHUD_phudVeh) then {
		BPD_CloneHUD_phudVeh = _veh;
		BPD_CloneHUD_phudG = 1;
		BPD_CloneHUD_phudPrevV = _v;
		BPD_CloneHUD_phudThreats = [];
		[_veh] call BPD_CloneHUD_fnc_phudWatch;
	};
	if (_dt > 0.001) then {
		private _acc = (_v vectorDiff BPD_CloneHUD_phudPrevV) vectorMultiply (1 / _dt);
		private _nz = ((_acc vectorAdd [0, 0, 9.81]) vectorDotProduct _vu) / 9.81;
		BPD_CloneHUD_phudG = BPD_CloneHUD_phudG + (((_nz max -5) min 12) - BPD_CloneHUD_phudG) * ((_dt * 4) min 1);
	};
	BPD_CloneHUD_phudPrevV = _v;

	// ---- radar scope (pilotRadar.sqf) - drawn first, so in a busy frame
	// (ladder, datalink, target boxes) the engine never drops its ring ----
	if (!isNil "BPD_CloneHUD_fnc_radarDraw") then { [_veh] call BPD_CloneHUD_fnc_radarDraw; };

	// ================= CONFORMAL =================

	// ---- horizon + pitch ladder ----
	if (missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_LADDER", true]) then {
		private _f = [sin _hdg, cos _hdg, 0];
		private _r = [cos _hdg, -(sin _hdg), 0];
		private _zu = [0, 0, 1];
		private _p0 = 5 * round (_pitch / 5);
		for "_k" from -3 to 3 do {
			private _pa = _p0 + 5 * _k;
			if (abs _pa <= 85) then {
				private _c = (_f vectorMultiply (cos _pa)) vectorAdd (_zu vectorMultiply (sin _pa));
				if (_c call _seen) then {
					if (_pa == 0) then {
						// horizon: long, open in the middle for the flight path marker
						{
							[_c vectorAdd (_r vectorMultiply (_x select 0)), _c vectorAdd (_r vectorMultiply (_x select 1))] call _WL;
						} forEach [[-0.7, -0.35], [-0.35, -0.06], [0.06, 0.35], [0.35, 0.7]];
					} else {
						private _up = (_f vectorMultiply (-(sin _pa))) vectorAdd (_zu vectorMultiply (cos _pa));
						private _major = (_pa mod 10) == 0;
						private _in = 0.045;
						private _out = [0.1, 0.15] select _major;
						private _tick = _up vectorMultiply ([0.022, -0.022] select (_pa > 0));	// end ticks point at the horizon
						{
							private _s = _x;
							private _a = _c vectorAdd (_r vectorMultiply (_s * _in));
							private _b = _c vectorAdd (_r vectorMultiply (_s * _out));
							if (_pa > 0) then {
								[_a, _b] call _WL;
							} else {
								// dashed below the horizon
								[_a, _c vectorAdd (_r vectorMultiply (_s * (_in + (_out - _in) * 0.4)))] call _WL;
								[_c vectorAdd (_r vectorMultiply (_s * (_in + (_out - _in) * 0.6))), _b] call _WL;
							};
							[_b, _b vectorAdd _tick] call _WL;
							if (_major) then {
								drawIcon3D ["", _col, (_c vectorAdd (_r vectorMultiply (_s * (_out + 0.04)))) call _W, 0, 0, 0, str (abs _pa), 0, _ts * 0.8, _font, "center"];
							};
						} forEach [-1, 1];
					};
				};
			};
		};
	};

	// ---- waterline (nose) ----
	if (_vd call _seen) then {
		private _wp = [[-0.045, 0], [-0.022, 0], [-0.011, -0.014], [0, 0], [0.011, -0.014], [0.022, 0], [0.045, 0]] apply {
			(_vd vectorAdd (_rt vectorMultiply (_x select 0))) vectorAdd (_vu vectorMultiply (_x select 1))
		};
		for "_i" from 0 to 5 do { [_wp select _i, _wp select (_i + 1)] call _WL; };
	};

	// ---- flight path marker ----
	if (!_hover && {vectorMagnitude _v > 8}) then {
		private _d = vectorNormalized _v;
		if (_d call _seen) then {
			private _rr = _d vectorCrossProduct _vu;
			if (vectorMagnitude _rr < 0.01) then { _rr = _rt; };
			_rr = vectorNormalized _rr;
			private _uu = _rr vectorCrossProduct _d;
			private _s = 0.016;
			private _pt = { params ["_a", "_b"]; (_d vectorAdd (_rr vectorMultiply _a)) vectorAdd (_uu vectorMultiply _b) };
			private _prev = [_s, 0] call _pt;
			for "_i" from 1 to 10 do {
				private _n = [_s * cos (_i * 36), _s * sin (_i * 36)] call _pt;
				[_prev, _n] call _WL;
				_prev = _n;
			};
			[[_s, 0] call _pt, [_s * 2.6, 0] call _pt] call _WL;
			[[-_s, 0] call _pt, [-_s * 2.6, 0] call _pt] call _WL;
			[[0, _s] call _pt, [0, _s * 1.9] call _pt] call _WL;
		};
	};

	// ---- waypoint (Shift+click on the map) ----
	private _wpBrg = -1;
	if (missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_WPT", true]) then {
		private _wpos = call BPD_CloneHUD_fnc_wptPos;
		if (count _wpos >= 2 && {!(_wpos isEqualTo [0, 0, 0])}) then {
			private _wAGL = [_wpos select 0, _wpos select 1, 2];
			private _dist = _veh distance2D _wAGL;
			private _dTxt = if (_dist >= 1000) then { format ["%1 km", (round (_dist / 100)) / 10] } else { format ["%1 m", round _dist] };
			private _eta = "";
			if (_gsMs > 3) then {
				private _sec = round (_dist / _gsMs);
				private _ss = _sec mod 60;
				_eta = format ["  %1:%2%3", floor (_sec / 60), ["", "0"] select (_ss < 10), _ss];
			};
			drawIcon3D ["\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", _col, _wAGL, 0.7, 0.7, 0, "WPT " + _dTxt + _eta, 0, _ts * 0.8, _font, "center", true];
			_wpBrg = _veh getDir _wAGL;
		};
	};

	// ---- threats ----
	BPD_CloneHUD_phudThreats = BPD_CloneHUD_phudThreats select {
		!isNull (_x select 0) && {time - (_x select 1) < ([6, 20] select (_x select 2))}
	};
	private _msl = BPD_CloneHUD_phudThreats isNotEqualTo [];
	{
		_x params ["_o", "", "_isM"];
		drawIcon3D ["\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", _red, ASLToAGL getPosASLVisual _o, 1, 1, 45, ["LAUNCH", "MSL"] select _isM, 0, _ts * 0.8, _font, "center", true];
	} forEach BPD_CloneHUD_phudThreats;

	// ---- squad datalink: what wingmen are engaging (pilotDatalink.sqf) ----
	if (!isNil "BPD_CloneHUD_fnc_pdlDraw") then { [_veh, _ts, _font, _lw] call BPD_CloneHUD_fnc_pdlDraw; };
	// ---- other pilots' callsigns over their aircraft (pilotCallsign.sqf) ----
	if (!isNil "BPD_CloneHUD_fnc_csDraw3D") then { [_veh, _ts, _font] call BPD_CloneHUD_fnc_csDraw3D; };
	// ---- radar target boxes (pilotRadar.sqf) ----
	if (!isNil "BPD_CloneHUD_fnc_radarBoxes") then { [_veh] call BPD_CloneHUD_fnc_radarBoxes; };

	// ================= HELMET-FIXED =================

	// ---- heading tape ----
	private _hy = 0.82;
	private _pd = 0.013;	// HUD units per degree
	for "_tk" from (5 * ceil ((_hdg - 22) / 5)) to (_hdg + 22) step 5 do {
		private _x0 = (_tk - _hdg) * _pd;
		private _n = round ((((_tk mod 360) + 360) mod 360));
		if (_n == 360) then { _n = 0; };
		private _maj = (_n mod 10) == 0;
		[[_x0, _hy], [_x0, _hy + ([0.015, 0.03] select _maj)]] call _L;
		if (_maj) then {
			private _lab = switch (_n) do {
				case 0: { "N" };
				case 90: { "E" };
				case 180: { "S" };
				case 270: { "W" };
				default { private _d2 = floor (_n / 10); if (_d2 < 10) then { "0" + str _d2 } else { str _d2 } };
			};
			[[_x0, _hy + 0.03 + _lh * 0.8], _lab, 0.8] call _T;
		};
	};
	[[0, _hy], [-0.014, _hy - 0.024]] call _L;
	[[0, _hy], [0.014, _hy - 0.024]] call _L;
	private _hdgR = (round _hdg) mod 360;
	[[0, _hy - 0.024 - _lh * 0.7], (["", "0", "00"] select ((3 - count str _hdgR) max 0)) + str _hdgR, 0.9] call _T;
	if (_wpBrg >= 0) then {
		private _rel = ((_wpBrg - _hdg + 540) mod 360) - 180;
		if (abs _rel <= 22) then {
			[(_rel * _pd) - 0.008, _hy + 0.036, (_rel * _pd) + 0.008, _hy + 0.05] call _box;
		} else {
			[[[-0.33, 0.33] select (_rel > 0), _hy + 0.015], ["< WPT", "WPT >"] select (_rel > 0), 0.7] call _T;
		};
	};

	private _xs = 0.62 min (_halfW - 0.2);

	// ---- speed tape (left) ----
	private _sx = -_xs;
	private _ppk = 0.0035;	// HUD units per km/h
	for "_k" from (10 * ceil ((_spd - 80) / 10)) to (_spd + 80) step 10 do {
		private _y = (_k - _spd) * _ppk;
		if (abs _y > 0.06) then {
			private _maj = ((round _k) mod 50) == 0;
			[[_sx, _y], [_sx + ([0.015, 0.03] select _maj), _y]] call _L;
			if (_maj) then { [[_sx - 0.055, _y], str (round _k), 0.75] call _T; };
		};
	};
	[_sx - 0.17, -0.045, _sx + 0.005, 0.045] call _box;
	[[_sx - 0.083, 0], str (round _spd)] call _T;
	[[_sx - 0.083, 0.36], format ["GS %1", round (_gsMs * 3.6)], 0.75] call _T;
	private _ly = -0.36;
	private _gCol = if (BPD_CloneHUD_phudG > 6 || {BPD_CloneHUD_phudG < -1.5}) then { _amber } else { _col };
	[[_sx - 0.083, _ly], format ["G %1", (round (BPD_CloneHUD_phudG * 10)) / 10], 0.75, _gCol] call _T;
	if (_isPlane) then {
		_ly = _ly - _lh;
		if (_spd > 30) then {
			[[_sx - 0.083, _ly], format ["AOA %1", round ((-(_vb select 2)) atan2 ((_vb select 1) max 0.1))], 0.75] call _T;
			_ly = _ly - _lh;
		};
		[[_sx - 0.083, _ly], format ["M %1", (round ((vectorMagnitude _v) / 3.43)) / 100], 0.75] call _T;
		_ly = _ly - _lh;
		[[_sx - 0.083, _ly], "THR " + str (round ((airplaneThrottle _veh) * 100)) + "%", 0.75] call _T;
	};

	// ---- altitude tape (right, sea level) ----
	private _ax = _xs;
	private _ppm = 0.0028;	// HUD units per metre
	for "_k" from (10 * ceil ((_alt - 100) / 10)) to (_alt + 100) step 10 do {
		private _y = (_k - _alt) * _ppm;
		if (abs _y > 0.06) then {
			private _maj = ((round _k) mod 50) == 0;
			[[_ax, _y], [_ax - ([0.015, 0.03] select _maj), _y]] call _L;
			if (_maj) then { [[_ax + 0.06, _y], str (round _k), 0.75] call _T; };
		};
	};
	// ground bar when low
	if (_agl < 100) then {
		private _gy = -_agl * _ppm;
		[[_ax - 0.04, _gy], [_ax + 0.02, _gy], _amber] call _L;
		for "_i" from 0 to 2 do {
			private _gx = _ax - 0.035 + _i * 0.02;
			[[_gx, _gy], [_gx - 0.012, _gy - 0.015], _amber] call _L;
		};
	};
	[_ax - 0.005, -0.045, _ax + 0.17, 0.045] call _box;
	[[_ax + 0.083, 0], str (round _alt)] call _T;
	[[_ax + 0.083, 0.36], "ASL", 0.75] call _T;
	private _ry = -0.36;
	if (_agl < 1500) then {
		private _rCol = if (_agl < 30 && {_vs < -3} && {_air}) then { _amber } else { _col };
		[[_ax + 0.083, _ry], format ["R %1", round _agl], 0.75, _rCol] call _T;
		_ry = _ry - _lh;
	};
	[[_ax + 0.083, _ry], format ["VS %1%2", ["", "+"] select (_vs >= 0), (round (_vs * 10)) / 10], 0.75] call _T;
	// vertical speed caret on the inside of the tape
	private _vy = ((_vs * 0.012) max -0.3) min 0.3;
	[[_ax - 0.05, _vy], [_ax - 0.035, _vy + 0.01]] call _L;
	[[_ax - 0.05, _vy], [_ax - 0.035, _vy - 0.01]] call _L;

	// ---- bank scale (bottom arc) ----
	private _br = 0.55;
	{
		private _len = [0.02, 0.035] select ((abs _x) in [0, 30, 60]);
		[[_br * sin _x, -_br * cos _x], [(_br + _len) * sin _x, -(_br + _len) * cos _x]] call _L;
	} forEach [-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60];
	private _ba = (_bank max -70) min 70;
	private _bCol = if (abs _bank > 60) then { _amber } else { _col };
	private _tip = [(_br - 0.005) * sin _ba, -(_br - 0.005) * cos _ba];
	private _bc = [(_br - 0.04) * sin _ba, -(_br - 0.04) * cos _ba];
	private _px = [0.013 * cos _ba, 0.013 * sin _ba];
	private _b1 = [(_bc select 0) + (_px select 0), (_bc select 1) + (_px select 1)];
	private _b2 = [(_bc select 0) - (_px select 0), (_bc select 1) - (_px select 1)];
	[_tip, _b1, _bCol] call _L;
	[_b1, _b2, _bCol] call _L;
	[_b2, _tip, _bCol] call _L;
	if (abs _bank > 5) then { [[0, -_br - 0.035 - _lh * 0.6], str (round (abs _bank)), 0.7, _bCol] call _T; };

	// ---- hover / drift cue ----
	if (_hover) then {
		private _hx = (_vb select 0) * 0.025;
		private _hz = (_vb select 1) * 0.025;
		private _m = sqrt ((_hx ^ 2) + (_hz ^ 2));
		if (_m > 0.3) then { _hx = _hx * 0.3 / _m; _hz = _hz * 0.3 / _m; };
		[[-0.03, 0], [-0.012, 0]] call _L;
		[[0.012, 0], [0.03, 0]] call _L;
		[[0, -0.03], [0, -0.012]] call _L;
		[[0, 0.012], [0, 0.03]] call _L;
		[[0, 0], [_hx, _hz]] call _L;
		private _prev = [_hx + 0.012, _hz];
		for "_i" from 1 to 8 do {
			private _n = [_hx + 0.012 * cos (_i * 45), _hz + 0.012 * sin (_i * 45)];
			[_prev, _n] call _L;
			_prev = _n;
		};
		[[0, -0.12], format ["DRIFT %1 m/s", (round ((sqrt (((_vb select 0) ^ 2) + ((_vb select 1) ^ 2))) * 10)) / 10], 0.7] call _T;
	};

	// ---- warnings ----
	// normally the big 2D banner (BPD_CloneHUD_fnc_phudWarnTick) shows them;
	// drawn here only with the banner turned off
	if !(missionNamespace getVariable ["BPD_CloneHUD_PILOT_WARN_BANNER", true]) then {
		private _warn = ([_veh] call BPD_CloneHUD_fnc_phudWarnings) apply { _x select 0 };
		if (_warn isNotEqualTo [] && {(diag_tickTime % 0.8) < 0.5}) then {
			[[0, -0.28], _warn joinString "   ", 1.3, _red] call _T;
		};
	};

	// ---- status line ----
	private _st = ["FUEL " + str (round ((fuel _veh) * 100)) + "%"];
	private _turret = if (player == driver _veh) then { [-1] } else { _veh unitTurret player };
	if !(_turret isEqualTo []) then {
		private _ws = weaponState [_veh, _turret];
		private _wn = _ws param [0, ""];
		if (_wn != "") then {
			private _name = getText (configFile >> "CfgWeapons" >> _wn >> "displayName");
			if (_name == "") then { _name = _wn; };
			private _rnd = _ws param [4, 0];
			if (!isNil "BPD_CloneHUD_fnc_turretRounds") then { _rnd = [_veh, _turret, _rnd] call BPD_CloneHUD_fnc_turretRounds; };
			private _rld = if (isNil "BPD_CloneHUD_fnc_reloadInfo" || {!(missionNamespace getVariable ["BPD_CloneHUD_AMMO_RELOAD", true])}) then { "" } else {
				[[_veh, _turret] call BPD_CloneHUD_fnc_reloadInfo] call BPD_CloneHUD_fnc_reloadText };
			_st pushBack format ["%1 %2%3", toUpper (_name select [0, 18]), _rnd, ["", "  " + _rld] select (_rld != "")];
		};
	};
	if (_isRotor && {isAutoHoverOn _veh}) then { _st pushBack "AUTO HOVER"; };
	[[0, -0.85], _st joinString "   |   ", 0.8] call _T;
	private _jl = _veh getVariable ["BPD_jumpLight", -1];
	if (_jl > 0) then {
		[[0, -0.85 - _lh], ["", "JUMP - RED", "JUMP - GREEN"] select _jl, 0.85, [[0, 0, 0, 0], _red, [0.3, 1, 0.45, 1]] select _jl] call _T;
	};
};

if (hasInterface && {isNil "BPD_CloneHUD_phudEH"}) then {
	BPD_CloneHUD_phudEH = addMissionEventHandler ["Draw3D", { call BPD_CloneHUD_fnc_phudDraw; }];
};
