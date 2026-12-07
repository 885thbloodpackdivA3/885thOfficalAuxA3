/*
	Name: cTab885_fnc_getPlayerSides
	
	Author(s):
		Gundy

	Description:
		Compile a list of valid sides based on the set encryption keys of the current player

	Parameters:
		NONE
	
	Returns:
		ARRAY - List of sides that share cTab885 data with the player unit
		
	Example:
		_validSides = call cTab885_fnc_getPlayerSides;
*/

private ["_return","_playerEncryptionKey"];

_return = [];
_playerEncryptionKey = call cTab885_fnc_getPlayerEncryptionKey;

if (cTab885_encryptionKey_west == _playerEncryptionKey) then {_return pushBack west};
if (cTab885_encryptionKey_east == _playerEncryptionKey) then {_return pushBack east};
if (cTab885_encryptionKey_guer == _playerEncryptionKey) then {_return pushBack resistance};
if (cTab885_encryptionKey_civ == _playerEncryptionKey) then {_return pushBack civilian};

_return