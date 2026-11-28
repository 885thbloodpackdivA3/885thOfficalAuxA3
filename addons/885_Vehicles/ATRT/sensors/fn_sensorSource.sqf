/*
	885th Sensor Suite - what is the local player's sensor source right now?

	Returns [object, kind]:
	  [walker, "ATRT"] - riding an 885th AT-RT
	  [player, "ARC"]  - wearing an ARC rangefinder with it flipped DOWN
	  [objNull, ""]    - neither (sensor window hidden)

	"Down" = the rangefinder is in one of its NVG/TI modes. The rangefinders'
	visionMode[] starts with "Normal", which is the flipped-up state, so
	currentVisionMode 0 means up and anything else means down.
*/
private _atrt = call BPD_fnc_atrtSensorGetATRT;
if (!isNull _atrt) exitWith { [_atrt, "ATRT"] };
private _arc = call BPD_fnc_arcRangefinderGet;
if (!isNull _arc && {(currentVisionMode _arc) > 0}) exitWith { [_arc, "ARC"] };
[objNull, ""]
