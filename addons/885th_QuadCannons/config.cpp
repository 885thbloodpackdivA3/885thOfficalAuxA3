/*
    885th Bloodpack Division - Quad Cannons
    885th patch for "[Alpha] HTL CiP Quad Cannon" by Hataaylir (Workshop 3823797907).

    Loads on top of htl_cip_quad_cannon and:
      - rebalances the cannon off the 885th Z7 Chaingun (rate, spread, velocity, ammo load)
        but with light, controllable recoil; ACE overheating tamed
      - rebalances the four energy packs (rounds, damage, weight)
      - fixes ammo / launcher loss when you die or drop the pack mid-swing
      - lets you deploy with a rifle in hand (it is put away and given back on stow)
      - adds a keybind, ACE self-interaction and CBA settings

    If the Quad Cannon mod is not loaded this whole addon is skipped (skipWhenMissingDependencies).
    Their models, animations and textures are untouched.
*/

class CfgPatches
{
	class 885th_QuadCannons
	{
		name = "885th Quad Cannons";
		author = "885th Bloodpack Division";
		units[] = {};
		weapons[] = {};
		requiredVersion = 2.14;
		requiredAddons[] = {"htl_cip_quad_cannon", "cba_main", "cba_xeh", "3AS_Weapons", "3AS_Weapons_Republic_DC15L"};
		skipWhenMissingDependencies = 1;
	};
};

// ---------------------------------------------------------------------------
// Functions: replace four of the mod's scripts, add our own helpers
// ---------------------------------------------------------------------------
class CfgFunctions
{
	class HTL_CiP
	{
		class gunpack
		{
			class deploy     { file = "\885th_QuadCannons\functions\fn_deploy.sqf"; };
			class stow       { file = "\885th_QuadCannons\functions\fn_stow.sqf"; };
			class watchdog   { file = "\885th_QuadCannons\functions\fn_watchdog.sqf"; };
			class addActions { file = "\885th_QuadCannons\functions\fn_addActions.sqf"; };
		};
	};
	class BPD_QC
	{
		tag = "BPD_QC";
		class quad
		{
			file = "\885th_QuadCannons\functions";
			class toggle {};
			class notify {};
			class dropItems {};
			class restorePrimary {};
			class onKilled {};
		};
	};
};

class Extended_PreInit_EventHandlers
{
	class BPD_QuadCannons_Pre
	{
		init = "call compile preprocessFileLineNumbers '\885th_QuadCannons\XEH_preInit.sqf'";
	};
};
class Extended_PostInit_EventHandlers
{
	class BPD_QuadCannons_Post
	{
		init = "call compile preprocessFileLineNumbers '\885th_QuadCannons\XEH_postInit.sqf'";
	};
};

// ---------------------------------------------------------------------------
// Recoil: the cannon fires two bolts per cycle, so every kick lands twice.
// Small straight-up climb, light random wobble, no sideways drift, settles fast.
// (The DC-15L recoil it inherited has a fixed 0.3 sideways kick, doubled per pair.
//  The Z7 uses 885_recoil_DC17M - 0.62 up / 0.3 wobble per round - which is the kick we're avoiding.)
// ---------------------------------------------------------------------------
class CfgRecoils
{
	class recoil_default;
	class 885_recoil_QuadCannon : recoil_default
	{
		muzzleOuter[] = {0, 0.11, 0.07, 0.07};
		kickBack[] = {0.015, 0.025};
		permanent = 0;
		temporary = 0.004;
	};
};

// ---------------------------------------------------------------------------
// Ammo - built off the 885th Z7 Chaingun (885_3AS_Experimental: 885th_Chaingun)
//   Z7: 1060 m/s, hit 105 explosive AP round, ~1090 rpm, 0.00174 spread, 500-round drum at mass 50.
//
//   LE  hit 18   = the 3AS chaingun's own bolt. Suppression, B1s drop fast.
//   ME  hit 30   main pack. Z7 velocity, kills B1s in 1, B2s in a short burst.
//   HE  hit 45   Z7-style AP (caliber 7.62 like the Z7 round) for B2s / droidekas / light vehicles.
//   HEX hit 105  the actual Z7 round (hit 105, explosive 0.5) + a small blast. Short, nasty pack.
//
// typicalSpeed is set to each pack's muzzle velocity: Arma scales bullet damage by
// speed / typicalSpeed, so without it the faster bolts would hit far harder than listed.
// ACE frag is off on HEX - 18 explosive rounds a second would flood every client with fragments.
// ---------------------------------------------------------------------------
#define QC_CYCLE 0.11      // seconds per pair of bolts = ~1090 rounds/min, same as the Z7
#define QC_SPREAD 0.00174  // Z7 spread

class CfgAmmo
{
	class 3AS_EC40_BluePlasma;
	class 3AS_EC60_BluePlasma;
	class 3AS_EC100_BluePlasma;
	class 3as_Jug_AutoCannon_Ammo;
	class HTL_CiP_Bolt_LE : 3AS_EC40_BluePlasma
	{
		hit = 18;
		caliber = 2;
		typicalSpeed = 900;
	};
	class HTL_CiP_Bolt_ME : 3AS_EC60_BluePlasma
	{
		hit = 30;
		caliber = 3;
		typicalSpeed = 1060;
	};
	class HTL_CiP_Bolt_HE : 3AS_EC100_BluePlasma
	{
		hit = 45;
		caliber = 7.62;
		ACE_caliber = 7.62;
		typicalSpeed = 1060;
		ace_vehicle_damage_incendiary = 0.5;
	};
	class HTL_CiP_Bolt_HEX : 3as_Jug_AutoCannon_Ammo
	{
		hit = 105;
		indirectHit = 14;
		indirectHitRange = 1.25;
		explosive = 0.5;
		caliber = 7.62;
		typicalSpeed = 1060;
		ace_vehicle_damage_incendiary = 1.5;
		ace_frag_enabled = 0;
		ace_frag_skip = 1;
		ace_frag_force = 0;
	};
};

// ---------------------------------------------------------------------------
// Energy packs. Counts stay multiples of 4 (the barrel order depends on it).
// Mass 50 like the Z7 drum -> the cannon's own pack carries 6.
// At ~1090 rpm: LE ~33 s of fire, ME ~28 s, HE ~17 s, HEX ~4.5 s.
// ---------------------------------------------------------------------------
class CfgMagazines
{
	class 3AS_200Rnd_EC40_Mag;
	class HTL_LE_1600 : 3AS_200Rnd_EC40_Mag
	{
		displayName = "[885th] Quad Cannon Pack - Low Energy (600)";
		displayNameShort = "Low Energy";
		descriptionShort = "Quad Cannon energy pack<br/>Rounds: 600<br/>Light bolts for suppression.";
		count = 600;
		initSpeed = 900;
		lastRoundsTracer = 600;
		mass = 50;
	};
	class HTL_ME_800 : HTL_LE_1600
	{
		displayName = "[885th] Quad Cannon Pack - Medium Energy (500)";
		displayNameShort = "Medium Energy";
		descriptionShort = "Quad Cannon energy pack<br/>Rounds: 500<br/>Z7-pattern bolts. The standard pack.";
		count = 500;
		initSpeed = 1060;
		lastRoundsTracer = 500;
	};
	class HTL_HE_400 : HTL_LE_1600
	{
		displayName = "[885th] Quad Cannon Pack - High Energy AP (300)";
		displayNameShort = "High Energy AP";
		descriptionShort = "Quad Cannon energy pack<br/>Rounds: 300<br/>Armour-piercing bolts for B2s, droidekas and light vehicles.";
		count = 300;
		initSpeed = 1060;
		lastRoundsTracer = 300;
	};
	class HTL_HE_120 : HTL_LE_1600
	{
		displayName = "[885th] Quad Cannon Pack - Explosive (80)";
		displayNameShort = "Explosive";
		descriptionShort = "Quad Cannon energy pack<br/>Rounds: 80<br/>Z7 explosive rounds with a small blast.";
		count = 80;
		initSpeed = 1060;
		lastRoundsTracer = 80;
		mass = 60;
	};
};

// ---------------------------------------------------------------------------
// The cannon
// ---------------------------------------------------------------------------
class CfgWeapons
{
	class Rifle_Base_F;
	class 3AS_DC15L_Base_F : Rifle_Base_F
	{
		class FullAuto;
		class close;
		class short;
		class medium;
		class far_optic1;
		class far_optic2;
	};
	class HTL_CiP_Quad_Cannon : 3AS_DC15L_Base_F
	{
		recoil = "885_recoil_QuadCannon";
		recoilProne = "885_recoil_QuadCannon";
		maxRecoilSway = 0.006;
		swayDecaySpeed = 2;
		inertia = 0.9;
		aimTransitionSpeed = 0.7;
		dexterity = 1;

		// ACE: the DC-15L values (3000 mean rounds between stoppages, full slowdown) would jam it every belt
		ace_overheating_mrbs = 40000;
		ace_overheating_slowdownFactor = 0.2;
		ace_overheating_dispersion = 0;
		ace_overheating_allowSwapBarrel = 0;
		ace_overheating_closedBolt = 0;
		ace_clearJamAction = "";

		// Z7 spread (0.00174) and rate; the DC-15L's 3AS recoil is replaced above.
		// Each mode sets its own recoil too, so a mode-level value can't bring back the old kick.
		class FullAuto : FullAuto
		{
			reloadTime = QC_CYCLE;
			dispersion = QC_SPREAD;
			recoil = "885_recoil_QuadCannon";
			recoilProne = "885_recoil_QuadCannon";
		};
		class close : close           { reloadTime = QC_CYCLE; dispersion = QC_SPREAD; };
		class short : short           { reloadTime = QC_CYCLE; dispersion = QC_SPREAD; };
		class medium : medium         { reloadTime = QC_CYCLE; dispersion = QC_SPREAD; };
		class far_optic1 : far_optic1 { reloadTime = QC_CYCLE; dispersion = QC_SPREAD; };
		class far_optic2 : far_optic2 { reloadTime = QC_CYCLE; dispersion = QC_SPREAD; };
	};
};

// ---------------------------------------------------------------------------
// The pack: heavier (it is a cannon), carries 6 energy packs
// ---------------------------------------------------------------------------
class CfgVehicles
{
	class Bag_Base;
	class HTL_CiP_Quad_Cannon_Pack : Bag_Base
	{
		displayName = "[885th] Quad Cannon";
		mass = 160;
		maximumLoad = 300;
	};
};
