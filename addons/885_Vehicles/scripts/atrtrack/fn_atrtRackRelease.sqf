/*
	885th - LAAT AT-RT rack: release one AT-RT (runs where the AT-RT is local).
	Short damage immunity so the drop out of a low hover doesn't hurt.

	Arguments:
		0: OBJECT - the AT-RT unit
*/
params ["_unit"];

if (isNull _unit || {!local _unit} || {isNull attachedTo _unit}) exitWith {};

private _laat = attachedTo _unit;
_unit allowDamage false;
detach _unit;
// keep the LAAT's drift so the walker doesn't snap to a stop, plus a nudge down
_unit setVelocity ((velocity _laat) vectorAdd [0, 0, -1]);
_unit setVariable ["BPD_atrtRack_laat", objNull, true];
_unit setVariable ["BPD_atrtRack_slot", nil, true];

[_unit] spawn {
	params ["_unit"];
	sleep 3;
	if (!isNull _unit) then {_unit allowDamage true};
};
