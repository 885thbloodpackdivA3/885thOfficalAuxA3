/*
    885th Quad Cannons - give back the rifle that was put away on deploy.
    If the primary slot is already taken (picked up another gun), the rifle goes on the ground.
*/
params ["_unit"];
private _rifle = _unit getVariable ["BPD_QC_primary", []];
if (_rifle isEqualTo []) exitWith {};
_unit setVariable ["BPD_QC_primary", nil];
if (primaryWeapon _unit == "") then {
    private _loadout = getUnitLoadout _unit;
    _loadout set [0, _rifle];
    _unit setUnitLoadout _loadout;
} else {
    [_unit, [_rifle], []] call BPD_QC_fnc_dropItems;
};
