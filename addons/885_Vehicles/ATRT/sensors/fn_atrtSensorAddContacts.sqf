/*
	885th AT-RT Sensor Suite - add spotted contacts on this machine.

	[contacts, sender] - contacts are [object, type] pairs, type is
	INF / ARM / MINE / STATIC. sender is the AT-RT pilot when another
	player's sweep was shared here (remoteExecCall to their squad or side),
	objNull for our own sweep. Our own copy of a side-wide share is ignored.

	Shared contacts are also revealed to this player (AI squadmates / target
	cycling), and get the same 3D icons; the radar window only shows while
	riding an AT-RT.

	Runs unscheduled (isNil) so the Draw3D/EachFrame handlers never see the
	list half-updated.
*/
params [["_contacts", [], [[]]], ["_sender", objNull, [objNull]]];
if (!hasInterface || {isNil "BPD_ATRT_contacts"}) exitWith {};
private _shared = !isNull _sender;
if (_shared && {_sender == player}) exitWith {};

isNil {
	private _expiry = time + BPD_ATRT_contactTime;
	{
		_x params [["_obj", objNull, [objNull]], ["_type", "INF", [""]]];
		if (!isNull _obj) then {
			private _i = BPD_ATRT_contacts findIf { (_x select 0) isEqualTo _obj };
			if (_i >= 0) then {
				(BPD_ATRT_contacts select _i) set [2, _expiry];
			} else {
				BPD_ATRT_contacts pushBack [_obj, _type, _expiry];
			};
			if (_shared && {_type != "MINE"}) then { player reveal [_obj, 2]; };
		};
	} forEach _contacts;
};

if (_shared && {BPD_ATRT_shareMessages}) then {
	systemChat format ["[AT-RT SENSORS] %1 spotted %2 contact(s)", name _sender, count _contacts];
};
