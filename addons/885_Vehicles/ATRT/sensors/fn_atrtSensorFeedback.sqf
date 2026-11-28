/*
	885th AT-RT Sensor Suite - feedback to the pilot / ARC.

	[result, message] - result is COMPLETE (complete chime), FAIL (fail buzz)
	or NONE (no sound, status unchanged). The message goes in the sensor
	window and in system chat. With no sensor window open (ARC rangefinder,
	or the window hidden) it is also shown as a short on-screen readout.
*/
params [["_result", "NONE", [""]], ["_msg", "", [""]]];

private _vol = BPD_ATRT_soundVolume;
switch (toUpper _result) do {
	case "COMPLETE": { if (_vol > 0) then { playSoundUI ["BPD_ATRT_SensorComplete", _vol]; }; BPD_ATRT_status = "COMPLETE"; };
	case "FAIL":     { if (_vol > 0) then { playSoundUI ["BPD_ATRT_SensorFail", _vol]; };     BPD_ATRT_status = "FAILED"; };
	default {};
};

if (_msg != "") then {
	BPD_ATRT_lastMsg = _msg;
	systemChat format ["[SENSORS] %1", _msg];

	if (isNull (uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull])) then {
		private _col = switch (toUpper _result) do { case "COMPLETE": {"#5dff8f"}; case "FAIL": {"#ff4a4a"}; default {"#ffd23f"}; };
		private _safe = (_msg splitString "<>&") joinString "";
		("BPD_ATRT_ReadoutLayer" call BIS_fnc_rscLayer) cutText [
			format ["<t font='RobotoCondensedBold' size='0.9' color='%1'>%2</t>", _col, _safe],
			"PLAIN DOWN", 0.2, true, true
		];
	};
};
