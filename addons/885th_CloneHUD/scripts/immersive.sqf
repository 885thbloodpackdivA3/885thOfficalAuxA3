/*
	885th Bloodpack Division - Clone HUD - Clone Immersive Mode
	---------------------------------------------------------------
	Per-player visor style (Addon Options > 885th Clone HUD > 14. Immersive):
	the view from inside a clone helmet. Inspired by the clone helmet POV
	in the work of PanMann Pictures (YouTube).

	  - Helmet interior: dark brow and V cheek plates
	    (textures\immersive\immersive_frame_ca.paa), drawn on the HUD's
	    overlay layer so every HUD element stays on top of it. The normal
	    visor frame / interior lines fade out while it's on.
	  - Glass: a blue ColorCorrections tint and a RadialBlur that softens
	    the edges and keeps the centre sharp.
	  - Holo shimmer: a seamless caustic strip scrolling slowly along the
	    top of the glass.
	  - GPS: metres to the nearest active OBJECTIVE you received through
	    the intel system, in Arma's LCD14 seven-segment font - hundreds big,
	    the last two digits small (991 m reads "9 91"). Green on site.

	Aiming down sights fades the frame, shimmer and blur out and drops the
	tint, so nothing gets in the way of a scope. Using the scroll / action
	menu or the ACE menu fades the frame to a faint outline (Arma draws its
	scroll menu under mod overlays, so the plates would cover it). Off in vehicles unless
	"Immersive in Vehicles" is on, and always off in pilot mode (the
	cockpit HUD takes over), on the map, in Zeus, and while the EMP /
	down effects run. Every setting applies live.
*/

BPD_CloneHUD_immActive = false;
BPD_CloneHUD_immFx = [-1, -1];	// [ColorCorrections, RadialBlur] handles
BPD_CloneHUD_immFxKey = [];
BPD_CloneHUD_immStdIds = [28636, 28637, 27637];	// normal visor frame, interior overlay, interior lines
// "Clean visor": everything else the HUD draws fades out while immersive
// is on. Kept: squad list (27650), Intel Log (27710), the tactical link
// panel (Tac Map / cTab / helm cam, 27680-27686 + 27730), radio comms
// strip (27700-27701), kill counter (27720), HUD crosshair (27760), the
// ammo counter (Style A / B panel 27690-27699, or the Default box's rounds
// and mags), the message log (its own display), intel / ping markers
// (their own pool) and immersive's own frame, glass and GPS.
BPD_CloneHUD_immClutterIds = [27638, 27639, 27640, 27641, 27642, 27643, 27644, 27646]	// trooper figure, limbs, CRT
	+ [27651, 27652, 27653, 27654, 27655, 27656, 27657, 27658, 27659, 27660, 27661, 27662, 27663, 27664, 27665, 27666, 27667, 27668, 27669, 27670, 27671, 27675, 27676, 27677, 27678];	// radar
// helmet info box text (HUD_INFO) kept with the Default ammo style: rounds +
// mags of each tier. Heading, rangefinder and the RC LR / SR / ALT go.
BPD_CloneHUD_immInfoKeep = [40860, 40861, 40864, 40865, 40868, 40869];

// ppEffectCreate fails on a priority already taken: walk up until one is free
BPD_CloneHUD_fnc_immFxCreate = {
	params ["_type", "_prio"];
	private _h = -1;
	for "_i" from 0 to 40 do {
		_h = ppEffectCreate [_type, _prio + _i];
		if (_h >= 0) exitWith {};
	};
	_h
};

BPD_CloneHUD_fnc_immCtrls = {
	private _d = uiNamespace getVariable ["BPD_CloneHUD_OVERLAY_BASE", displayNull];
	if (isNull _d) exitWith { [] };
	private _c = _d displayCtrl 27901;
	if (isNull _c) then {
		{
			_x params ["_idc", "_cls"];
			private _n = _d ctrlCreate [_cls, _idc];
			_n ctrlShow false;
			_n ctrlCommit 0;
		} forEach [[27907, "RscPicture"], [27908, "RscPicture"], [27902, "RscPicture"], [27903, "RscPicture"], [27901, "RscPicture"], [27904, "RscText"], [27905, "RscText"], [27906, "RscText"]];
		(_d displayCtrl 27901) ctrlSetText "\885th_CloneHUD\textures\immersive\immersive_frame_ca.paa";
		{ (_d displayCtrl _x) ctrlSetText "\885th_CloneHUD\textures\immersive\immersive_rayshield_a_ca.paa"; } forEach [27902, 27903];
		{ (_d displayCtrl _x) ctrlSetText "\885th_CloneHUD\textures\immersive\immersive_rayshield_b_ca.paa"; } forEach [27907, 27908];
		{ (_d displayCtrl _x) ctrlSetFont "LCD14"; } forEach [27904, 27905];
		(_d displayCtrl 27906) ctrlSetFont "EtelkaMonospacePro";
		BPD_CloneHUD_immFrameKey = [];
	};
	[27901, 27902, 27903, 27904, 27905, 27906, 27907, 27908] apply { _d displayCtrl _x }
};

// Fade the HUD's normal visor frame - and, with "Squad List & Intel Only",
// every other HUD element - while immersive is on. Restores only what it
// hid. Re-run every tick while on, so controls the HUD (re)creates later
// get hidden too.
BPD_CloneHUD_fnc_immFadeCtrl = {
	params ["_c", "_hide"];
	if (_hide) then {
		if (ctrlFade _c < 1) then { _c ctrlSetFade 1; _c ctrlCommit 0.3; };
		_c setVariable ["bpdImmHid", true];
	} else {
		if (_c getVariable ["bpdImmHid", false]) then {
			_c setVariable ["bpdImmHid", nil];
			if !(_c getVariable ["bpdPilotHid", false]) then { _c ctrlSetFade 0; _c ctrlCommit 0.3; };
		};
	};
};
BPD_CloneHUD_fnc_immStdFrame = {
	params ["_hide"];
	private _clean = _hide && {missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_CLEAN", true]};
	BPD_CloneHUD_immHideMarkers = _clean;	// scanner markers / name tags (icon2d.sqf)
	{
		private _d = uiNamespace getVariable [_x, displayNull];
		if (!isNull _d) then {
			{
				private _c = _d displayCtrl _x;
				if (!isNull _c) then { [_c, _hide] call BPD_CloneHUD_fnc_immFadeCtrl; };
			} forEach BPD_CloneHUD_immStdIds;
			{
				private _c = _d displayCtrl _x;
				if (!isNull _c) then { [_c, _clean] call BPD_CloneHUD_fnc_immFadeCtrl; };
			} forEach BPD_CloneHUD_immClutterIds;
		};
	} forEach ["BPD_CloneHUD_OVERLAY_BASE", "BPD_CloneHUD_INDICATOR_BASE"];
	// Helmet info box art. P1 / P2 / RC all share idc 27645, so displayCtrl
	// only ever found the first - the other two stayed up as empty boxes.
	{
		private _c = (missionNamespace getVariable [_x, []]) param [0, controlNull];
		if (!isNull _c) then { [_c, _clean] call BPD_CloneHUD_fnc_immFadeCtrl; };
	} forEach ["HUD_infoDisplay", "P2_infoDisplay", "RC_infoDisplay"];
	// Helmet info box text: with the Default ammo style the rounds / mags
	// stay as the ammo counter; heading and the rangefinder always go.
	private _keepAmmo = (missionNamespace getVariable ["BPD_CloneHUD_AMMO_STYLE", 0]) == 0;
	private _info = uiNamespace getVariable ["HUD_INFO", displayNull];
	if (!isNull _info) then {
		{
			[_x, _clean && {!_keepAmmo || {!(ctrlIDC _x in BPD_CloneHUD_immInfoKeep)}}] call BPD_CloneHUD_fnc_immFadeCtrl;
		} forEach allControls _info;
	};
};

// The HUD colour (4. Look & Colors - Interior Overlay) brought up to full
// brightness, so dark picks still read as a colour on the visor.
BPD_CloneHUD_fnc_immHudColor = {
	private _c = (missionNamespace getVariable ["INTERIOR_OVERLAY_COLOR", [0, 0.6, 1, 1]]) select [0, 3];
	private _m = selectMax _c;
	if (_m < 0.05) exitWith { [0, 0.6, 1] };
	_c apply { _x / _m }
};

BPD_CloneHUD_fnc_immOff = {
	{ if (_x >= 0) then { _x ppEffectEnable false; ppEffectDestroy _x; }; } forEach BPD_CloneHUD_immFx;
	BPD_CloneHUD_immFx = [-1, -1];
	BPD_CloneHUD_immFxKey = [];
	{ if (!isNull _x) then { _x ctrlShow false; }; } forEach (call BPD_CloneHUD_fnc_immCtrls);
	[false] call BPD_CloneHUD_fnc_immStdFrame;
	if (BPD_CloneHUD_immActive) then {
		BPD_CloneHUD_immActive = false;
		if (!isNil "BPD_CloneHUD_fnc_msgLayout") then { [true] call BPD_CloneHUD_fnc_msgLayout; };
	};
};

// Metres to the nearest active objective this player received (-1 = none)
BPD_CloneHUD_fnc_immObjDist = {
	if (isNil "BPD_CloneHUD_intelReceived") exitWith {-1};
	private _best = -1;
	{
		_y params ["_type", "", "", ["_pos", []]];
		if (_type == 2 && {_pos isNotEqualTo []}) then {
			private _d = (getPosASL player) distance2D _pos;
			if (_best < 0 || {_d < _best}) then { _best = _d; };
		};
	} forEach BPD_CloneHUD_intelReceived;
	_best
};

BPD_CloneHUD_fnc_immTick = {
	private _want = (missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE", false])
		&& {!isNil "BPD_CloneHUD_fnc_hudUp"} && {call BPD_CloneHUD_fnc_hudUp}
		&& {!visibleMap} && {isNull curatorCamera}
		&& {cameraView in ["INTERNAL", "GUNNER"]}	// first person / aiming only - never 3rd person
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false])}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_empOffline", false])}
		&& {(missionNamespace getVariable ["BPD_CloneHUD_downState", 0]) == 0}
		&& {vehicle player == player || {missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_VEHICLE", false]}};
	if (!_want) exitWith { if (BPD_CloneHUD_immActive || {(BPD_CloneHUD_immFx select 0) >= 0}) then { call BPD_CloneHUD_fnc_immOff; }; };

	private _ctrls = call BPD_CloneHUD_fnc_immCtrls;
	if (_ctrls isEqualTo []) exitWith {};
	_ctrls params ["_frame", "_sh1", "_sh2", "_gBig", "_gSmall", "_gLab", "_shb1", "_shb2"];
	// keep the decluttered elements hidden (setting changes, controls the HUD recreates)
	if (BPD_CloneHUD_immActive && {diag_tickTime > (missionNamespace getVariable ["BPD_CloneHUD_immNextSweep", 0])}) then {
		BPD_CloneHUD_immNextSweep = diag_tickTime + 0.5;
		[true] call BPD_CloneHUD_fnc_immStdFrame;
	};
	if (!BPD_CloneHUD_immActive) then {
		BPD_CloneHUD_immActive = true;
		[true] call BPD_CloneHUD_fnc_immStdFrame;
		// the message log moves down out of the GPS readout's way
		if (!isNil "BPD_CloneHUD_fnc_msgLayout") then { [true] call BPD_CloneHUD_fnc_msgLayout; };
	};

	private _ads = cameraView == "GUNNER";
	private _tint = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_TINT", 0.55];
	private _blur = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_BLUR", 6];
	private _fs = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_FRAME_SIZE", 1];
	private _fo = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_FRAME_OPACITY", 1];
	private _shimOn = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_SHIMMER", true];
	private _gpsOn = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_GPS", true];
	// HUD colour (4. Look & Colors), the same one the normal visor uses
	private _hc = call BPD_CloneHUD_fnc_immHudColor;
	_hc params ["_hr", "_hg", "_hb"];

	// ---- glass (post-process): only re-adjusted when something changed ----
	private _key = [_ads, _tint, _blur, _hc];
	if (_key isNotEqualTo BPD_CloneHUD_immFxKey) then {
		BPD_CloneHUD_immFxKey = _key;
		if ((BPD_CloneHUD_immFx select 0) < 0) then {
			BPD_CloneHUD_immFx = [["ColorCorrections", 1531] call BPD_CloneHUD_fnc_immFxCreate, ["RadialBlur", 1031] call BPD_CloneHUD_fnc_immFxCreate];
		};
		BPD_CloneHUD_immFx params ["_cc", "_rb"];
		private _t = _tint * ([1, 0.35] select _ads);
		if (_cc >= 0) then {
			_cc ppEffectEnable (_t > 0.01);
			// blend toward the HUD colour (default blue: [0, 0.35, 0.6] / [0.85, 1.03, 1.15])
			_cc ppEffectAdjust [1, 1 + _t * 0.05, 0, [_hr * 0.6, _hg * 0.6, _hb * 0.6, _t * 0.35], [0.85 + _hr * 0.3, 0.85 + _hg * 0.3, 0.85 + _hb * 0.3, 1 - _t * 0.3], [0.299, 0.587, 0.114, 0]];
			_cc ppEffectCommit 0.3;
		};
		if (_rb >= 0) then {
			private _p = _blur * 0.0015;
			_rb ppEffectEnable (!_ads && {_blur > 0});
			_rb ppEffectAdjust [_p, _p, 0.32 - _blur * 0.008, 0.32 - _blur * 0.008];
			_rb ppEffectCommit 0.3;
		};
	};

	// ---- helmet interior frame ----
	private _fkey = [_fs, _fo, safezoneW, safezoneH, _hc];
	if (_fkey isNotEqualTo (missionNamespace getVariable ["BPD_CloneHUD_immFrameKey", []])) then {
		BPD_CloneHUD_immFrameKey = _fkey;
		_frame ctrlSetPosition [safezoneX - safezoneW * (_fs - 1) / 2, safezoneY - safezoneH * (_fs - 1) / 2, safezoneW * _fs, safezoneH * _fs];
		// plates stay dark; their lit edges pick up the HUD colour
		_frame ctrlSetTextColor [0.45 + 0.55 * _hr, 0.45 + 0.55 * _hg, 0.45 + 0.55 * _hb, _fo];
		_frame ctrlCommit 0;
	};
	if (!ctrlShown _frame) then { _frame ctrlShow true; };
	// Arma draws its scroll / action menu UNDER mod overlays, so the plates
	// would hide it. While the menu is in use (scroll / action key in the
	// last few seconds - vanillaHud.sqf - or the ACE menu open) the frame
	// steps back to a faint outline, then returns.
	private _menu = diag_tickTime < (missionNamespace getVariable ["BPD_CloneHUD_immMenuUntil", -1])
		|| {missionNamespace getVariable ["BPD_CloneHUD_aceMenuOpen", false]}
		|| {!isNull (findDisplay 602)};	// inventory open
	private _fade = call {
		if (_ads) exitWith {1};
		if (_menu) exitWith {0.85};
		0
	};
	if ((ctrlFade _frame) != _fade) then { _frame ctrlSetFade _fade; _frame ctrlCommit ([0.25, 0.15] select _menu); };

	// ---- ray-shield shimmer ----
	// Two seamless energy-web strips (A: big cells, crisp veins; B: small
	// cells, softer) drift in opposite directions, so where their veins
	// cross the pattern keeps re-forming. Brightness flickers on a few
	// out-of-step pulses with an occasional surge, like a ray shield.
	private _shim = _shimOn && {!_ads};
	{ if (ctrlShown _x != _shim) then { _x ctrlShow _shim; }; } forEach [_sh1, _sh2, _shb1, _shb2];
	if (_shim) then {
		private _t = diag_tickTime;
		private _str = missionNamespace getVariable ["BPD_CloneHUD_IMMERSIVE_SHIMMER_STR", 1];
		// a thin band just under the brow - the middle of the visor stays clear
		private _y = safezoneY + 0.07 * safezoneH;
		private _h = 0.22 * safezoneH;
		private _surge = (sin (_t * 37)) max 0;	// slow beat
		_surge = _surge ^ 12;	// rare, short peaks
		private _flA = 0.62 + 0.14 * sin (_t * 410) + 0.08 * sin (_t * 1130) + 0.35 * _surge;
		private _flB = 0.5 + 0.12 * sin (_t * 530 + 60) + 0.1 * sin (_t * 1490) + 0.25 * _surge;
		private _base = (0.35 + 0.6 * _tint) * _str;
		private _offA = (_t * 0.010 * safezoneW) mod safezoneW;
		private _offB = safezoneW - ((_t * 0.017 * safezoneW) mod safezoneW);
		// a slight vertical breathing so the web never sits still
		private _bob = 0.004 * safezoneH * sin (_t * 23);
		_sh1 ctrlSetPosition [safezoneX - _offA, _y + _bob, safezoneW, _h];
		_sh2 ctrlSetPosition [safezoneX - _offA + safezoneW, _y + _bob, safezoneW, _h];
		_shb1 ctrlSetPosition [safezoneX - _offB, _y - _bob, safezoneW, _h];
		_shb2 ctrlSetPosition [safezoneX - _offB + safezoneW, _y - _bob, safezoneW, _h];
		// tinted toward the HUD colour, a little white kept so the veins stay bright
		private _sc = _hc apply { 0.3 + 0.7 * _x };
		{ _x ctrlSetTextColor (_sc + [(_base * _flA) min 1]); _x ctrlCommit 0; } forEach [_sh1, _sh2];
		{ _x ctrlSetTextColor (_sc + [(_base * _flB * 0.6) min 1]); _x ctrlCommit 0; } forEach [_shb1, _shb2];
	};

	// ---- GPS to the nearest objective ----
	private _d = if (_gpsOn) then { call BPD_CloneHUD_fnc_immObjDist } else { -1 };
	private _gps = _d >= 0;
	{ if (ctrlShown _x != _gps) then { _x ctrlShow _gps; }; } forEach [_gBig, _gSmall, _gLab];
	if (_gps) then {
		_d = round _d;
		private _onSite = _d <= 10;
		// HUD colour (softened toward white for the LCD glow); green on site
		private _col = if (_onSite) then { [0.43, 0.88, 0.63, 0.95] } else { (_hc apply { 0.3 + 0.7 * _x }) + [0.95] };
		private _a = [1, 0.3] select _ads;
		private _h = 0.085 * safezoneH;
		private _x0 = safezoneX + 0.05 * safezoneW;
		private _y0 = safezoneY + 0.165 * safezoneH;
		_gBig ctrlSetFontHeight _h;
		_gBig ctrlSetText str (floor (_d / 100));
		_gBig ctrlSetPosition [_x0, _y0, 0.2 * safezoneW, _h * 1.1];
		_gBig ctrlCommit 0;
		private _bw = ctrlTextWidth _gBig;
		private _small = _d mod 100;
		_gSmall ctrlSetFontHeight (_h * 0.45);
		_gSmall ctrlSetText ([str _small, "0" + str _small] select (_small < 10));
		_gSmall ctrlSetPosition [_x0 + _bw + 0.004 * safezoneW, _y0 + _h * 0.52, 0.08 * safezoneW, _h * 0.5];
		_gLab ctrlSetFontHeight (0.018 * safezoneH);
		_gLab ctrlSetText (if (_onSite) then {"OBJ - ON SITE"} else { format ["OBJ - %1 M", _d] });
		_gLab ctrlSetPosition [_x0, _y0 + _h * 1.1, 0.2 * safezoneW, 0.025 * safezoneH];
		{
			_x ctrlSetTextColor [_col select 0, _col select 1, _col select 2, (_col select 3) * _a];
			_x ctrlCommit 0;
		} forEach [_gBig, _gSmall, _gLab];
	};
};

// Scroll menu in use, for the frame fade above. Only scrolling opens /
// keeps the menu up, so only that starts the (short) window; using an
// action closes the menu, so it ends the window right away. (The HUD's own
// 5 s window in vanillaHud.sqf also starts on the Action keys - far too
// often for the frame, which kept going see-through.)
if (hasInterface && {isNil "BPD_CloneHUD_immMenuEHs"}) then {
	BPD_CloneHUD_immMenuEHs = (["nextAction", "prevAction"] apply {
		addUserActionEventHandler [_x, "Activate", { BPD_CloneHUD_immMenuUntil = diag_tickTime + 3; }]
	}) + (["Action", "ActionContext"] apply {
		addUserActionEventHandler [_x, "Activate", { BPD_CloneHUD_immMenuUntil = -1; }]
	});
};

if (hasInterface && {isNil "BPD_CloneHUD_immPFH"}) then {
	BPD_CloneHUD_immPFH = [{ call BPD_CloneHUD_fnc_immTick; }, 0] call CBA_fnc_addPerFrameHandler;
};
