/*
	885th - LAAT AT-RT rack: clamp nearby AT-RTs into the troop bay (pilot action).

	The Legion Studios AT-RT is a soldier (Man) class, not a vehicle, so the
	engine's vehicle-in-vehicle system (used by boxloader) can't carry it. It is
	attached to the LAAT instead, like the 3AS LAAT/C mag-lift does for vehicles.

	What's racked is read straight from attachedObjects (global, always right),
	not kept in a separate list two machines could both be writing. Each racked
	AT-RT remembers its slot ("BPD_atrtRack_slot"), so a new one never lands on
	top of one already in the bay.

	Arguments:
		0: OBJECT - the LAAT
*/
params ["_laat"];

// a clamp already in flight (attach is remoteExec'd, so it lands a moment later)
if ((_laat getVariable ["BPD_atrtRack_busy", -1]) > time) exitWith {};
_laat setVariable ["BPD_atrtRack_busy", time + 1.5, true];

private _max   = getNumber (configOf _laat >> "BPD_atrtRackMax");
private _range = 15;	// m from the middle of the bay

private _rack = (attachedObjects _laat) select {_x isKindOf "ls_vehicle_atrt_base" && {alive _x}};
if (count _rack >= _max) exitWith {hint format ["AT-RT rack is full (%1/%1)", _max]};

private _slots = [_laat, _max] call BPD_fnc_atrtRackSlots;
private _used  = _rack apply {_x getVariable ["BPD_atrtRack_slot", -1]};
private _free  = [];
for "_i" from 0 to (count _slots - 1) do { if !(_i in _used) then {_free pushBack _i} };

private _mid = [0, 0, 0];
{_mid = _mid vectorAdd _x} forEach _slots;
_mid = _laat modelToWorld (_mid vectorMultiply (1 / count _slots));

private _candidates = (nearestObjects [_mid, ["ls_vehicle_atrt_base"], _range]) select {
	alive _x
	&& {isNull objectParent _x}
	&& {isNull attachedTo _x}
	&& {isNil {_x getVariable "BPD_atrtRack_slot"}}	// not mid-clamp into another LAAT
};
if (_candidates isEqualTo []) exitWith {hint format ["No AT-RTs within %1 m of the troop bay", _range]};

private _added = 0;
{
	if (_free isEqualTo []) then {break};
	private _slot = _free deleteAt 0;
	_x setVariable ["BPD_atrtRack_slot", _slot, true];
	[_x, _laat, _slots select _slot] remoteExec ["BPD_fnc_atrtRackAttach", _x];
	_added = _added + 1;
} forEach _candidates;

if (isClass (configFile >> "CfgSounds" >> "TAS_Clamps")) then {playSound "TAS_Clamps"};
hint format ["AT-RT rack: %1/%2 clamped", count _rack + _added, _max];
