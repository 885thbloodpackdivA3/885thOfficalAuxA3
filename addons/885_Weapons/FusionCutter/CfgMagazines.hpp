// 885th Fusion Cutter - included inside class CfgMagazines in config.cpp
// Built-in power cell. 100 rounds = 100% charge. It recharges itself (FusionCutter\fnc_fusionRecharge.sqf),
// so it's hidden from the arsenal and a missing cell is put back automatically.
class 885th_FusionCutter_Cell: CA_Magazine
{
	author = "885th Bloodpack Division";
	scope = 2;
	scopeArsenal = 0;
	scopeCurator = 0;
	displayName = "[885th] Fusion Cutter Power Cell";
	displayNameShort = "Cutter Cell";
	descriptionShort = "Built-in rechargeable cell. Recharges on its own when the cutter isn't in use.";
	picture = "\3AS\3AS_Weapons\Data\UI\3as_fc_ww.paa";
	ammo = "885th_FusionCutter_Beam";
	count = 100;
	mass = 0;
	initSpeed = 60;
	tracersEvery = 0;
};
