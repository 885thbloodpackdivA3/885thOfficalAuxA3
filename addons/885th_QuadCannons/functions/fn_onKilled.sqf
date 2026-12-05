/*
    885th Quad Cannons - when a unit dies, drop whatever the cannon had put away:
    the rifle (BPD_QC_primary), the launcher (HTL_CiP_launcher, during a swing) and an
    energy pack that was between inventory and gun (BPD_QC_pendingBelt, during a swing).
    Runs from an EntityKilled handler on every machine; only the machine the unit was local to acts.
*/
params ["_unit"];
if (!local _unit) exitWith {};
private _rifle = _unit getVariable ["BPD_QC_primary", []];
private _launcher = _unit getVariable ["HTL_CiP_launcher", []];
private _belt = _unit getVariable ["BPD_QC_pendingBelt", []];
{ _unit setVariable [_x, nil]; } forEach ["BPD_QC_primary", "HTL_CiP_launcher", "BPD_QC_pendingBelt"];
[_unit, [_rifle, _launcher], [_belt]] call BPD_QC_fnc_dropItems;
