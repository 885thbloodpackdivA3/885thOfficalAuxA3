/*
	885th Bloodpack Division - Clone HUD - Vanilla HUD Replacement
	---------------------------------------------------------------
	Hides the vanilla Arma HUD (and optionally DUI Squad Radar) while the
	Clone HUD is up, and puts it all back the moment it isn't.

	WHY THE OLD VERSION DIDN'T STICK: it called showHUD once and then
	assumed it stayed applied. ACE keeps its own stack of showHUD masks
	and re-runs showHUD with only ITS masks whenever anything calls
	ace_common_fnc_showHud (interaction menu, arsenal, spectator, other
	mods...), which silently wiped ours - and since our "applied" flag
	was still true we never re-hid. Now:
	  - With ACE loaded, our mask goes INTO ACE's stack (reason
	    "bpd_clonehud"), so ACE itself keeps it applied.
	  - Every tick we also compare the live shownHUD against what we
	    want hidden and re-apply if anything (ACE or not) turned an
	    element back on.

	Which vanilla elements get hidden is chosen per element in Addon
	Options > 885th BPD Clone HUD - General > IV. Vanilla HUD:
	  showHUD index  element                    setting
	  1  info        weapon / ammo / stance     BPD_CloneHUD_HIDE_INFO
	  2  radar       vehicle radar              BPD_CloneHUD_HIDE_RADAR
	  3,4 compass    compass + direction        BPD_CloneHUD_HIDE_COMPASS
	  6  group       squad bar                  BPD_CloneHUD_HIDE_GROUP
	  8  panels      vehicle panels / GPS       BPD_CloneHUD_HIDE_PANELS
	  9  kills       "x killed by y" messages   BPD_CloneHUD_HIDE_KILLS
	  7  cursors     weapon crosshair (on foot) BPD_CloneHUD_HIDE_CURSORS
	Never touched: 0 (scripted HUD - would hide the Clone HUD's own
	3D icons), 5 (scroll/action menu - "Activate HUD" lives there).

	DUI Squad Radar isn't part of showHUD - BPD_CloneHUD_HIDE_DUI flips
	DUI's own toggle (diwako_dui_main_toggled_off) and restores whatever
	it was before.

	Applies while ALL of these are true:
	  - BPD_CloneHUD_REPLACE_VANILLA_HUD is on
	  - player alive, wearing a Clone HUD helmet, boot-up finished
	  - Zeus not open
	  - first person, OR BPD_CloneHUD_REPLACE_VANILLA_HUD_3RD is on
	  - on foot, OR BPD_CloneHUD_REPLACE_VANILLA_HUD_VEHICLES is on

	Public functions (mission makers can call these too):
	  call BPD_CloneHUD_fnc_hideVanillaHud;
	  call BPD_CloneHUD_fnc_restoreVanillaHud;
*/

BPD_CloneHUD_vanillaHudApplied = false;
BPD_CloneHUD_vanillaHudSaved = [];
BPD_CloneHUD_vanillaHudMask = [];
BPD_CloneHUD_duiSaved = nil;
BPD_CloneHUD_aceShowHud = isClass (configFile >> "CfgPatches" >> "ace_common");

// Pilot override (13. Pilot > Vanilla / ACE Vehicle HUD): while pilot mode
// is on (pilot helmet, in an aircraft) the Pilot HUD replaces the vehicle
// panels. Returns 0 Keep / 1 Hide vehicle info / 2 Hide all, or -1 when
// not in pilot mode (the normal rules apply).
BPD_CloneHUD_fnc_pilotVanillaMode = {
	if (!(missionNamespace getVariable ["BPD_CloneHUD_pilotMode", false]) || {vehicle player == player}) exitWith {-1};
	missionNamespace getVariable ["BPD_CloneHUD_PILOT_VANILLA", 1]
};

// ACE UI vehicle panel elements the pilot override hides
BPD_CloneHUD_ACEUI_VEHICLE = ["vehicleName","vehicleNameBackground","vehicleFuelBar","vehicleSpeed","vehicleAltitude","vehicleDamage","vehicleInfoBackground"];
BPD_CloneHUD_ACEUI_VEHICLE_ALL = ["vehicleRadar","vehicleCompass"];

// The "cursors" layer isn't just the crosshair: it also carries the action
// icon in the middle of the screen, the brackets around what you're looking
// at, and the scroll menu. Hiding it on foot made doors, crates, vehicles and
// ACE interaction feel dead. So it only goes off when nothing is close
// enough to interact with (5 m along your view), the ACE interaction menu is
// shut, and no action / scroll key was used in the last few seconds.
BPD_CloneHUD_fnc_lookingAtNear = {
	private _eye = eyePos player;
	private _dir = getCameraViewDirection player;
	private _hit = lineIntersectsSurfaces [_eye, _eye vectorAdd (_dir vectorMultiply 5), player, objNull, true, 1, "GEOM", "FIRE"];
	// bare ground doesn't count - only an object (door, crate, vehicle, person...)
	_hit isNotEqualTo [] && {!isNull ((_hit select 0) select 2)}
};
if (hasInterface && {isNil "BPD_CloneHUD_aceMenuEHs"} && {isClass (configFile >> "CfgPatches" >> "ace_interact_menu")}) then {
	BPD_CloneHUD_aceMenuEHs = [
		["ace_interactMenuOpened", {
			BPD_CloneHUD_aceMenuOpen = true;
			if (!isNil "BPD_CloneHUD_fnc_actionMenuUsed") then { call BPD_CloneHUD_fnc_actionMenuUsed; };
		}] call CBA_fnc_addEventHandler,
		["ace_interactMenuClosed", { BPD_CloneHUD_aceMenuOpen = false; }] call CBA_fnc_addEventHandler
	];
};

// 10-element showHUD mask: [hud, info, radar, compass, direction, menu, group, cursors, panels, kills]
BPD_CloneHUD_fnc_vanillaMask = {
	private _pm = call BPD_CloneHUD_fnc_pilotVanillaMode;
	if (_pm > 0) exitWith {
		private _m = [true,true,true,true,true,true,true,true,true,true];
		// "info" = the weapon panel (top right) and the aircraft status icons
		// (top left). ACE UI's per-element list doesn't cover the aircraft
		// icons, so in the cockpit the whole layer goes - the Clone HUD ammo
		// counter and flight data replace it.
		_m set [1, false];
		if (_pm == 2) then { _m set [2, false]; _m set [3, false]; _m set [4, false]; _m set [8, false]; };
		_m
	};
	private _m = [true,true,true,true,true,true,true,true,true,true];
	// With ACE UI loaded the weapon/ammo/stance panel is hidden per-control
	// (BPD_CloneHUD_fnc_aceUiHide), so leave showHUD "info" alone: mods
	// like Shadow Legion Armory force showHUD on EVERY frame, and toggling
	// "info" against that rebuilds the vanilla info displays = flicker.
	if ((missionNamespace getVariable ["BPD_CloneHUD_HIDE_INFO", true]) && {isNil "ace_ui_fnc_setElementVisibility"}) then { _m set [1, false]; };
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_RADAR", true]) then { _m set [2, false]; };
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_COMPASS", true]) then { _m set [3, false]; _m set [4, false]; };
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_GROUP", true]) then { _m set [6, false]; };
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_PANELS", false]) then { _m set [8, false]; };
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_KILLS", false]) then { _m set [9, false]; };
	// weapon crosshair - on foot only, so vehicle gunner sights keep theirs
	// ("Vanilla Crosshair" picked as the HUD Crosshair keeps Arma's own)
	// The scroll/action menu draws in the "cursors" layer too, so it is let
	// back on for a few seconds after any scroll / action key press.
	// BPD_CloneHUD_CURSOR_MODE: 0 keep, 1 smart (also back on while a unit /
	// vehicle is under the cursor, so its brackets show), 2 hide
	private _cm = missionNamespace getVariable ["BPD_CloneHUD_CURSOR_MODE", 0];
	if (_cm > 0
		&& {_cm == 2 || {isNull cursorTarget}}
		&& {(missionNamespace getVariable ["BPD_CloneHUD_CROSSHAIR", 1]) != 4}
		&& {diag_tickTime > (missionNamespace getVariable ["BPD_CloneHUD_actionMenuUntil", -1])}
		&& {vehicle player == player}
		&& {!(missionNamespace getVariable ["BPD_CloneHUD_aceMenuOpen", false])}
		&& {!(call BPD_CloneHUD_fnc_lookingAtNear)}) then { _m set [7, false]; };
	_m
};

// Pushes the mask to the engine (via ACE's stack when ACE is loaded).
BPD_CloneHUD_fnc_pushVanillaMask = {
	params ["_mask"];
	if (BPD_CloneHUD_aceShowHud && {!isNil "ace_common_fnc_showHud"}) then {
		["bpd_clonehud", +_mask] call ace_common_fnc_showHud;
	} else {
		// Only ever switch things OFF - anything the mission already hid stays hidden.
		private _new = +BPD_CloneHUD_vanillaHudSaved;
		{ if (!_x) then { _new set [_forEachIndex, false]; }; } forEach _mask;
		showHUD _new;
	};
};

// ACE UI per-control hiding for the weapon / ammo / stance panel.
// This fades the individual IGUI controls (ace_ui_fnc_setElementVisibility,
// ACE's public API), which a showHUD call from any other mod can NOT undo -
// so this part can't flicker no matter who else is calling showHUD. ACE UI
// also re-applies it itself whenever the IGUI displays get rebuilt.
BPD_CloneHUD_ACEUI_ELEMENTS = [
	"weaponName","weaponNameBackground","firingMode","ammoType","ammoCount","magCount",
	"throwableName","throwableCount","zeroing","weaponLowerInfoBackground","stance"
];
BPD_CloneHUD_aceUiApplied = false;
BPD_CloneHUD_aceUiOwned = []; // only the elements WE set - never unset another mod's

BPD_CloneHUD_aceUiTried = []; // asked for since the last restore - a refusal isn't retried every tick

// Make the set of ACE UI elements we hide match _want: hand back what's no
// longer wanted, take what's newly wanted.
BPD_CloneHUD_fnc_aceUiSync = {
	params ["_want"];
	if (isNil "ace_ui_fnc_setElementVisibility") exitWith {};
	private _drop = BPD_CloneHUD_aceUiOwned - _want;
	{
		// hand the element back at whatever the player's own ACE UI setting says
		["bpd_clonehud", false, _x, missionNamespace getVariable ["ace_ui_" + _x, true]] call ace_ui_fnc_setElementVisibility;
	} forEach _drop;
	BPD_CloneHUD_aceUiOwned = BPD_CloneHUD_aceUiOwned - _drop;
	BPD_CloneHUD_aceUiTried = BPD_CloneHUD_aceUiTried arrayIntersect _want;
	private _failed = [];
	{
		BPD_CloneHUD_aceUiTried pushBack _x;
		if (["bpd_clonehud", true, _x, false] call ace_ui_fnc_setElementVisibility) then {
			BPD_CloneHUD_aceUiOwned pushBack _x;
		} else {
			_failed pushBack _x;
		};
	} forEach (_want - BPD_CloneHUD_aceUiTried);
	if (count _failed > 0) then {
		diag_log format ["885th_CloneHUD: ACE UI refused to hide %1 (already set by another mod, or not on screen yet).", _failed];
	};
	BPD_CloneHUD_aceUiApplied = BPD_CloneHUD_aceUiOwned isNotEqualTo [];
};

// What ACE UI should hide right now
BPD_CloneHUD_fnc_aceUiWanted = {
	private _pm = call BPD_CloneHUD_fnc_pilotVanillaMode;
	if (_pm > 0) exitWith {
		BPD_CloneHUD_ACEUI_ELEMENTS + BPD_CloneHUD_ACEUI_VEHICLE + ([[], BPD_CloneHUD_ACEUI_VEHICLE_ALL] select (_pm == 2))
	};
	if (missionNamespace getVariable ["BPD_CloneHUD_HIDE_INFO", true]) then { BPD_CloneHUD_ACEUI_ELEMENTS } else { [] }
};

BPD_CloneHUD_fnc_aceUiHide = { [BPD_CloneHUD_ACEUI_ELEMENTS] call BPD_CloneHUD_fnc_aceUiSync; };

BPD_CloneHUD_fnc_aceUiRestore = {
	if (isNil "ace_ui_fnc_setElementVisibility") exitWith {};
	[[]] call BPD_CloneHUD_fnc_aceUiSync;
	BPD_CloneHUD_aceUiTried = [];
};

BPD_CloneHUD_vanillaLastPush = 0;
BPD_CloneHUD_vanillaStomps = 0;
BPD_CloneHUD_vanillaStompTimes = [];
BPD_CloneHUD_vanillaBackedOff = false;

BPD_CloneHUD_fnc_hideVanillaHud = {
	private _mask = call BPD_CloneHUD_fnc_vanillaMask;

	if (!BPD_CloneHUD_vanillaHudApplied) then {
		BPD_CloneHUD_vanillaHudSaved = (+shownHUD) select [0, 10];
		BPD_CloneHUD_vanillaHudApplied = true;
		[_mask] call BPD_CloneHUD_fnc_pushVanillaMask;
		BPD_CloneHUD_vanillaHudMask = _mask;
		BPD_CloneHUD_vanillaLastPush = diag_tickTime;
		diag_log format ["885th_CloneHUD: vanilla HUD hidden - mask %1 (ACE stack: %2).", _mask, BPD_CloneHUD_aceShowHud];
	} else {
		// Already applied: re-push if the settings changed, or if anything
		// turned a hidden element back on behind our back. Throttled to
		// once every 2s so a mod that forces showHUD on every frame can't
		// turn this into a visible on/off strobe.
		private _live = shownHUD;
		private _stomped = false;
		{ if (!_x && {_live param [_forEachIndex, false]}) exitWith { _stomped = true; }; } forEach _mask;
		private _changed = !(_mask isEqualTo BPD_CloneHUD_vanillaHudMask);
		// Back off if another mod is re-forcing showHUD constantly (e.g. Shadow
		// Legion Armory does it every frame): 3 stomps inside 15s = give up on
		// the showHUD part until the HUD is next re-applied, instead of strobing.
		if (_stomped && {!_changed} && {BPD_CloneHUD_vanillaBackedOff}) exitWith {};
		if (_changed || {_stomped && {diag_tickTime - BPD_CloneHUD_vanillaLastPush > 2}}) then {
			if (_stomped) then {
				BPD_CloneHUD_vanillaStomps = BPD_CloneHUD_vanillaStomps + 1;
				BPD_CloneHUD_vanillaStompTimes = (BPD_CloneHUD_vanillaStompTimes select {diag_tickTime - _x < 15}) + [diag_tickTime];
				if (BPD_CloneHUD_vanillaStomps in [1, 10, 100]) then {
					diag_log format ["885th_CloneHUD: another script turned the vanilla HUD back on (%1 times so far) - live %2, wanted %3.", BPD_CloneHUD_vanillaStomps, _live, _mask];
				};
				if (count BPD_CloneHUD_vanillaStompTimes >= 3) exitWith {
					BPD_CloneHUD_vanillaBackedOff = true;
					private _fought = [];
					{ if (!_x && {_live param [_forEachIndex, false]}) then { _fought pushBack (["hud","info","radar","compass","direction","menu","group","cursors","panels","kills"] select _forEachIndex); }; } forEach _mask;
					diag_log format ["885th_CloneHUD: another mod keeps forcing showHUD %1 back on - backing off so it doesn't flicker. Known cause: Shadow Legion Armory (ShadowLegion_fnc_updateHUD re-applies showHUD every frame).", _fought];
				};
			};
			if (BPD_CloneHUD_vanillaBackedOff && {!_changed}) exitWith {};
			[_mask] call BPD_CloneHUD_fnc_pushVanillaMask;
			BPD_CloneHUD_vanillaHudMask = _mask;
			BPD_CloneHUD_vanillaLastPush = diag_tickTime;
		};
	};

	[call BPD_CloneHUD_fnc_aceUiWanted] call BPD_CloneHUD_fnc_aceUiSync;

	// DUI Squad Radar
	if ((missionNamespace getVariable ["BPD_CloneHUD_HIDE_DUI", true]) && {!isNil "diwako_dui_main_toggled_off"}) then {
		if (isNil "BPD_CloneHUD_duiSaved") then {
			BPD_CloneHUD_duiSaved = diwako_dui_main_toggled_off;
		};
		if (!diwako_dui_main_toggled_off) then {
			diwako_dui_main_toggled_off = true;
			["diwako_dui_main_hudToggled", [true]] call CBA_fnc_localEvent;
		};
	} else {
		call BPD_CloneHUD_fnc_restoreDui;
	};
};

// Per-frame enforcer. Some mods force showHUD back on EVERY frame from a
// CBA per-frame handler (Shadow Legion Armory: ShadowLegion_fnc_updateHUD
// runs showHUD [true,..,true] each frame, turning the crosshair, compass
// etc. back on). CBA runs per-frame handlers in the order they were added,
// so this one - added a couple of seconds into the mission, after theirs -
// switches our hidden elements off again in the SAME frame, before anything
// is drawn. No fight, no strobe, and the stomp detector above stays quiet.
// Only switches things off; does nothing while we aren't hiding anything.
if (hasInterface && {isNil "BPD_CloneHUD_vanillaPFH"}) then {
	BPD_CloneHUD_vanillaPFH = -1;
	[] spawn {
		waitUntil { sleep 1; time > 2 };
		BPD_CloneHUD_vanillaPFH = [{
			if (!BPD_CloneHUD_vanillaHudApplied) exitWith {};
			private _mask = BPD_CloneHUD_vanillaHudMask;
			if (_mask isEqualTo []) exitWith {};
			private _live = shownHUD;
			private _need = false;
			{ if (!_x && {_live param [_forEachIndex, false]}) exitWith { _need = true; }; } forEach _mask;
			if (!_need) exitWith {};
			private _new = (+_live) select [0, 10];
			{ if (!_x) then { _new set [_forEachIndex, false]; }; } forEach _mask;
			showHUD _new;
		}, 0] call CBA_fnc_addPerFrameHandler;
	};
};

// Scroll / action menu: open it up again (see vanillaMask, cursors).
BPD_CloneHUD_fnc_actionMenuUsed = {
	BPD_CloneHUD_actionMenuUntil = diag_tickTime + 5;
	if (BPD_CloneHUD_vanillaHudApplied) then {
		private _mask = call BPD_CloneHUD_fnc_vanillaMask;
		if !(_mask isEqualTo BPD_CloneHUD_vanillaHudMask) then {
			BPD_CloneHUD_vanillaHudMask = _mask;           // the enforcer stops hiding cursors this frame
			[_mask] call BPD_CloneHUD_fnc_pushVanillaMask;
			private _new = (+shownHUD) select [0, 10];
			_new set [7, true];
			showHUD _new;
			BPD_CloneHUD_vanillaLastPush = diag_tickTime;
		};
	};
};
if (hasInterface && {isNil "BPD_CloneHUD_actionMenuEHs"}) then {
	BPD_CloneHUD_actionMenuEHs = ["nextAction", "prevAction", "Action", "ActionContext"] apply {
		addUserActionEventHandler [_x, "Activate", { call BPD_CloneHUD_fnc_actionMenuUsed; }]
	};
};

BPD_CloneHUD_fnc_restoreDui = {
	if (isNil "BPD_CloneHUD_duiSaved") exitWith {};
	if (!isNil "diwako_dui_main_toggled_off" && {diwako_dui_main_toggled_off isNotEqualTo BPD_CloneHUD_duiSaved}) then {
		diwako_dui_main_toggled_off = BPD_CloneHUD_duiSaved;
		["diwako_dui_main_hudToggled", [BPD_CloneHUD_duiSaved]] call CBA_fnc_localEvent;
	};
	BPD_CloneHUD_duiSaved = nil;
};

BPD_CloneHUD_fnc_restoreVanillaHud = {
	call BPD_CloneHUD_fnc_restoreDui;
	call BPD_CloneHUD_fnc_aceUiRestore;
	if (!BPD_CloneHUD_vanillaHudApplied) exitWith {};
	BPD_CloneHUD_vanillaHudApplied = false;
	BPD_CloneHUD_vanillaHudMask = [];
	BPD_CloneHUD_vanillaStompTimes = [];
	BPD_CloneHUD_vanillaBackedOff = false;
	if (BPD_CloneHUD_aceShowHud && {!isNil "ace_common_fnc_showHud"}) then {
		["bpd_clonehud", []] call ace_common_fnc_showHud;
	} else {
		if (count BPD_CloneHUD_vanillaHudSaved > 0) then {
			showHUD BPD_CloneHUD_vanillaHudSaved;
		};
	};
	diag_log format ["885th_CloneHUD: vanilla HUD restored (saved %1, ACE stack: %2).", BPD_CloneHUD_vanillaHudSaved, BPD_CloneHUD_aceShowHud];
};

BPD_CloneHUD_fnc_shouldReplaceVanillaHud = {
	private _pilot = (call BPD_CloneHUD_fnc_pilotVanillaMode) > 0;
	if (!(missionNamespace getVariable ["BPD_CloneHUD_REPLACE_VANILLA_HUD", true]) && {!_pilot}) exitWith {false};
	if (!alive player) exitWith {false};
	if (!(headgear player in (missionNamespace getVariable ["HUD_helmets", []]))) exitWith {false};
	// an EMP outage holds HUD_bootComplete false - the vanilla HUD stays hidden
	if (!(player getVariable ["HUD_bootComplete", false]) && {!(missionNamespace getVariable ["BPD_CloneHUD_empOffline", false])}) exitWith {false};
	if (!isNull (findDisplay 312)) exitWith {false}; // Zeus
	if (!(cameraView in ["INTERNAL","GUNNER"]) && {!(missionNamespace getVariable ["BPD_CloneHUD_REPLACE_VANILLA_HUD_3RD", true])}) exitWith {false};
	if ((vehicle player != player) && {!_pilot} && {!(missionNamespace getVariable ["BPD_CloneHUD_REPLACE_VANILLA_HUD_VEHICLES", false])}) exitWith {false};
	true
};

// One loop for the whole session (survives respawn - it just reads the
// current state every tick). Guarded so it can never be started twice.
if (isNil "BPD_CloneHUD_vanillaHudLoop") then {
	BPD_CloneHUD_vanillaHudLoop = [] spawn {
		waitUntil { sleep 1; !isNull player };
		while {true} do {
			if (call BPD_CloneHUD_fnc_shouldReplaceVanillaHud) then {
				call BPD_CloneHUD_fnc_hideVanillaHud;
			} else {
				call BPD_CloneHUD_fnc_restoreVanillaHud;
			};
			sleep 0.25;
		};
	};
};
