/*
    885th Bloodpack Division - Fusion Cutter
    XEH_postInit.sqf - starts the cell recharge loop for the local player.
*/

if (!hasInterface) exitWith {};

BPD_fnc_startFusionRecharge = {
    params [["_unit", player, [objNull]]];
    if (isNull _unit || {!local _unit}) exitWith {};

    if (!isNil "BPD_fusion_pfh") then { [BPD_fusion_pfh] call CBA_fnc_removePerFrameHandler; };

    _unit setVariable ["BPD_fusion_lastTick", time];
    BPD_fusion_pfh = [
        { [(_this select 0) select 0] call BPD_fnc_fusionRecharge },
        0.25,
        [_unit]
    ] call CBA_fnc_addPerFrameHandler;
};

[{ !isNull player && {local player} }, { [player] call BPD_fnc_startFusionRecharge; }] call CBA_fnc_waitUntilAndExecute;

// Respawn, team switch and Zeus remote control all change the player unit.
["unit", {
    params ["_unit"];
    if (!isNull _unit && {local _unit}) then { [_unit] call BPD_fnc_startFusionRecharge; };
}] call CBA_fnc_addPlayerEventHandler;
