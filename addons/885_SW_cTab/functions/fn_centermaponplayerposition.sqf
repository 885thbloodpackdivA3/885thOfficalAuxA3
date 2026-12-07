/*
 	Name: cTab885_fnc_centerMapOnPlayerPosition
 	
 	Author(s):
		Gundy

 	Description:
		Center BFT Map on current player position
	
	Parameters:
		0: STRING - Name of uiNamespace display / dialog variable
 	
 	Returns:
		BOOLEAN - TRUE
 	
 	Example:
		['cTab885_TAD_dlg'] call cTab885_fnc_centerMapOnPlayerPosition;
*/

private [];

[_this select 0,[["mapWorldPos",getPosASL vehicle cTab885_player]],true,true] call cTab885_fnc_setSettings;

true