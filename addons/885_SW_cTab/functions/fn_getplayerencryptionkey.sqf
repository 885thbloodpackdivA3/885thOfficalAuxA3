/*
	Name: cTab885_fnc_getPlayerEncryptionKey
	
	Author(s):
		Gundy

	Description:
		Return the used encryption key for the currently controlled unit

	Parameters:
		NONE
	
	Returns:
		STRING - Encryption key
		
	Example:
		_playerEncryptionKey = call cTab885_fnc_getPlayerEncryptionKey;
*/

missionNamespace getVariable [format ["cTab885_encryptionKey_%1",side cTab885_player],""];