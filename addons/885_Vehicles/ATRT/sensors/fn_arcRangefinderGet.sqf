/*
	885th Sensor Suite - is the local player an ARC wearing a scan rangefinder?

	True when on foot (not riding an AT-RT, not in a vehicle) with a helmet
	rangefinder from BPD_ARC_items in the NVG slot (comma list of classnames,
	child classes count; CBA setting, default "885th_ARC_Rangefinder").

	Returns player, or objNull.
*/
private _u = player;
if (!alive _u || {vehicle _u != _u} || {!isNull (call BPD_fnc_atrtSensorGetATRT)}) exitWith { objNull };
private _hmd = hmd _u;
if (_hmd == "") exitWith { objNull };
private _items = BPD_ARC_items splitString ", ";
if ((_items findIf { _hmd isKindOf [_x, configFile >> "CfgWeapons"] }) >= 0) then { _u } else { objNull }
