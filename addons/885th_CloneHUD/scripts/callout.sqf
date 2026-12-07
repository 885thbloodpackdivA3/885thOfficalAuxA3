/*
	885th Bloodpack Division - Clone HUD - Bearing & Range callout bar
	---------------------------------------------------------------
	One strip at the top of the visor with everything a trooper needs to
	call a contact, read left to right the way it's said on the radio:

	    BRG 274° W    RNG 342 m

	  - Bearing: where you're LOOKING (the camera), not where your body
	    faces - free-look at a contact and call it. Degrees or mils, with
	    the 16-point compass direction.
	  - Range: laser-style range to whatever is under the centre of the
	    screen (same ray as the helmet box's rangefinder). "---" when
	    there's nothing in range.
	  - Grid (off by default, Show Grid): map grid of the point you're
	    ranging, added as a third field.

	This replaces the old heading / range readouts in the helmet box -
	their slots are gone from the helmet art. Settings in Addon Options >
	885th Clone HUD > 15. Bearing & Range; placed with 2. Layout -
	Bearing & Range Bar.

	Hidden in 3rd person, on the map, in Zeus, in pilot mode (the flight
	readout has heading) and while Clone Immersive Mode is on (its clean
	visor drops the rangefinder).
*/

BPD_CloneHUD_fnc_calloutCtrl = {
	private _d = uiNamespace getVariable ["BPD_CloneHUD_INDICATOR_BASE", displayNull];
	if (isNull _d) exitWith {controlNull};
	private _c = _d displayCtrl 27772;
	if (isNull _c) then {
		_c = _d ctrlCreate ["RscStructuredText", 27772];
		// no box - plain text with a shadow, like the radar letters and helmet readouts
		_c ctrlSetBackgroundColor [0, 0, 0, 0];
		_c ctrlShow false;
		_c ctrlCommit 0;
		_c setVariable ["bpdLayoutDone", false];
	};
	_c
};

BPD_CloneHUD_fnc_calloutLayout = {
	private _c = call BPD_CloneHUD_fnc_calloutCtrl;
	if (isNull _c) exitWith {};
	private _s = ["CALLOUT"] call BPD_CloneHUD_fnc_layoutScale;
	private _grid = missionNamespace getVariable ["BPD_CloneHUD_CALLOUT_GRID", false];
	private _w = ([0.2, 0.29] select _grid) * safezoneW * _s;
	private _h = 0.034 * safezoneH * _s;
	(["CALLOUT", _w, _h] call BPD_CloneHUD_fnc_layoutPos) params ["_px", "_py"];
	_c ctrlSetPosition [_px, _py, _w, _h];
	_c ctrlSetFontHeight (0.022 * safezoneH * _s);
	_c ctrlCommit 0;
	_c setVariable ["bpdLayoutDone", true];
};

BPD_CloneHUD_fnc_calloutText = {
	private _hc = missionNamespace getVariable ["INTERIOR_OVERLAY_COLOR", [0, 0.6, 1, 1]];
	private _lab = [_hc select 0, _hc select 1, _hc select 2] call BIS_fnc_colorRGBtoHTML;
	private _tc = missionNamespace getVariable ["INFO_TEXT_COLOR", [1, 1, 1, 1]];
	private _val = [_tc select 0, _tc select 1, _tc select 2] call BIS_fnc_colorRGBtoHTML;

	// bearing: where the camera looks
	private _eye = AGLToASL positionCameraToWorld [0, 0, 0];
	private _fwd = (AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff _eye;
	private _brg = ((_fwd select 0) atan2 (_fwd select 1) + 360) mod 360;
	private _card = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"] select ((round (_brg / 22.5)) mod 16);
	private _brgTxt = if ((missionNamespace getVariable ["BPD_CloneHUD_CALLOUT_UNITS", 0]) == 1) then {
		private _mil = (round (_brg * 6400 / 360)) mod 6400;
		format ["%1%2 mil", ["", "0", "00", "000"] select ((4 - count str _mil) max 0), _mil]
	} else {
		private _deg = (round _brg) mod 360;
		format ["%1%2°", ["", "0", "00"] select ((3 - count str _deg) max 0), _deg]
	};

	// range: the helmet box's ray (camera centre, 5 km)
	private _ins = lineIntersectsSurfaces [_eye, AGLToASL positionCameraToWorld [0, 0, 5000], vehicle player, objNull, true, 1, "FIRE", "NONE"];
	private _hit = if (_ins isEqualTo []) then { [] } else { (_ins select 0) select 0 };
	private _rngTxt = if (_hit isEqualTo []) then { "---" } else { format ["%1 m", round (_hit vectorDistance (eyePos player))] };

	// labels small and in the HUD colour, values in the readout colour,
	// same condensed font as the radar's N / E / S / W
	private _sep = format ["<t color='%1' size='0.75'>    ·    </t>", _lab];
	private _txt = format [
		"<t align='center' font='RobotoCondensedBold' shadow='2'><t color='%1' size='0.75'>BRG  </t><t color='%2'>%3</t><t color='%1' size='0.75'>  %4</t>%5<t color='%1' size='0.75'>RNG  </t><t color='%2'>%6</t>",
		_lab, _val, _brgTxt, _card, _sep, _rngTxt
	];
	if (missionNamespace getVariable ["BPD_CloneHUD_CALLOUT_GRID", false]) then {
		private _g = if (_hit isEqualTo []) then { "---" } else {
			private _gp = mapGridPosition (ASLToAGL _hit);
			private _n = count _gp;
			if (_n >= 6 && {_n mod 2 == 0}) then { format ["%1 %2", _gp select [0, _n / 2], _gp select [_n / 2]] } else { _gp }
		};
		_txt = _txt + format ["%1<t color='%2' size='0.75'>GRID  </t><t color='%3'>%4</t>", _sep, _lab, _val, _g];
	};
	_txt + "</t>"
};

BPD_CloneHUD_fnc_calloutTick = {
	private _c = call BPD_CloneHUD_fnc_calloutCtrl;
	if (isNull _c) exitWith {};
	private _show = (missionNamespace getVariable ["DISPLAY_INFO", true])
		&& {!isNil "BPD_CloneHUD_fnc_hudUp" && {call BPD_CloneHUD_fnc_hudUp}}
		&& {cameraView in ["INTERNAL", "GUNNER"]}
		&& {!visibleMap}
		&& {isNull curatorCamera}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false])}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_immActive", false])}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_empOffline", false])}
		&& {(missionNamespace getVariable ["BPD_CloneHUD_downState", 0]) == 0}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_downRebooting", false])};
	if (!_show) exitWith { if (ctrlShown _c) then { _c ctrlShow false; }; };
	if !(_c getVariable ["bpdLayoutDone", false]) then { call BPD_CloneHUD_fnc_calloutLayout; };
	_c ctrlSetStructuredText parseText (call BPD_CloneHUD_fnc_calloutText);
	// fit the strip to one line of text
	private _p = ctrlPosition _c;
	private _th = (ctrlTextHeight _c) + 0.004 * safezoneH;
	if (abs ((_p select 3) - _th) > 0.002) then {
		_c ctrlSetPosition [_p select 0, _p select 1, _p select 2, _th];
		_c ctrlCommit 0;
	};
	if (!ctrlShown _c) then { _c ctrlShow true; };
};

if (hasInterface && {isNil "BPD_CloneHUD_calloutPFH"}) then {
	BPD_CloneHUD_calloutPFH = [{
		if (isNull player) exitWith {};
		call BPD_CloneHUD_fnc_calloutTick;
	}, 0.1] call CBA_fnc_addPerFrameHandler;
};
