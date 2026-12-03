/*
    Function: BPD_fnc_fusionDoor
    Weld / Cut Door mode. Aim at a building door and pull the trigger once.

    Finds the door nearest to where you're aiming (door number read from the
    building's OpenDoor_N actions, not their order like 3AS), then runs a progress
    bar. Welding locks it with the standard bis_disabled_door_N variable (and swings
    it shut); cutting unlocks it. Uses BPD_fusion_doorCost % of the cell.
*/

params ["_unit"];

([_unit, BPD_fusion_range] call BPD_fnc_fusionTarget) params ["_house", "_hitPos"];

if (isNull _house || {!(_house isKindOf "Building")}) exitWith {
    hintSilent "Fusion Cutter\nAim at a building door.";
};

// Doors: [number, model position of its trigger point]
private _doors = [];
{
    private _cls = toLower configName _x;
    if (_cls find "opendoor" > -1) then {
        private _num = 0;
        { if (parseNumber _x > 0) exitWith { _num = parseNumber _x; }; } forEach (_cls splitString "_");
        if (_num > 0) then {
            _doors pushBack [_num, _house selectionPosition (getText (_x >> "position"))];
        };
    };
} forEach configProperties [configOf _house >> "UserActions", "isClass _x"];

if (_doors isEqualTo []) exitWith { hintSilent "Fusion Cutter\nThis building has no doors to weld."; };

private _aim = if (_hitPos isEqualTo []) then { _house worldToModel (ASLToAGL eyePos _unit) } else { _house worldToModel (ASLToAGL _hitPos) };
private _best = [1e9, 0];
{
    _x params ["_num", "_pos"];
    private _d = _pos vectorDistance _aim;
    if (_d < (_best select 0)) then { _best = [_d, _num]; };
} forEach _doors;
_best params ["_dist", "_door"];

if (_dist > 3) exitWith { hintSilent "Fusion Cutter\nNo door close to where you're aiming."; };

private _cost = BPD_fusion_doorCost;
private _charge = [_unit] call BPD_fnc_fusionCharge;
if (_charge < _cost) exitWith {
    hintSilent format ["Fusion Cutter\nNot enough charge (%1% / %2%).", _charge, _cost];
};

private _var = format ["bis_disabled_door_%1", _door];
private _weld = (_house getVariable [_var, 0]) != 1;
private _reach = (_unit distance _house) + 3;

_unit setVariable ["BPD_fusion_busy", true];

[
    ["Welding door...", "Cutting through door..."] select !_weld,
    BPD_fusion_doorTime,
    { (_this select 0) params ["_unit", "_house", "", "", "", "_reach"]; [_unit, _house, _reach] call BPD_fnc_fusionCanContinue },
    {
        (_this select 0) params ["_unit", "_house", "_door", "_weld", "_cost"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        [_unit, _cost] call BPD_fnc_fusionDrain;
        _house setVariable [format ["bis_disabled_door_%1", _door], [0, 1] select _weld, true];
        if (_weld) then {
            _house animateSource [format ["Door_%1_source", _door], 0];
            _house animate [format ["Door_%1_rot", _door], 0];
            hintSilent "Fusion Cutter\nDoor welded shut.";
        } else {
            hintSilent "Fusion Cutter\nDoor cut open.";
        };
    },
    {
        (_this select 0) params ["_unit"];
        _unit setVariable ["BPD_fusion_busy", false];
        _unit setVariable ["BPD_fusion_lastFired", time];
        hintSilent "Fusion Cutter\nInterrupted.";
    },
    [_unit, _house, _door, _weld, _cost, _reach]
] call CBA_fnc_progressBar;
