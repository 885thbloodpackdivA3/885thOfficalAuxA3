/*
    885th Quad Cannons - deploy if stowed, stow if deployed. Used by the keybind and ACE action.
    Returns true if something started.
*/
params [["_unit", objNull]];
if (isNull _unit || {!alive _unit} || {!isNull objectParent _unit} || {_unit getVariable ["HTL_CiP_busy", false]}) exitWith { false };
switch (backpack _unit) do {
    case "HTL_CiP_Quad_Cannon_Pack": { [_unit] spawn HTL_CiP_fnc_deploy; true };
    case "HTL_CiP_Quad_Cannon_Pack_Deployed": { [_unit] spawn HTL_CiP_fnc_stow; true };
    default { false };
}
