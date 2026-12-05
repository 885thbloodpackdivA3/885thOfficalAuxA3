/*
    885th Quad Cannons - put weapons / energy packs on the ground next to a unit.
    _weapons: getUnitLoadout weapon entries [class, muzzle, pointer, optic, mag, mag2, bipod]
    _mags:    [class, ammo] pairs
*/
params ["_unit", ["_weapons", []], ["_mags", []]];
_weapons = _weapons select { _x isNotEqualTo [] };
_mags = _mags select { _x isNotEqualTo [] };
if (_weapons isEqualTo [] && {_mags isEqualTo []}) exitWith {};
private _holder = createVehicle ["GroundWeaponHolder", getPosATL _unit, [], 0.5, "CAN_COLLIDE"];
{ _holder addWeaponWithAttachmentsCargoGlobal [_x, 1]; } forEach _weapons;
{ _holder addMagazineAmmoCargo [_x select 0, 1, _x select 1]; } forEach _mags;
