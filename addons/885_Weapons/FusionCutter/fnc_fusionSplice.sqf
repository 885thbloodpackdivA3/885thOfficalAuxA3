/*
    Function: BPD_fnc_fusionSplice
    Splice mode. Cut into a hostile-crewed or locked vehicle and take the driver seat.

    Time = BPD_fusion_spliceTime x (0.5 + hull health) x heavy multiplier, so a
    battered hull is quicker to cut. Uses BPD_fusion_spliceCost % of the cell
    whether or not it works; BPD_fusion_spliceFail % chance the cut doesn't take.
    On success: unlock, throw the crew out (on their owner's machine), and move
    the engineer into the driver seat.
*/

params ["_unit"];

([_unit, BPD_fusion_range] call BPD_fnc_fusionTarget) params ["_veh"];

if (isNull _veh || {!(_veh isKindOf "AllVehicles")}) exitWith {
    hintSilent "Fusion Cutter\nNo vehicle in reach.";
};
if (!alive _veh) exitWith { hintSilent "Fusion Cutter\nIt's a wreck. Use Salvage Wreck mode."; };
if (_veh getVariable ["BPD_fusion_working", false]) exitWith { hintSilent "Fusion Cutter\nSomeone is already cutting into this."; };

private _crew = (crew _veh) select { alive _x };
private _hostile = (_crew isNotEqualTo []) && {!([side group _unit, side group (_crew select 0)] call BIS_fnc_sideIsFriendly)};
private _locked = (locked _veh) >= 2;

if (!_hostile && {_crew isNotEqualTo []}) exitWith { hintSilent "Fusion Cutter\nThat vehicle is crewed by friendlies."; };
if (!_hostile && {!_locked}) exitWith { hintSilent "Fusion Cutter\nIt isn't locked. Just get in."; };

private _cost = BPD_fusion_spliceCost;
private _charge = [_unit] call BPD_fnc_fusionCharge;
if (_charge < _cost) exitWith {
    hintSilent format ["Fusion Cutter\nNot enough charge (%1% / %2%).", _charge, _cost];
};

private _hull = _veh getHitPointDamage "HitHull";
if (isNil "_hull") then { _hull = damage _veh; };
private _time = BPD_fusion_spliceTime * (0.5 + (1 - _hull)) * ([_veh] call BPD_fnc_fusionHeavyMult);
private _reach = BPD_fusion_range + ((boundingBoxReal _veh) select 2);

_unit setVariable ["BPD_fusion_busy", true];
_veh setVariable ["BPD_fusion_working", true, true];

[
    "Splicing vehicle controls...",
    _time,
    { (_this select 0) params ["_unit", "_veh", "", "_reach"]; ([_unit, _veh, _reach] call BPD_fnc_fusionCanContinue) && {alive _veh} },
    {
        (_this select 0) params ["_unit", "_veh", "_cost"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        _veh setVariable ["BPD_fusion_working", false, true];
        [_unit, _cost] call BPD_fnc_fusionDrain;

        if (random 100 < BPD_fusion_spliceFail) exitWith {
            hintSilent "Fusion Cutter\nThe splice didn't take. Try again.";
        };

        [_veh, 0] remoteExec ["lock", _veh];
        {
            if (alive _x) then {
                _x remoteExec ["unassignVehicle", _x];
                _x remoteExec ["moveOut", _x];
            };
        } forEach crew _veh;

        [
            { params ["", "_veh"]; private _d = driver _veh; isNull _d || {!alive _d} },
            {
                params ["_unit", "_veh"];
                _unit moveInDriver _veh;
                hintSilent "Fusion Cutter\nSplice complete. You have control.";
            },
            [_unit, _veh],
            5,
            { hintSilent "Fusion Cutter\nSpliced, but the driver seat is still taken."; }
        ] call CBA_fnc_waitUntilAndExecute;
    },
    {
        (_this select 0) params ["_unit", "_veh"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        _veh setVariable ["BPD_fusion_working", false, true];
        hintSilent "Fusion Cutter\nInterrupted.";
    },
    [_unit, _veh, _cost, _reach]
] call CBA_fnc_progressBar;
