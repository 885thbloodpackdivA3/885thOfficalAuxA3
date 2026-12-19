/*
	885th Bloodpack Division - Clone HUD - Pilot mode
	---------------------------------------------------------------
	Troopers in a PILOT helmet (the Pilot life-indicator list, or any
	helmet whose classname contains "pilot") get a cockpit version of the
	HUD while they sit in an aircraft. On foot the HUD is exactly the same
	as everyone else's.

	In an aircraft (Addon Options > 13. Pilot):
	  - Declutter: the infantry parts of the HUD fade out.
	      Minimal: trooper figure, squad list, radar, ammo counter / info
	               box readouts, crosshair.
	      Full:    all of that plus the visor frame, interior overlay and
	               CRT scanlines - a clean canopy view.
	    The message log, radio comms, intel log, kill counter, tactical
	    link panel, cracks, and the down / EMP effects stay.
	  - Scanner markers over units (and their labels / name tags) hide.
	  - Flight readout: a pilots-only panel with speed, altitude, vertical
	    speed, heading, throttle, fuel, hull / engine state, the current
	    weapon, auto-hover, the LAAT jump light and AT-RT rack, plus
	    PULL UP / LOW FUEL / ENGINE warnings. Placed with 2. Layout -
	    Flight Readout. It also carries ground speed, pitch / bank, G,
	    AoA / Mach, hover drift and waypoint, and shows every row in
	    both 1st and 3rd person.

	Hiding is done with ctrlSetFade, which the rest of the HUD doesn't use
	for these controls, so nothing fights over them. While the down /
	EMP effects are running (they also drive fade) this script stands back
	and lets them finish, then puts its own state back.
*/

// Control IDs (see hudInit.sqf / ammoStyle.sqf / crosshair.sqf)
BPD_CloneHUD_pilotHideMinimal = [27638]	// trooper stand (overlay display)
	+ [27639, 27640, 27641, 27642, 27643, 27644, 27645]	// limbs + info display art
	+ [27650]	// squad list
	+ [27651, 27652, 27653, 27654, 27655, 27656, 27657, 27658, 27659, 27660, 27661, 27662, 27663, 27664, 27665, 27666, 27667, 27668, 27669, 27670, 27671, 27675, 27676, 27677, 27678]	// radar
	+ [27690, 27691, 27692, 27693, 27694, 27695, 27696, 27697, 27698, 27699]	// ammo counter A / B
	+ [27760];	// crosshair
BPD_CloneHUD_pilotHideFull = [28636, 28637, 27637, 27646];	// visor frame, interior overlay, CRT

BPD_CloneHUD_pilotMode = false;
BPD_CloneHUD_pilotDirty = false;
BPD_CloneHUD_pilotHelmCache = ["", false];

BPD_CloneHUD_fnc_isPilotHelmet = {
	private _hg = headgear player;
	if (_hg isEqualTo (BPD_CloneHUD_pilotHelmCache select 0)) exitWith { BPD_CloneHUD_pilotHelmCache select 1 };
	private _low = toLower _hg;
	private _list = (missionNamespace getVariable ["BPD_CloneHUD_roleList_Pilot", []]) apply { toLower _x };
	private _is = _hg != "" && {_low in _list || {(_low find "pilot") >= 0}};
	BPD_CloneHUD_pilotHelmCache = [_hg, _is];
	_is
};

// Pilot helmet + sitting in an aircraft (not a parachute), HUD up.
BPD_CloneHUD_fnc_pilotModeNow = {
	if !(call BPD_CloneHUD_fnc_isPilotHelmet) exitWith {false};
	private _veh = objectParent player;
	if (isNull _veh || {!(_veh isKindOf "Air")} || {_veh isKindOf "ParachuteBase"}) exitWith {false};
	if ((missionNamespace getVariable ["BPD_CloneHUD_PILOT_SEATS", 0]) == 0) exitWith {true};
	if (player == driver _veh) exitWith {true};
	private _t = _veh unitTurret player;
	!(_t isEqualTo [] || {_t isEqualTo [-1]}) && {getNumber (([_veh, _t] call BIS_fnc_turretConfig) >> "isCopilot") == 1}
};

// ---- Declutter ----
BPD_CloneHUD_fnc_pilotDeclutter = {
	params ["_on"];
	// nothing hidden and nothing to hide: skip the control sweep (the usual case on foot)
	if (!_on && {!BPD_CloneHUD_pilotDirty}) exitWith {};
	BPD_CloneHUD_pilotDirty = _on;
	private _level = missionNamespace getVariable ["BPD_CloneHUD_PILOT_DECLUTTER", 1];
	private _ids = if (!_on || _level == 0) then { [] } else {
		if (_level == 2) then { BPD_CloneHUD_pilotHideMinimal + BPD_CloneHUD_pilotHideFull } else { BPD_CloneHUD_pilotHideMinimal }
	};
	// Cockpit Ammo Counter on: the ammo panel stays (it shows the aircraft's weapon)
	if (_on && {!isNil "BPD_CloneHUD_fnc_ammoStyleNow"} && {(call BPD_CloneHUD_fnc_ammoStyleNow) > 0}) then {
		_ids = _ids - [27690, 27691, 27692, 27693, 27694, 27695, 27696, 27697, 27698, 27699];
	};
	{
		private _d = uiNamespace getVariable [_x, displayNull];
		if (!isNull _d) then {
			{
				private _hide = (ctrlIDC _x) in _ids;
				if (_hide) then {
					if (ctrlFade _x < 1) then { _x ctrlSetFade 1; _x ctrlCommit 0.25; };
					_x setVariable ["bpdPilotHid", true];
				} else {
					if (_x getVariable ["bpdPilotHid", false]) then {
						_x setVariable ["bpdPilotHid", nil];
						_x ctrlSetFade 0; _x ctrlCommit 0.25;
					};
				};
			} forEach allControls _d;
		};
	} forEach ["BPD_CloneHUD_OVERLAY_BASE", "BPD_CloneHUD_INDICATOR_BASE"];

	// HUD_INFO (helmet box ammo / mags / heading / range text)
	private _info = uiNamespace getVariable ["HUD_INFO", displayNull];
	if (!isNull _info) then {
		private _hideInfo = _on && _level > 0;
		{
			if (_hideInfo) then {
				if (ctrlFade _x < 1) then { _x ctrlSetFade 1; _x ctrlCommit 0.25; };
				_x setVariable ["bpdPilotHid", true];
			} else {
				if (_x getVariable ["bpdPilotHid", false]) then {
					_x setVariable ["bpdPilotHid", nil];
					_x ctrlSetFade 0; _x ctrlCommit 0.25;
				};
			};
		} forEach allControls _info;
	};
};

// ---- Flight readout (layout key FLIGHT) ----
BPD_CloneHUD_fnc_flightCtrl = {
	private _d = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _d) exitWith {controlNull};
	private _c = _d displayCtrl 27770;
	if (isNull _c) then {
		_c = _d ctrlCreate ["RscStructuredText", 27770];
		_c ctrlSetBackgroundColor [0.02, 0.05, 0.07, 0.55];
		_c ctrlShow false;
		_c ctrlCommit 0;
		_c setVariable ["bpdLayoutDone", false];
	};
	_c
};

BPD_CloneHUD_fnc_flightLayout = {
	private _c = call BPD_CloneHUD_fnc_flightCtrl;
	if (isNull _c) exitWith {};
	private _s = ["FLIGHT"] call BPD_CloneHUD_fnc_layoutScale;
	private _w = 0.19 * safezoneW * _s;
	private _h = 0.2 * safezoneH * _s;	// placement size; the tick shrinks it to the text
	(["FLIGHT", _w, _h] call BPD_CloneHUD_fnc_layoutPos) params ["_px", "_py"];
	_c ctrlSetPosition [_px, _py, _w, _h];
	_c ctrlSetFontHeight (0.022 * safezoneH * _s);
	_c ctrlCommit 0;
	_c setVariable ["bpdLayoutDone", true];
};

BPD_CloneHUD_fnc_flightText = {
	params ["_veh"];
	private _hc = missionNamespace getVariable ["INTERIOR_OVERLAY_COLOR", [0, 0.6, 1, 1]];
	private _hud = [_hc select 0, _hc select 1, _hc select 2] call BIS_fnc_colorRGBtoHTML;
	private _pct = { (str _this) + "%" };
	private _val = "#e6f2ff";
	private _warn = "#ff3b30";
	private _caution = "#ffb347";
	private _ok = "#3cb371";
	private _row = {
		params ["_label", "_value", ["_col", _val]];
		format ["<t align='left' color='%1' font='PuristaBold'>%2</t><t align='right' color='%3' font='PuristaMedium'>%4</t>", _hud, _label, _col, _value]
	};
	// segmented bar row: LABEL  ■■■■■■■□□□  value
	private _bar = {
		params ["_label", "_frac", ["_value", ""], ["_rgb", []]];
		_frac = 0 max (_frac min 1);
		if (_rgb isEqualTo []) then {
			_rgb = [[0.27, 0.78, 0.84], [1, 0.7, 0.28], [1, 0.23, 0.19]] select ((parseNumber (_frac < 0.6)) + (parseNumber (_frac < 0.3)));
		};
		private _on = round (_frac * 10);
		private _seg = "";
		for "_i" from 1 to 10 do {
			private _a = [0.18, 0.95] select (_i <= _on);
			_seg = _seg + format ["<img size='0.62' image='#(argb,8,8,3)color(%1,%2,%3,%4)'/><t size='0.25'> </t>", _rgb select 0, _rgb select 1, _rgb select 2, _a];
		};
		if (_value isEqualTo "") then { _value = (round (_frac * 100)) call _pct; };
		format ["<t align='left' color='%1' font='PuristaBold'>%2</t><t align='right'>%3  <t color='%4' font='PuristaMedium'>%5</t></t>", _hud, _label, _seg, [_rgb select 0, _rgb select 1, _rgb select 2] call BIS_fnc_colorRGBtoHTML, _value]
	};

	private _name = getText (configOf _veh >> "displayName");
	_name = toUpper ((((_name select [0, 22]) regexReplace ["&", "&amp;"]) regexReplace ["<", "&lt;"]) regexReplace [">", "&gt;"]);
	private _lines = [format ["<t align='left' color='%1' font='PuristaBold'>&gt; FLIGHT DATA</t><t align='right' color='#8aa0a8' size='0.8'>%2</t>", _hud, _name]];

	private _spd = round (speed _veh);
	private _agl = round ((getPos _veh) select 2);
	private _asl = round ((getPosASL _veh) select 2);
	private _vs = (velocity _veh) select 2;
	private _vsTxt = format ["%1%2 m/s", ["", "+"] select (_vs >= 0), (round (_vs * 10)) / 10];
	private _vsCol = if (_vs < -10 && {_agl < 150}) then {_caution} else {_val};
	private _isPlane = _veh isKindOf "Plane";

	// Readout Detail: Full = every row; Minimal = speed, altitude, V/S,
	// heading, fuel, hull and the status chips. Same rows in 1st and 3rd person.
	private _min = (missionNamespace getVariable ["BPD_CloneHUD_PILOT_READOUT_MODE", 0]) == 1;
	if (true) then {
		private _dim = { format ["<t color='#8aa0a8' size='0.8'>%1</t>", _this] };
		private _v = velocity _veh;
		private _vd = vectorDir _veh;
		private _vu = vectorUp _veh;
		private _rt = _vd vectorCrossProduct _vu;
		private _vb = _veh vectorWorldToModel _v;	// [right, forward, up] m/s
		private _gsMs = sqrt (((_v select 0) ^ 2) + ((_v select 1) ^ 2));
		private _pitch = asin (((_vd select 2) max -1) min 1);
		private _bank = (-(_rt select 2)) atan2 (_vu select 2);
		private _isRotor = _veh isKindOf "Helicopter" || {getNumber (configOf _veh >> "vtol") > 0};

		// G (load factor), smoothed - same maths as the Pilot HUD, at the readout's rate
		private _now = diag_tickTime;
		if !(_veh isEqualTo (missionNamespace getVariable ["BPD_CloneHUD_flightGVeh", objNull])) then {
			BPD_CloneHUD_flightGVeh = _veh;
			BPD_CloneHUD_flightG = 1;
			BPD_CloneHUD_flightPrevV = _v;
			BPD_CloneHUD_flightPrevT = _now;
		};
		private _dt = _now - BPD_CloneHUD_flightPrevT;
		if (_dt > 0.001 && {_dt < 1}) then {
			private _acc = (_v vectorDiff BPD_CloneHUD_flightPrevV) vectorMultiply (1 / _dt);
			private _nz = ((_acc vectorAdd [0, 0, 9.81]) vectorDotProduct _vu) / 9.81;
			BPD_CloneHUD_flightG = BPD_CloneHUD_flightG + (((_nz max -5) min 12) - BPD_CloneHUD_flightG) * ((_dt * 4) min 1);
		};
		BPD_CloneHUD_flightPrevV = _v;
		BPD_CloneHUD_flightPrevT = _now;
		private _g = BPD_CloneHUD_flightG;

		private _hdg = (round (getDir _veh)) mod 360;
		if (_min) then {
			_lines pushBack (["SPD", format ["%1 km/h", _spd]] call _row);
			_lines pushBack (["ALT", format ["%1 m %2", _agl, "AGL" call _dim]] call _row);
		} else {
			_lines pushBack (["SPD", format ["%1 km/h   %2 %3", _spd, "GS" call _dim, round (_gsMs * 3.6)]] call _row);
			_lines pushBack (["ALT", format ["%1 m %2   %3 m %4", _agl, "AGL" call _dim, _asl, "ASL" call _dim]] call _row);
		};
		_lines pushBack (["V/S", _vsTxt, _vsCol] call _row);
		_lines pushBack (["HDG", format ["%1%2°", ["", "0", "00"] select ((3 - count str _hdg) max 0), _hdg]] call _row);
		if (_min) exitWith {};
		private _bCol = if (abs _bank > 60) then {_caution} else {_val};
		_lines pushBack (["ATT", format ["%1 %2%3°   <t color='%4'>%5 %6° %7</t>", "PITCH" call _dim, ["", "+"] select (_pitch >= 0), round _pitch, _bCol, "BANK" call _dim, round (abs _bank), ["", ["L", "R"] select (_bank > 0)] select (abs _bank > 1)]] call _row);
		private _gCol = if (_g > 6 || {_g < -1.5}) then {_caution} else {_val};
		private _perf = format ["<t color='%1'>%2 %3</t>", _gCol, "G" call _dim, (round (_g * 10)) / 10];
		if (_isPlane) then {
			if (_spd > 30) then {
				_perf = _perf + format ["   %1 %2°", "AOA" call _dim, round ((-(_vb select 2)) atan2 ((_vb select 1) max 0.1))];
			};
			_perf = _perf + format ["   %1 %2", "M" call _dim, (round ((vectorMagnitude _v) / 3.43)) / 100];
		};
		_lines pushBack (["PERF", _perf] call _row);
		// hover / drift (helicopters, VTOL, LAATs at low speed)
		if (_isRotor && {abs _spd < 60}) then {
			private _fw = (round ((_vb select 1) * 10)) / 10;
			private _sd = (round ((_vb select 0) * 10)) / 10;
			_lines pushBack (["DRIFT", format ["%1 m/s   %2 %3%4   %5 %6%7",
				(round ((sqrt (((_vb select 0) ^ 2) + ((_vb select 1) ^ 2))) * 10)) / 10,
				"FWD" call _dim, ["", "+"] select (_fw >= 0), _fw,
				"RGT" call _dim, ["", "+"] select (_sd >= 0), _sd]] call _row);
		};
		// custom waypoint (Shift+click on the map): range, bearing, ETA
		if (missionNamespace getVariable ["BPD_CloneHUD_PILOT_HUD_WPT", true]) then {
			private _wpos = call (missionNamespace getVariable ["BPD_CloneHUD_fnc_wptPos", { customWaypointPosition }]);
			if (count _wpos >= 2 && {!(_wpos isEqualTo [0, 0, 0])}) then {
				private _dist = _veh distance2D _wpos;
				private _dTxt = if (_dist >= 1000) then { format ["%1 km", (round (_dist / 100)) / 10] } else { format ["%1 m", round _dist] };
				private _brg = (round (_veh getDir _wpos)) mod 360;
				private _eta = "";
				if (_gsMs > 3) then {
					private _sec = round (_dist / _gsMs);
					private _ss = _sec mod 60;
					_eta = format ["   %1 %2:%3%4", "ETA" call _dim, floor (_sec / 60), ["", "0"] select (_ss < 10), _ss];
				};
				_lines pushBack (["WPT", format ["%1   %2 %3%4°%5", _dTxt, "BRG" call _dim, ["", "0", "00"] select ((3 - count str _brg) max 0), _brg, _eta]] call _row);
			};
		};
	};

	// ---- systems as bars ----
	_lines pushBack (["FUEL", fuel _veh] call _bar);
	private _engD = _veh getHitPointDamage "HitEngine";
	if (isNil "_engD") then { _engD = 0; };
	_lines pushBack (["HULL", 1 - damage _veh] call _bar);
	if (!_min) then {
		_lines pushBack (["ENG", 1 - _engD] call _bar);
		if (_isPlane) then {
			_lines pushBack (["THR", airplaneThrottle _veh, "", [0.27, 0.78, 0.84]] call _bar);
		};
	};
	// 885th ARC-170 deflectors + emergency repair
	if (!_min && {_veh getVariable ["BPD_arc_registered", false]}) then {
		private _max = (missionNamespace getVariable ["AUX_885th_ARC_ShieldMax", 1]) max 0.001;
		private _sh = (_veh getVariable ["BPD_arc_shield", 0]) / _max;
		private _pw = ["BAL", "SHLD", "ENG"] select ((_veh getVariable ["BPD_arc_power", 0]) min 2);
		_lines pushBack (["DEF", _sh, format ["%1%2 %3", round (_sh * 100), "%", _pw], [0.45, 0.75, 1]] call _bar);
	};

	// ---- status chips ----
	private _chips = [];
	private _chip = { params ["_t", ["_c", _val]]; format ["<t color='%1' font='PuristaBold'>%2</t>", _c, _t] };
	if (!_isPlane && {isAutoHoverOn _veh}) then { _chips pushBack (["AUTO HOVER", _ok] call _chip); };
	if (_veh getVariable ["BPD_arc_repairing", false]) then {
		_chips pushBack (["REPAIRING", _ok] call _chip);
	} else {
		private _rc = _veh getVariable ["BPD_arc_repairCharges", -1];
		if (_rc >= 0) then { _chips pushBack ([format ["REP %1", _rc], [_val, _caution] select (_rc == 0)] call _chip); };
	};
	private _jl = _veh getVariable ["BPD_jumpLight", -1];
	if (_jl > 0) then { _chips pushBack ([["", "JUMP RED", "JUMP GREEN"] select _jl, ["", _warn, _ok] select _jl] call _chip); };
	private _rackMax = getNumber (configOf _veh >> "BPD_atrtRackMax");
	if (_rackMax > 0) then {
		private _n = {_x isKindOf "ls_vehicle_atrt_base"} count attachedObjects _veh;
		_chips pushBack ([format ["AT-RT %1/%2", _n, _rackMax], [_val, _ok] select (_n > 0)] call _chip);
	};

	// current weapon - only when the cockpit ammo counter isn't showing it
	if (!_min && {(isNil "BPD_CloneHUD_fnc_ammoStyleNow") || {(call BPD_CloneHUD_fnc_ammoStyleNow) == 0}}) then {
		private _turret = if (player == driver _veh) then { [-1] } else { _veh unitTurret player };
		if !(_turret isEqualTo []) then {
			private _ws = weaponState [_veh, _turret];
			private _w = _ws param [0, ""];
			if (_w != "") then {
				private _wn = getText (configFile >> "CfgWeapons" >> _w >> "displayName");
				if (_wn == "") then { _wn = _w; };
				_wn = toUpper ((((_wn select [0, 18]) regexReplace ["&", "&amp;"]) regexReplace ["<", "&lt;"]) regexReplace [">", "&gt;"]);
				private _rnd = _ws param [4, 0];
				if (!isNil "BPD_CloneHUD_fnc_turretRounds") then { _rnd = [_veh, _turret, _rnd] call BPD_CloneHUD_fnc_turretRounds; };
				private _rld = if (isNil "BPD_CloneHUD_fnc_reloadInfo" || {!(missionNamespace getVariable ["BPD_CloneHUD_AMMO_RELOAD", true])}) then { "" } else {
					[[_veh, _turret] call BPD_CloneHUD_fnc_reloadInfo] call BPD_CloneHUD_fnc_reloadText };
				_lines pushBack (["WPN", format ["<t size='0.8'>%1</t>  %2%3", _wn, _rnd, ["", format ["  <t color='#ffb347'>%1</t>", _rld]] select (_rld != "")]] call _row);
			};
		};
	};
	if (_chips isNotEqualTo []) then {
		_lines pushBack format ["<t align='left' size='0.85'>%1</t>", _chips joinString "<t color='#8aa0a8'>  ·  </t>"];
	};

	// warnings live in the big banner (pilotHUD.sqf) - only here when that's off
	if !(missionNamespace getVariable ["BPD_CloneHUD_PILOT_WARN_BANNER", true]) then {
		private _warns = [];
		if (!isTouchingGround _veh && {_agl < 60} && {_vs < -12} && {((toLower (typeOf _veh)) find "laat") < 0}) then { _warns pushBack "PULL UP"; };
		if (fuel _veh < 0.1) then { _warns pushBack "LOW FUEL"; };
		if (_engD > 0.7) then { _warns pushBack "ENGINE"; };
		if (_warns isNotEqualTo [] && {(diag_tickTime % 1) < 0.6}) then {
			_lines pushBack format ["<t align='center' color='%1' font='PuristaBold'>%2</t>", _warn, _warns joinString "  |  "];
		};
	};

	_lines joinString "<br/>"
};

BPD_CloneHUD_fnc_flightTick = {
	params ["_on"];
	private _c = call BPD_CloneHUD_fnc_flightCtrl;
	if (isNull _c) exitWith {};
	private _show = _on
		&& {missionNamespace getVariable ["BPD_CloneHUD_PILOT_READOUT", true]}
		&& {cameraView in ["INTERNAL", "GUNNER"] || {missionNamespace getVariable ["BPD_CloneHUD_PILOT_READOUT_3RD", true]}}
		&& {!visibleMap}
		&& {isNull curatorCamera};
	if (!_show) exitWith { if (ctrlShown _c) then { _c ctrlShow false; }; };
	if !(_c getVariable ["bpdLayoutDone", false]) then { call BPD_CloneHUD_fnc_flightLayout; };
	_c ctrlSetStructuredText parseText ([objectParent player] call BPD_CloneHUD_fnc_flightText);
	// shrink the panel to its text, so no empty box hangs below it
	private _p = ctrlPosition _c;
	private _th = (ctrlTextHeight _c) + 0.004 * safezoneH;
	if (abs ((_p select 3) - _th) > 0.002) then {
		_c ctrlSetPosition [_p select 0, _p select 1, _p select 2, _th];
		_c ctrlCommit 0;
	};
	if (!ctrlShown _c) then { _c ctrlShow true; };
};

if (hasInterface && {isNil "BPD_CloneHUD_pilotPFH"}) then {
	BPD_CloneHUD_pilotPFH = [{
		if (isNull player) exitWith {};
		private _up = !isNil "BPD_CloneHUD_fnc_hudUp" && {call BPD_CloneHUD_fnc_hudUp};
		private _on = _up && {call BPD_CloneHUD_fnc_pilotModeNow};
		BPD_CloneHUD_pilotMode = _on;
		BPD_CloneHUD_pilotHideMarkers = _on && {missionNamespace getVariable ["BPD_CloneHUD_PILOT_MARKERS", true]};

		// the down / EMP effects drive fade on these same controls - let them finish
		private _fxBusy = (missionNamespace getVariable ["BPD_CloneHUD_empOffline", false])
			|| {(missionNamespace getVariable ["BPD_CloneHUD_downState", 0]) != 0}
			|| {missionNamespace getVariable ["BPD_CloneHUD_downRebooting", false]};
		if (!_fxBusy) then { [_on] call BPD_CloneHUD_fnc_pilotDeclutter; };

		[_on && {!_fxBusy}] call BPD_CloneHUD_fnc_flightTick;
		if (!isNil "BPD_CloneHUD_fnc_phudWarnTick") then { [_on && {!_fxBusy}] call BPD_CloneHUD_fnc_phudWarnTick; };
	}, 0.1] call CBA_fnc_addPerFrameHandler;
};
