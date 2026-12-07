/*
 	Name: cTab885_fnc_onIfKeyDown
 	
 	Author(s):
		Gundy, Riouken

 	Description:
		Process onKeyDown events from cTab885 dialogs
		
	
	Parameters:
		0: OBJECT  - Display that called the onKeyDown event
		1: INTEGER - DIK code of onKeyDown event
		2: BOOLEAN - Shift key pressed
		3: BOOLEAN - Ctrl key pressed
		4: BOOLEAN - Alt key pressed
 	
 	Returns:
		BOOLEAN - If onKeyDown event was acted upon
 	
 	Example:
		[_display,_dikCode,_shiftKey,_ctrlKey,_altKey] call cTab885_fnc_onIfKeyDown;
*/

#include "\a3\editor_f\Data\Scripts\dikCodes.h"

private["_display","_dikCode","_shiftKey","_ctrlKey","_altKey","_displayName","_mapTypes","_currentMapType","_currentMapTypeIndex","_ctrlScreen","_markerIndex"];

_display = _this select 0;
_displayName = cTab885IfOpen select 1;
_dikCode = _this select 1;
_shiftKey = _this select 2;
_ctrlKey = _this select 3;
_altKey = _this select 4;

if (_dikCode == DIK_F1 && {_displayName in ["cTab885_Tablet_dlg","cTab885_Android_dlg"]}) exitWith {
	[_displayName,[["mode","BFT"]]] call cTab885_fnc_setSettings;
	true
};
if (_dikCode == DIK_F2 && {_displayName in ["cTab885_Tablet_dlg"]}) exitWith {
	[_displayName,[["mode","UAV"]]] call cTab885_fnc_setSettings;
	true
};
if (_dikCode == DIK_F3 && {_displayName in ["cTab885_Tablet_dlg"]}) exitWith {
	[_displayName,[["mode","HCAM"]]] call cTab885_fnc_setSettings;
	true
};
if (_dikCode == DIK_F4 && {_displayName in ["cTab885_Tablet_dlg","cTab885_Android_dlg"]}) exitWith {
	[_displayName,[["mode","MESSAGE"]]] call cTab885_fnc_setSettings;
	true
};
if (_dikCode == DIK_F5 && {_displayName in ["cTab885_Tablet_dlg","cTab885_Android_dlg","cTab885_TAD_dlg","cTab885_microDAGR_dlg","cTab885_FBCB2_dlg"]}) exitWith {
	[_displayName] call cTab885_fnc_toggleMapTools;
	true
};
if (_dikCode == DIK_F6 && {_displayName in ["cTab885_Tablet_dlg","cTab885_Android_dlg","cTab885_TAD_dlg","cTab885_microDAGR_dlg","cTab885_FBCB2_dlg"]}) exitWith {
	[_displayName] call cTab885_fnc_mapType_toggle;
	true
};
if (_dikCode == DIK_F7 && {_displayName in ["cTab885_Tablet_dlg","cTab885_Android_dlg","cTab885_TAD_dlg","cTab885_microDAGR_dlg","cTab885_FBCB2_dlg"]}) exitWith {
	[_displayName] call cTab885_fnc_centerMapOnPlayerPosition;
	true
};
if (_dikCode == DIK_DELETE && {cTab885CursorOnMap}) exitWith {
	_mapTypes = [_displayName,"mapTypes"] call cTab885_fnc_getSettings;
	_currentMapType = [_displayName,"mapType"] call cTab885_fnc_getSettings;
	_currentMapTypeIndex = [_mapTypes,_currentMapType] call BIS_fnc_findInPairs;
	_ctrlScreen = _display displayCtrl (_mapTypes select _currentMapTypeIndex select 1);
	_markerIndex = [_ctrlScreen,cTab885MapCursorPos] call cTab885_fnc_findUserMarker;
	if (_markerIndex != -1) then {
		[call cTab885_fnc_getPlayerEncryptionKey,_markerIndex] call cTab885_fnc_deleteUserMarker;
	};
	true
};

false