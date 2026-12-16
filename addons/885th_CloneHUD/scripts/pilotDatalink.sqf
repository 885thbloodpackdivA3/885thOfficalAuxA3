/*
	885th Bloodpack Division - Clone HUD - Pilot Datalink
	---------------------------------------------------------------
	Squad-only target sharing for pilots, so two ships don't put their
	ordnance on the same target.

	SEND (your shots + your target, to the other players in YOUR squad
	and every pilot with a callsign - the wing):
	    - LOCK: the enemy you're targeting in an aircraft (cursorTarget -
	      the lock / designated target), sent when it changes and every
	      2 s while you hold it, cleared when you drop it
	    - MSL: a guided missile reports the target it's locked on
	    - GUN / RKT: guns, rockets, unguided - where the round is heading
	      (ray along its flight path, 5 km), at most once a second
	  Who may send: pilot helmets (default) or anyone in an aircraft
	  ("Datalink Senders").

	RECEIVE - pilot helmets only, drawn on the Pilot HUD (pilotHUD.sqf
	  calls BPD_CloneHUD_fnc_pdlDraw), the radar scope (pilotRadar.sqf)
	  and the Clone HUD Tac Map (ctab.sqf):
	    - wingman targets: bold team-coloured bracket, "VIPER 2 MSL  1.4 km",
	      optional shot line, SPLASH when it dies, arrows when off screen
	    - YOUR target: if a wingman already has it, a flashing amber box and
	      "TGT TAKEN - VIPER 2 LOCK" on the visor; if not, a green CLEAR
	  Shots fade after "Datalink Track Time" (6 s); locks after 3 s
	  without a refresh.

	Datalink jamming (tier 2+, jamming.sqf) stops sending, receiving and
	drawing. Settings: 885th Clone HUD > 13. Pilot.

	NOTE: SQF names ignore case. pdlDraw runs inside phudDraw's scope,
	where _P / _L / _T / _W are drawing functions - never use _p, _l, _t,
	_w as local names in here.
*/

BPD_CloneHUD_pdlTracks = createHashMap;	// sender name -> [sender, label, kind, tgtObj, tgtPosASL, tgtName, expiry]
BPD_CloneHUD_pdlNext = 0;
BPD_CloneHUD_pdlLockSent = objNull;
BPD_CloneHUD_pdlLockAt = 0;

BPD_CloneHUD_fnc_pdlJammed = { (missionNamespace getVariable ["BPD_CloneHUD_jamTier", 0]) >= 2 };

BPD_CloneHUD_fnc_pdlCanSend = {
	if !(missionNamespace getVariable ["BPD_CloneHUD_PDL", true]) exitWith {false};
	if (call BPD_CloneHUD_fnc_pdlJammed) exitWith {false};
	if ((missionNamespace getVariable ["BPD_CloneHUD_PDL_SENDERS", 0]) == 0 && {!(call BPD_CloneHUD_fnc_isPilotHelmet)}) exitWith {false};
	true
};

// Who gets your datalink: players in your squad + every pilot with a
// callsign (the wing - pilots are often split over several groups).
BPD_CloneHUD_fnc_pdlSquad = {
	private _to = (units group player) select { isPlayer _x && {_x != player} && {alive _x} };
	if (!isNil "BPD_CloneHUD_csList") then {
		{ private _u = _x select 0; if (_u != player && {alive _u} && {!(_u in _to)}) then { _to pushBack _u; }; } forEach BPD_CloneHUD_csList;
	};
	_to
};

// The hostile vehicle / unit under your crosshair / selection, or objNull.
BPD_CloneHUD_fnc_pdlCursorHostile = {
	private _veh = objectParent player;
	if (isNull _veh || {!(_veh isKindOf "Air")}) exitWith {objNull};
	private _tg = cursorTarget;
	if (isNull _tg || {!alive _tg} || {!(_tg isKindOf "AllVehicles")}) exitWith {objNull};
	_tg = vehicle _tg;
	if (_tg == _veh || {_veh distance _tg > 8000}) exitWith {objNull};
	if (count crew _tg > 0 && {((side group player) getFriend (side group _tg)) >= 0.6}) exitWith {objNull};
	_tg
};

// "Your target" = what you LOCKED with a lock / target key (Arma's Lock
// Target, Next / Previous Target ... whatever they're bound to), not
// whatever the crosshair sweeps over - so the log, the datalink LOCK and
// TAKEN / CLEAR only react to a deliberate lock. Held until you lock
// something else, lock on nothing, it dies, goes past 8 km or you get out.
BPD_CloneHUD_pdlLocked = objNull;
BPD_CloneHUD_pdlLockSrc = "";	// key, fire or dwell - the log ignores dwell
BPD_CloneHUD_pdlLockActions = ["LockTarget", "LockTargets", "LockEmptyTarget", "NextTarget", "PrevTarget", "VehLockTargets"];

BPD_CloneHUD_fnc_pdlLockKey = {
	params ["_code"];
	if (isNull objectParent player) exitWith {};
	if ((BPD_CloneHUD_pdlLockActions findIf { _code in (actionKeys _x) }) < 0) exitWith {};
	// let the engine switch its target first
	[] spawn {
		sleep 0.25;
		BPD_CloneHUD_pdlLocked = call BPD_CloneHUD_fnc_pdlCursorHostile;
		BPD_CloneHUD_pdlLockSrc = "key";
		// locked a friendly (crewed, friendly side): warn, once per target per 30 s
		private _ct = vehicle cursorTarget;
		if (isNull BPD_CloneHUD_pdlLocked && {!isNull _ct} && {alive _ct} && {_ct != objectParent player}
			&& {count crew _ct > 0} && {((side group player) getFriend (side group ((crew _ct) select 0))) >= 0.6}) then {
			private _k = "ff_" + hashValue _ct;
			if (diag_tickTime - (missionNamespace getVariable [_k, -100]) > 30) then {
				missionNamespace setVariable [_k, diag_tickTime];
				private _cs = [_ct] call BPD_CloneHUD_fnc_iffName;
				[format ["<t color='#4ce64c' font='PuristaBold'>FRIENDLY - DO NOT ENGAGE</t>  %1  %2", _cs, [player distance _ct] call BPD_CloneHUD_fnc_pdlDistText], "bpdFF_" + hashValue _ct, 6] call HUD_fnc_addSystemMessage;
				playSound "threat_detector";
			};
		};
	};
};

// Also a lock: holding the same hostile as your target for 1.5 s (engine
// lock, sensor panel, auto-lock missiles - cursorTarget holds the locked
// target for as long as the lock lasts), and whatever you just fired at.
BPD_CloneHUD_pdlDwellTgt = objNull;
BPD_CloneHUD_pdlDwellAt = 0;
BPD_CloneHUD_fnc_pdlDwellTick = {
	private _c = call BPD_CloneHUD_fnc_pdlCursorHostile;
	if !(_c isEqualTo BPD_CloneHUD_pdlDwellTgt) exitWith {
		BPD_CloneHUD_pdlDwellTgt = _c;
		BPD_CloneHUD_pdlDwellAt = diag_tickTime;
	};
	if (!isNull _c && {diag_tickTime > BPD_CloneHUD_pdlDwellAt + 1.5} && {!(_c isEqualTo BPD_CloneHUD_pdlLocked)}) then {
		BPD_CloneHUD_pdlLocked = _c;
		BPD_CloneHUD_pdlLockSrc = "dwell";
	};
};

BPD_CloneHUD_fnc_pdlMyTarget = {
	private _veh = objectParent player;
	private _tg = BPD_CloneHUD_pdlLocked;
	if (isNull _tg) exitWith {objNull};
	if (isNull _veh || {!(_veh isKindOf "Air")} || {!alive _tg} || {_veh distance _tg > 8000}) exitWith {
		BPD_CloneHUD_pdlLocked = objNull;
		objNull
	};
	_tg
};

BPD_CloneHUD_fnc_pdlTgtName = {
	params ["_o"];
	if (isNull _o) exitWith {""};
	if (_o isKindOf "CAManBase") exitWith {"Infantry"};
	getText (configOf _o >> "displayName")
};

// Fired EH on the aircraft (added on this machine only, see the loop below).
// Vehicle Fired: [unit, weapon, muzzle, mode, ammo, magazine, projectile, gunner]
BPD_CloneHUD_fnc_pdlFired = {
	params ["_veh", "", "", "", "_ammo", "", "_proj", "_gunner"];
	if (_gunner != player) exitWith {};
	// what you fire at is your target (missile lock, or the hostile you're on)
	if (!isNull _proj) then {
		private _ft = missileTarget _proj;
		if (isNull _ft) then { _ft = call BPD_CloneHUD_fnc_pdlCursorHostile; };
		if (!isNull _ft && {alive _ft}) then {
			if !((vehicle _ft) isEqualTo BPD_CloneHUD_pdlLocked && {BPD_CloneHUD_pdlLockSrc != "dwell"}) then { BPD_CloneHUD_pdlLockSrc = "fire"; };
			BPD_CloneHUD_pdlLocked = vehicle _ft;
		};
	};
	if (diag_tickTime < BPD_CloneHUD_pdlNext) exitWith {};
	if (isNull _proj || {!(call BPD_CloneHUD_fnc_pdlCanSend)}) exitWith {};
	private _to = call BPD_CloneHUD_fnc_pdlSquad;
	if (_to isEqualTo []) exitWith {};
	BPD_CloneHUD_pdlNext = diag_tickTime + 1;

	private _sim = toLower getText (configFile >> "CfgAmmo" >> _ammo >> "simulation");
	private _kind = switch (_sim) do {
		case "shotmissile": { "MSL" };
		case "shotrocket": { "RKT" };
		default { "GUN" };
	};
	private _tObj = objNull;
	private _tPos = [];
	if (_kind == "MSL") then { _tObj = missileTarget _proj; };
	// guns / rockets at a hostile you're on: report that (a ray along the
	// round almost never touches a moving aircraft)
	if (isNull _tObj) then { _tObj = call BPD_CloneHUD_fnc_pdlCursorHostile; };
	if (!isNull _tObj) then {
		_tPos = getPosASL _tObj;
	} else {
		private _pp = getPosASL _proj;
		private _v = velocity _proj;
		if (vectorMagnitude _v < 1) then { _v = vectorDir _proj; };
		private _hits = lineIntersectsSurfaces [_pp, _pp vectorAdd ((vectorNormalized _v) vectorMultiply 5000), _veh, _proj, true, 1, "FIRE", "GEOM"];
		if (_hits isNotEqualTo []) then {
			(_hits select 0) params ["_hPos", "", "_hObj", "_hParent"];
			_tPos = _hPos;
			private _o = [_hObj, _hParent] select (!isNull _hParent);
			if (!isNull _o && {_o isKindOf "AllVehicles"} && {alive _o}) then { _tObj = vehicle _o; };
		};
	};
	// nothing hit (shooting at the sky): try again on the next shot
	if (_tPos isEqualTo []) exitWith { BPD_CloneHUD_pdlNext = diag_tickTime + 0.25; };
	[[player, name player, groupId group player, _kind, _tObj, _tPos, [_tObj] call BPD_CloneHUD_fnc_pdlTgtName]] remoteExec ["BPD_CloneHUD_fnc_pdlReceive", _to];
};

// Lock sharing - every 0.5 s from the loop below.
BPD_CloneHUD_fnc_pdlLockTick = {
	private _tg = call BPD_CloneHUD_fnc_pdlMyTarget;
	if (!(call BPD_CloneHUD_fnc_pdlCanSend)) then { _tg = objNull; };
	private _changed = !(_tg isEqualTo BPD_CloneHUD_pdlLockSent);
	if (!_changed && {isNull _tg || {diag_tickTime < BPD_CloneHUD_pdlLockAt + 2}}) exitWith {};
	private _to = call BPD_CloneHUD_fnc_pdlSquad;
	BPD_CloneHUD_pdlLockSent = _tg;
	BPD_CloneHUD_pdlLockAt = diag_tickTime;
	if (_to isEqualTo []) exitWith {};
	[[player, name player, groupId group player, "LOCK", _tg, [[], getPosASL _tg] select (!isNull _tg), [_tg] call BPD_CloneHUD_fnc_pdlTgtName]] remoteExec ["BPD_CloneHUD_fnc_pdlReceive", _to];
};

BPD_CloneHUD_fnc_pdlReceive = {
	params ["_data"];
	if (!hasInterface) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_PDL", true]) exitWith {};
	if (call BPD_CloneHUD_fnc_pdlJammed) exitWith {};
	if !(call BPD_CloneHUD_fnc_isPilotHelmet) exitWith {};
	_data params ["_sender", "_name", "_gid", "_kind", "_tObj", "_tPos", "_tName"];
	private _old = BPD_CloneHUD_pdlTracks getOrDefault [_name, []];
	if (_kind == "LOCK") exitWith {
		// lock dropped: clear a lock track, leave a fresh shot track alone
		if (isNull _tObj) exitWith {
			if (_old isNotEqualTo [] && {(_old select 2) == "LOCK"}) then { BPD_CloneHUD_pdlTracks deleteAt _name; };
		};
		// same target as a fresh shot track: just keep that one alive
		if (_old isNotEqualTo [] && {(_old select 2) != "LOCK"} && {(_old select 3) isEqualTo _tObj} && {(_old select 6) > diag_tickTime}) exitWith {
			_old set [6, (_old select 6) max (diag_tickTime + 3)];
		};
		private _who = [_sender, _name, _gid] call BPD_CloneHUD_fnc_pdlWho;
		BPD_CloneHUD_pdlTracks set [_name, [_sender, _who, "LOCK", _tObj, _tPos, _tName, diag_tickTime + 3]];
	};
	private _who = [_sender, _name, _gid] call BPD_CloneHUD_fnc_pdlWho;
	BPD_CloneHUD_pdlTracks set [_name, [_sender, _who, _kind, _tObj, _tPos, _tName, diag_tickTime + (missionNamespace getVariable ["BPD_CloneHUD_PDL_TIME", 6])]];
};

// Lock log - every 0.5 s from the loop below. Quiet by design:
//   - you lock a target: ONE line, once -
//       "VIPER 1  LOCK  AAT 2.1 km - CLEAR TO ENGAGE"   or
//       "VIPER 1  LOCK  AAT 2.1 km - TARGETED BY VIPER 2 (MSL)"
//     Locking the same target again within 2 minutes says nothing.
//   - after that, only updates from the other pilots (squad / callsigned)
//     on YOUR target, once each, when it has held for 1 s:
//       "VIPER 3 (GUN) ENGAGING YOUR TARGET  AAT 2.1 km"
//       "VIPER 3 OFF TARGET - CLEAR TO ENGAGE  AAT 2.1 km"
BPD_CloneHUD_pdlScanTgt = objNull;
BPD_CloneHUD_pdlScanAt = 0;
BPD_CloneHUD_pdlScanState = "";		// "" new lock, "DONE" announced / skipped
BPD_CloneHUD_pdlScanWho = [];		// other pilots on your target, as last reported
BPD_CloneHUD_pdlScanPend = [[], 0];	// a change waiting to hold for 1 s
BPD_CloneHUD_pdlSaid = createHashMap;	// hashValue target -> when its lock line was shown

BPD_CloneHUD_fnc_pdlScanTick = {
	private _tg = objNull;
	if ((missionNamespace getVariable ["BPD_CloneHUD_PDL", true])
		&& {missionNamespace getVariable ["BPD_CloneHUD_PDL_LOG", true]}
		&& {call BPD_CloneHUD_fnc_isPilotHelmet}
		&& {BPD_CloneHUD_pdlLockSrc != "dwell"}) then { _tg = call BPD_CloneHUD_fnc_pdlMyTarget; };
	if !(_tg isEqualTo BPD_CloneHUD_pdlScanTgt) exitWith {
		BPD_CloneHUD_pdlScanTgt = _tg;
		BPD_CloneHUD_pdlScanAt = diag_tickTime;
		BPD_CloneHUD_pdlScanState = "";
		BPD_CloneHUD_pdlScanPend = [[], 0];
	};
	if (isNull _tg || {diag_tickTime < BPD_CloneHUD_pdlScanAt + 0.6}) exitWith {};
	if (isNil "BPD_CloneHUD_fnc_hudUp" || {!(call BPD_CloneHUD_fnc_hudUp)}) exitWith {};
	private _jam = call BPD_CloneHUD_fnc_pdlJammed;
	private _what = format ["%1  %2", [_tg] call BPD_CloneHUD_fnc_pdlTgtName, [player distance _tg] call BPD_CloneHUD_fnc_pdlDistText];
	// the other pilots on it: [[who, kind], ...] sorted by who
	private _on = [];
	if (!_jam) then {
		private _groups = call BPD_CloneHUD_fnc_pdlGroups;
		private _gi = [_groups, _tg] call BPD_CloneHUD_fnc_pdlFindTarget;
		if (_gi >= 0) then { _on = ((_groups select _gi) select 4) apply { [_x select 0, _x select 1] }; };
	};
	_on sort true;
	private _names = _on apply { _x select 0 };
	private _fmt = { (_this apply { format ["%1 (%2)", _x select 0, _x select 1] }) joinString " + " };

	// ---- the lock line, once ----
	if (BPD_CloneHUD_pdlScanState isEqualTo "") exitWith {
		BPD_CloneHUD_pdlScanState = "DONE";
		BPD_CloneHUD_pdlScanWho = _names;
		private _key = hashValue _tg;
		if (diag_tickTime - (BPD_CloneHUD_pdlSaid getOrDefault [_key, -1000]) < 120) exitWith {};
		BPD_CloneHUD_pdlSaid set [_key, diag_tickTime];
		private _me = player getVariable ["BPD_CloneHUD_callsign", ""];
		if (_me isNotEqualTo "") then { _me = format ["<t color='#6ec6ff' font='PuristaBold'>%1</t>  ", _me]; };
		private _res = switch (true) do {
			case (_jam): { "<t color='#ff3b30' font='PuristaBold'>NO DATALINK</t>" };
			case (_on isEqualTo []): { "<t color='#3cb371' font='PuristaBold'>CLEAR TO ENGAGE</t>" };
			default { format ["<t color='#ff9f1a' font='PuristaBold'>TARGETED BY %1</t>", _on call _fmt] };
		};
		[format ["%1<t color='#6ec6ff' font='PuristaBold'>LOCK</t>  %2  - %3", _me, _what, _res], "bpdLock_" + _key, 8] call HUD_fnc_addSystemMessage;
		playSound (["BPD_CloneHUD_logBell", "threat_detector"] select (_on isNotEqualTo []));
	};

	// ---- then only changes from the other pilots ----
	if (_jam) exitWith {};
	if (_names isEqualTo BPD_CloneHUD_pdlScanWho) exitWith { BPD_CloneHUD_pdlScanPend = [[], 0]; };
	if !((BPD_CloneHUD_pdlScanPend select 0) isEqualTo _names) exitWith { BPD_CloneHUD_pdlScanPend = [_names, diag_tickTime]; };
	if (diag_tickTime < (BPD_CloneHUD_pdlScanPend select 1) + 1) exitWith {};
	private _added = _on select { !((_x select 0) in BPD_CloneHUD_pdlScanWho) };
	private _gone = BPD_CloneHUD_pdlScanWho - _names;
	BPD_CloneHUD_pdlScanWho = _names;
	BPD_CloneHUD_pdlScanPend = [[], 0];
	private _line = switch (true) do {
		case (_added isNotEqualTo []): { format ["<t color='#ff9f1a' font='PuristaBold'>%1 ENGAGING YOUR TARGET</t>  %2", _added call _fmt, _what] };
		case (_names isEqualTo []): { format ["<t color='#3cb371' font='PuristaBold'>%1 OFF TARGET - CLEAR TO ENGAGE</t>  %2", _gone joinString " + ", _what] };
		default { format ["<t color='#8aa0a8'>%1 OFF TARGET</t>  %2", _gone joinString " + ", _what] };
	};
	[_line, "bpdLockUpd_" + str diag_tickTime, 8] call HUD_fnc_addSystemMessage;
	playSound (["BPD_CloneHUD_logBell", "threat_detector"] select (_added isNotEqualTo []));
};

// callsign (pilotCallsign.sqf) beats the fireteam label
BPD_CloneHUD_fnc_pdlWho = {
	params ["_sender", "_name", "_gid"];
	private _who = _sender getVariable ["BPD_CloneHUD_callsign", ""];
	if (_who isEqualTo "") then { _who = [_sender, _name, _gid] call BPD_CloneHUD_fnc_senderLabel; };
	_who
};

BPD_CloneHUD_fnc_pdlTeamColor = {
	params ["_u", "_a"];
	(switch (assignedTeam _u) do {
		case "RED": { [1, 0.3, 0.25] };
		case "GREEN": { [0.3, 1, 0.4] };
		case "BLUE": { [0.35, 0.7, 1] };
		case "YELLOW": { [1, 0.85, 0.2] };
		default { [1, 1, 1] };
	}) + [_a]
};

// Live tracks grouped by target:
// [[posASL, tgtObj, tgtName, splashed, [[label, kind, sender, alpha], ...]], ...]
BPD_CloneHUD_fnc_pdlGroups = {
	private _now = diag_tickTime;
	private _dead = [];
	private _groups = [];
	{
		_y params ["_s", "_who", "_kind", "_tObj", "_tPos", "_tName", "_exp"];
		if (_now > _exp || {isNull _s} || {!alive _s}) then { _dead pushBack _x; } else {
			private _live = !isNull _tObj && {alive _tObj};
			private _pos = if (_live) then { getPosASLVisual _tObj } else { _tPos };
			private _a = ((_exp - _now) / 1.5) min 1;	// fade over the last 1.5 s
			private _sh = [_who, _kind, _s, _a];
			private _i = _groups findIf { (!isNull _tObj && {(_x select 1) isEqualTo _tObj}) || {((_x select 0) distance _pos) < 25} };
			if (_i < 0) then {
				_groups pushBack [_pos, _tObj, _tName, !isNull _tObj && {!_live}, [_sh]];
			} else {
				((_groups select _i) select 4) pushBack _sh;
			};
		};
	} forEach BPD_CloneHUD_pdlTracks;
	{ BPD_CloneHUD_pdlTracks deleteAt _x; } forEach _dead;
	_groups
};

BPD_CloneHUD_fnc_pdlDistText = {
	params ["_dd"];
	if (_dd >= 1000) then { format ["%1 km", (round (_dd / 100)) / 10] } else { format ["%1 m", round _dd] }
};

// Short tag: "VIPER 2 MSL  1.4 km" / "2x  VIPER 2 MSL / Red Team 1 GUN  1.4 km"
BPD_CloneHUD_fnc_pdlTagText = {
	params ["_pos", "_splash", "_shooters", "_from"];
	format ["%1%2%3  %4",
		["", "SPLASH  "] select _splash,
		["", format ["%1x  ", count _shooters]] select (count _shooters > 1),
		(_shooters apply { format ["%1 %2", _x select 0, _x select 1] }) joinString " / ",
		[_from distance _pos] call BPD_CloneHUD_fnc_pdlDistText]
};

// Which group (index) is on this target, -1 if none.
BPD_CloneHUD_fnc_pdlFindTarget = {
	params ["_groups", "_tg"];
	if (isNull _tg) exitWith {-1};
	private _tp = getPosASLVisual _tg;
	_groups findIf { ((_x select 1) isEqualTo _tg) || {((_x select 0) distance _tp) < 25} }
};

// Called from BPD_CloneHUD_fnc_phudDraw (Pilot HUD up, pilot mode, 1st person).
// Uses phudDraw's _T helper and _amber colour for the visor warning.
BPD_CloneHUD_fnc_pdlDraw = {
	params ["_veh", "_ts", "_font", "_lw"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_PDL", true]) exitWith {};
	if (call BPD_CloneHUD_fnc_pdlJammed) exitWith {};
	private _groups = call BPD_CloneHUD_fnc_pdlGroups;
	private _mine = call BPD_CloneHUD_fnc_pdlMyTarget;
	private _mi = [_groups, _mine] call BPD_CloneHUD_fnc_pdlFindTarget;
	private _lines = missionNamespace getVariable ["BPD_CloneHUD_PDL_LINES", true];
	private _bracket = "\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa";
	{
		_x params ["_pos", "", "", "_splash", "_shooters"];
		private _gi = _forEachIndex;
		private _a = 0;
		{ _a = _a max (_x select 3); } forEach _shooters;
		if (_lines) then {
			{
				_x params ["", "", "_s", "_sa"];
				drawLine3D [ASLToAGL getPosASLVisual (vehicle _s), ASLToAGL _pos, [_s, 0.85 * _sa] call BPD_CloneHUD_fnc_pdlTeamColor, _lw + 1];
			} forEach _shooters;
		};
		private _txt = [_pos, _splash, _shooters, getPosASL _veh] call BPD_CloneHUD_fnc_pdlTagText;
		if (_gi == _mi) then {
			// your target and a wingman's: flashing amber, rotated box
			private _on = (diag_tickTime % 0.5) < 0.32;
			private _cA = [1, 0.62, 0.1, [0.55, 1] select _on];
			drawIcon3D [_bracket, _cA, ASLToAGL _pos, 1.8, 1.8, 45, "TAKEN  " + _txt, 2, _ts * 1.0, "PuristaBold", "center", true];
		} else {
			drawIcon3D [_bracket, [(_shooters select 0) select 2, _a] call BPD_CloneHUD_fnc_pdlTeamColor, ASLToAGL _pos, 1.3, 1.3, 0, _txt, 2, _ts * 0.95, "PuristaBold", "center", true];
		};
	} forEach _groups;

	// visor line for your own target
	if (!isNull _mine && {!isNil "_T"}) then {
		if (_mi >= 0) then {
			private _sh = (_groups select _mi) select 4;
			if ((diag_tickTime % 0.8) < 0.55) then {
				[[0, -0.2], format ["TGT TAKEN - %1", (_sh apply { format ["%1 %2", _x select 0, _x select 1] }) joinString " / "], 1.25, [1, 0.62, 0.1, 1]] call _T;
			};
		} else {
			if (missionNamespace getVariable ["BPD_CloneHUD_PDL_CLEAR", true]) then {
				drawIcon3D ["", [0.3, 1, 0.45, 0.95], ASLToAGL ((getPosASLVisual _mine) vectorAdd [0, 0, -3]), 0, 0, 0, "CLEAR", 2, _ts * 0.85, "PuristaBold", "center"];
			};
		};
	};
};

// Called from the Tac Map Draw (ctab.sqf), pilot mode only.
BPD_CloneHUD_fnc_pdlMapDraw = {
	params ["_map"];
	if !(missionNamespace getVariable ["BPD_CloneHUD_PDL", true]) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_PDL_MAP", true]) exitWith {};
	if !(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false]) exitWith {};
	if (count BPD_CloneHUD_pdlTracks == 0 || {call BPD_CloneHUD_fnc_pdlJammed}) exitWith {};
	private _lines = missionNamespace getVariable ["BPD_CloneHUD_PDL_LINES", true];
	{
		_x params ["_pos", "", "", "_splash", "_shooters"];
		private _a = 0;
		{ _a = _a max (_x select 3); } forEach _shooters;
		if (_lines) then {
			{
				_x params ["", "", "_s", "_sa"];
				_map drawLine [getPosASLVisual (vehicle _s), _pos, [_s, _sa] call BPD_CloneHUD_fnc_pdlTeamColor];
			} forEach _shooters;
		};
		_map drawIcon ["\a3\ui_f\data\igui\cfg\cursors\select_target_ca.paa", [(_shooters select 0) select 2, _a] call BPD_CloneHUD_fnc_pdlTeamColor, _pos, 24, 24, 0,
			[_pos, _splash, _shooters, getPosASL player] call BPD_CloneHUD_fnc_pdlTagText,
			1, 0.04, "PuristaBold", "right"];
	} forEach (call BPD_CloneHUD_fnc_pdlGroups);
};

// Hook the Fired EH onto each aircraft you sit in (this machine only; the
// handler only reports your own shots) and share your lock twice a second.
if (hasInterface) then {
	// lock / target keys (keyboard or mouse) - see BPD_CloneHUD_fnc_pdlLockKey
	[] spawn {
		waitUntil { sleep 1; !isNull (findDisplay 46) };
		(findDisplay 46) displayAddEventHandler ["KeyDown", { [_this select 1] call BPD_CloneHUD_fnc_pdlLockKey; false }];
		(findDisplay 46) displayAddEventHandler ["MouseButtonDown", { [65536 + (_this select 1)] call BPD_CloneHUD_fnc_pdlLockKey; false }];
	};
	[] spawn {
		waitUntil { sleep 1; !isNull player };
		while {true} do {
			sleep 0.5;
			private _veh = objectParent player;
			if (!isNull _veh && {_veh isKindOf "Air"} && {!(_veh isKindOf "ParachuteBase")} && {(_veh getVariable ["bpdPdlEH", -1]) < 0}) then {
				_veh setVariable ["bpdPdlEH", _veh addEventHandler ["Fired", { _this call BPD_CloneHUD_fnc_pdlFired; }]];
			};
			call BPD_CloneHUD_fnc_pdlDwellTick;
			call BPD_CloneHUD_fnc_pdlLockTick;
			call BPD_CloneHUD_fnc_pdlScanTick;
		};
	};
};
