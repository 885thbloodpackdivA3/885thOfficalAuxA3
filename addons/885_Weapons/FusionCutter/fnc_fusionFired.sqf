/*
    Function: BPD_fnc_fusionFired
    Called from Extended_FiredBIS_EventHandlers (config.cpp) for every shot of 885th_FusionCutter_F.
    FiredBIS runs on every machine, so only the shooter's machine does anything.

    The round is a dummy: delete it, then run the tool for the current fire mode.
    Only the unit the local player is controlling uses the camera-based aiming; AI
    that fire it just waste the pulse.
*/

params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile"];

if (!local _unit) exitWith {};
if (!isNull _projectile) then { deleteVehicle _projectile; };
if (!hasInterface) exitWith {};

private _controlled = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", objNull];
if (isNull _controlled) then { _controlled = player; };
if (_unit != _controlled) exitWith {};

_unit setVariable ["BPD_fusion_lastFired", time];

if (_unit getVariable ["BPD_fusion_busy", false]) exitWith {};

switch (_mode) do {
    case "BPD_Repair":  { [_unit] call BPD_fnc_fusionRepair; };
    case "BPD_Door":    { [_unit] call BPD_fnc_fusionDoor; };
    case "BPD_Splice":  { [_unit] call BPD_fnc_fusionSplice; };
    case "BPD_Dewreck": { [_unit] call BPD_fnc_fusionDewreck; };
};
