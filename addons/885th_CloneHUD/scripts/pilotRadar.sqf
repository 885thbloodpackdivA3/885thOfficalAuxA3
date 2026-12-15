/*
	885th Bloodpack Division - Clone HUD - Pilot Radar (arcade style)
	---------------------------------------------------------------
	A heading-up radar scope in the corner of the Pilot HUD, plus target
	boxes on everything your radar sees - the arcade flight-sim look.

	SCOPE (helmet-fixed, bottom left or right):
	    - your ship in the middle, nose up; N marker turns with you
	    - outer ring = radar range, dashed inner ring = half range
	    - contacts from the aircraft's OWN sensors (getSensorTargets - radar,
	      IR, visual, datalink as the vehicle config allows): red enemy,
	      blue friendly, yellow unknown; arrows for aircraft (pointing the
	      way they fly), dots for ground targets
	    - squadmates' and callsigned pilots' aircraft always show (blue, with
	      callsign) - that's the 885th datalink
	    - wingman targets from the Pilot Datalink: team-coloured bracket
	    - your target: white TGT bracket
	    - range 2 / 4 / 8 / 16 km - "Cycle Radar Range" keybind
	    - RDR PASSIVE when the aircraft's radar is off, RDR JAMMED under
	      datalink jamming (tier 2+), which blanks the scope

	TARGET BOXES (world-locked): small red / yellow bracket with name and
	range on every non-friendly contact in radar range. Your target and
	wingman targets are drawn by the datalink instead.

	Runs inside BPD_CloneHUD_fnc_phudDraw (pilotHUD.sqf), so it uses that
	function's _P / _L / _T helpers and _col, _halfW, _hdg, _lh, _ts, _font.
	SQF names ignore case: never use _p, _l, _t, _w as local names here.

	Settings: 885th Clone HUD > 13. Pilot.
*/

BPD_CloneHUD_radarRanges = [2000, 4000, 8000, 16000];
BPD_CloneHUD_radarIdx = -1;	// -1 = take "Radar Range" setting on first use
BPD_CloneHUD_radarCache = [objNull, []];
BPD_CloneHUD_radarCacheAt = -1;

BPD_CloneHUD_fnc_radarRange = {
	if (BPD_CloneHUD_radarIdx < 0) then {
		BPD_CloneHUD_radarIdx = ((missionNamespace getVariable ["BPD_CloneHUD_RADAR_RANGE", 2]) min 3) max 0;
	};
	BPD_CloneHUD_radarRanges select BPD_CloneHUD_radarIdx
};

// keybind
BPD_CloneHUD_fnc_radarCycle = {
	if !(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false]) exitWith {false};
	call BPD_CloneHUD_fnc_radarRange;
	BPD_CloneHUD_radarIdx = (BPD_CloneHUD_radarIdx + 1) mod (count BPD_CloneHUD_radarRanges);
	playSound "click";
	true
};

// [[object, isAir, relation (0 enemy, 1 friendly, 2 unknown), callsign], ...]
// refreshed 4x a second
BPD_CloneHUD_fnc_radarContacts = {
	params ["_veh"];
	if (diag_tickTime < BPD_CloneHUD_radarCacheAt + 0.25 && {(BPD_CloneHUD_radarCache select 0) isEqualTo _veh}) exitWith { BPD_CloneHUD_radarCache select 1 };
	private _out = [];
	{
		_x params [["_o", objNull], ["_type", ""], ["_relTxt", ""]];
		if (!isNull _o && {alive _o}) then {
			_o = vehicle _o;
			if (_o != _veh && {(_out findIf { (_x select 0) isEqualTo _o }) < 0}) then {
				private _rl = switch (toLower _relTxt) do { case "enemy": {0}; case "friendly": {1}; default {2}; };
				_out pushBack [_o, _o isKindOf "Air", _rl, ""];
			};
		};
	} forEach (getSensorTargets _veh);
	// squad + callsigned pilots' aircraft: always on the scope
	private _friends = ((units group player) select { alive _x && {_x != player} }) apply { [vehicle _x, _x getVariable ["BPD_CloneHUD_callsign", ""]] };
	if (!isNil "BPD_CloneHUD_csList") then {
		{ _friends pushBack [vehicle (_x select 0), _x select 1]; } forEach BPD_CloneHUD_csList;
	};
	{
		_x params ["_fv", "_cs"];
		if (_fv != _veh && {_fv isKindOf "Air"} && {alive _fv}) then {
			private _i = _out findIf { (_x select 0) isEqualTo _fv };
			if (_i < 0) then {
				_out pushBack [_fv, true, 1, _cs];
			} else {
				private _e = _out select _i;
				_e set [2, 1];
				if (_cs isNotEqualTo "") then { _e set [3, _cs]; };
			};
		};
	} forEach _friends;
	BPD_CloneHUD_radarCache = [_veh, _out];
	BPD_CloneHUD_radarCacheAt = diag_tickTime;
	_out
};

BPD_CloneHUD_radarColors = [[1, 0.25, 0.2, 1], [0.35, 0.75, 1, 1], [1, 0.85, 0.25, 1]];

// Conformal target boxes - called from the conformal part of phudDraw.
BPD_CloneHUD_fnc_radarBoxes = {
	params ["_veh"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR_BOXES", true]) exitWith {};
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {};
	private _range = call BPD_CloneHUD_fnc_radarRange;
	private _mine = if (isNil "BPD_CloneHUD_fnc_pdlMyTarget") then {objNull} else { call BPD_CloneHUD_fnc_pdlMyTarget };
	{
		_x params ["_o", "", "_rl"];
		if (_rl != 1 && {!(_o isEqualTo _mine)}) then {
			private _dd = _veh distance _o;
			if (_dd <= _range) then {
				private _cc = +(BPD_CloneHUD_radarColors select _rl);
				_cc set [3, 0.85];
				drawIcon3D ["\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", _cc, ASLToAGL getPosASLVisual _o, 0.7, 0.7, 0,
					format ["%1  %2", (getText (configOf _o >> "displayName")) select [0, 16],
						(if (_dd >= 1000) then { format ["%1 km", (round (_dd / 100)) / 10] } else { format ["%1 m", round _dd] })],
					2, _ts * 0.6, _font, "center"];
			};
		};
	} forEach ([_veh] call BPD_CloneHUD_fnc_radarContacts);
};

// Frame control behind the pilot scope (idc 27730, not in any declutter
// list). Made on the HUD's indicator display; hidden again by the loop
// below as soon as the scope stops drawing (out of the aircraft, map, EMP...).
BPD_CloneHUD_radarFrameAt = -1;
BPD_CloneHUD_fnc_radarFrame = {
	private _d = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _d) exitWith {controlNull};
	private _c = uiNamespace getVariable ["BPD_CloneHUD_radarFrameCtrl", controlNull];
	if (isNull _c || {!((ctrlParent _c) isEqualTo _d)}) then {
		_c = _d ctrlCreate ["RscPicture", 27730];
		_c ctrlSetText "\A3\ui_f\data\IGUI\Cfg\SquadRadar\SquadRadarBackgroundTexture_ca.paa";
		_c ctrlShow false;
		uiNamespace setVariable ["BPD_CloneHUD_radarFrameCtrl", _c];
	};
	_c
};
if (hasInterface) then {
	[] spawn {
		while {true} do {
			sleep 0.1;
			private _c = uiNamespace getVariable ["BPD_CloneHUD_radarFrameCtrl", controlNull];
			if (!isNull _c && {ctrlShown _c} && {diag_tickTime - BPD_CloneHUD_radarFrameAt > 0.2}) then { _c ctrlShow false; };
		};
	};
};

// The scope - called from the helmet-fixed part of phudDraw.
BPD_CloneHUD_fnc_radarDraw = {
	params ["_veh"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]) exitWith {};
	// The scope sits low in the corner, where the instrument panel is closer
	// than the HUD's 4 m projection plane - and 3D lines are hidden behind
	// cockpit geometry. So project the scope 0.3 m from the eye instead (same
	// size on screen): in front of the panel. This _P shadows phudDraw's, and
	// _L / _T / _blip pick it up.
	private _Zr = 0.3;
	private _ur = _u * _Zr / _Z;
	private _P = { positionCameraToWorld [(_this select 0) * _ur, (_this select 1) * _ur, _Zr] };
	// a bit heavier than the HUD lines, so the scope reads against the sky
	// (_L picks this _lw up, like _P above)
	private _lw = (missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_WIDTH", 2]) + 1;
	private _rad = 0.26 * (["PRADAR"] call BPD_CloneHUD_fnc_layoutScale);
	// Placed like every other HUD element (2. Layout - Pilot Radar): the
	// scope + N marker + header make a screen box; layoutPos puts its top
	// left, and that turns back into HUD units round the camera centre.
	private _sxU = _u * _kx;	// screen x per HUD unit
	private _syU = _u * _ky;	// screen y per HUD unit
	private _mg = _rad + 0.05;	// ring + N marker
	private _hd = _lh * 1.6;	// header line above
	private _bw = 2 * _mg * _sxU;
	private _bh = (2 * _mg + _hd) * _syU;
	(["PRADAR", _bw, _bh] call BPD_CloneHUD_fnc_layoutPos) params ["_bx", "_by"];
	private _cx = ((_bx + _bw / 2) - (_c0 select 0)) / _sxU;
	private _cy = -(((_by + _hd * _syU + _mg * _syU)) - (_c0 select 1)) / _syU;

	// border: the infantry radar's frame (same texture, same tint), as a flat
	// screen control so the cockpit can never hide it
	private _frame = [] call BPD_CloneHUD_fnc_radarFrame;
	if (!isNull _frame) then {
		private _fk = 1.18;
		private _fw = 2 * _rad * _sxU * _fk;
		private _fh = 2 * _rad * _syU * _fk;
		_frame ctrlSetPosition [(_c0 select 0) + _cx * _sxU - _fw / 2, (_c0 select 1) - _cy * _syU - _fh / 2, _fw, _fh];
		_frame ctrlSetTextColor [_col select 0, _col select 1, _col select 2, 0.85];
		_frame ctrlCommit 0;
		if (!ctrlShown _frame) then { _frame ctrlShow true; };
		BPD_CloneHUD_radarFrameAt = diag_tickTime;
	};
	private _jam = (missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2;
	private _range = call BPD_CloneHUD_fnc_radarRange;
	private _cDim = +_col;
	_cDim set [3, (_col select 3) * 0.7];

	// rings
	// 24 segments + 8 dashes: round enough, and a light line budget
	private _seg = 24;
	for "_i" from 0 to (_seg - 1) do {
		private _a1 = 360 * _i / _seg;
		private _a2 = 360 * (_i + 1) / _seg;
		[[_cx + _rad * sin _a1, _cy + _rad * cos _a1], [_cx + _rad * sin _a2, _cy + _rad * cos _a2]] call _L;
		if (_i mod 3 == 0) then {
			[[_cx + 0.5 * _rad * sin _a1, _cy + 0.5 * _rad * cos _a1], [_cx + 0.5 * _rad * sin _a2, _cy + 0.5 * _rad * cos _a2], _cDim] call _L;
		};
	};
	// north marker, turning with your heading
	private _na = -_hdg;
	[[_cx + (_rad + 0.035) * sin _na, _cy + (_rad + 0.035) * cos _na - _lh * 0.45], "N", 0.75] call _T;
	// own ship
	[[_cx, _cy + 0.028], [_cx + 0.018, _cy - 0.016]] call _L;
	[[_cx + 0.018, _cy - 0.016], [_cx - 0.018, _cy - 0.016]] call _L;
	[[_cx - 0.018, _cy - 0.016], [_cx, _cy + 0.028]] call _L;
	// header
	private _head = switch (true) do {
		case (_jam): { "RDR JAMMED" };
		case (!isVehicleRadarOn _veh): { format ["RDR PASSIVE  %1 km", _range / 1000] };
		default { format ["RDR  %1 km", _range / 1000] };
	};
	[[_cx, _cy + _rad + _lh * 0.9], _head, 0.75, [_col, [1, 0.25, 0.2, 1]] select _jam] call _T;
	if (_jam) exitWith {
		// static instead of contacts
		for "_i" from 0 to 5 do {
			private _ra = _rad * random 0.95;
			private _aa = random 360;
			private _ln = random 0.05;
			[[_cx + _ra * sin _aa, _cy + _ra * cos _aa], [_cx + _ra * sin _aa + _ln, _cy + _ra * cos _aa], _cDim] call _L;
		};
	};

	// blip: [posASL, texture, colour, angle, size, label]
	private _myPos = getPosASLVisual _veh;
	private _blip = {
		params ["_bp", "_tex", "_cc", "_ang", "_sz", "_lbl"];
		private _dd = _myPos distance2D _bp;
		if (_dd > _range) exitWith {};
		private _rel = (_myPos getDir _bp) - _hdg;
		private _rr = _rad * _dd / _range;
		drawIcon3D [_tex, _cc, [_cx + _rr * sin _rel, _cy + _rr * cos _rel] call _P, _sz, _sz, _ang, _lbl, 2, _ts * 0.62, _font, "right"];
	};
	// "name  range" - the same tag the radar target boxes carry
	private _tag = {
		params ["_o", "_cs"];
		private _dd = _veh distance _o;
		private _rng = if (_dd >= 1000) then { format ["%1km", (round (_dd / 100)) / 10] } else { format ["%1m", round _dd] };
		private _nm = if (_cs isNotEqualTo "") then { _cs } else { (getText (configOf _o >> "displayName")) select [0, 12] };
		format ["%1 %2", _nm, _rng]
	};
	// ---- sweep (modern): a beam turns round the scope as a scan cue. Contacts
	// are always live; the beam just flashes each one brighter as it passes.
	// (The old sonar mode hid contacts between passes and froze them where the
	// beam last saw them, so turning made blips vanish / jump.) ----
	private _sweep = missionNamespace getVariable ["BPD_CloneHUD_RADAR_SWEEP", true];
	private _period = (missionNamespace getVariable ["BPD_CloneHUD_RADAR_SWEEP_TIME", 3]) max 1;
	private _now = diag_tickTime;
	private _sw = (_now * 360 / _period) mod 360;	// beam angle on the scope, clockwise from the nose
	private _prevSw = missionNamespace getVariable ["BPD_CloneHUD_radarPrevSw", _sw];
	BPD_CloneHUD_radarPrevSw = _sw;
	private _span = ((_sw - _prevSw) + 720) mod 360;
	if (_span > 90) then { _span = 0; };	// first frame / long hitch: don't paint half the scope at once
	if (_sweep) then {
		// beam + fading trail
		[[_cx, _cy], [_cx + _rad * sin _sw, _cy + _rad * cos _sw]] call _L;
		for "_i" from 1 to 4 do {
			private _ta = _sw - _i * 6;
			private _tc = +_col;
			_tc set [3, (_col select 3) * 0.5 * (1 - _i / 5)];
			[[_cx, _cy], [_cx + _rad * sin _ta, _cy + _rad * cos _ta], _tc] call _L;
		};
		// sonar ping once a turn
		if (_sw < _prevSw && {missionNamespace getVariable ["BPD_CloneHUD_RADAR_PING", true]}) then { playSound "BPD_CloneHUD_radarPing"; };
	};
	// nearest first, so the tag cap below keeps the ones that matter
	private _list = ([_veh] call BPD_CloneHUD_fnc_radarContacts) select { (_veh distance2D (_x select 0)) <= _range };
	_list = [_list, [], { _veh distance2D (_x select 0) }, "ASCEND"] call BIS_fnc_sortBy;
	private _tags = 0;
	{
		_x params ["_o", "_isAir", "_rl", "_cs"];
		private _bp = getPosASLVisual _o;
		private _flash = 0;
		if (_sweep) then {
			private _ang = (((_myPos getDir _bp) - _hdg) + 720) mod 360;
			if ((((_ang - _prevSw) + 720) mod 360) <= _span) then {
				_o setVariable ["bpdRdrPaint", _now];
			};
			_flash = (1 - (_now - (_o getVariable ["bpdRdrPaint", -100])) / 0.8) max 0;
		};
		private _bc = +(BPD_CloneHUD_radarColors select _rl);
		_bc set [3, 0.8 + 0.2 * _flash];
		// tag: every aircraft, plus non-friendly ground contacts, nearest 8
		private _lbl = "";
		if ((_isAir || {_rl != 1}) && {_tags < 8}) then {
			_lbl = [_o, _cs] call _tag;
			_tags = _tags + 1;
		};
		if (_isAir) then {
			[_bp, "\A3\ui_f\data\map\VehicleIcons\iconmanvirtual_ca.paa", _bc, (getDir _o) - _hdg, 0.6 + 0.15 * _flash, _lbl] call _blip;
		} else {
			[_bp, "\A3\ui_f\data\map\markers\military\dot_CA.paa", _bc, 0, 0.5 + 0.15 * _flash, _lbl] call _blip;
		};
	} forEach _list;
	// wingman targets (Pilot Datalink)
	if (!isNil "BPD_CloneHUD_fnc_pdlGroups" && {missionNamespace getVariable ["BPD_CloneHUD_PDL", true]}) then {
		{
			_x params ["_gp", "", "", "", "_shooters"];
			private _s0 = _shooters select 0;
			[_gp, "\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", [_s0 select 2, 1] call BPD_CloneHUD_fnc_pdlTeamColor, 0, 0.7, _s0 select 0] call _blip;
		} forEach (call BPD_CloneHUD_fnc_pdlGroups);
	};
	// your target
	if (!isNil "BPD_CloneHUD_fnc_pdlMyTarget") then {
		private _mine = call BPD_CloneHUD_fnc_pdlMyTarget;
		if (!isNull _mine) then {
			[getPosASLVisual _mine, "\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", [1, 1, 1, 1], 0, 0.85, "TGT"] call _blip;
		};
	};
};

// ---- Radar scan log: in pilot mode, a scan runs on entering the aircraft
// and then every BPD_CloneHUD_RADAR_LOG_TIME seconds (60 by default):
// "RADAR SCAN..." in the message log, then the count of aircraft actually
// inside the current scope range, split hostile / friendly / unknown. ----
BPD_CloneHUD_fnc_radarScanLog = {
	params ["_veh"];
	private _range = call BPD_CloneHUD_fnc_radarRange;
	private _km = _range / 1000;
	["<t color='#9fdcff'>RADAR SCAN...</t>", "bpdRadarScan", 4] call HUD_fnc_addSystemMessage;
	sleep 2;
	if (!BPD_CloneHUD_pilotMode || {vehicle player != _veh}) exitWith {};
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {
		["<t color='#ff3b30'>RADAR SCAN FAILED</t> - jammed", "bpdRadarScan", 8] call HUD_fnc_addSystemMessage;
	};
	private _air = ([_veh] call BPD_CloneHUD_fnc_radarContacts) select { (_x select 1) && {(_veh distance2D (_x select 0)) <= _range} };
	private _n = count _air;
	private _hos = { (_x select 2) == 0 } count _air;
	private _fr = { (_x select 2) == 1 } count _air;
	private _unk = _n - _hos - _fr;
	private _txt = if (_n == 0) then {
		format ["RADAR: no air contacts within %1 km", _km]
	} else {
		format ["RADAR: %1 air contact%2 within %3 km - <t color='#ff4033'>%4 hostile</t>, <t color='#59bfff'>%5 friendly</t>%6",
			_n, ["s", ""] select (_n == 1), _km, _hos, _fr,
			["", format [", <t color='#ffd940'>%1 unknown</t>", _unk]] select (_unk > 0)]
	};
	[_txt, "bpdRadarScan", 20] call HUD_fnc_addSystemMessage;
};
if (hasInterface) then {
	[] spawn {
		private _next = -1;
		private _veh = objNull;
		while {true} do {
			sleep 1;
			private _v = vehicle player;
			private _on = BPD_CloneHUD_pilotMode && {_v isKindOf "Air"}
				&& {missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]}
				&& {missionNamespace getVariable ["BPD_CloneHUD_RADAR_LOG", true]};
			if (!_on) then { _next = -1; _veh = objNull; } else {
				// new aircraft: scan straight away
				if (_v != _veh) then { _veh = _v; _next = time + 3; };
				if (time >= _next) then {
					_next = time + ((missionNamespace getVariable ["BPD_CloneHUD_RADAR_LOG_TIME", 60]) max 10);
					[_v] call BPD_CloneHUD_fnc_radarScanLog;
				};
			};
		};
	};
};
