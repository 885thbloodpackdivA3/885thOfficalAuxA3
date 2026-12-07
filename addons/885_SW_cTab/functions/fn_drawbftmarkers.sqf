/*
 	Name: cTab885_fnc_drawBftMarkers
 	
 	Author(s):
		Gundy, Riouken

 	Description:
		Draw BFT markers
		
		List format:
			Index 0: Unit object
			Index 1: Path to icon A
			Index 2: Path to icon B (either group size or wingmen)
			Index 3: Text to display
			Index 4: String of group index

	
	Parameters:
		0: OBJECT  - Map control to draw BFT icons on
		1: INTEGER - Mode, 0 = draw normal, 1 = draw for TAD, 2 = draw for MicroDAGR
 	
 	Returns:
		BOOLEAN - Always TRUE
 	
 	Example:
		[_ctrlScreen,0] call cTab885_fnc_drawBftMarkers;
*/

private ["_ctrlScreen","_mode","_veh","_iconB","_text","_groupID","_pos","_vehicles","_vehIndex","_mountedLabels","_mountedIndex","_drawText","_playerVehicle","_playerGroup","_teamColor"];

_ctrlScreen = _this select 0;
_mode = _this select 1;
_vehicles = [];
_playerVehicle = vehicle cTab885_player;
_playerGroup = group cTab885_player;
_mountedLabels = [];
_drawText = cTab885BFTtxt;

// Anything but MicroDAGR
if (_mode != 2) then {
	// ------------------ VEHICLES ------------------
	{
		_veh = _x select 0;
		_iconB = _x select 2;
		_text = if (_drawText) then {_x select 3} else {""};
		_groupID = _x select 4;
		_pos = getPosASL _veh;
		
		call {
			if (_mode == 1 && {_iconB != "" && {_veh != _playerVehicle}}) exitWith {
				// Drawing on TAD && vehicle is an air contact
				call {
					if (_groupID != "") exitWith {
						// air contact is in our group
						_ctrlScreen drawIcon [_iconB,cTab885TADgroupColour,_pos,cTab885AirContactSize,cTab885AirContactSize,direction _veh,"",0,cTab885TxtSize,"TahomaB","right"];
						_ctrlScreen drawIcon ["\A3\ui_f\data\map\Markers\System\dummy_ca.paa",cTab885TADgroupColour,_pos,0,0,0,_groupID,0,cTab885AirContactGroupTxtSize * 0.8,"TahomaB","center"];
					};
					// air contact is _not_ in our group
					_ctrlScreen drawIcon [_iconB,cTab885TADfontColour,_pos,cTab885AirContactSize,cTab885AirContactSize,direction _veh,"",0,cTab885TxtSize,"TahomaB","right"];
					if (_drawText) then {
						_ctrlScreen drawIcon ["\A3\ui_f\data\map\Markers\System\dummy_ca.paa",cTab885TADfontColour,_pos,cTab885AirContactDummySize,cTab885AirContactDummySize,0,_text,0,cTab885TxtSize,"TahomaB","right"];
					};
				};
			};
			// Draw on anything but TAD
			call {
				if (_veh != _playerVehicle) exitWith {
					// player is not sitting in this vehicle
					_ctrlScreen drawIcon [_x select 1,cTab885ColorBlue,_pos,cTab885IconSize,cTab885IconSize,0,_text,0,cTab885TxtSize,"TahomaB","right"];
				};
				if (group _veh != _playerGroup) then {
					// player is not in the same group as this vehicle
					_ctrlScreen drawIcon ["\A3\ui_f\data\map\Markers\System\dummy_ca.paa",cTab885ColorBlue,_pos,cTab885IconSize,cTab885IconSize,0,_text,0,cTab885TxtSize,"TahomaB","right"];
				};
			};
		};
		0 = _vehicles pushBack _veh;
	} count cTab885BFTvehicles;

	// ------------------ GROUPS ------------------
	{
		_veh = vehicle (_x select 0);
		
		call {
			// See if the group leader's vehicle is in the list of drawn vehicles
			_vehIndex = _vehicles find _veh;
			
			// Only do this if the vehicle has not been drawn yet, or the player is sitting in the same vehicle as the group leader
			if (_vehIndex != -1 || {_veh == _playerVehicle}) exitWith {
				if (_drawText) then {
					// we want to draw text and the group leader is in a vehicle that has already been drawn
					_text = _x select 3;
					// _vehIndex == -1 means that the player sits in the vehicle
					if (_vehIndex == -1 || {(groupID group _veh) != _text}) then {
						// group name is not the same as that of the vehicle the leader is sitting in
						_mountedIndex = _mountedLabels find _veh;
						if (_mountedIndex != -1) then {
							_mountedLabels set [_mountedIndex + 1,(_mountedLabels select (_mountedIndex + 1)) + "/" + (_text)];
						} else {
							0 = _mountedLabels pushBack _veh;
							0 = _mountedLabels pushBack _text;
						};
					};
				};
			};
			_text = if (_drawText) then {_x select 3} else {""};
			_pos = getPosASL _veh;
			_ctrlScreen drawIcon [_x select 1,cTab885ColorBlue,_pos,cTab885IconSize,cTab885IconSize,0,_text,0,cTab885TxtSize,"TahomaB","right"];
			_ctrlScreen drawIcon [_x select 2,cTab885ColorBlue,_pos,cTab885GroupOverlayIconSize,cTab885GroupOverlayIconSize,0,"",0,cTab885TxtSize,"TahomaB","right"];
		};
	} count cTab885BFTgroups;
};

// ------------------ MEMBERS ------------------
{
	_veh = vehicle (_x select 0);
	
	call {
		// make sure we are still in the same team
		if (group cTab885_player != group (_x select 0)) exitWith {};
		
		// get the fire-team color
		_teamColor = cTab885ColorTeam select (["MAIN","RED","GREEN","BLUE","YELLOW"] find (assignedTeam (_x select 0)));
		
		if (_mode != 2 && {_veh == _playerVehicle || {_veh in _vehicles}}) exitWith {
			if (_drawText) then {
				// we want to draw text on anything but MicroDAGR and the unit sits in a vehicle that has already been drawn
				_mountedIndex = _mountedLabels find _veh;
				if (_mountedIndex != -1) then {
					_mountedLabels set [_mountedIndex + 1,(_mountedLabels select (_mountedIndex + 1)) + "/" + (_x select 4)];
				} else {
					0 = _mountedLabels pushBack _veh;
					0 = _mountedLabels pushBack (_x select 4);
				};
			};
		};
		if (_veh != (_x select 0)) exitWith {
			// the unit _does_ sit in a vehicle
			_mountedIndex = _mountedLabels find _veh;
			if (_mountedIndex != -1 && _drawText) then {
				_mountedLabels set [_mountedIndex + 1,(_mountedLabels select (_mountedIndex + 1)) + "/" + (_x select 4)];
			} else {
				0 = _mountedLabels pushBack _veh;
				if  (_drawText) then {
					0 = _mountedLabels pushBack (_x select 4);
				};
				if (_veh != _playerVehicle) then {
					_ctrlScreen drawIcon ["\A3\ui_f\data\map\VehicleIcons\iconmanvirtual_ca.paa",cTab885ColorBlue,getPosASL _veh,cTab885IconSize,cTab885IconSize,direction _veh,"",0,cTab885TxtSize,"TahomaB","right"];
				};
			};
		};
		_pos = getPosASL _veh;
		_ctrlScreen drawIcon [_x select 1,_teamColor,_pos,cTab885IconManSize,cTab885IconManSize,direction _veh,"",0,cTab885TxtSize,"TahomaB","right"];
		if (_drawText) then {
			_ctrlScreen drawIcon ["\A3\ui_f\data\map\Markers\System\dummy_ca.paa",_teamColor,_pos,cTab885IconManSize,cTab885IconManSize,0,_x select 4,0,cTab885TxtSize,"TahomaB","right"];
		};
	};
} count cTab885BFTmembers;

// ------------------ ADD LABEL TO VEHICLES WITH MOUNTED GROUPS / MEMBERS ------------------
if (_drawText && !(_mountedLabels isEqualTo [])) then {
	for "_i" from 0 to (count _mountedLabels - 2) step 2 do {
		_veh = _mountedLabels select _i;
		if (_veh != _playerVehicle) then {
			_ctrlScreen drawIcon ["\A3\ui_f\data\map\Markers\System\dummy_ca.paa",cTab885ColorBlue,getPosASL _veh,cTab885IconSize,cTab885IconSize,0,_mountedLabels select (_i + 1),0,cTab885TxtSize,"TahomaB","left"];
		};
	};
};

true