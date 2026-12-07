/*
	Name: cTab885_fnc_deleteHelmetCam
	
	Author(s):
		Gundy

	Description:
		Delete helmet camera
	
	Parameters:
		NONE
	
	Returns:
		BOOLEAN - TRUE
	
	Example:
		call cTab885_fnc_deleteHelmetCam;

*/

private ["_cam"];

if (!isNil "cTab885Hcams") then {
	_cam = cTab885Hcams select 0;
	_cam cameraEffect ["TERMINATE","BACK"];
	camDestroy _cam;
	deleteVehicle (cTab885Hcams select 1);
	cTab885Hcams = nil;
};

true