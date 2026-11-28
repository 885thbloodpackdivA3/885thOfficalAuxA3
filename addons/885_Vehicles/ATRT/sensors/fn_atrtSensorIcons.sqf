/*
	885th AT-RT Sensor Suite - resolve icons and colors.

	Uses the Clone HUD scanner's own icons and colors so AT-RT contacts look
	the same as the trooper scanner: first the Clone HUD CBA settings
	(HUD_HUMAN_ICON, HUD_ENEMY_COLOR, ...), then the Clone HUD files, then
	vanilla fallbacks if Clone HUD is not loaded. Mines have no Clone HUD
	icon, so they use the vanilla mine task icon.
*/
private _pick = {
	params ["_var", "_file", "_fallback"];
	private _set = missionNamespace getVariable [_var, ""];
	if (_set isEqualType "" && {_set != ""}) exitWith { _set };
	if (fileExists _file) exitWith { _file };
	_fallback
};

BPD_ATRT_icons = createHashMapFromArray [
	["INF",    ["HUD_HUMAN_ICON",   "\885th_CloneHUD\textures\Target_Human.paa",       "\A3\ui_f\data\map\markers\military\triangle_CA.paa"] call _pick],
	["ARM",    ["HUD_VEHICLE_ICON", "\885th_CloneHUD\textures\Target_Armor.paa",       "\A3\ui_f\data\map\markers\military\box_CA.paa"] call _pick],
	["STATIC", ["HUD_STATIC_ICON",  "\885th_CloneHUD\textures\Target_Emplacement.paa", "\A3\ui_f\data\map\markers\military\destroy_CA.paa"] call _pick],
	["DEAD",   ["",                 "\885th_CloneHUD\textures\Target_Dead.paa",        "\A3\ui_f\data\map\markers\military\objective_CA.paa"] call _pick],
	["MINE",   "\A3\ui_f\data\IGUI\Cfg\simpleTasks\types\mine_ca.paa"],
	["SQUAD",  "\A3\ui_f\data\Map\VehicleIcons\iconObject_circle_CA.paa"]
];

private _col = {
	params ["_var", "_fallback"];
	private _c = missionNamespace getVariable [_var, _fallback];
	if (_c isEqualType [] && {count _c >= 4}) then { _c } else { _fallback }
};

BPD_ATRT_colors = createHashMapFromArray [
	["INF",    ["HUD_ENEMY_COLOR", [1, 0, 0, 1]] call _col],
	["ARM",    ["HUD_ENEMY_COLOR", [1, 0, 0, 1]] call _col],
	["STATIC", ["HUD_ENEMY_COLOR", [1, 0, 0, 1]] call _col],
	["MINE",   [1, 0.85, 0, 1]],
	["DEAD",   [0.6, 0.6, 0.6, 1]],
	["SQUAD",  ["HUD_GROUP_COLOR", [0.1, 1, 0.5, 1]] call _col]
];
