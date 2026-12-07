/*
 	Name: cTab885_fnc_toggleMapTools
 	
 	Author(s):
		Gundy

 	Description:
		Toggle drawing of map tools
		
	
	Parameters:
		0: STRING - Name of uiNamespace variable for interface
 	
 	Returns:
		BOOLEAN - Draw map tools
 	
 	Example:
		cTab885DrawMapTools = call cTab885_fnc_toggleMapTools;
*/

private ["_displayName","_currentMapTools","_newMapTools"];

_displayName = _this select 0;
_currentMapTools = [_displayName,"mapTools"] call cTab885_fnc_getSettings;
_newMapTools = if (_currentMapTools) then {false} else {true};
[_displayName,[["mapTools",_newMapTools]]] call cTab885_fnc_setSettings;
_newMapTools