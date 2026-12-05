/*
    885th Quad Cannons - replaces HTL_CiP_fnc_deploy

    Changes from the original:
      - a rifle in the primary slot no longer blocks deploying: it is put away
        (BPD_QC_primary) and given back on stow
      - the energy pack taken out of your inventory is tracked (BPD_QC_pendingBelt)
        until it is loaded, so BPD_QC_fnc_onKilled can drop it if you die mid-swing
      - stops touching the loadout if you die during the swing
      - CBA notification instead of hint
*/
params ["_unit"];
if (!local _unit || {backpack _unit != "HTL_CiP_Quad_Cannon_Pack"} || {_unit getVariable ["HTL_CiP_busy", false]}) exitWith {};
if (!isNull objectParent _unit || {!alive _unit}) exitWith {};
_unit setVariable ["HTL_CiP_busy", true];
private _log = { if (HTL_CiP_debugSwing) then { diag_log format ["[885th QC] %1 deploy: %2 (%3, %4, gesture %5)", time, _this, stance _unit, animationState _unit, gestureState _unit]; }; };

if (stance _unit == "PRONE") then {
    _unit playActionNow "PlayerCrouch";
    private _until = time + 3;
    waitUntil { sleep 0.05; stance _unit != "PRONE" || {time > _until} };
};
if (stance _unit == "PRONE" || {!alive _unit}) exitWith { _unit setVariable ["HTL_CiP_busy", false]; };
private _crouch = stance _unit == "CROUCH";
private _guns = ["HTL_CiP_Quad_Cannon", "HTL_CiP_Quad_Cannon_Deploying"];

private _loadout = getUnitLoadout _unit;

// Put the rifle away
private _primary = _loadout select 0;
if (_primary isNotEqualTo [] && {!((_primary select 0) in _guns)}) then {
    private _old = _unit getVariable ["BPD_QC_primary", []];
    if (_old isNotEqualTo []) then { [_unit, [_old], []] call BPD_QC_fnc_dropItems; };
    _unit setVariable ["BPD_QC_primary", _primary];
};

// Pick the energy pack to load: fullest, last used type preferred
private _belts = getArray (configFile >> "CfgWeapons" >> "HTL_CiP_Quad_Cannon" >> "magazines");
private _last = _unit getVariable ["HTL_CiP_lastBelt", ""];
private _best = [];
{
    private _container = _loadout select _x;
    if (_container isNotEqualTo []) then {
        private _items = _container select 1;
        {
            if (_x isEqualTypeArray ["", 0, 0] && {(_x select 0) in _belts}) then {
                _x params ["_mag", "", "_left"];
                private _full = _left / (getNumber (configFile >> "CfgMagazines" >> _mag >> "count") max 1);
                private _score = _full + ([0, 10] select (_mag == _last));
                if (_best isEqualTo [] || {_score > _best select 0}) then { _best = [_score, _items, _forEachIndex]; };
            };
        } forEach _items;
    };
} forEach [5, 4, 3];
private _belt = [];
if (_best isNotEqualTo []) then {
    _best params ["", "_items", "_i"];
    private _entry = _items select _i;
    _belt = [_entry select 0, _entry select 2];
    if (_entry select 1 > 1) then { _entry set [1, (_entry select 1) - 1]; } else { _items deleteAt _i; };
};
_unit setVariable ["BPD_QC_pendingBelt", _belt];

_loadout set [0, ["HTL_CiP_Quad_Cannon_Deploying", "", "", "", [], [], ""]];
_unit setUnitLoadout _loadout;
[_unit, ["AmovPercMstpSrasWrflDnon", "AmovPknlMstpSrasWrflDnon"] select _crouch] remoteExec ["switchMove", 0];
_unit selectWeapon "HTL_CiP_Quad_Cannon_Deploying";
[_unit, "stash"] call HTL_CiP_fnc_launcher;
_unit playActionNow (["HTL_CiP_DeployStand", "HTL_CiP_DeployCrouch"] select _crouch);
"gesture" call _log;

sleep HTL_CiP_swapDelay;
if (!alive _unit) exitWith {};   // onKilled already dropped the rifle, launcher and pack

_loadout = getUnitLoadout _unit;
if ((_loadout select 5) isNotEqualTo []) then { (_loadout select 5) set [0, "HTL_CiP_Quad_Cannon_Pack_Swing"]; };
_unit setUnitLoadout _loadout;
"swing pack on" call _log;
[_unit] remoteExec ["HTL_CiP_fnc_addFiredEH", 0, _unit];
[_unit] spawn HTL_CiP_fnc_deployedLoop;

sleep (HTL_CiP_preRoll + HTL_CiP_swingTime - HTL_CiP_swapDelay + 0.05);
if (!alive _unit) exitWith {};

_loadout = getUnitLoadout _unit;
if ((_loadout select 5) isNotEqualTo []) then { (_loadout select 5) set [0, "HTL_CiP_Quad_Cannon_Pack_Deployed"]; };
_loadout set [0, ["HTL_CiP_Quad_Cannon", "", "", "", _belt, [], ""]];
_unit setUnitLoadout _loadout;
_unit setVariable ["BPD_QC_pendingBelt", nil];
if (currentWeapon _unit != "HTL_CiP_Quad_Cannon") then { _unit selectWeapon "HTL_CiP_Quad_Cannon"; };
"gun in hands" call _log;
if (_belt isEqualTo []) then { [_unit, "No Quad Cannon energy pack on you - the cannon is empty."] call BPD_QC_fnc_notify; };

sleep 0.1;
if (HTL_CiP_uprightHold && {alive _unit} && {stance _unit in ["STAND", "CROUCH"]}) then {
    _unit playActionNow (["HTL_CiP_HoldStand", "HTL_CiP_HoldCrouch"] select (stance _unit == "CROUCH"));
};
sleep 0.5;
if (!alive _unit) exitWith {};
[_unit, "restore"] call HTL_CiP_fnc_launcher;
"done" call _log;
_unit setVariable ["HTL_CiP_busy", false];
