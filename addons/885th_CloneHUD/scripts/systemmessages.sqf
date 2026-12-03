/*
	885th Bloodpack Division - Clone HUD - System message log
	---------------------------------------------------------------
	HUD_systemMessages entries:
		[text, id, lifeTime (unused, kept for callers), addedAt (time),
		 typeStart (diag_tickTime), fullyTyped (bool)]

	One CBA per-frame handler (added once, below) does both jobs:
	  - expiry: lines older than "Message Lifetime" are dropped
	  - typewriter: the newest lines type out at "Typing Speed"
	It replaces the old spawned HUD_fnc_SystemMessageLoop, which exited
	for good the first time HUD_systemMessageAllowed went false (Deactivate
	HUD, EMP, going down / reboot) - after that nothing ever expired and
	the log stayed on screen forever.
*/

// Cut structured text down to _n visible characters. Tags are copied whole
// and don't count, &entities; count as one character, and any <t> left
// open by the cut is closed. Returns [text, reachedTheEnd].
HUD_fnc_msgTruncate = {
	params ["_text", "_n"];
	private _chars = toArray _text;
	private _len = count _chars;
	private _out = [];
	private _shown = 0;
	private _open = 0;
	private _i = 0;
	while {_i < _len && {_shown < _n}} do {
		private _c = _chars select _i;
		switch (_c) do {
			case 60: { // <tag>
				private _j = _i;
				while {_j < _len - 1 && {(_chars select _j) != 62}} do { _j = _j + 1; };
				private _tag = _chars select [_i, _j - _i + 1];
				_out append _tag;
				if ((_tag param [1, 0]) == 47) then {
					_open = (_open - 1) max 0;           // </t>
				} else {
					if ((_tag param [count _tag - 2, 0]) != 47) then { _open = _open + 1; }; // not <br/>
				};
				_i = _j + 1;
			};
			case 38: { // &entity;
				private _j = _i;
				while {_j < _len - 1 && {(_chars select _j) != 59}} do { _j = _j + 1; };
				_out append (_chars select [_i, _j - _i + 1]);
				_i = _j + 1;
				_shown = _shown + 1;
			};
			default {
				_out pushBack _c;
				_i = _i + 1;
				_shown = _shown + 1;
			};
		};
	};
	// swallow closing tags that sit right after the last visible character
	while {_i < _len && {(_chars select _i) == 60} && {(_chars param [_i + 1, 0]) == 47}} do {
		private _j = _i;
		while {_j < _len - 1 && {(_chars select _j) != 62}} do { _j = _j + 1; };
		_out append (_chars select [_i, _j - _i + 1]);
		_open = (_open - 1) max 0;
		_i = _j + 1;
	};
	private _res = toString _out;
	for "_k" from 1 to _open do { _res = _res + "</t>"; };
	[_res, _i >= _len]
};

// Uppercase the visible text only - tags and &entities; are left alone
// (Terminal log style).
HUD_fnc_msgUpper = {
	params ["_text"];
	private _chars = toArray _text;
	private _in = 0; // 0 text, 1 inside <tag>, 2 inside &entity;
	{
		switch (_in) do {
			case 0: {
				if (_x == 60) then { _in = 1; } else {
					if (_x == 38) then { _in = 2; } else {
						if (_x >= 97 && {_x <= 122}) then { _chars set [_forEachIndex, _x - 32]; };
					};
				};
			};
			case 1: { if (_x == 62) then { _in = 0; }; };
			case 2: { if (_x == 59) then { _in = 0; }; };
		};
	} forEach _chars;
	toString _chars
};

/*
	Log Style (BPD_CloneHUD_MSG_STYLE):
	  0 Classic    - types in with a "_" cursor, one typing sound per line
	  1 Typewriter - uneven keystroke rhythm, a key click per letter,
	                 a bell when the line is done
	  2 Terminal   - like the ship computers in the Aliens films: uppercase
	                 monospace, "> " prompt, solid block cursor, an
	                 electronic chirp per letter and a closing tone
	Key sounds can be turned off (BPD_CloneHUD_MSG_KEYSOUND).
*/
/*
	Log placement (BPD_CloneHUD_MSG_TOP / BPD_CloneHUD_MSG_WIDTH): moves the
	log down out from under the visor rim and compass, and makes long lines
	wrap at the chosen width (default: half the screen) instead of running
	across it. The boot-up sequence moves the same text field around, so this
	is re-applied whenever the log redraws and the values have changed.
*/
BPD_CloneHUD_fnc_msgLayout = {
	// typed: callers that `call` this without args would otherwise pass
	// their own _this (e.g. a message string) in as _force
	params [["_force", false, [false]]];
	private _top = 0 max ((missionNamespace getVariable ["BPD_CloneHUD_MSG_TOP", 0.12]) min 0.8);
	// Clone Immersive Mode: the GPS readout sits in the top-left - start the log under it
	if (missionNamespace getVariable ["BPD_CloneHUD_immActive", false]) then { _top = (_top max 0.3) min 0.8; };
	private _wid = 0.15 max ((missionNamespace getVariable ["BPD_CloneHUD_MSG_WIDTH", 0.48]) min 0.95);
	private _key = [_top, _wid, safezoneW, safezoneH];
	if (!_force && {_key isEqualTo (missionNamespace getVariable ["BPD_CloneHUD_msgLayoutKey", []])}) exitWith {};
	if (isNil "HUD_bootUpTextField" || {isNil "HUD_bootUpControlGroup"}) exitWith {};
	private _grp = HUD_bootUpControlGroup#0;
	private _fld = HUD_bootUpTextField#0;
	if (isNull _grp || {isNull _fld}) exitWith {};
	BPD_CloneHUD_msgLayoutKey = _key;
	// group: from the left edge margin, top at _top, tall enough for 15 lines
	_grp ctrlSetPosition [0.0101562 * safezoneW + safezoneX, _top * safezoneH + safezoneY, _wid * safezoneW, (1 - _top) * safezoneH];
	_grp ctrlCommit 0;
	// text field fills the group width, so the text wraps there
	_fld ctrlSetPosition [0, 0, _wid * safezoneW, 1.9 * safezoneH];
	_fld ctrlCommit 0;
};

HUD_fnc_parseText = {
	if (!HUD_systemMessageAllowed) exitWith {};
	[false] call BPD_CloneHUD_fnc_msgLayout;
	private _textScale = (safezoneH / 1.81818) * (0.3 max (missionNamespace getVariable ["BPD_CloneHUD_MSG_SCALE", 1]));
	private _style = missionNamespace getVariable ["BPD_CloneHUD_MSG_STYLE", 2];
	private _font = if (_style == 2) then { " font='EtelkaMonospacePro'" } else { "" };
	private _structuredText = "<t align='left'" + format [" size='%1'%2>", [_textScale, _textScale * 0.92] select (_style == 2), _font] + "%1</t>";
	private _textToShow = "";
	private _typing = missionNamespace getVariable ["BPD_CloneHUD_MSG_TYPE", true];
	private _speed = (missionNamespace getVariable ["BPD_CloneHUD_MSG_TYPE_SPEED", 45]) max 1;
	private _cursor = switch (_style) do {
		case 2: { "<img image='#(argb,8,8,3)color(1,1,1,1)' size='0.8'/>" };
		default { "_" };
	};
	private _now = diag_tickTime;
	private _keyed = false;
	private _lineDone = false;
	{
		_x params ["_text", "", "", "", ["_start", 0], ["_done", true], ["_shownN", 0]];
		private _body = if (_style == 2) then { [_text] call HUD_fnc_msgUpper } else { _text };
		private _prefix = if (_style == 2) then { "&gt; " } else { "" };
		if (_done || {!_typing}) then {
			_textToShow = _textToShow + _prefix + _body + "<br/>";
		} else {
			private _el = _now - _start;
			// Typewriter: uneven rhythm (always moving forward - the wobble is
			// kept slower than the base speed)
			private _n = if (_style == 1) then {
				floor (_el * _speed + (sin (_el * 745)) * ((_speed * 0.6 / 13) min 1.2))
			} else { floor (_el * _speed) };
			(([_body, _n] call HUD_fnc_msgTruncate)) params ["_part", "_finished"];
			if (_finished) then {
				_x set [5, true];
				_lineDone = true;
				_textToShow = _textToShow + _prefix + _body + "<br/>";
			} else {
				if (_n > _shownN) then { _x set [6, _n]; _keyed = true; };
				_textToShow = _textToShow + _prefix + _part + _cursor + "<br/>";
			};
		};
	} forEach HUD_systemMessages;
	if (!_typing) then { { _x set [5, true]; } forEach HUD_systemMessages; };

	// one sound per refresh at most, so a burst of lines doesn't stack up
	if (_typing && {_style > 0} && {missionNamespace getVariable ["BPD_CloneHUD_MSG_KEYSOUND", true]}) then {
		if (_lineDone) then {
			playSound (["", "BPD_CloneHUD_logBell", "BPD_CloneHUD_logTermEnd"] select _style);
		} else {
			if (_keyed) then {
				playSound (selectRandom ([[], ["BPD_CloneHUD_logKey1", "BPD_CloneHUD_logKey2", "BPD_CloneHUD_logKey3"], ["BPD_CloneHUD_logTerm1", "BPD_CloneHUD_logTerm2"]] select _style));
			};
		};
	};

	(HUD_bootUpTextField#0) ctrlSetStructuredText parseText format [_structuredText, _textToShow];
};

// The "new line" sound when a message arrives: Classic keeps its typing
// sound; Typewriter / Terminal make their own per-letter sounds instead.
HUD_fnc_msgArriveSound = {
	private _style = missionNamespace getVariable ["BPD_CloneHUD_MSG_STYLE", 2];
	if (_style == 0 || {!(missionNamespace getVariable ["BPD_CloneHUD_MSG_TYPE", true])}) then { playsound "typing_1"; };
};

HUD_fnc_addSystemMessage = {
	params ["_text","_messageID","_lifeTime"];

	if (!SYSTEM_MESSAGES OR !HUD_systemMessageAllowed OR !HUD_hasHelmet) exitWith {};

	if (_messageID == "") then {
		_messageID = "ID_NOT_FOUND:" + str time;
	};

	private _foundIndex = HUD_systemMessages findIf {(_x select 1) isEqualTo _messageID};

	if (_foundIndex > -1) exitWith {
		private _old = HUD_systemMessages select _foundIndex;
		if ((_old select 0) isEqualTo _text) then {
			// same line again (e.g. a repeated reminder) - keep it, just refresh its timer
			_old set [3, time];
		} else {
			HUD_systemMessages set [_foundIndex, [_text, _messageID, _lifeTime, time, diag_tickTime, false, 0]];
			call HUD_fnc_msgArriveSound;
		};
		call HUD_fnc_parseText;
	};

	HUD_systemMessages pushBack [_text, _messageID, _lifeTime, time, diag_tickTime, false, 0];

	if (count HUD_systemMessages > 15) then {
		HUD_systemMessages deleteAt 0;
	};

	call HUD_fnc_msgArriveSound;
	call HUD_fnc_parseText;
};

// Kept so HUD_suit_activation's spawn still resolves - the per-frame
// handler below does the work now.
HUD_fnc_SystemMessageLoop = {};

if (hasInterface && {isNil "BPD_CloneHUD_msgPFH"}) then {
	BPD_CloneHUD_msgPFH = [{
		if (isNil "HUD_systemMessages" || {!(missionNamespace getVariable ["HUD_systemMessageAllowed", false])}) exitWith {};
		if (HUD_systemMessages isEqualTo []) exitWith {};
		private _dirty = false;

		private _life = missionNamespace getVariable ["BPD_CloneHUD_MSG_LIFETIME", 30];
		if (_life > 0) then {
			private _before = count HUD_systemMessages;
			HUD_systemMessages = HUD_systemMessages select { time - (_x select 3) < _life };
			if (count HUD_systemMessages != _before) then { _dirty = true; };
		};
		if (HUD_systemMessages findIf { !(_x param [5, true]) } > -1) then { _dirty = true; };

		if (_dirty) then { call HUD_fnc_parseText; };
	}, 0.04] call CBA_fnc_addPerFrameHandler;
};
