/*
	885th - LAAT AT-RT rack: action conditions (kept cheap - runs every frame
	for everyone in action range, so the cheapest / most-often-false test goes
	first).

	Arguments:
		0: OBJECT - the LAAT
		1: STRING - "load" (pilot/co-pilot, rack not full, near stopped)
		            "drop" (pilot/co-pilot, something racked, low and slow)
		            "self" (the local AT-RT is racked in this LAAT, LAAT low and slow)
	Returns: BOOL
*/
params ["_laat", ["_mode", "load"]];

if (!alive _laat) exitWith {false};

private _lowSlow = {speed _laat < 15 && {((getPos _laat) select 2) < 6}};
private _racked  = {{_x isKindOf "ls_vehicle_atrt_base"} count attachedObjects _laat};

switch (_mode) do {
	case "load": {
		speed _laat < 10
		&& {[_laat] call BPD_fnc_jumpLightCanUse}
		&& {(call _racked) < getNumber (configOf _laat >> "BPD_atrtRackMax")}
	};
	case "drop": {
		[_laat] call BPD_fnc_jumpLightCanUse
		&& {(call _racked) > 0}
		&& _lowSlow
	};
	case "self": {
		private _unit = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", player];
		if (isNull _unit) then {_unit = player};
		attachedTo _unit == _laat
		&& _lowSlow
	};
	default {false};
};
