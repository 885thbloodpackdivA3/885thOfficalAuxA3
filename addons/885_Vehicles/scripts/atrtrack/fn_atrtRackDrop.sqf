/*
	885th - LAAT AT-RT rack: release every racked AT-RT (pilot action).

	Arguments:
		0: OBJECT - the LAAT
*/
params ["_laat"];

private _rack = (attachedObjects _laat) select {_x isKindOf "ls_vehicle_atrt_base"};
{
	[_x] remoteExec ["BPD_fnc_atrtRackRelease", _x];
} forEach _rack;

if (isClass (configFile >> "CfgSounds" >> "TAS_Clamps")) then {playSound "TAS_Clamps"};
hint format ["AT-RT rack: %1 released", count _rack];
