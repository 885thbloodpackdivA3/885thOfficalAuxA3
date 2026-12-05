/*
    885th Quad Cannons - XEH_preInit.sqf (every machine)
    CBA settings (Addon Options > 885th Quad Cannon) and the keybind.

    HTL_CiP_uprightHold / HTL_CiP_walkAfterShot are the Quad Cannon mod's own variables:
    its postInit only sets them if they're still nil, so these settings take over.
*/
diag_log "[885th QuadCannons] preInit";

private _cat = "885th Quad Cannon";

["HTL_CiP_walkAfterShot", "SLIDER", ["Walk while firing (s)", "Forced to walk for this long after each shot. 0 = never forced to walk."],
    [_cat, "Handling"], [0, 2, 0.6, 1], 1] call CBA_fnc_addSetting;
["HTL_CiP_uprightHold", "CHECKBOX", ["Upright hold", "Hold the cannon in the mod's upright pose while deployed."],
    [_cat, "Handling"], true, 1] call CBA_fnc_addSetting;
["BPD_QC_scrollActions", "CHECKBOX", ["Scroll-menu actions", "Show Deploy / Stow in the scroll menu. The keybind and ACE self-interaction work either way."],
    [_cat, "Controls"], true, 0] call CBA_fnc_addSetting;
["BPD_QC_aiDeploy", "CHECKBOX", ["AI auto-deploy", "AI carrying the pack deploy it in combat and stow it 30 s after."],
    [_cat, "AI"], true, 1] call CBA_fnc_addSetting;

// Keybind: deploy / stow (default Ctrl+Q, change under Controls > Configure Addons > 885th Quad Cannon)
if (hasInterface) then {
    [_cat, "BPD_QC_toggle", ["Deploy / Stow Quad Cannon", "Swing the quad cannon over your shoulder, or put it back on the pack."],
        { [player] call BPD_QC_fnc_toggle }, {}, [16, [false, true, false]]] call CBA_fnc_addKeybind;
};

diag_log "[885th QuadCannons] preInit done";
