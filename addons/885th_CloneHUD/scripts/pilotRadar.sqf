/*
	885th Bloodpack Division - Clone HUD - Pilot Radar (arcade style)
	---------------------------------------------------------------
	A heading-up radar scope in the corner of the Pilot HUD, plus target
	boxes on everything your radar sees - the arcade flight-sim look.

	SCOPE (helmet-fixed, bottom left or right) on a dark square panel; header
	above it: RDR range + scan cycle (SCANNING / SCAN COMPLETE / NEXT ##s):
	    - your ship in the middle, nose up; N marker turns with you
	    - outer ring = radar range, dashed inner ring = half range
	    - sweep beam always on, one turn per 2 s, flashes contacts it passes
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

	The scope is flat screen controls (see BPD_CloneHUD_fnc_rdrCtrl); it is
	called from BPD_CloneHUD_fnc_phudDraw only for that function's screen scale.
	SQF names ignore case: never use _p, _l, _t, _w as local names here.

	Settings: 885th Clone HUD > 13. Pilot.
*/

BPD_CloneHUD_radarRanges = [2000, 4000, 8000, 16000];
BPD_CloneHUD_radarIdx = -1;	// -1 = take "Radar Range" setting on first use
BPD_CloneHUD_radarCache = [objNull, []];
BPD_CloneHUD_radarCacheAt = -1;
// scan cycle (diag_tickTime): scan starts, 2 s of sweep, results, countdown
// The sweep IS the scan: the beam makes one turn every 20 s, and a contact
// is updated (painted) only when the beam passes it - between passes it
// stays where the beam last saw it. Lost / out of range: dropped on the
// next pass.
BPD_CloneHUD_rdrSweepTime = 20;			// seconds per beam turn
BPD_CloneHUD_rdrPaint = createHashMap;	// hashValue obj -> [contact, posASL, paintedAt]
BPD_CloneHUD_rdrPaintVeh = objNull;
BPD_CloneHUD_rdrPrevSw = -1;
BPD_CloneHUD_rdrSet = [];				// painted contacts (world target boxes)
// RDR OFF = passive: no beam, nothing your own radar alone sees. Only what
// heat / visual / passive sensors (and the datalink) pick up, out to 3 km,
// live but dropped 4 s after it's lost. Enemy radar warning can't see you.
BPD_CloneHUD_rdrPassiveRange = 3000;
BPD_CloneHUD_rdrPassiveHold = 4;
// missiles in the air near you (refreshed 4x a second)
BPD_CloneHUD_ms = [];
BPD_CloneHUD_msAt = -1;
BPD_CloneHUD_msVeh = objNull;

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

// [[object, isAir, relation (0 enemy, 1 friendly, 2 unknown), callsign, datalink only], ...]
// refreshed 4x a second
BPD_CloneHUD_fnc_radarContacts = {
	params ["_veh"];
	if (diag_tickTime < BPD_CloneHUD_radarCacheAt + 0.25 && {(BPD_CloneHUD_radarCache select 0) isEqualTo _veh}) exitWith { BPD_CloneHUD_radarCache select 1 };
	private _out = [];
	{
		_x params [["_o", objNull], ["_type", ""], ["_relTxt", ""], ["_src", []]];
		if (!isNull _o && {alive _o}) then {
			_o = vehicle _o;
			if (_o != _veh && {(_out findIf { (_x select 0) isEqualTo _o }) < 0}) then {
				private _rl = switch (toLower _relTxt) do { case "enemy": {0}; case "friendly": {1}; default {2}; };
				// seen only over datalink (no own sensor): the vanilla "remote" icon
				private _remote = _src isNotEqualTo [] && {(_src findIf { (toLower _x) != "datalink" }) < 0};
				_out pushBack [_o, _o isKindOf "Air", _rl, "", _remote, _src apply { toLower _x }];
			};
		};
	} forEach (getSensorTargets _veh);
	// every friendly (BLUFOR side) player flying an aircraft: always on the
	// scope, labelled with their callsign, or their name if they have none
	private _friends = [];
	{
		if (alive _x && {_x != player} && {(vehicle _x) isKindOf "Air"} && {((side group player) getFriend (side group _x)) >= 0.6}) then {
			private _cs = _x getVariable ["BPD_CloneHUD_callsign", ""];
			_friends pushBack [vehicle _x, [_cs, name _x] select (_cs isEqualTo ""), _cs isNotEqualTo ""];
		};
	} forEach (allPlayers - entities "HeadlessClient_F");
	{
		_x params ["_fv", "_cs", "_isCs"];
		if (_fv != _veh && {alive _fv}) then {
			private _i = _out findIf { (_x select 0) isEqualTo _fv };
			if (_i < 0) then {
				_out pushBack [_fv, true, 1, _cs, true, ["datalink"]];
			} else {
				private _e = _out select _i;
				_e set [2, 1];
				// a callsign beats a plain name (two players in one ship)
				if ((_e select 3) isEqualTo "" || {_isCs}) then { _e set [3, _cs]; };
			};
		};
	} forEach _friends;
	BPD_CloneHUD_radarCache = [_veh, _out];
	BPD_CloneHUD_radarCacheAt = diag_tickTime;
	_out
};

// scope colours: enemy red, friendly blue, unknown yellow
BPD_CloneHUD_radarColors = [[0.95, 0.2, 0.15, 1], [0.3, 0.6, 1, 1], [0.95, 0.85, 0.3, 1]];

// IFF name for a friendly aircraft: "<callsign> · <squad>", or
// "<pilot name> · <squad>" if nobody aboard set a callsign; the aircraft
// type if it's AI-only / empty of names. Squad = the group's ID (Alpha 1-1).
BPD_CloneHUD_fnc_iffName = {
	params ["_vh"];
	private _crw = (crew _vh) select { alive _x };
	if (_crw isEqualTo []) exitWith { (getText (configOf _vh >> "displayName")) select [0, 18] };
	private _ix = _crw findIf { (_x getVariable ["BPD_CloneHUD_callsign", ""]) isNotEqualTo "" };
	private _who = if (_ix >= 0) then { _crw select _ix } else { [driver _vh, _crw select 0] select (isNull driver _vh) };
	private _cs = _who getVariable ["BPD_CloneHUD_callsign", ""];
	private _nm = if (_cs isNotEqualTo "") then { _cs } else {
		if (isPlayer _who) then { name _who } else { (getText (configOf _vh >> "displayName")) select [0, 18] }
	};
	format ["%1 · %2", _nm, groupId group _who]
};

// Conformal target boxes - called from the conformal part of phudDraw.
BPD_CloneHUD_fnc_radarBoxes = {
	params ["_veh"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]) exitWith {};
	if ((missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2) exitWith {};
	private _range = call BPD_CloneHUD_fnc_radarRange;
	// ---- IFF: every friendly aircraft in radar range gets a green NATO
	// friendly-air symbol + "FRIENDLY  callsign / name  range", live (not
	// swept), so you can tell what NOT to lock. Nearest 12. ----
	private _frs = (([_veh] call BPD_CloneHUD_fnc_radarContacts) select {
		(_x select 2) == 1 && {_x select 1} && {alive (_x select 0)} && {(_veh distance (_x select 0)) <= _range}
	}) apply { [_veh distance (_x select 0), _x] };
	_frs sort true;
	{
		(_x select 1) params ["_o", "", "", "_cs"];
		private _dd = _x select 0;
		private _nm = [_o] call BPD_CloneHUD_fnc_iffName;
		drawIcon3D ["\A3\ui_f\data\map\markers\nato\b_air.paa", [0.3, 0.9, 0.3, 0.9], (ASLToAGL getPosASLVisual _o) vectorAdd [0, 0, 3], 0.8, 0.8, 0,
			format ["FRIENDLY  %1  %2", _nm, (if (_dd >= 1000) then { format ["%1 km", (round (_dd / 100)) / 10] } else { format ["%1 m", round _dd] })],
			2, _ts * 0.6, _font, "center"];
	} forEach (_frs select [0, 12]);
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR_BOXES", true]) exitWith {};
	// boxes on what the sweep has painted (held until the beam passes again)
	private _mine = if (isNil "BPD_CloneHUD_fnc_pdlMyTarget") then {objNull} else { call BPD_CloneHUD_fnc_pdlMyTarget };
	{
		_x params ["_o", "", "_rl"];
		if (alive _o && {_rl != 1} && {!(_o isEqualTo _mine)}) then {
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
	} forEach BPD_CloneHUD_rdrSet;
};

// ---- The scope is built from flat screen controls (like the infantry
// radar), NOT 3D lines: in some cockpits (the V-wing canopy glass) every
// drawLine3D is hidden, so a 3D scope was a blank block. Screen controls
// always draw on top. They live on the HUD's indicator display, idc
// 28100-28199 (nothing else uses that range), and are hidden whenever the
// scope isn't drawn this frame (out of the aircraft, map, EMP...). ----
BPD_CloneHUD_rdrCtrls = createHashMap;	// key -> control
BPD_CloneHUD_rdrUsed = [];				// keys drawn this frame
BPD_CloneHUD_rdrDrawnAt = -1;

BPD_CloneHUD_fnc_rdrCtrl = {
	params ["_key", "_type", "_idc"];
	private _d = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _d) exitWith {controlNull};
	private _c = BPD_CloneHUD_rdrCtrls getOrDefault [_key, controlNull];
	if (isNull _c || {!((ctrlParent _c) isEqualTo _d)}) then {
		_c = _d ctrlCreate [_type, _idc];
		_c ctrlShow false;
		BPD_CloneHUD_rdrCtrls set [_key, _c];
	};
	_c
};

// [key, idc, texture, [r,g,b,a], [x,y,w,h]]
BPD_CloneHUD_fnc_rdrPic = {
	params ["_key", "_idc", "_tex", "_cc", "_rect", ["_ang", 0]];
	private _c = [_key, "RscPicture", _idc] call BPD_CloneHUD_fnc_rdrCtrl;
	if (isNull _c) exitWith {};
	if (ctrlText _c != _tex) then { _c ctrlSetText _tex; };
	_c ctrlSetTextColor _cc;
	_c ctrlSetPosition _rect;
	_c ctrlCommit 0;
	_c ctrlSetAngle [_ang, 0.5, 0.5];
	if (!ctrlShown _c) then { _c ctrlShow true; };
	BPD_CloneHUD_rdrUsed pushBack _key;
};

// [key, idc, text, [r,g,b,a], [x,y,w,h], size, align]
BPD_CloneHUD_fnc_rdrText = {
	params ["_key", "_idc", "_str", "_cc", "_rect", ["_sz", 1], ["_al", "center"]];
	private _c = [_key, "RscStructuredText", _idc] call BPD_CloneHUD_fnc_rdrCtrl;
	if (isNull _c) exitWith {};
	_c ctrlSetStructuredText parseText format ["<t align='%1' size='%2' color='%3' font='PuristaMedium' shadow='1'>%4</t>",
		_al, _sz, (_cc select [0, 3]) call BIS_fnc_colorRGBtoHTML, _str];
	_c ctrlSetFade (1 - ((_cc param [3, 1]) max 0 min 1));
	_c ctrlSetPosition _rect;
	_c ctrlCommit 0;
	if (!ctrlShown _c) then { _c ctrlShow true; };
	BPD_CloneHUD_rdrUsed pushBack _key;
};

// The vanilla sensor display's target icons (same set Arma's SENS panel
// uses): air / ground / infantry, "Remote" = seen over datalink only.
BPD_CloneHUD_fnc_rdrIcon = {
	params ["_o", "_isAir", "_remote", "_rl"];
	private _b = "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Targets\";
	private _r = ["", "Remote"] select _remote;
	if (_o isKindOf "CAManBase") exitWith { format ["%1%2%3_ca.paa", _b, ["EnemyMan", "FriendlyMan", "UnknownMan"] select _rl, _r] };
	format ["%1%2%3_ca.paa", _b, ["Ground", "Air"] select _isAir, _r]
};

BPD_CloneHUD_fnc_rdrHideUnused = {
	{
		if (!(_x in BPD_CloneHUD_rdrUsed) && {!isNull _y} && {ctrlShown _y}) then { _y ctrlShow false; };
	} forEach BPD_CloneHUD_rdrCtrls;
};

if (hasInterface) then {
	[] spawn {
		while {true} do {
			sleep 0.1;
			if (diag_tickTime - BPD_CloneHUD_rdrDrawnAt > 0.2) then {
				{ if (!isNull _y && {ctrlShown _y}) then { _y ctrlShow false; }; } forEach BPD_CloneHUD_rdrCtrls;
			};
			// panel from an older build of this script
			private _old = uiNamespace getVariable ["BPD_CloneHUD_radarFrameCtrl", controlNull];
			if (!isNull _old) then { ctrlDelete _old; uiNamespace setVariable ["BPD_CloneHUD_radarFrameCtrl", nil]; };
			_old = uiNamespace getVariable ["BPD_CloneHUD_radarBeamCtrl", controlNull];
			if (!isNull _old) then { ctrlDelete _old; uiNamespace setVariable ["BPD_CloneHUD_radarBeamCtrl", nil]; };
		};
	};
};

// The scope - called from the helmet-fixed part of phudDraw (for its
// screen scale: _u, _kx, _ky, _c0, _lh, _col, _hdg). Draws nothing 3D.
BPD_CloneHUD_fnc_radarDraw = {
	params ["_veh"];
	BPD_CloneHUD_rdrUsed = [];
	if !(missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]) exitWith {};
	if (isNull (uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull])) exitWith {};
	private _scl = ["PRADAR"] call BPD_CloneHUD_fnc_layoutScale;
	private _rad = 0.26 * _scl;
	// screen size of the scope (same size as before; round in real pixels)
	private _sxU = _u * _kx;
	private _syU = _u * _ky;
	private _rx = _rad * _sxU;	// radius, screen x units
	private _ry = _rad * _syU;	// radius, screen y units
	private _mx = 0.05 * _sxU;	// margin round the ring (N marker)
	private _my = 0.05 * _syU;
	private _hdH = _lh * 1.6 * _syU;	// header line
	private _bw = 2 * (_rx + _mx);
	private _bh = 2 * (_ry + _my) + 2 * _hdH;	// header bar on top, scan status line at the bottom
	(["PRADAR", _bw, _bh] call BPD_CloneHUD_fnc_layoutPos) params ["_bx", "_by"];
	private _scx = _bx + _bw / 2;
	private _scy = _by + _hdH + _my + _ry;
	// a point on the scope: [bearing relative to the nose, fraction of radius]
	private _at = { params ["_rb", "_fr"]; [_scx + _fr * _rx * sin _rb, _scy - _fr * _ry * cos _rb] };
	private _sq = { params ["_ctr", "_wx"]; private _hy = _wx * (pixelH / pixelW); [(_ctr select 0) - _wx / 2, (_ctr select 1) - _hy / 2, _wx, _hy] };

	private _hud = [_col select 0, _col select 1, _col select 2, 1];
	private _jam = (missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2;
	private _range = call BPD_CloneHUD_fnc_radarRange;
	// RDR OFF (passive) only sees 3 km: scale the scope to that, so close
	// contacts spread out instead of piling up on your own ship
	if (!_jam && {!isVehicleRadarOn _veh}) then { _range = _range min BPD_CloneHUD_rdrPassiveRange; };
	// smooth heading (render frame), the same one the contacts are turned by
	private _hdg = getDirVisual _veh;
	private _now = diag_tickTime;

	// panel, range rings (the vanilla sensor display's circles), own ship
	["panel", 28100, "#(argb,8,8,3)color(0.02,0.04,0.05,0.55)", [1, 1, 1, 1], [_bx, _by, _bw, _bh]] call BPD_CloneHUD_fnc_rdrPic;
	["rings", 28101, "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\SENSCircles_ca.paa", [_hud select 0, _hud select 1, _hud select 2, 1], [_scx - _rx, _scy - _ry, 2 * _rx, 2 * _ry]] call BPD_CloneHUD_fnc_rdrPic;
	// (no separate border: the map circle marker scales into a thick band -
	// the sensor rings' own thin outer circle is the edge)
	// own ship: the vanilla air icon, nose up
	["self", 28103, "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Targets\Air_ca.paa", [1, 1, 1, 1], [[_scx, _scy], 0.1 * _rx] call _sq] call BPD_CloneHUD_fnc_rdrPic;
	// N marker, turning with your heading
	(([-_hdg, 1.1] call _at)) params ["_nx", "_ny"];
	["north", 28104, "N", _hud, [_nx - 0.02 * safezoneW, _ny - 0.014 * safezoneH, 0.04 * safezoneW, 0.028 * safezoneH], 0.7 * _scl] call BPD_CloneHUD_fnc_rdrText;

	// ---- header bar, like the vanilla SENS panel:  SENS  RDR ON   026   16.0 km ----
	private _grey = [0.85, 0.87, 0.88, 1];
	["hbar", 28106, "#(argb,8,8,3)color(0,0,0,0.55)", [1, 1, 1, 1], [_bx, _by, _bw, _hdH]] call BPD_CloneHUD_fnc_rdrPic;
	private _rdrTxt = switch (true) do {
		case (_jam): { "<t color='#ff3b30'>RDR JAM</t>" };
		case (!isVehicleRadarOn _veh): { "RDR OFF" };
		default { "RDR ON" };
	};
	private _hRect = [_bx + 0.006 * safezoneW, _by, _bw - 0.012 * safezoneW, _hdH];
	["hL", 28107, "SENS   " + _rdrTxt, _grey, _hRect, 0.7 * _scl, "left"] call BPD_CloneHUD_fnc_rdrText;
	["hC", 28108, str (round _hdg mod 360), _grey, _hRect, 0.7 * _scl, "center"] call BPD_CloneHUD_fnc_rdrText;
	["hR", 28109, format ["%1 km", (_range / 1000) toFixed 1], _grey, _hRect, 0.7 * _scl, "right"] call BPD_CloneHUD_fnc_rdrText;
	// sweep status, small, bottom left of the panel: contacts held + time to the beam's next turn
	private _act = isVehicleRadarOn _veh;
	private _cyc = switch (true) do {
		case (_jam): { "" };
		case (!_act): { format ["PASSIVE   %1 CONTACTS   %2 km", count BPD_CloneHUD_rdrPaint, ((BPD_CloneHUD_rdrPassiveRange min _range) / 1000) toFixed 1] };
		default { format ["%1 CONTACTS   SWEEP %2s", count BPD_CloneHUD_rdrPaint,
			ceil (BPD_CloneHUD_rdrSweepTime - (_now mod BPD_CloneHUD_rdrSweepTime))] };
	};
	["scan", 28105, _cyc, [_hud select 0, _hud select 1, _hud select 2, 0.9], [_bx + 0.006 * safezoneW, _by + _bh - _hdH, _bw, _hdH], 0.6 * _scl, "left"] call BPD_CloneHUD_fnc_rdrText;
	// corner brackets round the scope, like the vanilla panel's frame marks
	private _thx = pixelW * 2;
	private _thy = pixelH * 2;
	private _lx = 0.14 * _rx;
	private _ly = 0.14 * _ry;
	private _x0 = _scx - _rx - 0.02 * _rx;
	private _x1 = _scx + _rx + 0.02 * _rx;
	private _y0 = _scy - _ry - 0.02 * _ry;
	private _y1 = _scy + _ry + 0.02 * _ry;
	{
		_x params ["_cxx", "_cyy", "_dx", "_dy", "_k"];
		["brH" + str _k, 28190 + 2 * _k, "#(argb,8,8,3)color(1,1,1,1)", [_grey select 0, _grey select 1, _grey select 2, 0.7],
			[[_cxx, _cxx - _lx] select (_dx < 0), [_cyy, _cyy - _thy] select (_dy < 0), _lx, _thy]] call BPD_CloneHUD_fnc_rdrPic;
		["brV" + str _k, 28191 + 2 * _k, "#(argb,8,8,3)color(1,1,1,1)", [_grey select 0, _grey select 1, _grey select 2, 0.7],
			[[_cxx, _cxx - _thx] select (_dx < 0), [_cyy, _cyy - _ly] select (_dy < 0), _thx, _ly]] call BPD_CloneHUD_fnc_rdrPic;
	} forEach [[_x0, _y0, 1, 1, 0], [_x1, _y0, -1, 1, 1], [_x0, _y1, 1, -1, 2], [_x1, _y1, -1, -1, 3]];

	if (_jam) exitWith {
		// static instead of contacts
		for "_i" from 0 to 11 do {
			["jam" + str _i, 28110 + _i, "#(argb,8,8,3)color(1,1,1,1)", [_hud select 0, _hud select 1, _hud select 2, 0.5],
				[[random 360, random 0.95] call _at, (0.004 + random 0.01) * safezoneW] call _sq] call BPD_CloneHUD_fnc_rdrPic;
		};
		call BPD_CloneHUD_fnc_rdrHideUnused;
		BPD_CloneHUD_rdrDrawnAt = diag_tickTime;
	};

	// ---- sweep = scan: one turn every BPD_CloneHUD_rdrSweepTime (20 s).
	// The beam is a row of dots with a faint trail. Each contact is painted
	// where it is as the beam passes it and holds there until the next pass;
	// one the beam passes that is no longer seen (or out of range / dead) is
	// dropped. Friendly pilots on the datalink stay live. ----
	private _T20 = BPD_CloneHUD_rdrSweepTime;
	private _sw = (_now * 360 / _T20) mod 360;
	private _prev = if (_act) then { BPD_CloneHUD_rdrPrevSw } else { -1 };
	BPD_CloneHUD_rdrPrevSw = [-1, _sw] select _act;
	private _span = if (_prev < 0) then {0} else { ((_sw - _prev) + 720) mod 360 };
	if (_span > 90) then { _span = 0; };	// first frame / long hitch
	if (_act) then {
		// one soft ping per turn, as the beam passes the nose
		if (_prev >= 0 && {_sw < _prev} && {missionNamespace getVariable ["BPD_CloneHUD_RADAR_PING", true]}) then { playSound "BPD_CloneHUD_radarPing"; };
		// thin: small dots, two faint trail lines
		private _dots = 18;
		private _dw = ((_rx / _dots) * 0.55) max (pixelW * 2);
		{
			_x params ["_off", "_al", "_n"];
			for "_i" from 1 to _n do {
				["beam" + str _off + "_" + str _i, 28120, "#(argb,8,8,3)color(1,1,1,1)", [_hud select 0, _hud select 1, _hud select 2, _al],
					[[_sw - _off, 0.05 + 0.95 * _i / _n] call _at, _dw] call _sq] call BPD_CloneHUD_fnc_rdrPic;
			};
		} forEach [[0, 0.9, _dots], [5, 0.3, 12], [10, 0.12, 12]];
	};

	// ---- from the default SENS panel: the active radar's cone, and dotted
	// rings where the IR / visual sensors run out (only when that's inside
	// the scope). Read from the aircraft's own sensor config. ----
	private _cfgS = configOf _veh >> "Components" >> "SensorsManagerComponent" >> "Components";
	if (_act) then {
		private _ang = getNumber (_cfgS >> "ActiveRadarSensorComponent" >> "angleRangeHorizontal");
		if (_ang > 0 && {_ang < 360}) then {
			private _sec = (((round (_ang / 15)) * 15) max 15) min 345;
			["cone", 28150, format ["\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Sectors\sector%1_ca.paa", _sec],
				[_hud select 0, _hud select 1, _hud select 2, 0.16], [_scx - _rx, _scy - _ry, 2 * _rx, 2 * _ry]] call BPD_CloneHUD_fnc_rdrPic;
		};
	};
	{
		_x params ["_cls", "_lbl", "_k", "_lb"];
		private _mr = getNumber (_cfgS >> _cls >> "AirTarget" >> "maxRange");
		if (_mr > 0 && {_mr < _range * 0.97}) then {
			private _fr = _mr / _range;
			private _dw = pixelW * 2.5;
			for "_i" from 0 to 35 do {
				["arc" + _k + str _i, 28151, "#(argb,8,8,3)color(1,1,1,1)", [_grey select 0, _grey select 1, _grey select 2, 0.35],
					[[_i * 10 + 5, _fr] call _at, _dw] call _sq] call BPD_CloneHUD_fnc_rdrPic;
			};
			([_lb, _fr] call _at) params ["_ax", "_ay"];
			["arcL" + _k, 28152, _lbl, [_grey select 0, _grey select 1, _grey select 2, 0.6],
				[_ax + 0.003 * safezoneW, _ay - 0.01 * safezoneH, 0.04 * safezoneW, 0.02 * safezoneH], 0.5 * _scl, "left"] call BPD_CloneHUD_fnc_rdrText;
		};
	} forEach [["IRSensorComponent", "IR", "i", 45], ["VisualSensorComponent", "VIS", "v", 135]];

	// contacts
	private _myPos = getPosASLVisual _veh;
	private _relB = { ((((_myPos getDir _this) - _hdg) + 720) mod 360) };
	// bearing (on the scope) inside the arc the beam crossed this frame
	private _inSpan = { _span > 0 && {(((_this - _prev) + 720) mod 360) <= _span} };
	if !(_veh isEqualTo BPD_CloneHUD_rdrPaintVeh) then {
		BPD_CloneHUD_rdrPaint = createHashMap;
		BPD_CloneHUD_rdrPaintVeh = _veh;
	};
	private _live = ([_veh] call BPD_CloneHUD_fnc_radarContacts) select { (_veh distance2D (_x select 0)) <= _range };
	private _isLink = { ((_this select 2) == 1) && {_this param [4, false]} };	// friendly pilot on the datalink
	private _drop = [];
	if (_act) then {
		// RDR ON: paint what the beam crosses
		{
			if !(_x call _isLink) then {
				private _pp = getPosASLVisual (_x select 0);
				if ((_pp call _relB) call _inSpan) then { BPD_CloneHUD_rdrPaint set [hashValue (_x select 0), [_x, _pp, _now]]; };
			};
		} forEach _live;
		// drop what the beam crosses that it didn't see again, the dead, and the stale
		// (where it is now: painted contacts are tracked, see below)
		{
			_y params ["_cn", "", "_pt"];
			if (!alive (_cn select 0) || {_now - _pt > 2.2 * _T20} || {_pt != _now && {((getPosASLVisual (_cn select 0)) call _relB) call _inSpan}}) then { _drop pushBack _x; };
		} forEach BPD_CloneHUD_rdrPaint;
	} else {
		// RDR OFF (passive): live, short range, only what something other
		// than your own radar sees (heat, visual, passive, datalink)
		private _pr = BPD_CloneHUD_rdrPassiveRange min _range;
		{
			if (!(_x call _isLink) && {(_veh distance2D (_x select 0)) <= _pr}
				&& {((_x param [5, []]) findIf { _x != "activeradar" }) >= 0}) then {
				BPD_CloneHUD_rdrPaint set [hashValue (_x select 0), [_x, getPosASLVisual (_x select 0), _now]];
			};
		} forEach _live;
		{
			_y params ["_cn", "", "_pt"];
			if (!alive (_cn select 0) || {_now - _pt > BPD_CloneHUD_rdrPassiveHold}) then { _drop pushBack _x; };
		} forEach BPD_CloneHUD_rdrPaint;
	};
	{ BPD_CloneHUD_rdrPaint deleteAt _x; } forEach _drop;
	BPD_CloneHUD_rdrSet = (values BPD_CloneHUD_rdrPaint) apply { _x select 0 };
	// what to draw: [contact, posASL, paintedAt]. Once the beam has painted a
	// contact it is TRACKED: drawn where it really is every frame (an aircraft
	// at 800 km/h covers 4 km in one 20 s turn - a frozen blip was way off).
	// The beam still decides what's on the scope: it adds new contacts and
	// drops the ones it no longer sees.
	private _list = ((values BPD_CloneHUD_rdrPaint) apply { [_x select 0, getPosASLVisual ((_x select 0) select 0), _x select 2] })
		+ ((_live select { _x call _isLink }) apply { [_x, getPosASLVisual (_x select 0), -1] });
	_list = [_list, [], { _myPos distance2D (_x select 1) }, "ASCEND"] call BIS_fnc_sortBy;
	private _bi = 0;
	private _tags = 0;
	// [posASL, texture, colour, size (fraction of radius), label, angle]
	private _blip = {
		params ["_bp", "_tex", "_cc", "_szF", "_lbl", ["_ang", 0]];
		if (_bi >= 40) exitWith {};
		private _dd = _myPos distance2D _bp;
		if (_dd > _range) exitWith {};
		private _pt = [_bp call _relB, _dd / _range] call _at;
		["blip" + str _bi, 28140, _tex, _cc, [_pt, _szF * _rx] call _sq, _ang] call BPD_CloneHUD_fnc_rdrPic;
		if (_lbl isNotEqualTo "" && {_tags < 8}) then {
			["tag" + str _tags, 28170 + _tags, _lbl, _cc,
				[(_pt select 0) + 0.06 * _rx, (_pt select 1) - 0.012 * safezoneH, 0.12 * safezoneW, 0.024 * safezoneH], 0.6 * _scl, "left"] call BPD_CloneHUD_fnc_rdrText;
			_tags = _tags + 1;
		};
		_bi = _bi + 1;
	};
	private _tag = {
		params ["_o", "_cs"];
		private _dd = _veh distance _o;
		private _rng = if (_dd >= 1000) then { format ["%1km", (round (_dd / 100)) / 10] } else { format ["%1m", round _dd] };
		private _nm = if (_cs isNotEqualTo "") then { _cs } else { (getText (configOf _o >> "displayName")) select [0, 12] };
		format ["%1 %2", _nm, _rng]
	};
	{
		_x params ["_cn", "_bp", "_pt"];
		_cn params ["_o", "_isAir", "_rl", "_cs", ["_remote", false]];
		// bright for a second when painted, then dims a little until the next pass
		private _age = if (_pt < 0) then {0} else { _now - _pt };
		private _flash = if (_pt < 0) then {0} else { (1 - _age) max 0 };
		private _bc = +(BPD_CloneHUD_radarColors select _rl);
		_bc set [3, (0.6 + 0.4 * ((1 - _age / _T20) max 0)) max _flash];
		// vanilla SENS icons, no name clutter: only friendly pilots get a tag
		// (callsign, or name if they have none)
		private _lbl = if (_rl == 1 && {_cs isNotEqualTo ""}) then { [_o, _cs] call _tag } else { "" };
		[_bp, [_o, _isAir, _remote, _rl] call BPD_CloneHUD_fnc_rdrIcon, _bc, ([0.08, 0.1] select _isAir) + 0.02 * _flash, _lbl,
			[0, (getDir _o) - _hdg] select _isAir] call _blip;
	} forEach _list;
	// ---- missiles, like the default SENS panel: red flashing = coming for
	// you, blue = yours, yellow = anyone else's. Drawn where they are. ----
	if (diag_tickTime > BPD_CloneHUD_msAt + 0.25 || {!(BPD_CloneHUD_msVeh isEqualTo _veh)}) then {
		BPD_CloneHUD_msAt = diag_tickTime;
		BPD_CloneHUD_msVeh = _veh;
		BPD_CloneHUD_ms = ((_veh nearObjects ["MissileBase", _range min 8000]) select { alive _x }) select [0, 16];
	};
	private _blink = 0.55 + 0.45 * sin (_now * 900);
	private _mTex = "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Threats\missile_ca.paa";
	{
		if (!isNull _x) then {
			private _inc = (missileTarget _x) isEqualTo _veh;
			private _own = ((getShotParents _x) param [0, objNull]) isEqualTo _veh;
			private _mc = switch (true) do {
				case (_inc): { [1, 0.2, 0.15, _blink] };
				case (_own): { [0.3, 0.6, 1, 0.8] };
				default { [0.95, 0.85, 0.3, 0.7] };
			};
			[getPosASLVisual _x, _mTex, _mc, [0.08, 0.12] select _inc, "", (getDirVisual _x) - _hdg] call _blip;
		};
	} forEach BPD_CloneHUD_ms;
	// ---- threats on the ring's edge, pointing where they are: orange =
	// locking / marking you, red = missile inbound (getSensorThreats where the
	// game has it, plus any missile homing on you) ----
	if (isNil "BPD_CloneHUD_threatsFn") then {
		BPD_CloneHUD_threatsFn = if ((supportInfo "u:getSensorThreats") isNotEqualTo []) then { compile "getSensorThreats _this" } else { {[]} };
	};
	private _thr = [];	// [object, 0 lock/mark | 1 missile]
	{
		private _ent = _x;
		if (_ent isEqualType []) then {
			private _src = (_ent select { _x isEqualType objNull }) param [0, objNull];
			private _ty = toLower str (_ent select { !(_x isEqualType objNull) });
			if (!isNull _src && {alive _src}) then { _thr pushBack [_src, [0, 1] select ((_ty find "missile") >= 0)]; };
		};
	} forEach (_veh call BPD_CloneHUD_threatsFn);
	{ if (!isNull _x && {(missileTarget _x) isEqualTo _veh}) then { _thr pushBack [_x, 1]; }; } forEach BPD_CloneHUD_ms;
	{
		_x params ["_src", "_kind"];
		if (_forEachIndex < 8) then {
			private _rb = (getPosASLVisual _src) call _relB;
			["thr" + str _forEachIndex, 28160, ["\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Threats\locking_ca.paa", _mTex] select _kind,
				[[1, 0.6, 0.1, 0.95], [1, 0.2, 0.15, _blink]] select _kind,
				[[_rb, 1.06] call _at, 0.13 * _rx] call _sq, _rb] call BPD_CloneHUD_fnc_rdrPic;
		};
	} forEach _thr;

	// wingman targets (Pilot Datalink)
	if (!isNil "BPD_CloneHUD_fnc_pdlGroups" && {missionNamespace getVariable ["BPD_CloneHUD_PDL", true]}) then {
		{
			_x params ["_gp", "", "", "", "_shooters"];
			private _s0 = _shooters select 0;
			[_gp, "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Targets\MarkedTarget_ca.paa", [_s0 select 2, 1] call BPD_CloneHUD_fnc_pdlTeamColor, 0.18, _s0 select 0] call _blip;
		} forEach (call BPD_CloneHUD_fnc_pdlGroups);
	};
	// your target
	if (!isNil "BPD_CloneHUD_fnc_pdlMyTarget") then {
		private _mine = call BPD_CloneHUD_fnc_pdlMyTarget;
		if (!isNull _mine) then {
			// dotted line from you to it, like the default panel's lock line
			private _mf = ((_myPos distance2D (getPosASLVisual _mine)) / _range) min 1;
			private _mb = (getPosASLVisual _mine) call _relB;
			for "_i" from 1 to 12 do {
				["lkl" + str _i, 28165, "#(argb,8,8,3)color(1,1,1,1)", [1, 1, 1, 0.45], [[_mb, _mf * _i / 13] call _at, pixelW * 2.5] call _sq] call BPD_CloneHUD_fnc_rdrPic;
			};
			[getPosASLVisual _mine,"\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\Targets\AssignedTarget_ca.paa", [1, 1, 1, 1], 0.2, ""] call _blip;
		};
	};

	call BPD_CloneHUD_fnc_rdrHideUnused;
	BPD_CloneHUD_rdrDrawnAt = diag_tickTime;
};

// ---- Pilot HUD on: Arma's own SENS panel stays closed, our scope replaces
// it. Whenever a side panel (left / right) is on the sensor page it's
// switched to the empty page (or the minimap if the aircraft has no empty
// page). When the Pilot HUD goes off, the panel comes back as it was. ----
BPD_CloneHUD_sensHidden = [];	// panels we switched off ("left" / "right")
BPD_CloneHUD_sensVeh = objNull;
if (hasInterface) then {
	[] spawn {
		while {true} do {
			sleep 0.25;
			private _veh = vehicle player;
			private _on = (missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false]) && {_veh isKindOf "Air"}
				&& {missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]};
			if !(_veh isEqualTo BPD_CloneHUD_sensVeh) then {
				BPD_CloneHUD_sensHidden = [];
				BPD_CloneHUD_sensVeh = _veh;
			};
			if (_on) then {
				{
					private _pnl = _x;
					if ("SensorsDisplayComponent" in (infoPanel _pnl)) then {
						if (setInfoPanel [_pnl, "EmptyDisplay"] || {setInfoPanel [_pnl, "MinimapDisplay"]}) then {
							BPD_CloneHUD_sensHidden pushBackUnique _pnl;
						};
					};
				} forEach ["left", "right"];
			} else {
				if (BPD_CloneHUD_sensHidden isNotEqualTo []) then {
					{ setInfoPanel [_x, "SensorDisplay"]; } forEach BPD_CloneHUD_sensHidden;
					BPD_CloneHUD_sensHidden = [];
				};
			};
		};
	};
};

// ---- leaving the aircraft / radar off: forget what the sweep painted ----
if (hasInterface) then {
	[] spawn {
		while {true} do {
			sleep 0.5;
			private _on = BPD_CloneHUD_pilotMode && {(vehicle player) isKindOf "Air"} && {missionNamespace getVariable ["BPD_CloneHUD_RADAR", true]};
			if (!_on && {count BPD_CloneHUD_rdrPaint > 0}) then {
				BPD_CloneHUD_rdrPaint = createHashMap;
				BPD_CloneHUD_rdrPaintVeh = objNull;
				BPD_CloneHUD_rdrSet = [];
				BPD_CloneHUD_rdrPrevSw = -1;
			};
		};
	};
};
