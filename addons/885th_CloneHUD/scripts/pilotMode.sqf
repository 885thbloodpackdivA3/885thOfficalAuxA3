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
	    Flight Readout.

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
		_c ctrlSetBackgroundColor [0, 0, 0, 0.35];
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
	private _w = 0.17 * safezoneW * _s;
	private _h = 0.25 * safezoneH * _s;
	(["FLIGHT", _w, _h] call BPD_CloneHUD_fnc_layoutPos) params ["_px", "_py"];
	_c ctrlSetPosition [_px, _py, _w, _h];
	_c ctrlSetFontHeight (0.018 * safezoneH * _s);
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
		format ["<t align='left' color='%1'>%2</t><t align='right' color='%3'>%4</t>", _hud, _label, _col, _value]
	};

	private _lines = [format ["<t color='%1' size='0.8'>&gt; FLIGHT DATA</t>", _hud]];

	private _spd = round (speed _veh);
	private _agl = round ((getPos _veh) select 2);
	private _asl = round ((getPosASL _veh) select 2);
	private _vs = (velocity _veh) select 2;
	private _vsTxt = format ["%1%2 m/s", ["", "+"] select (_vs >= 0), (round (_vs * 10)) / 10];
	private _vsCol = if (_vs < -10 && {_agl < 150}) then {_caution} else {_val};

	// the Pilot HUD (pilotHUD.sqf) already shows speed / altitude / heading -
	// while it's up the readout keeps to the aircraft's systems
	private _phudUp = diag_tickTime - (missionNamespace getVariable ["BPD_CloneHUD_phudShownAt", -1]) < 0.5;
	if (!_phudUp) then {
		_lines pushBack (["SPD", format ["%1 km/h", _spd]] call _row);
		_lines pushBack (["ALT", format ["%1 m AGL", _agl]] call _row);
		_lines pushBack (["", format ["<t size='0.8'>%1 m ASL</t>", _asl]] call _row);
		_lines pushBack (["V/S", _vsTxt, _vsCol] call _row);
		private _hdg = (round (getDir _veh)) mod 360;
		_lines pushBack (["HDG", format ["%1%2°", ["", "0", "00"] select ((3 - count str _hdg) max 0), _hdg]] call _row);

		if (_veh isKindOf "Plane") then {
			_lines pushBack (["THR", (round ((airplaneThrottle _veh) * 100)) call _pct] call _row);
		};
	};
	if (!(_veh isKindOf "Plane") && {isAutoHoverOn _veh}) then { _lines pushBack (["HOVER", "AUTO", _ok] call _row); };

	private _fuel = round ((fuel _veh) * 100);
	_lines pushBack (["FUEL", _fuel call _pct, [_val, _caution, _warn] select ((parseNumber (_fuel < 25)) + (parseNumber (_fuel < 10)))] call _row);

	private _hull = round ((1 - damage _veh) * 100);
	private _engD = _veh getHitPointDamage "HitEngine";
	if (isNil "_engD") then { _engD = 0; };
	private _eng = round ((1 - _engD) * 100);
	private _hCol = [_val, _caution, _warn] select ((parseNumber (_hull < 60)) + (parseNumber (_hull < 30)));
	private _eCol = [_val, _caution, _warn] select ((parseNumber (_eng < 60)) + (parseNumber (_eng < 30)));
	_lines pushBack (["HULL", format ["<t color='%1'>%2</t>  <t color='%3'>ENG</t> <t color='%4'>%5</t>", _hCol, _hull call _pct, _hud, _eCol, _eng call _pct]] call _row);

	// current weapon of the seat you're in
	private _turret = if (player == driver _veh) then { [-1] } else { _veh unitTurret player };
	if !(_turret isEqualTo []) then {
		private _ws = weaponState [_veh, _turret];
		private _w = _ws param [0, ""];
		if (_w != "") then {
			private _name = getText (configFile >> "CfgWeapons" >> _w >> "displayName");
			if (_name == "") then { _name = _w; };
			_name = toUpper ((((_name select [0, 18]) regexReplace ["&", "&amp;"]) regexReplace ["<", "&lt;"]) regexReplace [">", "&gt;"]);
			_lines pushBack (["WPN", format ["<t size='0.8'>%1</t>  %2", _name, _ws param [4, 0]]] call _row);
		};
	};

	// 885th LAAT systems
	private _jl = _veh getVariable ["BPD_jumpLight", -1];
	if (_jl > 0) then {
		_lines pushBack (["JUMP", ["", "RED", "GREEN"] select _jl, ["", _warn, _ok] select _jl] call _row);
	};
	private _rackMax = getNumber (configOf _veh >> "BPD_atrtRackMax");
	if (_rackMax > 0) then {
		private _n = {_x isKindOf "ls_vehicle_atrt_base"} count attachedObjects _veh;
		_lines pushBack (["AT-RT", format ["%1/%2", _n, _rackMax], [_val, _ok] select (_n > 0)] call _row);
	};

	// warnings
	private _warns = [];
	if (!isTouchingGround _veh && {_agl < 60} && {_vs < -12}) then { _warns pushBack "PULL UP"; };
	if (_fuel < 10) then { _warns pushBack "LOW FUEL"; };
	if (_eng < 30) then { _warns pushBack "ENGINE"; };
	if (_warns isNotEqualTo [] && {(diag_tickTime % 1) < 0.6}) then {
		_lines pushBack format ["<t align='center' color='%1'>%2</t>", _warn, _warns joinString "  |  "];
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
	}, 0.1] call CBA_fnc_addPerFrameHandler;
};
