/*
	Name: cTab885_fnc_deleteUAVcam
	
	Author(s):
		Gundy

	Description:
		Delete UAV camera
	
	Parameters:
		Optional:
		0: OBJECT - Camera to delete
 	
	Returns:
		BOOLEAN - TRUE
	
	Example:
		// delete all UAV cameras
		[] call cTab885_fnc_deleteUAVcam;
		
		// delete a specific UAV camera
		[_cam] call cTab885_fnc_deleteUAVcam;
*/

private ["_cam","_camToDelete","_i"];

_camToDelete = if (count _this == 1) then {_this select 0} else {objNull};

// remove cameras
for "_i" from (count cTab885UAVcams -1) to 0 step -1 do {
	_cam = cTab885UAVcams select _i select 2;
	if (isNull _camToDelete || {_cam == _camToDelete}) then {
		0 = cTab885UAVcams deleteAt _i;
		_cam cameraEffect ["TERMINATE","BACK"];
		camDestroy _cam;
	};
};

// remove camera direction update event handler if no more cams are present
if (count cTab885UAVcams == 0) then {
	if (!isNil "cTab885UavEventHandle") then {
		removeMissionEventHandler ["Draw3D",cTab885UavEventHandle];
		cTab885UavEventHandle = nil;
	};
};

true