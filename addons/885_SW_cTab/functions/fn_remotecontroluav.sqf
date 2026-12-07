/*
	Name: cTab885_fnc_remoteControlUav
	
	Author(s):
		Gundy

	Description:
		Take control of the currently selected UAV's gunner turret
	
	Parameters:
		NONE
 	
	Returns:
		BOOLEAN - TRUE
	
	Example:
		[] call cTab885_fnc_remoteControlUav;
*/

private ["_uavGunner"];

// see if there is a selected UAV and if it is alive before continuing
if (isNil 'cTab885ActUav' || {!alive cTab885ActUav}) exitWith {false};

// make sure there is noone currently controlling the gunner seat
// unfortunately this fails as soon as there is a driver connected as only one unit is returned using UAVControl and it will alwasys be the driver if present.
// see http://feedback.arma3.com/view.php?id=23693
if (UAVControl cTab885ActUav select 1 != "GUNNER") then {
	// see if there is actually a gunner AI that we can remote control
	_uavGunner = gunner cTab885ActUav;
	if (!isNull _uavGunner) then {
		[] call cTab885_fnc_close;
		player remoteControl _uavGunner;
		cTab885ActUav switchCamera "Gunner";
		cTab885UavViewActive = true;
		// spawn a loop in-case control of the UAV is released elsewhere
		cTab885ActUav spawn {
			waitUntil {(cameraOn != _this) || (!cTab885UavViewActive)};
			cTab885UavViewActive = false;
		};
	} else {
		// show notification
		["UAV","No gunner optics available",5] call cTab885_fnc_addNotification;
	};
} else {
	// show notification
	["UAV","Another user has control",5] call cTab885_fnc_addNotification;
};

true