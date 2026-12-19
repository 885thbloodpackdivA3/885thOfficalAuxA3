/*
    Author: 885th Bloodpack Division
    BPD_fnc_vwingEject - params: [vehicle, unit (default: player)]

    In-flight eject for the 885th V-wing. Replaces the vanilla Buzzard
    ejection (bis_fnc_planeEjection) that 3AS_Vwing_base inherits: that script
    needs the Buzzard's ejection-seat rail animation and pos_eject memory point,
    which the 3AS V-wing model doesn't have. The pilot got moved into an
    ejection seat glued inside the jet and its waitUntil never finished, so you
    could not get out at all once moving.

    This one throws the pilot clear above the canopy, keeps them invulnerable
    for the first moments (so the airframe or the blast can't kill them) and
    puts them under a steerable parachute.
    Run where _unit is local (player action, or the AI hit handler on the
    vehicle owner).
*/
params [["_veh", objNull, [objNull]], ["_unit", player, [objNull]]];

if (isNull _veh || {isNull _unit} || {!alive _unit} || {objectParent _unit != _veh}) exitWith {};
if (_unit getVariable ["BPD_vwing_ejecting", false]) exitWith {};
_unit setVariable ["BPD_vwing_ejecting", true];
// stops the vanilla ejection if anything else still calls it on this jet
_veh setVariable ["bis_ejected", true, true];

[_veh, _unit] spawn {
    params ["_veh", "_unit"];

    private _vel = velocity _veh;
    private _up = vectorUp _veh;
    // clear of the canopy and wings, slightly behind the cockpit
    private _posASL = _veh modelToWorldWorld [0, -3, 4];
    private _wasVulnerable = isDamageAllowed _unit;
    _unit allowDamage false;

    moveOut _unit;
    private _t = time + 2;
    waitUntil { isNull objectParent _unit || {time > _t} };
    if (!isNull objectParent _unit) exitWith {
        _unit allowDamage _wasVulnerable;
        _unit setVariable ["BPD_vwing_ejecting", false];
    };

    // AI: don't try to climb back into the jet
    if (!isPlayer _unit) then {
        unassignVehicle _unit;
        [_unit] allowGetIn false;
    };

    _unit setPosASL _posASL;
    // keep part of the jet's speed, kick out along the jet's up axis
    // (eject inverted near the ground and you go down - like a real seat)
    _unit setVelocity ((_vel vectorMultiply 0.35) vectorAdd (_up vectorMultiply 22));
    if (isPlayer _unit) then { playSound "Plane_Fighter_01_ejection_in_sound" };

    // let the pilot clear the airframe, then open the chute
    sleep 0.8;

    if (alive _unit && {isNull objectParent _unit} && {(getPosATL _unit select 2) > 3}) then {
        private _chute = createVehicle ["Steerable_Parachute_F", [0, 0, 1000], [], 0, "CAN_COLLIDE"];
        _chute setPosASL (getPosASL _unit);
        _chute setDir getDir _unit;
        _chute setVelocity ((velocity _unit) vectorMultiply 0.25);
        _unit moveInDriver _chute;
        private _t2 = time + 2;
        waitUntil { objectParent _unit == _chute || {time > _t2} };
        // brief lock so the still-held Eject / Get Out key can't drop them out
        _chute lock 2;
        sleep 1.5;
        if (!isNull _chute) then { _chute lock 0 };
    };

    _unit allowDamage _wasVulnerable;
    _unit setVariable ["BPD_vwing_ejecting", false];

    // abandoned jet: cut the fuel so it glides down instead of flying off
    if (!isNull _veh && {alive _veh} && {crew _veh findIf {alive _x} < 0}) then {
        [_veh, 0] remoteExecCall ["setFuel", _veh];
    };
};
