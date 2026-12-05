/*
    885th Quad Cannons - short on-screen message for the local player only.
*/
params ["_unit", "_text"];
if (!hasInterface || {_unit != player}) exitWith {};
[["Quad Cannon", 1.1, [0.62, 0.83, 1, 1]], [_text]] call CBA_fnc_notify;
