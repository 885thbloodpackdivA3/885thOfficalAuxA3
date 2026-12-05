/*
    885th Quad Cannons - replaces HTL_CiP_fnc_stow

    Changes from the original:
      - gives back the rifle that was put away on deploy
      - the energy pack taken out of the gun is tracked (BPD_QC_pendingBelt) until it is
        back in the backpack, so it drops on the ground if you die mid-swing
      - stops touching the loadout if you die during the swing
*/
params ["_unit"];
if (!local _unit || {backpack _unit != "HTL_CiP_Quad_Cannon_Pack_Deployed"} || {_unit getVariable ["HTL_CiP_busy", false]}) exitWith {};
if (!isNull objectParent _unit || {!alive _unit}) exitWith {};
_unit setVariable ["HTL_CiP_busy", true];
private _log = { if (HTL_CiP_debugSwing) then { diag_log format ["[885th QC] %1 stow: %2 (%3, %4, gesture %5)", time, _this, stance _unit, animationState _unit, gestureState _unit]; }; };

if (stance _unit == "PRONE") then {
    _unit playActionNow "PlayerCrouch";
    private _until = time + 3;
    waitUntil { sleep 0.05; stance _unit != "PRONE" || {time > _until} };
};
if (stance _unit == "PRONE" || {!alive _unit}) exitWith { _unit setVariable ["HTL_CiP_busy", false]; };
private _crouch = stance _unit == "CROUCH";

[_unit, "stash"] call HTL_CiP_fnc_launcher;
_unit playActionNow (["HTL_CiP_StowStand", "HTL_CiP_StowCrouch"] select _crouch);
"gesture" call _log;

sleep HTL_CiP_swapDelay;
if (!alive _unit) exitWith {};

private _loadout = getUnitLoadout _unit;
private _belt = [];
private _primary = _loadout select 0;
if (_primary isNotEqualTo [] && {_primary select 0 == "HTL_CiP_Quad_Cannon"} && {(_primary select 4) isNotEqualTo []}) then {
    _belt = _primary select 4;
    _unit setVariable ["HTL_CiP_lastBelt", _belt select 0];
};
_unit setVariable ["BPD_QC_pendingBelt", _belt];
if ((_loadout select 5) isNotEqualTo []) then { (_loadout select 5) set [0, "HTL_CiP_Quad_Cannon_Pack_Swing"]; };
_loadout set [0, ["HTL_CiP_Quad_Cannon_Deploying", "", "", "", [], [], ""]];
_unit setUnitLoadout _loadout;
_unit selectWeapon "HTL_CiP_Quad_Cannon_Deploying";
"swing pack on" call _log;

sleep (HTL_CiP_preRoll + HTL_CiP_swingTime - HTL_CiP_swapDelay + 0.05);
if (!alive _unit) exitWith {};

_loadout = getUnitLoadout _unit;
private _rifle = _unit getVariable ["BPD_QC_primary", []];
_loadout set [0, _rifle];
if ((_loadout select 5) isNotEqualTo []) then {
    (_loadout select 5) set [0, "HTL_CiP_Quad_Cannon_Pack"];
    if (_belt isNotEqualTo []) then { ((_loadout select 5) select 1) pushBack [_belt select 0, 1, _belt select 1]; };
} else {
    // backpack gone mid-swing: put the pack on the ground rather than lose it
    if (_belt isNotEqualTo []) then { [_unit, [], [_belt]] call BPD_QC_fnc_dropItems; };
};
_unit setUnitLoadout _loadout;
_unit setVariable ["BPD_QC_pendingBelt", nil];
_unit setVariable ["BPD_QC_primary", nil];
if (_rifle isNotEqualTo []) then {
    _unit selectWeapon (_rifle select 0);
    [_unit, ["AmovPercMstpSrasWrflDnon", "AmovPknlMstpSrasWrflDnon"] select (stance _unit == "CROUCH")] remoteExec ["switchMove", 0];
} else {
    [_unit, ["AmovPercMstpSnonWnonDnon", "AmovPknlMstpSnonWnonDnon"] select (stance _unit == "CROUCH")] remoteExec ["switchMove", 0];
};
"stowed" call _log;

sleep 0.2;
if ((toLower gestureState _unit) in ["htl_cip_stowstand", "htl_cip_stowcrouch"]) then { _unit playActionNow "HTL_CiP_HoldEnd"; };
sleep 0.4;
if (!alive _unit) exitWith {};
[_unit, "restore"] call HTL_CiP_fnc_launcher;
"done" call _log;
_unit setVariable ["HTL_CiP_busy", false];
