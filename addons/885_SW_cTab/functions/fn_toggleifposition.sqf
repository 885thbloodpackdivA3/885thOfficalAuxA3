/*
	Name: cTab885_fnc_toggleIfPosition
	
	Author(s):
		Gundy
	
	Description:
		Toggle position of interface (display only) from left to right or reset dialog to default position
		
	
	Parameters:
		NONE
	
	Returns:
		BOOLEAN - TRUE
	
	Example:
		[] call cTab885_fnc_toggleIfPosition;
*/

private ["_displayName"];

// bail if there is no interface open
if (isNil "cTab885IfOpen") exitWith {false};

_displayName = cTab885IfOpen select 1;

if ([_displayName] call cTab885_fnc_isDialog) then {
	// reset position to default
	[_displayName,[["dlgIfPosition",[]]],true,true] call cTab885_fnc_setSettings;
} else {
	_dspIfPosition = [_displayName,"dspIfPosition"] call cTab885_fnc_getSettings;
	// toggle position
	[_displayName,[["dspIfPosition",!_dspIfPosition]]] call cTab885_fnc_setSettings;
};

true