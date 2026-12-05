/*
    885th Quad Cannons - replaces HTL_CiP_fnc_addActions
    Same scroll-menu entries, but they can be hidden with the CBA setting
    "Scroll-menu actions" (the keybind and ACE self-interaction still work).
*/
params ["_unit"];
_unit addAction [
    "<t color='#9fd3ff'>Deploy Quad Cannon</t>",
    { params ["", "_caller"]; [_caller] spawn HTL_CiP_fnc_deploy; },
    nil, 6, false, true, "",
    "_this == _target && {missionNamespace getVariable ['BPD_QC_scrollActions', true]} && {backpack _this == 'HTL_CiP_Quad_Cannon_Pack'} && {isNull objectParent _this} && {!(_this getVariable ['HTL_CiP_busy', false])}"
];
_unit addAction [
    "<t color='#9fd3ff'>Stow Quad Cannon</t>",
    { params ["", "_caller"]; [_caller] spawn HTL_CiP_fnc_stow; },
    nil, 6, false, true, "",
    "_this == _target && {missionNamespace getVariable ['BPD_QC_scrollActions', true]} && {backpack _this == 'HTL_CiP_Quad_Cannon_Pack_Deployed'} && {isNull objectParent _this} && {!(_this getVariable ['HTL_CiP_busy', false])}"
];
