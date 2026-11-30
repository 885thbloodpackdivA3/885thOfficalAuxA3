/*
	885th - LAAT AT-RT rack: attach one AT-RT (runs where the AT-RT is local).

	Arguments:
		0: OBJECT - the AT-RT unit
		1: OBJECT - the LAAT
		2: ARRAY  - model-space offset in the LAAT
*/
params ["_unit", "_laat", "_offset"];

if (!local _unit || {!alive _unit} || {!alive _laat} || {!isNull attachedTo _unit}) exitWith {
	if (!isNull _unit && {isNull attachedTo _unit}) then {_unit setVariable ["BPD_atrtRack_slot", nil, true]};
};

_unit attachTo [_laat, _offset];
_unit setDir 0;		// relative to the LAAT: face forward
_unit setVariable ["BPD_atrtRack_laat", _laat, true];

// Watch for the LAAT dying / being deleted, or the AT-RT being released
[_unit, _laat] spawn {
	params ["_unit", "_laat"];
	waitUntil {
		sleep 1;
		isNull _unit || {!alive _unit} || {!alive _laat} || {attachedTo _unit != _laat}
	};
	if (isNull _unit) exitWith {};
	if (attachedTo _unit == _laat && {!isNull _laat}) then {
		// LAAT destroyed with us aboard: just let go (no fall-damage immunity -
		// at altitude that would only delay the landing)
		detach _unit;
	};
	_unit setVariable ["BPD_atrtRack_laat", objNull, true];
	_unit setVariable ["BPD_atrtRack_slot", nil, true];
};
