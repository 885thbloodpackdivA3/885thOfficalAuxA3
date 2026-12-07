/*
    885th Bloodpack Division - Fusion Cutter
    XEH_preInit.sqf - runs on every machine (server, clients, HCs)

    Compiles the cutter functions, registers the CBA settings and the
    "BPD_fusion_setHit" event that applies repairs where the vehicle is local.
*/

diag_log "[885th FusionCutter] preInit";

private _path = "885_Weapons\FusionCutter\";

BPD_fnc_fusionFired    = compile preprocessFileLineNumbers (_path + "fnc_fusionFired.sqf");
BPD_fnc_fusionTarget   = compile preprocessFileLineNumbers (_path + "fnc_fusionTarget.sqf");
BPD_fnc_fusionRepair   = compile preprocessFileLineNumbers (_path + "fnc_fusionRepair.sqf");
BPD_fnc_fusionDoor     = compile preprocessFileLineNumbers (_path + "fnc_fusionDoor.sqf");
BPD_fnc_fusionSplice   = compile preprocessFileLineNumbers (_path + "fnc_fusionSplice.sqf");
BPD_fnc_fusionDewreck  = compile preprocessFileLineNumbers (_path + "fnc_fusionDewreck.sqf");
BPD_fnc_fusionRecharge = compile preprocessFileLineNumbers (_path + "fnc_fusionRecharge.sqf");
BPD_fnc_fusionHud      = compile preprocessFileLineNumbers (_path + "fnc_fusionHud.sqf");

BPD_fusion_weapon = "885th_FusionCutter_F";
BPD_fusion_cell   = "885th_FusionCutter_Cell";

// --- Small shared helpers ------------------------------------------------

// Current cell charge (0-100) of the cutter the unit carries.
BPD_fnc_fusionCharge = {
    params ["_unit"];
    if (handgunWeapon _unit != BPD_fusion_weapon) exitWith {0};
    _unit ammo BPD_fusion_weapon
};

// Take charge out of the cell.
BPD_fnc_fusionDrain = {
    params ["_unit", "_amount"];
    private _now = [_unit] call BPD_fnc_fusionCharge;
    _unit setAmmo [BPD_fusion_weapon, (_now - _amount) max 0];
};

// Heavy vehicles take longer to splice / salvage.
BPD_fnc_fusionHeavyMult = {
    params ["_veh"];
    private _heavy = (typeOf _veh in BPD_fusion_heavyArr)
        || {_veh isKindOf "Tank"}
        || {getMass _veh > 20000};
    [1, BPD_fusion_heavyMult] select _heavy
};

// Still allowed to keep cutting? Used as the progress bar condition.
BPD_fnc_fusionCanContinue = {
    params ["_unit", "_target", "_reach"];
    alive _unit
    && {currentWeapon _unit == BPD_fusion_weapon}
    && {vehicle _unit == _unit}
    && {!isNull _target}
    && {_unit distance _target < _reach}
};

// --- Owner-side repair ---------------------------------------------------
// Index -1 = the vehicle's overall (structural) damage. setDamage resets every
// hitpoint, so they are put back afterwards.
["BPD_fusion_setHit", {
    params ["_veh", "_idx", "_dmg"];
    if (!local _veh) exitWith {};
    if (_idx < 0) then {
        private _all = (getAllHitPointsDamage _veh) param [2, []];
        _veh setDamage [_dmg, false];
        { _veh setHitIndex [_forEachIndex, _x, false]; } forEach _all;
    } else {
        _veh setHitIndex [_idx, _dmg, false];
    };
}] call CBA_fnc_addEventHandler;

// --- CBA settings (Addon Options > 885th Fusion Cutter) ------------------
private _cat = "885th Fusion Cutter";

["BPD_fusion_rechargeTime", "SLIDER", ["Recharge time (s)", "Seconds for an empty cell to refill completely."],
    [_cat, "Cell"], [10, 600, 90, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_rechargeDelay", "SLIDER", ["Recharge delay (s)", "Seconds after the last use before the cell starts refilling."],
    [_cat, "Cell"], [0, 15, 2, 1], 1] call CBA_fnc_addSetting;

["BPD_fusion_range", "SLIDER", ["Reach (m)", "How close you must be to what you're cutting."],
    [_cat, "Repair"], [2, 10, 5, 1], 1] call CBA_fnc_addSetting;
["BPD_fusion_repairMult", "SLIDER", ["Repair speed multiplier", "1x = 1.5% part health per pulse (4 pulses a second, 1% charge each). 5x = 7.5% per pulse for the same charge."],
    [_cat, "Repair"], [0.25, 5, 1, 2], 1] call CBA_fnc_addSetting;

BPD_fusion_repairBase = 0.015;   // damage removed per pulse at 1x
["BPD_fusion_repairCap", "SLIDER", ["Field repair limit", "Parts can only be repaired up to this health. Above it needs a repair vehicle or facility."],
    [_cat, "Repair"], [0.5, 1, 0.8, 2, true], 1] call CBA_fnc_addSetting;

["BPD_fusion_doorTime", "SLIDER", ["Door weld/cut time (s)", ""],
    [_cat, "Doors"], [1, 120, 15, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_doorCost", "SLIDER", ["Door weld/cut charge", "Cell % used."],
    [_cat, "Doors"], [0, 100, 15, 0], 1] call CBA_fnc_addSetting;

["BPD_fusion_spliceTime", "SLIDER", ["Splice time (s)", "Base time; longer the healthier the hull, and for heavy vehicles."],
    [_cat, "Splice"], [5, 300, 25, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_spliceCost", "SLIDER", ["Splice charge", "Cell % used."],
    [_cat, "Splice"], [0, 100, 50, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_spliceFail", "SLIDER", ["Splice failure chance (%)", ""],
    [_cat, "Splice"], [0, 100, 10, 0], 1] call CBA_fnc_addSetting;

["BPD_fusion_dewreckTime", "SLIDER", ["Salvage time (s)", "Base time to turn a wreck back into a (badly damaged) vehicle."],
    [_cat, "Salvage"], [10, 900, 120, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_dewreckCost", "SLIDER", ["Salvage charge", "Cell % used. 100 = needs a full cell."],
    [_cat, "Salvage"], [0, 100, 100, 0], 1] call CBA_fnc_addSetting;
["BPD_fusion_dewreckDamage", "SLIDER", ["Salvaged vehicle damage", "Damage every part comes back with."],
    [_cat, "Salvage"], [0, 0.95, 0.75, 2], 1] call CBA_fnc_addSetting;

["BPD_fusion_heavyMult", "SLIDER", ["Heavy vehicle time multiplier", "Applied to splice and salvage on tanks, very heavy vehicles and the list below."],
    [_cat, "Heavy vehicles"], [1, 5, 1.5, 2], 1] call CBA_fnc_addSetting;
["BPD_fusion_heavyList", "EDITBOX", ["Heavy vehicle classes", "Extra class names treated as heavy, as an array."],
    [_cat, "Heavy vehicles"], "[""3AS_MTT"",""3AS_ATT_Red"",""3AS_GAT""]", 1, {
        params ["_value"];
        private _arr = [];
        if (_value find "[" == 0) then { _arr = parseSimpleArray _value; };
        if (isNil "_arr" || {!(_arr isEqualType [])}) then { _arr = []; };
        BPD_fusion_heavyArr = _arr;
    }] call CBA_fnc_addSetting;

if (isNil "BPD_fusion_heavyArr") then { BPD_fusion_heavyArr = []; };

diag_log "[885th FusionCutter] preInit done";
