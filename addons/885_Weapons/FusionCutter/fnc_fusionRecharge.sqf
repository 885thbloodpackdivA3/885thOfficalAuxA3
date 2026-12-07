/*
    Function: BPD_fnc_fusionRecharge
    Per-frame-handler body (every 0.25 s, local player only).

    Works while the cutter is in the handgun slot, in hand or holstered:
      - Puts a cell back if the cutter has none, at the charge it last had
        (full the first time), and removes loose cells from the inventory, so
        unloading can't be used to get a free full cell.
      - Refills the cell at 100 % per BPD_fusion_rechargeTime seconds, starting
        BPD_fusion_rechargeDelay seconds after the last use, and not while a
        weld / splice / salvage is in progress.
      - Plays the DC-15 SA "charged" sound once when the cell tops off.
*/

params ["_unit"];

[_unit] call BPD_fnc_fusionHud;

if (isNull _unit || {!alive _unit}) exitWith {};

private _weapon = BPD_fusion_weapon;
private _cell = BPD_fusion_cell;

if (handgunWeapon _unit != _weapon) exitWith {
    _unit setVariable ["BPD_fusion_lastTick", time];
};

if (_cell in magazines _unit) then { _unit removeMagazines _cell; };

private _max = getNumber (configFile >> "CfgMagazines" >> _cell >> "count");

if ((handgunMagazine _unit) isEqualTo []) then {
    _unit addHandgunItem _cell;
    _unit setAmmo [_weapon, _unit getVariable ["BPD_fusion_charge", _max]];
};

private _now = _unit ammo _weapon;
_unit setVariable ["BPD_fusion_charge", _now];

private _dt = time - (_unit getVariable ["BPD_fusion_lastTick", time]);
_unit setVariable ["BPD_fusion_lastTick", time];

if (_now >= _max) exitWith {
    _unit setVariable ["BPD_fusion_acc", 0];
    if !(_unit getVariable ["BPD_fusion_wasFull", true]) then {
        _unit setVariable ["BPD_fusion_wasFull", true];
        if (currentWeapon _unit == _weapon) then { _unit say3D "BPD_DC15SA_ChargeFull"; };
    };
};
_unit setVariable ["BPD_fusion_wasFull", false];

if (_unit getVariable ["BPD_fusion_busy", false]) exitWith {};
if (time - (_unit getVariable ["BPD_fusion_lastFired", -1e6]) < BPD_fusion_rechargeDelay) exitWith {
    _unit setVariable ["BPD_fusion_acc", 0];
};

private _acc = (_unit getVariable ["BPD_fusion_acc", 0]) + _dt * _max / (BPD_fusion_rechargeTime max 1);
private _add = floor _acc;
if (_add > 0) then {
    _now = (_now + _add) min _max;
    _unit setAmmo [_weapon, _now];
    _unit setVariable ["BPD_fusion_charge", _now];
    _acc = _acc - _add;
};
_unit setVariable ["BPD_fusion_acc", _acc];
