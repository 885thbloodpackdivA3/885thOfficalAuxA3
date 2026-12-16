/*
	V-wing swarm missiles: every shot is a twin launch - one missile from the
	left wing and one from the right, at the same instant.
	Called from the V-wing's Fired event (XEH), on the machine where the
	V-wing is local. The launcher's own missile is moved to the left gun
	muzzle ("Usti hlavne"); a second missile of the same type is created at
	the right muzzle ("Usti hlavne2") in the same frame, with the same
	heading, speed and locked target. The twin costs a round too: each shot
	takes 2 from the magazine (20 = 10 twin launches). With no round left for
	it, the shot goes out single.

	params: Fired event args [vehicle, weapon, muzzle, mode, ammo, magazine, projectile, gunner]
*/
params ["_veh", "_weapon"];
if (_weapon != "885th_VWING_SwarmLauncher" || {!local _veh}) exitWith {};
// the missile: the first object in the args that isn't a vehicle or unit
// (it isn't reliably at index 6 - the RPT once showed a string there)
private _proj = (_this select { _x isEqualType objNull && {!isNull _x} && {!(_x isKindOf "AllVehicles")} }) param [0, objNull];
if (isNull _proj) exitWith {};

// wing positions: just under each gun muzzle (fallback ~2.5 m out each side)
private _wing = {
	private _mp = _veh selectionPosition [["Usti hlavne", "Usti hlavne2"] select _this, "Memory"];
	if (_mp isEqualTo [0, 0, 0]) then { _mp = [[-2.5, 2, -0.5], [2.5, 2, -0.5]] select _this; };
	_veh modelToWorldVisualWorld (_mp vectorAdd [0, 0, -0.4])
};

// left: the launcher's own missile
_proj setPosASL (0 call _wing);

// the twin's round: rounds left in the loaded magazine (the engine has
// already taken the launcher's own missile off by now)
private _rnd = {
	private _m = (_veh currentMagazineDetailTurret [-1]) regexFind ["\((\d+)/\d+\)\[", 0];
	if (_m isEqualTo []) exitWith { -1 };
	parseNumber (((_m select 0) select 1) select 0)
};
private _left = call _rnd;
if (_left == 0) exitWith {};	// last round: single shot
if (_left > 0) then {
	_veh setAmmo [_weapon, _left - 1];
	if ((call _rnd) == _left) then {
		_veh setMagazineTurretAmmo [_veh currentMagazineTurret [-1], _left - 1, [-1]];
	};
	if ((call _rnd) == _left && {!(_veh getVariable ["BPD_vwing_twinCostLogged", false])}) then {
		_veh setVariable ["BPD_vwing_twinCostLogged", true];
		diag_log format ["[885th swarm] couldn't take the twin's round off the magazine (still %1)", _left];
	};
};

// right: its twin, same frame, same heading / speed / target
private _twin = createVehicle [typeOf _proj, [0, 0, 1000], [], 0, "CAN_COLLIDE"];
_twin setPosASL (1 call _wing);
_twin setVectorDirAndUp [vectorDir _proj, vectorUp _proj];
_twin setVelocity (velocity _proj);
private _tgt = missileTarget _proj;
// never guide onto a friendly: Arma has no config switch that stops a lock
// on a friendly aircraft, so if the lock is on one, both missiles fly
// unguided (straight on) instead
if (!isNull _tgt && {(side group _tgt) getFriend (side group _veh) >= 0.6}) then {
	_proj setMissileTarget objNull;
	_tgt = objNull;
};
if (!isNull _tgt) then { _twin setMissileTarget _tgt; };
// kill credit to the pilot (setShotParents runs on the server)
private _pilot = driver _veh;
[_twin, [_veh, _pilot]] remoteExecCall ["setShotParents", 2];
