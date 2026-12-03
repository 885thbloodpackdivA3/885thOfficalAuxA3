/*
    Function: BPD_fnc_fusionDewreck
    Salvage Wreck mode. Turn a destroyed vehicle back into a working but badly
    damaged one: no fuel, no ammo, every part at BPD_fusion_dewreckDamage.

    Time = BPD_fusion_dewreckTime x heavy multiplier. Uses BPD_fusion_dewreckCost
    % of the cell (default 100 = needs a full cell). The new vehicle is placed
    upright on the wreck's spot, facing the same way.
*/

params ["_unit"];

([_unit, BPD_fusion_range + 2] call BPD_fnc_fusionTarget) params ["_wreck"];

if (isNull _wreck || {!(_wreck isKindOf "AllVehicles")} || {_wreck isKindOf "CAManBase"}) exitWith {
    hintSilent "Fusion Cutter\nNo wreck in reach.";
};
if (alive _wreck) exitWith { hintSilent "Fusion Cutter\nThat vehicle isn't destroyed. Use Repair mode."; };
if (_wreck getVariable ["BPD_fusion_working", false]) exitWith { hintSilent "Fusion Cutter\nSomeone is already salvaging this."; };

private _cost = BPD_fusion_dewreckCost;
private _charge = [_unit] call BPD_fnc_fusionCharge;
if (_charge < _cost) exitWith {
    hintSilent format ["Fusion Cutter\nNot enough charge (%1% / %2%).", _charge, _cost];
};

private _time = BPD_fusion_dewreckTime * ([_wreck] call BPD_fnc_fusionHeavyMult);
private _reach = BPD_fusion_range + 2 + ((boundingBoxReal _wreck) select 2);

_unit setVariable ["BPD_fusion_busy", true];
_wreck setVariable ["BPD_fusion_working", true, true];

[
    "Salvaging wreck...",
    _time,
    { (_this select 0) params ["_unit", "_wreck", "", "_reach"]; [_unit, _wreck, _reach] call BPD_fnc_fusionCanContinue },
    {
        (_this select 0) params ["_unit", "_wreck", "_cost"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        [_unit, _cost] call BPD_fnc_fusionDrain;

        private _type = typeOf _wreck;
        private _pos  = getPosATL _wreck;
        private _dir  = getDir _wreck;

        { deleteVehicle _x; } forEach (crew _wreck);
        deleteVehicle _wreck;

        // Give the wreck a moment to disappear before spawning in its place.
        [{
            params ["_type", "_pos", "_dir"];
            private _veh = createVehicle [_type, [0, 0, 0], [], 0, "CAN_COLLIDE"];
            _veh setDir _dir;
            _veh setPosATL [_pos select 0, _pos select 1, ((_pos select 2) max 0) + 0.3];
            _veh setVectorUp (surfaceNormal _pos);
            _veh setFuel 0;
            _veh setVehicleAmmo 0;
            private _dmg = BPD_fusion_dewreckDamage;
            { _veh setHitIndex [_forEachIndex, _dmg, false]; } forEach ((getAllHitPointsDamage _veh) param [2, []]);
            hintSilent "Fusion Cutter\nWreck salvaged. It has no fuel or ammo and needs repairs.";
        }, [_type, _pos, _dir], 0.5] call CBA_fnc_waitAndExecute;
    },
    {
        (_this select 0) params ["_unit", "_wreck"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        if (!isNull _wreck) then { _wreck setVariable ["BPD_fusion_working", false, true]; };
        hintSilent "Fusion Cutter\nSalvage interrupted.";
    },
    [_unit, _wreck, _cost, _reach]
] call CBA_fnc_progressBar;
