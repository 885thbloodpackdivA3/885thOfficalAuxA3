/*
    885th Quad Cannons - replaces HTL_CiP_fnc_watchdog
    Runs on every machine (spawned by the mod's postInit), looks after local units once a second.

    Changes from the original:
      - if the cannon has to be taken away (pack dropped / swapped), the energy pack loaded in it
        goes back into your inventory (or on the ground) instead of being deleted
      - gives back the put-away rifle whenever the cannon is no longer deployed
      - AI: auto-deploy is a CBA setting, works with a rifle in hand, and AI stows again
        after 30 s out of combat
*/
private _cannon = "HTL_CiP_Quad_Cannon";
private _packStowed = "HTL_CiP_Quad_Cannon_Pack";
private _packDeployed = "HTL_CiP_Quad_Cannon_Pack_Deployed";
private _packSwing = "HTL_CiP_Quad_Cannon_Pack_Swing";

while {true} do {
    sleep 1;
    {
        private _unit = _x;
        if (local _unit && {alive _unit} && {!(_unit getVariable ["HTL_CiP_busy", false])}) then {
            if (!isNil { _unit getVariable "HTL_CiP_launcher" }) then { [_unit, "restore"] call HTL_CiP_fnc_launcher; };
            if (primaryWeapon _unit == "HTL_CiP_Quad_Cannon_Deploying") then {
                _unit removeWeapon "HTL_CiP_Quad_Cannon_Deploying";
            };

            private _pack = backpack _unit;
            if (_pack == _packSwing) then {
                private _loadout = getUnitLoadout _unit;
                (_loadout select 5) set [0, _packStowed];
                _unit setUnitLoadout _loadout;
                _pack = _packStowed;
            };

            private _hasGun = primaryWeapon _unit == _cannon;

            // Cannon in hand but the deployed pack is gone: take the cannon, keep the ammo
            if (_hasGun && {_pack != _packDeployed}) then {
                private _belt = ((getUnitLoadout _unit) select 0) param [4, []];
                _unit removeWeapon _cannon;
                _hasGun = false;
                if (_belt isNotEqualTo []) then {
                    _belt params ["_mag", "_ammo"];
                    if (_unit canAdd _mag) then {
                        _unit addMagazine [_mag, _ammo];
                    } else {
                        [_unit, [], [_belt]] call BPD_QC_fnc_dropItems;
                    };
                };
            };

            // Deployed pack but no cannon (arsenal, loadout load, ...): fold the pack back up
            if (_pack == _packDeployed && {!_hasGun}) then {
                private _loadout = getUnitLoadout _unit;
                (_loadout select 5) set [0, _packStowed];
                _unit setUnitLoadout _loadout;
                _pack = _packStowed;
            };

            // Not deployed any more: hand the rifle back
            if (_pack != _packDeployed) then { [_unit] call BPD_QC_fnc_restorePrimary; };

            // AI
            if (!isPlayer _unit && {missionNamespace getVariable ["BPD_QC_aiDeploy", true]}) then {
                private _combat = behaviour _unit == "COMBAT";
                if (_combat) then { _unit setVariable ["BPD_QC_calmSince", nil]; };
                if (_pack == _packStowed && {_combat}) then {
                    [_unit] spawn HTL_CiP_fnc_deploy;
                };
                if (_pack == _packDeployed && {!_combat}) then {
                    private _since = _unit getVariable ["BPD_QC_calmSince", -1];
                    if (_since < 0) then {
                        _unit setVariable ["BPD_QC_calmSince", time];
                    } else {
                        if (time - _since > 30) then {
                            _unit setVariable ["BPD_QC_calmSince", nil];
                            [_unit] spawn HTL_CiP_fnc_stow;
                        };
                    };
                };
            };
        };
    } forEach allUnits;
};
