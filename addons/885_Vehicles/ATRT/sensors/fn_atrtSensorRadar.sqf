/*
	885th AT-RT Sensor Suite - sensor window (radar + info).

	["OPEN"] / ["CLOSE"] / ["TOGGLE"] / ["UPDATE"]
	UPDATE runs from an EachFrame handler and is throttled.

	Heading-up radar (BPD_ATRT_radarRange) built from the same vanilla
	ui_f_data textures as the Clone HUD radar. It shows only what the sensors
	have marked plus your own squad - no free wallhack. Each sensor pulse
	sends a ring out from the centre.

	Info panel: mode + status, charges (+ recharge timer), live contact
	counts, last result message.

	Source (fn_sensorSource): the ridden AT-RT, or an ARC with the rangefinder
	flipped down. Title, radar range and charge pool follow the source; if the
	source kind changes the window rebuilds itself.
*/
params [["_action", "UPDATE", [""]]];

#define LAYER ("BPD_ATRT_RadarLayer" call BIS_fnc_rscLayer)
#define BLIPS 40

switch (_action) do {
	case "TOGGLE": {
		BPD_ATRT_radarOn = !BPD_ATRT_radarOn;
		[["CLOSE", "OPEN"] select BPD_ATRT_radarOn] call BPD_fnc_atrtSensorRadar;
	};

	case "CLOSE": {
		LAYER cutText ["", "PLAIN"];
		uiNamespace setVariable ["BPD_ATRT_RadarCtrls", nil];
	};

	case "OPEN": {
		LAYER cutRsc ["BPD_ATRT_Radar", "PLAIN", -1, false];
		private _disp = uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull];
		if (isNull _disp) exitWith {};
		private _kind = (call BPD_fnc_sensorSource) select 1;
		private _isArc = _kind == "ARC";
		private _radarRange = [BPD_ATRT_radarRange, BPD_ARC_radarRange] select _isArc;
		private _titleText = ["AT-RT SENSOR SUITE", "ARC RANGEFINDER"] select _isArc;

		// Square radar in real pixels; window anchored right side, below centre.
		private _ws = BPD_ATRT_windowScale;	// CBA client setting
		private _rH = 0.19 * safezoneH * _ws;
		private _rW = _rH * (pixelW / pixelH);
		private _padY = 0.006 * safezoneH * _ws;
		private _padX = _padY * (pixelW / pixelH);
		private _titleH = 0.024 * safezoneH * _ws;
		private _infoH = 0.13 * safezoneH * _ws;
		private _fW = (_rW * 1.7) + (2 * _padX);
		private _fH = _titleH + _rH + _infoH + (3 * _padY);
		private _fX = safezoneX + safezoneW - _fW - (0.012 * safezoneW);
		private _fY = safezoneY + (0.40 * safezoneH);
		private _rX = _fX + ((_fW - _rW) / 2);
		private _rY = _fY + _titleH + (2 * _padY);

		private _mk = {
			params ["_type", "_pos", ["_text", ""]];
			private _c = _disp ctrlCreate [_type, -1];
			_c ctrlSetPosition _pos;
			if (_text != "") then { _c ctrlSetText _text; };
			_c ctrlCommit 0;
			_c
		};

		private _frame = ["RscText", [_fX, _fY, _fW, _fH]] call _mk;
		_frame ctrlSetBackgroundColor [0.02, 0.06, 0.10, 0.72];
		private _titleBar = ["RscText", [_fX, _fY, _fW, _titleH]] call _mk;
		_titleBar ctrlSetBackgroundColor [0.10, 0.45, 0.70, 0.55];
		private _title = ["RscStructuredText", [_fX, _fY + (0.002 * safezoneH), _fW, _titleH]] call _mk;
		_title ctrlSetStructuredText parseText format [
			"<t align='center' font='RobotoCondensedBold' size='%1' color='#d8f1ff'>%2</t>", 0.85 * _ws, _titleText];

		private _bg = ["RscPicture", [_rX, _rY, _rW, _rH], "\A3\ui_f\data\IGUI\Cfg\SquadRadar\SquadRadarBackgroundTexture_ca.paa"] call _mk;
		_bg ctrlSetTextColor [0.25, 0.78, 1, 0.45];
		private _disc = ["RscPicture", [_rX, _rY, _rW, _rH], "\A3\ui_f\data\IGUI\RscCustomInfo\Sensors\SENSCircles_ca.paa"] call _mk;
		_disc ctrlSetTextColor [0.75, 0.92, 1, 0.8];
		private _ring = ["RscPicture", [_rX, _rY, 0, 0], "\A3\ui_f\data\Map\Markers\Military\circle_CA.paa"] call _mk;
		_ring ctrlSetTextColor [0.25, 0.78, 1, 0];

		private _blips = [];
		for "_i" from 1 to BLIPS do {
			private _b = ["RscPicture", [_rX, _rY, 0, 0]] call _mk;
			_b ctrlShow false;
			_blips pushBack _b;
		};

		private _selfW = 0.09 * _rW; private _selfH = 0.09 * _rH;
		private _self = ["RscPicture", [_rX + (_rW - _selfW) / 2, _rY + (_rH - _selfH) / 2, _selfW, _selfH], "\A3\ui_f\data\map\markers\military\triangle_CA.paa"] call _mk;
		_self ctrlSetTextColor [1, 1, 1, 0.95];
		private _north = ["RscStructuredText", [_rX, _rY, 0.2 * _rW, 0.16 * _rH]] call _mk;
		private _range = ["RscStructuredText", [_rX + _rW * 0.6, _rY + _rH * 0.86, _rW * 0.4, 0.14 * _rH]] call _mk;
		_range ctrlSetStructuredText parseText format ["<t align='right' size='%1' color='#9fd8ff'>%2m</t>", 0.7 * (_rH / (0.19 * safezoneH)), round _radarRange];

		private _info = ["RscStructuredText", [_fX + _padX, _rY + _rH + _padY, _fW - (2 * _padX), _infoH]] call _mk;

		uiNamespace setVariable ["BPD_ATRT_RadarCtrls", createHashMapFromArray [
			["all", [_frame, _titleBar, _title, _bg, _disc, _ring, _self, _north, _range, _info]],
			["blips", _blips], ["ring", _ring], ["north", _north], ["info", _info],
			["rect", [_rX, _rY, _rW, _rH]], ["shown", true], ["nextInfo", 0], ["nextUpd", 0],
			["kind", _kind]
		]];
	};

	case "UPDATE": {
		private _disp = uiNamespace getVariable ["BPD_ATRT_RadarDisplay", displayNull];
		if (isNull _disp) exitWith {};
		private _c = uiNamespace getVariable ["BPD_ATRT_RadarCtrls", nil];
		if (isNil "_c") exitWith {};
		if (diag_tickTime < (_c get "nextUpd")) exitWith {};
		_c set ["nextUpd", diag_tickTime + 0.03];

		(call BPD_fnc_sensorSource) params ["_unit", "_kind"];	// walker or ARC (heading, charges)
		if (_kind != "" && {_kind != (_c get "kind")}) exitWith { ["OPEN"] call BPD_fnc_atrtSensorRadar; };
		private _isArc = _kind == "ARC";
		private _show = !isNull _unit && {!visibleMap} && {isNull (findDisplay 312)} && {isNull (findDisplay 49)};
		if (_show != (_c get "shown")) then {
			{ _x ctrlShow _show; } forEach (_c get "all");
			if (!_show) then { { _x ctrlShow false; } forEach (_c get "blips"); };
			_c set ["shown", _show];
		};
		if (!_show) exitWith {};

		(_c get "rect") params ["_rX", "_rY", "_rW", "_rH"];
		private _cx = _rX + (_rW / 2);
		private _cy = _rY + (_rH / 2);
		private _radX = (_rW / 2) * 0.88;
		private _radY = (_rH / 2) * 0.88;
		private _range = [BPD_ATRT_radarRange, BPD_ARC_radarRange] select _isArc;
		private _heading = if (_isArc) then {
			// ARC: heading-up on where he is looking, matching the forward scan.
			private _v = (positionCameraToWorld [0, 0, 10]) vectorDiff (positionCameraToWorld [0, 0, 0]);
			((_v select 0) atan2 (_v select 1) + 360) mod 360
		} else { getDirVisual _unit };
		private _myPos = getPosASLVisual _unit;
		private _scale = _rH / (0.19 * safezoneH);

		// North tick rides the ring.
		private _nRel = -_heading;
		private _north = _c get "north";
		_north ctrlSetPosition [_cx + (sin _nRel * _radX * 1.04) - (0.1 * _rW), _cy - (cos _nRel * _radY * 1.04) - (0.08 * _rH), 0.2 * _rW, 0.16 * _rH];
		_north ctrlSetStructuredText parseText format ["<t align='center' size='%1' font='RobotoCondensedBold' color='#ffffff'>N</t>", 0.75 * _scale];
		_north ctrlCommit 0;

		// Pulse ring: grows from the centre to the edge over 0.9 s.
		private _ring = _c get "ring";
		private _t = time - BPD_ATRT_pulseStart;
		if (_t >= 0 && {_t < 0.9}) then {
			private _k = _t / 0.9;
			private _w = _rW * 0.92 * _k; private _h = _rH * 0.92 * _k;
			_ring ctrlSetPosition [_cx - _w / 2, _cy - _h / 2, _w, _h];
			_ring ctrlSetTextColor [0.25, 0.85, 1, 0.9 * (1 - _k)];
		} else {
			_ring ctrlSetTextColor [0.25, 0.78, 1, 0];
		};
		_ring ctrlCommit 0;

		// Blips: sensor contacts, then squadmates.
		private _entries = [];
		{
			_x params ["_obj", "_type", "_expiry"];
			if (!isNull _obj && {time < _expiry}) then {
				_entries pushBack [getPosASLVisual _obj, [_type, "DEAD"] select (_type != "MINE" && {!alive _obj}), ((_expiry - time) / 5) min 1];
			};
		} forEach BPD_ATRT_contacts;
		{
			if (_x != _unit && {_x != player} && {alive _x}) then { _entries pushBack [getPosASLVisual _x, "SQUAD", 1]; };
		} forEach (units group player);

		private _icons = BPD_ATRT_icons;
		private _colors = BPD_ATRT_colors;
		private _blips = _c get "blips";
		{
			private _b = _x;
			if (_forEachIndex < count _entries) then {
				(_entries select _forEachIndex) params ["_pos", "_type", "_alpha"];
				private _d = (_myPos distance2D _pos) / _range;
				private _edge = _d > 1;
				_d = _d min 1;
				private _rel = (_myPos getDir _pos) - _heading;
				private _sz = switch (_type) do { case "ARM": {0.13}; case "SQUAD": {0.06}; case "MINE": {0.08}; default {0.09}; };
				private _bw = _sz * _rW; private _bh = _sz * _rH;
				_b ctrlSetPosition [_cx + (sin _rel * _d * _radX) - (_bw / 2), _cy - (cos _rel * _d * _radY) - (_bh / 2), _bw, _bh];
				_b ctrlSetText (_icons getOrDefault [_type, ""]);
				private _col = _colors getOrDefault [_type, [1, 0, 0, 1]];
				_b ctrlSetTextColor [_col select 0, _col select 1, _col select 2, (_col select 3) * _alpha * ([1, 0.45] select _edge)];
				_b ctrlShow true;
				_b ctrlCommit 0;
			} else {
				if (ctrlShown _b) then { _b ctrlShow false; };
			};
		} forEach _blips;

		// Info text, 4x a second.
		if (diag_tickTime >= (_c get "nextInfo")) then {
			_c set ["nextInfo", diag_tickTime + 0.25];
			private _max = round ([BPD_ATRT_sensorMaxCharges, BPD_ARC_scanMaxCharges] select _isArc);
			private _charges = _unit getVariable [["BPD_atrtSensorCharges", "BPD_arcScanCharges"] select _isArc, _max];
			private _bar = "";
			for "_i" from 1 to _max do {
				_bar = _bar + format ["<t color='%1'>|</t>", ["#2a4a5e", "#40c8ff"] select (_i <= _charges)];
			};
			private _next = _unit getVariable [["BPD_atrtSensorNextCharge", "BPD_arcScanNextCharge"] select _isArc, -1];
			private _rech = if (_next > 0 && {_charges < _max}) then { format [" <t color='#7aa6c2'>+%1s</t>", ceil ((_next - time) max 0)] } else { "" };

			private _status = BPD_ATRT_status;
			private _stCol = switch (_status) do {
				case "SWEEPING": { ["#ffd23f", "#8a7322"] select ((floor (time * 3)) mod 2) };
				case "COMPLETE": { "#5dff8f" };
				case "FAILED":   { "#ff4a4a" };
				default          { "#9fb7c8" };
			};
			private _cnt = createHashMapFromArray [["INF", 0], ["ARM", 0], ["MINE", 0], ["STATIC", 0]];
			{
				private _k = _x select 1;
				if (_k != "MINE" && {!alive (_x select 0)}) then { _k = ""; };
				if (_k != "") then { _cnt set [_k, (_cnt get _k) + 1]; };
			} forEach BPD_ATRT_contacts;

			private _sz = 0.6 * _scale;
			(_c get "info") ctrlSetStructuredText parseText format [
				"<t size='%1' font='RobotoCondensed' color='#d8f1ff'>" +
				"MODE <t font='RobotoCondensedBold'>%2</t><t align='right' font='RobotoCondensedBold' color='%3'>%4</t><br/>" +
				"CHARGES <t font='RobotoCondensedBold' size='%5'>%6</t> %7/%8%9<br/>" +
				"<t color='#ff6b6b'>INF %10</t>   <t color='#ff9b5b'>ARM %11</t>   <t color='#ffd84a'>MINE %12</t>   <t color='#ff6b6b'>EMPL %13</t><br/>" +
				"<t color='#9fb7c8' size='%14'>%15</t></t>",
				_sz, if (_isArc) then { "RANGE" } else { [BPD_ATRT_mode, "---"] select (BPD_ATRT_mode == "" || {BPD_ATRT_mode == "RANGE"}) }, _stCol, _status,
				_sz * 1.15, _bar, _charges, _max, _rech,
				_cnt get "INF", _cnt get "ARM", _cnt get "MINE", _cnt get "STATIC",
				_sz * 0.9, BPD_ATRT_lastMsg
			];
		};
	};
};
