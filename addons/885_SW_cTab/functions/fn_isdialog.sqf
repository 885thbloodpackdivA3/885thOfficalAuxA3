/*
 	Name: cTab885_fnc_isDialog
 	
 	Author(s):
		Gundy

 	Description:
		Check if interface name ends with "dlg"
	
	Parameters:
		0: Name of interface
 	
 	Returns:
		BOOLEAN - True if interface name ends with "dlg"
 	
 	Example:
 		// returns true
		["cTab885_Tablet_dlg"] call cTab885_fnc_isDialog;
		
		// returns false
		["cTab885_TAD_dsp"] call cTab885_fnc_isDialog;
*/

private ["_interfaceName","_subArray"];

_interfaceName = _this select 0;

// select the last three characters from the interface name
_subString = _interfaceName select [(count _interfaceName) - 3];

if (_subString == "dlg") then {true} else {false};