/*
    Function: BPD_fnc_fusionRepair
    One repair pulse (called per shot in Repair mode, 4 a second while fire is held).

    Fixes the single worst-damaged part first, down to the field repair limit
    (BPD_fusion_repairCap, default 80% health). Glass and lights are left until
    everything else is done. The vehicle's overall damage counts as a part
    ("Structure"). The change is sent to whichever machine owns the vehicle.
*/

params ["_unit"];

private _range = BPD_fusion_range;
([_unit, _range] call BPD_fnc_fusionTarget) params ["_veh"];

if (isNull _veh || {!(_veh isKindOf "AllVehicles")}) exitWith {
    hintSilent "Fusion Cutter\nNo vehicle in reach.";
};
if (!alive _veh) exitWith {
    hintSilent "Fusion Cutter\nThat's a wreck. Switch to Salvage Wreck mode (F).";
};

private _floor = 1 - BPD_fusion_repairCap;   // lowest damage a field repair can reach

// If we just sent a value for this part, the owner may not have applied it yet:
// use our own newer number so pulses aren't wasted on the network delay.
private _pending = _unit getVariable ["BPD_fusion_pending", [objNull, -2, 0, -10]];
_pending params ["_pVeh", "_pIdx", "_pDmg", "_pTime"];
private _pendingLive = (_pVeh == _veh) && {time - _pTime < 1.5};

(getAllHitPointsDamage _veh) params [["_names", []], ["_sels", []], ["_dmgs", []]];

// Candidates: [tier, -damage, index, name]. Lower sorts first.
private _cands = [];
{
    private _name = _x;
    if (_name != "") then {
        private _d = _dmgs select _forEachIndex;
        if (_pendingLive && {_pIdx == _forEachIndex}) then { _d = _d min _pDmg; };
        if (_d > _floor + 0.001) then {
            private _lower = toLower _name;
            private _tier = [0, 1] select ((_lower find "glass" > -1) || {_lower find "light" > -1});
            _cands pushBack [_tier, -_d, _forEachIndex, _name];
        };
    };
} forEach _names;

private _struct = damage _veh;
if (_pendingLive && {_pIdx == -1}) then { _struct = _struct min _pDmg; };
if (_struct > _floor + 0.001) then { _cands pushBack [0, -_struct, -1, "Structure"]; };

if (_cands isEqualTo []) exitWith {
    hintSilent format ["Fusion Cutter\nField repair complete (%1%).\nAnything more needs a repair vehicle or facility.", round (BPD_fusion_repairCap * 100)];
};

_cands sort true;
(_cands select 0) params ["", "_negD", "_idx", "_name"];

private _new = ((-_negD) - BPD_fusion_repairBase * BPD_fusion_repairMult) max _floor;
["BPD_fusion_setHit", [_veh, _idx, _new], _veh] call CBA_fnc_targetEvent;
_unit setVariable ["BPD_fusion_pending", [_veh, _idx, _new, time]];

// Friendly part name
private _l = toLower _name;
private _has = { _l find _this > -1 };
private _part = switch (true) do {
    case (_name == "Structure"):  { "Structure" };
    case ("engine" call _has):    { "Engine" };
    case ("hull" call _has):      { "Hull" };
    case ("fuel" call _has):      { "Fuel tank" };
    case ("wheel" call _has):     { "Wheel" };
    case ("track" call _has):     { "Track" };
    case ("hrotor" call _has):    { "Main rotor" };
    case ("vrotor" call _has):    { "Tail rotor" };
    case ("avionics" call _has):  { "Avionics" };
    case ("turret" call _has):    { "Turret" };
    case ("gun" call _has):       { "Gun" };
    case ("glass" call _has):     { "Glass" };
    case ("light" call _has):     { "Light" };
    default {
        private _s = _name;
        if ((toLower _s) find "hit" == 0) then { _s = _s select [3]; };
        _s
    };
};

hintSilent format ["Fusion Cutter\n%1: %2%\nParts left to fix: %3\nCell: %4%",
    _part, round ((1 - _new) * 100), count _cands, [_unit] call BPD_fnc_fusionCharge];
