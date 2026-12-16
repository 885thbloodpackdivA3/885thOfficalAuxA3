/*
	V-wing swarm missiles: Battlefront-style lock-on HUD (players only).
	Called every frame from a Draw3D mission event (XEH_postInit.sqf).

	While you fly an 885th V-wing with the swarm launcher selected:
	  1. LOCKING - when an enemy aircraft sits inside the lock cone (32 deg,
	     100 m - 4 km), four white arrows appear around it and close in over
	     0.4 s (the launcher's weaponLockDelay).
	  2. LOCKED  - a red dashed ring snaps tight round the target and slowly
	     turns; a "NAME  range" tag and LOCKED show beside it.
	Arma doesn't let scripts read the engine's lock progress, so the arrows
	run on their own timer with the same cone and delay as the launcher. The
	target is the one you have selected (cursorTarget) when it qualifies,
	otherwise the enemy aircraft closest to your nose.

	Everything is drawn in the world round the target, kept a fixed size on
	screen (sizes are angles, scaled by distance).
*/
private _veh = vehicle player;
if (_veh == player || {!(_veh isKindOf "885th_VWING")} || {player != driver _veh} || {!alive _veh}) exitWith {
	BPD_vwing_lockTgt = objNull;
};
if (((weaponState [_veh, [-1]]) param [0, ""]) != "885th_VWING_SwarmLauncher") exitWith {
	BPD_vwing_lockTgt = objNull;
};
if (isNil "BPD_vwing_lockTgt") then { BPD_vwing_lockTgt = objNull; BPD_vwing_lockAt = 0; };

private _cone = 16;		// half of the launcher's 32 deg lock cone
private _delay = 0.4;	// = weaponLockDelay
private _myPos = getPosASLVisual _veh;
private _fwd = vectorDirVisual _veh;
// angle off the nose (deg) for a candidate, or -1 if it can't be locked
private _off = {
	if (isNull _this || {!alive _this} || {!(_this isKindOf "Air")} || {(side group _this) getFriend (side group player) >= 0.6}) exitWith { -1 };
	private _tp = getPosASLVisual _this;
	private _d = _myPos distance _tp;
	if (_d < 100 || {_d > 4000}) exitWith { -1 };
	acos ((_fwd vectorDotProduct (vectorNormalized (_tp vectorDiff _myPos))) min 1)
};

// camera space round a target: x right, y up, z depth (m); returns false if
// it's behind the camera. Sets _cx / _cy / _cz for _pt below.
private _cx = 0; private _cy = 0; private _cz = 0;
private _o0 = AGLToASL (positionCameraToWorld [0, 0, 0]);
private _ax = (AGLToASL (positionCameraToWorld [1, 0, 0])) vectorDiff _o0;
private _ay = (AGLToASL (positionCameraToWorld [0, 1, 0])) vectorDiff _o0;
private _az = (AGLToASL (positionCameraToWorld [0, 0, 1])) vectorDiff _o0;
private _cam = {
	private _rel = (getPosASLVisual _this) vectorDiff _o0;
	_cz = _rel vectorDotProduct _az;
	_cx = _rel vectorDotProduct _ax;
	_cy = _rel vectorDotProduct _ay;
	_cz >= 1
};
// screen offset (angles in deg, x right / y up) -> world point AGL
private _pt = {
	params ["_dx", "_dy"];
	positionCameraToWorld [_cx + _cz * tan _dx, _cy + _cz * tan _dy, _cz]
};

private _ct = cursorTarget;
// FRIENDLY: your selected target is a friendly aircraft in front of you -
// green ring + cross and FRIENDLY / NO LOCK, never the arrows or red ring
if (!isNull _ct && {alive _ct} && {_ct isKindOf "Air"} && {_ct != _veh}
	&& {(side group _ct) getFriend (side group player) >= 0.6}
	&& {(_myPos distance (getPosASLVisual _ct)) <= 4000}
	&& {(acos ((_fwd vectorDotProduct (vectorNormalized ((getPosASLVisual _ct) vectorDiff _myPos))) min 1)) <= _cone}) exitWith {
	BPD_vwing_lockTgt = objNull;
	if !(_ct call _cam) exitWith {};
	private _gc = [0.3, 1, 0.45, 0.95];
	private _rr = 1.5;
	for "_i" from 0 to 23 do {
		private _a1 = _i * 15; private _a2 = _a1 + 15;
		drawLine3D [[_rr * sin _a1, _rr * cos _a1] call _pt, [_rr * sin _a2, _rr * cos _a2] call _pt, _gc, 3];
	};
	drawLine3D [[-0.9, 0.9] call _pt, [0.9, -0.9] call _pt, _gc, 3];
	drawLine3D [[-0.9, -0.9] call _pt, [0.9, 0.9] call _pt, _gc, 3];
	private _d = _veh distance _ct;
	private _rng = if (_d >= 1000) then { format ["%1km", (round (_d / 100)) / 10] } else { format ["%1m", round _d] };
	// "<callsign> · <squad>", same as the Clone HUD: the first live crew member
	// with a Clone HUD callsign; else the driver (or first crew member) - their
	// name if a player, else the aircraft's name. Squad = that unit's groupId.
	private _crew = (crew _ct) select { alive _x };
	private _cs = _crew findIf { (_x getVariable ["BPD_CloneHUD_callsign", ""]) isNotEqualTo "" };
	private _ac = getText (configOf _ct >> "displayName");
	private _who = if (_cs >= 0) then {
		private _u = _crew select _cs;
		format ["%1 · %2", _u getVariable "BPD_CloneHUD_callsign", groupId group _u]
	} else {
		private _u = if (alive driver _ct) then { driver _ct } else { _crew param [0, objNull] };
		if (isNull _u) then { _ac } else {
			format ["%1 · %2", [_ac, name _u] select (isPlayer _u), groupId group _u]
		}
	};
	drawIcon3D ["", _gc, [2.0, 1.7] call _pt, 0, 0, 0, format ["FRIENDLY  %1  %2", _who, _rng], 2, 0.032, "RobotoCondensedBold", "right"];
	drawIcon3D ["", _gc, [0, -2.4] call _pt, 0, 0, 0, "NO LOCK", 2, 0.034, "RobotoCondensedBold", "center"];
};

// pick the target (enemies only - _off rules out friendlies)
private _tgt = objNull;
private _ca = _ct call _off;
if (_ca >= 0 && {_ca <= _cone}) then {
	_tgt = _ct;
} else {
	private _best = _cone;
	{
		_x params ["_o"];
		private _a = _o call _off;
		if (_a >= 0 && {_a <= _best}) then { _best = _a; _tgt = _o; };
	} forEach (getSensorTargets _veh);
};
if (isNull _tgt) exitWith { BPD_vwing_lockTgt = objNull; };
if (_tgt != BPD_vwing_lockTgt) then { BPD_vwing_lockTgt = _tgt; BPD_vwing_lockAt = diag_tickTime; };
private _k = ((diag_tickTime - BPD_vwing_lockAt) / _delay) min 1;

if !(_tgt call _cam) exitWith {};	// behind the camera

if (_k < 1) then {
	// LOCKING: four white chevrons closing in (6 deg -> 1.6 deg)
	private _r = 6 - 4.4 * (1 - (1 - _k) ^ 3);
	private _s = 0.7;	// chevron arm (deg)
	private _wc = [1, 1, 1, 0.95];
	{
		_x params ["_ux", "_uy"];
		private _tx = _ux * _r; private _ty = _uy * _r;
		// arms point back outward from the tip
		private _p0 = [_tx, _ty] call _pt;
		private _p1 = [_tx + _ux * _s, _ty + _uy * _s * 0.2] call _pt;
		private _p2 = [_tx + _ux * _s * 0.2, _ty + _uy * _s] call _pt;
		drawLine3D [_p0, _p1, _wc, 3];
		drawLine3D [_p0, _p2, _wc, 3];
	} forEach [[-0.7071, 0.7071], [0.7071, 0.7071], [0.7071, -0.7071], [-0.7071, -0.7071]];
} else {
	// LOCKED: red dashed ring (12 dashes, slowly turning) + tag
	private _rc = [1, 0.23, 0.19, 0.95];
	private _rr = 1.5;
	private _rot = (diag_tickTime * 90) mod 360;
	for "_i" from 0 to 11 do {
		private _a1 = _rot + _i * 30;
		private _a2 = _a1 + 18;
		drawLine3D [[_rr * sin _a1, _rr * cos _a1] call _pt, [_rr * sin _a2, _rr * cos _a2] call _pt, _rc, 3];
	};
	private _d = _veh distance _tgt;
	private _rng = if (_d >= 1000) then { format ["%1km", (round (_d / 100)) / 10] } else { format ["%1m", round _d] };
	private _nm = toUpper ((getText (configOf _tgt >> "displayName")) select [0, 14]);
	drawIcon3D ["", _rc, [2.0, 1.7] call _pt, 0, 0, 0, format ["%1  %2", _nm, _rng], 2, 0.032, "RobotoCondensedBold", "right"];
	drawIcon3D ["", _rc, [0, -2.4] call _pt, 0, 0, 0, "LOCKED", 2, 0.034, "RobotoCondensedBold", "center"];
};
