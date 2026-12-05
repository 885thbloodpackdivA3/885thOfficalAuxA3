/*
    885th Quad Cannons - XEH_postInit.sqf (every machine)
    Drop handler for deaths, ACE self-interaction.
*/
diag_log "[885th QuadCannons] postInit";

// Death: drop the put-away rifle, a launcher mid-swing and an energy pack mid-swing
addMissionEventHandler ["EntityKilled", {
    params ["_unit"];
    if (_unit isKindOf "CAManBase") then { [_unit] call BPD_QC_fnc_onKilled; };
}];

// ACE self-interaction: Equipment > Deploy / Stow Quad Cannon
if (hasInterface && {isClass (configFile >> "CfgPatches" >> "ace_interact_menu")}) then {
    private _icon = "\htl_cip_quad_cannon\data\ui\icon_htl_cip_quad_cannon_ca.paa";
    private _deploy = ["BPD_QC_deploy", "Deploy Quad Cannon", _icon,
        { [_player] call BPD_QC_fnc_toggle },
        { backpack _player == "HTL_CiP_Quad_Cannon_Pack" && {isNull objectParent _player} && {!(_player getVariable ["HTL_CiP_busy", false])} }
    ] call ace_interact_menu_fnc_createAction;
    private _stow = ["BPD_QC_stow", "Stow Quad Cannon", _icon,
        { [_player] call BPD_QC_fnc_toggle },
        { backpack _player == "HTL_CiP_Quad_Cannon_Pack_Deployed" && {isNull objectParent _player} && {!(_player getVariable ["HTL_CiP_busy", false])} }
    ] call ace_interact_menu_fnc_createAction;
    {
        ["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _x, true] call ace_interact_menu_fnc_addActionToClass;
    } forEach [_deploy, _stow];
};

diag_log "[885th QuadCannons] postInit done";
