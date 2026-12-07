/*
    Function: BPD_fnc_fusionHud
    Small on-screen readout while the Fusion Cutter is in hand:
        FUSION CUTTER | REPAIR | Cell 84%
    The mode name is the fire mode's displayName (F to switch); the cell % turns
    yellow under 67% and red under 34%. Hidden when the cutter isn't the current
    weapon, in a vehicle, dead, or with the map open - and while the 885th Clone
    HUD is showing the mode on its own ammo counter (BPD_CloneHUD_modeShownAt).

    Called every 0.25 s from BPD_fnc_fusionRecharge (local player only).
    Position: lower centre. Change _px/_py below to move it.
*/

params ["_unit"];

private _ctrl = uiNamespace getVariable ["BPD_fusion_hudCtrl", controlNull];
private _show = !isNull _unit
    && {alive _unit}
    && {currentWeapon _unit == BPD_fusion_weapon}
    && {vehicle _unit == _unit}
    && {!visibleMap}
    // the 885th Clone HUD shows mode + cell on its own ammo counter; don't double up
    && {time - (missionNamespace getVariable ["BPD_CloneHUD_modeShownAt", -100]) > 1};

if (!_show) exitWith {
    if (!isNull _ctrl) then { _ctrl ctrlShow false; };
};

if (isNull _ctrl) then {
    private _disp = findDisplay 46;
    if (!isNull _disp) then {
        private _w = 0.62;
        private _h = 0.045;
        private _px = safeZoneX + (safeZoneW - _w) / 2;
        private _py = safeZoneY + safeZoneH * 0.82;
        _ctrl = _disp ctrlCreate ["RscStructuredText", -1];
        _ctrl ctrlSetPosition [_px, _py, _w, _h];
        _ctrl ctrlSetBackgroundColor [0, 0, 0, 0.4];
        _ctrl ctrlCommit 0;
        uiNamespace setVariable ["BPD_fusion_hudCtrl", _ctrl];
    };
};
if (isNull _ctrl) exitWith {};

private _mode = currentWeaponMode _unit;
private _name = getText (configFile >> "CfgWeapons" >> BPD_fusion_weapon >> _mode >> "displayName");
if (_name == "") then { _name = _mode; };

private _charge = _unit ammo BPD_fusion_weapon;
private _col = ["#ff5050", "#ffcc33", "#7fdcff"] select ((floor (_charge / 34)) min 2);

_ctrl ctrlSetStructuredText parseText format [
    "<t align='center' size='0.95' font='PuristaMedium'><t color='#9fd8ff'>FUSION CUTTER</t>   |   <t color='#ffffff'>%1</t>   |   Cell <t color='%3'>%2%</t></t>",
    toUpper _name, _charge, _col
];
_ctrl ctrlShow true;
