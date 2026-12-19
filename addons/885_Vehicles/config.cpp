#include "scripts\jumplight\jumplight_actions.hpp"
#include "scripts\atrtrack\atrtrack_actions.hpp"

class Cfgpatches
{
	class 885th_Vehicles
	{
		author = "885th Bloodpack Div";
		requiredAddons[] = {"A3_Data_F", "A3_Weapons_F", "A3_Characters_F", "3AS_VehicleWeapons", "3AS_LAAT", "3AS_ARC_170", "3AS_Vwing","3AS_Republic_Heli_LAS", "3AS_ITT", "TKE_Ext_Core_V", "ls_core", "cba_main", "885th_Armor"};
		requiredVersion = 0.1;
		units[] = {
			"885th_LSV_base_F",
			"885th_LSV_EWeb",
			"885th_LAAT_Transport",
			"885th_LAAT_Gunship",
			"885th_Cerberus_LAAT_Gunship",
			"885th_ITT_Base",
			"885th_ITT",
			"885th_Draco_Base",
			"885th_Draco_Unarmed",
			"885th_Draco_Autocannon",
			"885th_Reaver_Base",
			"885th_Reaver",
			"885th_ATTE_base",
			"885th_ATTE",
			"885th_Saber_Base",
			"885th_Saber",
			"885th_ARC170_Base",
			"885th_ARC170",
			"885th_VWING",
			"885th_LAS_Base",
			"885th_LAS_F",
        	"885th_LAS_Z6_F",
			"885th_LAAT_C"};
		weapons[] = {
			"885th_Main_Turret",
			"885th_Commander_Turret",
			"885th_RocketPod",
			"885th_AA_Launcher",
			"885th_VWING_SwarmLauncher"};
	};
};
class ls_impulsor_base;
class WeaponCloudsGun;

class cfgFactionClasses
{
	class 885th_Faction;
};
class CFgEditorSubcategories
{
	class Sub885thNS
	{
		displayName = "Nightsingers - Multi-Role";
	};
	class Sub885thKraytLogi
	{
		displayName = "Krayt - Logistics";
	};
	class Sub885thKraytArmor
	{
		displayName = "Krayt - Armored";
	};
	class Sub885thLWFighters
	{
		displayName = "LothWulf - Fighters";
	};
	class Sub885thRecon
	{
		displayName = "Najax Recon Assets"
	};
};
class CfgAmmo
{
	class 3AS_FF4_20mm;
	class 885th_vehicleshell : 3AS_FF4_20mm
	{
		ACE_damageType = "plasmashell";
		ace_vehicle_damage_incendiary = 0.8;
		warheadName = "HEAT";
		aiAmmoUsageFlags = "64 + 128 + 256";
		brightness = 1000;
		craterEffects = "ExploAmmoCrater";
		model = "\Indecisive_Armoury_Ammos\Data\Tracers\IDA_Blasterbolt_Blue.p3d";
		effectfly = "IDA_BlasterBoltGlow_Large_Blue_Fly";
		effectflare = "FlareShell";
		effectsFire = "CannonFire";
		effectsSmoke = "SmokeShellWhite";
		explosionAngle = 60;
		explosionDir = "explosionDir";
		explosionEffects = "ExploAmmoExplosion";
		explosionEffectsDir = "explosionDir";
		explosionForceCoef = 1;
		explosionPos = "explosionPos";
		explosionType = "explosive";
		hit = 200;
		initSpeed = 100;
		indirectHit = 15;
		explosive = 1;
		flaresize = 5;
		indirectHitRange = 2.5;
		caliber = 20;
		coefGravity = 0.8;
	};

	// ARC-170 "CAS" light energy bolt: 3AS Z-95 light bolt visuals/impacts with the
	// vanilla A-10 GAU-8 round's ballistics and damage (Gatling_30mm_HE_Plane_CAS_01_F).
	class 3as_Z95_Light_Energy_shell;
	class 885th_ARC170_CAS_Energy_shell : 3as_Z95_Light_Energy_shell
	{
		displayname = "CAS Energy";
		hit = 180;
		indirectHit = 4;
		indirectHitRange = 3;
		caliber = 15; // A-10 is 5 (~84mm); 15 ~= 250mm at 1120 m/s, matching the old Z-95 light bolt
		explosive = 0.4;
		deflecting = 5;
		fuseDistance = 10;
		airFriction = -0.00036;
		typicalSpeed = 960;
		aiAmmoUsageFlags = "64 + 128 + 256";
	};

	// ---- LAAT munitions (replace the FIR Hydra 70 / AIM-9X ammo; FIR AWS is optional now, used only for the AMS menu when loaded) ----
	// 3AS Vulture rocket already flies exactly like the Hydra (thrust 1060 / 0.69 s / 590), so only the warheads change.
	class 3AS_Vulture_Rocket_HEAP;
	class 885th_Rocket_HE : 3AS_Vulture_Rocket_HEAP
	{
		// = FIR Hydra M229 HE: 800 / 120 / 30 m, no penetrator
		warheadName = "HE";
		hit = 800;
		indirectHit = 120;
		indirectHitRange = 30;
		submunitionAmmo = "";
		triggerOnImpact = 0;
		aiAmmoUsageFlags = "64 + 128 + 256";
	};
	class 885th_Rocket_AP : 3AS_Vulture_Rocket_HEAP
	{
		// = FIR Hydra M282 MPP: 800 / 120 / 1 m + 105mm penetrator
		warheadName = "AP";
		hit = 800;
		indirectHit = 120;
		indirectHitRange = 1;
		submunitionAmmo = "ammo_Penetrator_105mm";
		aiAmmoUsageFlags = "128 + 512";
	};

	// 3AS Discord missile (3AS model + blue trail) with the FIR AIM-9X flight, warhead and seeker
	class 3AS_Discord_Missile;
	class 885th_AA_Missile : 3AS_Discord_Missile
	{
		warheadName = "HE";
		hit = 250;
		indirectHit = 120;
		indirectHitRange = 8;
		proximityExplosionDistance = 25;
		cmImmunity = 0.94;
		lockSeekRadius = 0;
		timeToLive = 20;
		maneuvrability = 50;
		lockType = 0;
		airLock = 2;
		irLock = 1;
		laserLock = 0;
		weaponLockSystem = "2 + 16";
		initTime = 0.1;
		maxSpeed = 850;
		thrust = 240;
		thrustTime = 10;
		trackOversteer = 1;
		trackLead = 1;
		missileLockCone = 180;
		missileKeepLockedCone = 180;
		missileLockMinDistance = 10;
		missileLockMaxSpeed = 600;
		class Components
		{
			class SensorsManagerComponent
			{
				class Components
				{
					class IRSensorComponent
					{
						componentType = "IRSensorComponent";
						class AirTarget
						{
							minRange = 10;
							maxRange = 5000;
							objectDistanceLimitCoef = -1;
							viewDistanceLimitCoef = -1;
						};
						class GroundTarget
						{
							minRange = 10;
							maxRange = 4500;
							objectDistanceLimitCoef = -1;
							viewDistanceLimitCoef = -1;
						};
						angleRangeHorizontal = 180;
						angleRangeVertical = 180;
						groundNoiseDistanceCoef = 0.2;
						maxGroundNoiseDistance = 50;
						minSpeedThreshold = 30;
						maxSpeedThreshold = 40;
						minTrackableSpeed = -1e+010;
						maxTrackableSpeed = 2500;
						minTrackableATL = 10;
						maxTrackableATL = 1e+010;
						typeRecognitionDistance = 5000;
						allowsMarking = 1;
						animDirection = "";
						aimDown = 0;
						color[] = {0, 1, 1, 1};
					};
				};
			};
		};
	};

	// V-wing swarm missile: fast, short-range dogfight missile on the 3AS Discord
	// model (blue trail). Streamed in rapid fire to swarm a target. Tuned fast
	// (little time to react), mainly for use against AI. Each missile is a bit
	// lighter than a single big AA missile; the stream is what kills, and it
	// overwhelms flares (each missile ignores them 90% of the time).
	class 885th_VWING_Swarm_Missile : 3AS_Discord_Missile
	{
		warheadName = "HE";
		// Proximity fuse: most missiles burst next to the target, not on it, so
		// the blast (indirectHit) does the real work. Was 170 / 75 / 6 m / 10 m
		// fuse - a burst 10 m out did little, and a kill took too many missiles.
		// Now about 1-2 twin launches for a fighter.
		hit = 350;
		indirectHit = 220;
		indirectHitRange = 8;
		proximityExplosionDistance = 6;
		cmImmunity = 0.9;
		lockSeekRadius = 0;
		timeToLive = 8;
		maneuvrability = 70;
		lockType = 0;
		airLock = 2;
		irLock = 1;
		laserLock = 0;
		nvLock = 0;
		weaponLockSystem = "2 + 16";
		initTime = 0;
		maxSpeed = 1400;
		thrust = 500;
		thrustTime = 3;
		trackOversteer = 1;
		trackLead = 0.9;
		missileLockCone = 32;
		missileKeepLockedCone = 120;
		missileLockMinDistance = 50;
		missileLockMaxDistance = 4000;
		missileLockMaxSpeed = 2000;
		aiAmmoUsageFlags = "256";
		class Components
		{
			class SensorsManagerComponent
			{
				class Components
				{
					// Arma files a target seen against terrain (below your
					// horizon: look-down, low flyers, hovering gunships) as a
					// GroundTarget, against the sky as an AirTarget. GroundTarget
					// was 0 m, so anything under the nose never locked. Both
					// ranges now 50 m - 4 km; airLock = 2 still means aircraft only.
					// Speed thresholds 0/1: slow or hovering helicopters aren't lost
					// in ground clutter.
					class IRSensorComponent
					{
						componentType = "IRSensorComponent";
						class AirTarget
						{
							minRange = 50;
							maxRange = 4000;
							objectDistanceLimitCoef = -1;
							viewDistanceLimitCoef = -1;
						};
						class GroundTarget
						{
							minRange = 50;
							maxRange = 4000;
							objectDistanceLimitCoef = -1;
							viewDistanceLimitCoef = -1;
						};
						angleRangeHorizontal = 90;
						angleRangeVertical = 90;
						groundNoiseDistanceCoef = 0.05;
						maxGroundNoiseDistance = 10;
						minSpeedThreshold = 0;
						maxSpeedThreshold = 1;
						minTrackableSpeed = -1e+010;
						maxTrackableSpeed = 2000;
						minTrackableATL = 2;
						maxTrackableATL = 1e+010;
						typeRecognitionDistance = 4000;
						allowsMarking = 1;
						animDirection = "";
						aimDown = 0;
						color[] = {0, 1, 1, 1};
					};
				};
			};
		};
	};
};

class CfgMagazines
{
	class 885th_cell;
	class 885th_vehicleshell_cell : 885th_cell
	{
		count = 200;
		displayName = "[885th] Vehicle Plasma Cell";
		displayNameShort = "Std. Cell";
		descriptionShort = "200 round capacity, 20mm Plasma Shell.";
		ammo = "885th_vehicleshell";
		tracersEvery = 1;
		nameSound = "cannon";
	};

	class 885th_vehicle_battery : 885th_cell
	{
		count = 500;
		displayName = "[885th] High Power Vechicle Battery";
		displayNameShort = "HP Battery";
		descriptionShort = "500 round capacity, high power blaster bolts.";
		model = "\MRC\JLTS\weapons\z6\z6_mag.p3d";
		picture = "\MRC\JLTS\weapons\z6\data\ui\z6_mag_ui_ca.paa";
		ammo = "885th_blasterbolt_bHigh";
		tracersEvery = 1;
	};

	// ARC-170 main gun magazine, A-10 equivalent (1000Rnd_Gatling_30mm_Plane_CAS_01_F).
	class 3as_Z95_1000Rnd_Light_shells;
	class 885th_ARC170_1000Rnd_CAS_shells : 3as_Z95_1000Rnd_Light_shells
	{
		displayName = "[885th] CAS Energy Cell";
		displayNameShort = "CAS";
		descriptionShort = "1000 rounds, A-10 equivalent light energy bolts.";
		ammo = "885th_ARC170_CAS_Energy_shell";
		count = 1000;
		initSpeed = 1120;
		maxLeadSpeed = 83.3333;
		tracersEvery = 1;
	};

	// ---- LAAT rockets / AA missiles ----
	// Built-in mags (vehicle magazines[]) match the old FIR counts: 38 rockets per pod, 4 AA per rack.
	// Pylon versions carry the 885th_LAAT_* hardpoints so the FIR AMS (generic mode) lists them.
	class 3AS_12Rnd_Vulture_Rocket_HEAP;
	class 885th_38Rnd_Rocket_HE : 3AS_12Rnd_Vulture_Rocket_HEAP
	{
		scope = 2;
		displayName = "[885th] HE Rockets x38";
		displayNameShort = "HE RKT";
		descriptionShort = "38 unguided high-explosive rockets";
		displayNameMFDFormat = "HE RKT";
		ammo = "885th_Rocket_HE";
		count = 38;
	};
	class 885th_38Rnd_Rocket_AP : 885th_38Rnd_Rocket_HE
	{
		displayName = "[885th] AP Rockets x38";
		displayNameShort = "AP RKT";
		descriptionShort = "38 unguided armor-piercing rockets";
		displayNameMFDFormat = "AP RKT";
		ammo = "885th_Rocket_AP";
	};
	class 885th_PylonRack_19Rnd_Rocket_HE : 885th_38Rnd_Rocket_HE
	{
		displayName = "[885th] HE Rocket Pod x19";
		count = 19;
		model = "\3AS\3as_hmp\HMP_Rocket.p3d";
		hardpoints[] = {"885th_LAAT_RKT_HP"};
		pylonWeapon = "885th_RocketPod";
		mass = 150;
	};
	class 885th_PylonRack_19Rnd_Rocket_AP : 885th_38Rnd_Rocket_AP
	{
		displayName = "[885th] AP Rocket Pod x19";
		count = 19;
		model = "\3AS\3as_hmp\HMP_Rocket.p3d";
		hardpoints[] = {"885th_LAAT_RKT_HP"};
		pylonWeapon = "885th_RocketPod";
		mass = 150;
	};

	class 3AS_1Rnd_Discord_Missile;
	class 885th_4Rnd_AA_Missile : 3AS_1Rnd_Discord_Missile
	{
		scope = 2;
		displayName = "[885th] AA Missiles x4";
		displayNameShort = "AA MSL";
		descriptionShort = "4 IR-guided air-to-air missiles";
		displayNameMFDFormat = "AA MSL";
		ammo = "885th_AA_Missile";
		count = 4;
		initSpeed = 0;
	};
	class 885th_PylonMissile_1Rnd_AA : 885th_4Rnd_AA_Missile
	{
		displayName = "[885th] AA Missile x1";
		count = 1;
		model = "\A3\Weapons_F\DynamicLoadout\PylonPod_1x_Missile_AA_04_F.p3d";
		hardpoints[] = {"885th_LAAT_AA_HP"};
		pylonWeapon = "885th_AA_Launcher";
		mass = 125;
	};

	// V-wing swarm missiles: 20 per magazine, streamed while the trigger is held
	class 885th_VWING_20Rnd_Swarm_Missile : 3AS_1Rnd_Discord_Missile
	{
		scope = 2;
		displayName = "[885th] Swarm Missiles x20";
		displayNameShort = "SWARM";
		descriptionShort = "20 IR air-to-air missiles, 4 km, rapid fire, twin launch (left + right wing, 10 launches)";
		displayNameMFDFormat = "SWARM";
		ammo = "885th_VWING_Swarm_Missile";
		count = 20;
		initSpeed = 0;
	};
};

class CfgWeapons
{
	class Mode_FullAuto;
	class HMG_127;
	class 3AS_ITT_Turret_MG;
	class 3AS_FF4_Blaster_20mm;

	// ARC-170 main gun at the A-10 GAU-8 fire rate (0.03s = 2000 rpm) and spread.
	// Inherits the 3AS LEC95 sounds/lock; AI modes come from the vanilla Neophron cannon.
	class 3as_ARC_Light_Canon;
	class 3as_Z95_Light_Cannon : 3as_ARC_Light_Canon
	{
		class LowROF;
		class close;
		class short;
		class medium;
		class far;
	};
	class 885th_ARC170_CAS_Cannon : 3as_Z95_Light_Cannon
	{
		displayName = "[885th] Blastech LEC170-C CAS Cannon";
		magazines[] = {"885th_ARC170_1000Rnd_CAS_shells", "3as_Z95_1000Rnd_Light_shells", "3as_Z95_750Rnd_Light_shells"};
		reloadTime = 0.03;
		class LowROF : LowROF
		{
			displayName = "[885th] Blastech LEC170-C CAS Cannon";
			reloadTime = 0.03;
			dispersion = 0.0095;
			burst = 1;
		};
		class close : close { reloadTime = 0.03; dispersion = 0.0095; };
		class short : short { reloadTime = 0.03; dispersion = 0.0095; };
		class medium : medium { reloadTime = 0.03; dispersion = 0.0095; };
		class far : far { reloadTime = 0.03; dispersion = 0.0095; };
	};

	// ---- LAAT rocket pod: 3AS Vulture pod (sounds/AI modes) with the FIR Hydra launcher's fire modes ----
	class RocketPods;
	class 3AS_Vulture_Rocket_HEAP_F : RocketPods
	{
		class Far_AI;
		class Medium_AI;
		class Close_AI;
		class Burst;
	};
	class 885th_RocketPod : 3AS_Vulture_Rocket_HEAP_F
	{
		displayName = "[885th] Rocket Pods";
		magazines[] = {"885th_38Rnd_Rocket_HE", "885th_38Rnd_Rocket_AP", "885th_PylonRack_19Rnd_Rocket_HE", "885th_PylonRack_19Rnd_Rocket_AP"};
		modes[] = {"Single", "Burst", "Far_AI", "Medium_AI", "Close_AI"};
		class Far_AI : Far_AI { salvo = 1; reloadTime = 0.08; };
		class Medium_AI : Medium_AI { salvo = 1; reloadTime = 0.08; };
		class Close_AI : Close_AI { salvo = 1; reloadTime = 0.08; };
		class Burst : Burst
		{
			displayName = "FULLAUTO";
			autoFire = 1;
			burst = 1;
			salvo = 1;
			reloadTime = 0.1;
			dispersion = 0.006;
		};
		class Single : Burst
		{
			displayName = "SINGLE";
			textureType = "semi";
			autoFire = 0;
			reloadTime = 0.1;
		};
	};

	// ---- LAAT AA launcher: 3AS Discord launcher with the FIR AIM-9X lock time and reload ----
	class 3AS_Discord_Missile_Weapon;
	class 885th_AA_Launcher : 3AS_Discord_Missile_Weapon
	{
		displayName = "[885th] AA Missile Launcher";
		magazines[] = {"885th_4Rnd_AA_Missile", "885th_PylonMissile_1Rnd_AA"};
		weaponLockDelay = 2;
		weaponLockSystem = 2;
		cmImmunity = 0.9;
		lockAcquire = 1;
		reloadTime = 0.5;
		magazineReloadTime = 0.5;
		minRange = 100;
		minRangeProbab = 0.75;
		midRange = 1000;
		midRangeProbab = 0.95;
		maxRange = 2000;
		maxRangeProbab = 0.85;
	};

	// ---- V-wing swarm launcher: fast lock, hold the trigger to stream missiles ----
	// Every shot is a twin launch: one missile from each wing at the same
	// instant (BPD_fnc_vwingSwarmTwin, Fired XEH; each launch takes 2 rounds,
	// so 20 = 10 launches). 0.4 s lock,
	// ~7 launches a second (0.15 s), 4 km, 5 s to load the next magazine. A full
	// stream outnumbers the target's flares: each missile rolls its own
	// countermeasure check, so some get through even when it pops flares.
	class 885th_VWING_SwarmLauncher : 3AS_Discord_Missile_Weapon
	{
		displayName = "[885th] Swarm Missiles";
		magazines[] = {"885th_VWING_20Rnd_Swarm_Missile"};
		weaponLockDelay = 0.4;
		weaponLockSystem = 2;
		lockAcquire = 1;
		// After a fight the engine keeps your last target selected and keeps
		// trying to lock it, even off the nose or out of the cone, so the
		// "locking" beep looped with nothing being locked. The lock HUD's
		// closing arrows show locking now; only the LOCKED tone (inherited)
		// still plays, and only on a real lock.
		lockingTargetSound[] = {"", 0, 1};
		cmImmunity = 0.9;
		autoFire = 1;
		burst = 1;
		reloadTime = 0.15;
		magazineReloadTime = 5;
		aiRateOfFire = 1;
		aiRateOfFireDistance = 2000;
		minRange = 100;
		minRangeProbab = 0.6;
		midRange = 1500;
		midRangeProbab = 0.9;
		maxRange = 4000;
		maxRangeProbab = 0.7;
	};

	class 885th_HRB_127 : HMG_127 {
		displayName = "[885th] Heavy Repeating Blaster";
		magazines[] = {885th_vehicle_battery};
	};
	class 885th_Main_Turret : 3AS_ITT_Turret_MG
	{
		scope = 2;
		scopeArsenal = 1;
		displayName = "[885th] ITT Heavy Laser Turret";
		magazines[] = {
			"885th_vehicleshell_cell"
		};
		class GunClouds
		{
			cloudletGrowUp = 0.200000;
			cloudletFadeIn = 0;
			cloudletFadeOut = 0.400000;
			cloudletDuration = 0.200000;
			cloudletAlpha = 1;
			cloudletAccY = 2;
			cloudletMinYSpeed = -10;
			cloudletMaxYSpeed = 10;
			interval = 0.020000;
			size = 0.300000;
			sourceSize = 0.015000;
		};
		class GunParticles
		{
			class FirstEffect
			{
				effectName="CannonFired";
				positionName="Usti_hlavne_r_1";
				directionName="Konec_hlavne_r_1";
			};
			class SecondEffect
			{
				effectName="CannonFired";
				positionName="Usti_hlavne_r_2";
				directionName="Konec_hlavne_r_2";
			};
		};
	};
	class 885th_Commander_Turret : 3AS_FF4_Blaster_20mm
	{
		scope = 2;
		scopeArsenal = 1;
		displayName = "[885th] ITT Anti-Personnel Turret";
		magazines[] = {
			"885th_vehicle_battery"
		};
		class GunClouds
		{
			cloudletGrowUp = 0.200000;
			cloudletFadeIn = 0;
			cloudletFadeOut = 0.400000;
			cloudletDuration = 0.200000;
			cloudletAlpha = 1;
			cloudletAccY = 2;
			cloudletMinYSpeed = -10;
			cloudletMaxYSpeed = 10;
			interval = 0.020000;
			size = 0.300000;
			sourceSize = 0.015000;
		};
		class GunParticles
		{
			class FirstEffect
			{
				effectName="CannonFired";
				positionName="Usti_hlavne_r_1";
				directionName="Konec_hlavne_r_1";
			};
			class SecondEffect
			{
				effectName="CannonFired";
				positionName="Usti_hlavne_r_2";
				directionName="Konec_hlavne_r_2";
			};
		};
	};
};

// Sensor + vehicle-display templates live at the config ROOT in vanilla Arma.
// Declaring them inside CfgVehicles made empty classes, so sensors built on them
// had no entries ("No entry ...DataLinkSensorComponent.AirTarget" on the Reaver).
class SensorTemplatePassiveRadar;
class SensorTemplateAntiRadiation;
class SensorTemplateActiveRadar;
class SensorTemplateIR;
class SensorTemplateVisual;
class SensorTemplateMan;
class SensorTemplateLaser;
class SensorTemplateNV;
class SensorTemplateDataLink;

class VehicleSystemsTemplateLeftDriver;
class VehicleSystemsTemplateRightDriver;
class VehicleSystemsTemplateLeftCommander;
class VehicleSystemsTemplateRightCommander;
class VehicleSystemsTemplateLeftGunner;
class VehicleSystemsTemplateRightGunner;

class CfgVehicles
{
	class Turrets;
	class MainTurret;
	class Components;
	class RCWSOptics;
	class OpticsIn;
	class UserActions;
	class HitTurret;
	class HitGun;
	class GunParticles;
	class AnimationSources;
	class Eventhandlers;
	class HitPoints;
	class HitEngine;
	class HitLTrack;
	class HitRTrack;
	class HitHull;
	class HitFuel;
	class MarkerLights;
	class ViewPilot;
	
	class All
	{
		class ViewCargo;
		class ViewOptics;
	};
	class AllVehicles: All
	{
		class NewTurret
		{
			class ViewGunner;
			class ViewOptics;
			class HitPoints
			{
				class HitTurret;
				class HitGun;
			};
		};
		class ViewPilot;
		class ViewCargo;
		class ViewOptics;
		class CargoTurret: NewTurret
		{
			class ViewGunner: ViewCargo
			{
			};
		};
	};
	class Land: AllVehicles
	{
	};
	class LandVehicle: Land
	{
		class CommanderOptics: NewTurret
		{
			class ViewOptics: ViewOptics
			{
			};
			class ViewGunner: ViewCargo
			{
			};
		};
	};
	class Car: LandVehicle
	{
		class HitPoints
		{
			class HitEngine;
			class HitRGlass;
			class HitLGlass;
			class HitBody;
			class HitFuel;
			class HitLFWheel;
			class HitRFWheel;
			class HitLF2Wheel;
			class HitRF2Wheel;
			class HitLMWheel;
			class HitRMWheel;
			class HitLBWheel;
			class HitRBWheel;
		};
		class ViewPilot: ViewPilot
		{
		};
		class DestructionEffects
		{
			class Light1;
		};
		class EventHandlers;
	};
	class Car_F: Car
	{
		class HitPoints
		{
			class HitRGlass;
			class HitLGlass;
			class HitGlass1;
			class HitGlass2;
			class HitGlass3;
			class HitGlass4;
			class HitGlass5;
			class HitGlass6;
			class HitBody;
			class HitFuel;
			class HitLFWheel;
			class HitLBWheel;
			class HitLMWheel;
			class HitLF2Wheel;
			class HitRFWheel;
			class HitRBWheel;
			class HitRMWheel;
			class HitRF2Wheel;
			class HitEngine;
			class HitHull;
		};
		class ViewPilot: ViewPilot
		{
		};
		class NewTurret: NewTurret
		{
		};
		class Turrets
		{
			class MainTurret: NewTurret
			{
				class HitPoints
				{
					class HitTurret;
					class HitGun;
				};
				class ViewOptics: ViewOptics
				{
				};
				class ViewGunner: ViewGunner
				{
				};
			};
		};
		class AnimationSources
		{
			class HitLFWheel;
			class HitRFWheel: HitLFWheel
			{
			};
			class HitLBWheel: HitLFWheel
			{
			};
			class HitRBWheel: HitLFWheel
			{
			};
			class HitLF2Wheel: HitLFWheel
			{
			};
			class HitRF2Wheel: HitLFWheel
			{
			};
			class HitLMWheel: HitLFWheel
			{
			};
			class HitRMWheel: HitLFWheel
			{
			};
			class HitGlass1;
			class HitGlass2: HitGlass1
			{
			};
			class HitGlass3: HitGlass1
			{
			};
			class HitGlass4: HitGlass1
			{
			};
			class HitGlass5: HitGlass1
			{
			};
			class HitGlass6: HitGlass1
			{
			};
		};
		class Exhausts
		{
			class Exhaust1;
		};
		class Reflectors
		{
			class Left;
			class Right: Left
			{
			};
			class Right2: Right
			{
			};
			class Left2: Left
			{
			};
		};
	};
	class Wheeled_Apc_F: Car_F
	{
		class ViewPilot;
		class HitPoints: HitPoints
		{
		};
		class Exhausts
		{
		};
		class Turrets
		{
			class MainTurret: NewTurret
			{
				class ViewOptics;
				class Components;
				class Turrets
				{
					class CommanderOptics: CommanderOptics
					{
						class Components;
						class ViewGunner;
					};
				};
			};
		};
	};
	class APC_Wheeled_01_base_F: Wheeled_Apc_F
	{
		class ViewPilot;
		class HitPoints: HitPoints
		{
		};
		class Exhausts
		{
		};
		class Turrets
		{
			class MainTurret: NewTurret
			{
				class ViewOptics;
				class Components;
				class Turrets
				{
					class CommanderOptics: CommanderOptics
					{
						class Components;
						class ViewGunner;
					};
				};
			};
		};
	};

	class 3AS_laat_Base;
	// Reference only: keeps 3AS_laat_Base's Ramp Open/Close + Activate/Deactivate Impulse on every LAAT/i
	class 3AS_LAAT_Mk1 : 3AS_laat_Base
	{
		class UserActions;
		class Components;
	};
	class 3AS_LAAT_Mk2 : 3AS_laat_Base
	{
		class UserActions;
		class Components;
	};
	class 885th_LAAT_Transport : 3AS_LAAT_Mk2
	{
		// No FIR AWS init/AMS on the transport (gunships only); its 885th rockets and AA missiles work as normal weapons
		class UserActions : UserActions
		{
			class ls_impulsor_impulse
			{
				displayName="Impulse";
				position="pilotview";
				radius=5;
				onlyForPlayer=0;
				condition="ls_player == currentPilot this and {this call ls_impulsor_fnc_canImpulse}";
				statement="[this, 1] call ls_impulsor_fnc_impulse";
			};
			class ls_impulsor_repulse: ls_impulsor_impulse
			{
				displayName="Repulse";
				statement="[this, -1] call ls_impulsor_fnc_impulse";
			};
			BPD_JUMPLIGHT_ACTIONS
			BPD_ATRTRACK_ACTIONS
		};
		// AT-RT rack (scripts\atrtrack): AT-RTs clamped in the troop bay
		BPD_atrtRackMax = 2;
		class ls_impulsor: ls_impulsor_base
		{
			// Quick-response transport: faster impulse than the gunships (Legion Studios defaults 400 / 600 km/h)
			speed = 600;			// km/h, impulse
			overchargeSpeed = 900;	// km/h, overcharge
		};
		ls_hasImpulse = 1;
		_mainBladeCenter = "rotor_center";
		author = "3rd Army Studios + 885th BPD";
		acceleration = 500;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 20;
		ace_fastroping_enabled = 1;
		ace_interaction_bodyWidth = 3;
		ace_refuel_canReceive = 1;
		ace_refuel_flowRate = 8;
		ace_tagging_canTag = 1;
		attendant = 1;
		airBrakeFrictionCoef = 3;
		airCapacity = 10;
		class Components: Components
		{
			class TransportPylonsComponent
			{
				UIPicture = "3as\3AS_LAAT\LAATI\data\ui\pylon_laat.paa";
				class pylons {};
				class presets {};
			};
			#include "laat_sensors.hpp"	// 3AS IR/Visual are 0-range -> AGMs needed someone else's laser/datalink
		};
		// Light quick-response handling: faster top speed, more pitch/roll authority than the gunships (3AS defaults: 600 / 2.0 / 2.8 / 3.0)
		maxSpeed = 600;					// km/h
		cyclicForwardForceCoef = 2.4;	// nose-down authority -> reaches top speed faster
		cyclicAsideForceCoef = 3.2;		// roll/bank authority
		liftForceCoef = 3.3;			// extra lift for a lighter feel
		// Lore: same LAAT/i airframe as the gunship, so same armor
		armor = 250;
		armorLights = 0.8;
		armorStructural = 1.6;
		armorFuel = 2.5;
		armorEngine = 1.8;
		armorAvionics = 2.5;
		audible = 50;
		availableforsupporttypes[] = {"CAS_Heli", "Transport", "Drop"};
		commanderCanSee = 31;					// default
		gunnerCanSee = 1 + 2 + 4 + 8 + 16 + 32; // default
		driverCanSee = 2 + 8 + 16 + 32;			// default
		cost = 3000;
		camouflage = 10.0;
		canFloat = 1;
		crew = "885th_Pilot";
		crewCrashProtection = 0;
		crewVulnerable = 1;
		displayname = "[885th] LAAT/I Mk.1 Transport";
		driverAction = "LAAT_Pilot";
		driverCompartments = "Compartment1";
		editorpreview = "\3AS\3AS_Laat\LAATI\data\editorpreview\3AS_laat.jpg";
		enableGPS = 1;
		enableManualFire = 1;
		enableRadio = 1;
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thNS";
		gearDown[] = {"gearDownInt", "gearDownExt"};
		gearDownExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 1000};
		gearDownInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		gearUp[] = {"gearUpInt", "gearUpExt"};
		gearUpExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 0.8, 1000};
		gearUpInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		getOutAction = "GetOutLow";
		getInRadius = 10;
		hiddenSelections[] = {"camo", "camo1", "camo2", "camo3", "camo4"};
		hiddenSelectionsMaterials[] = {};
		hiddenSelectionsTextures[] = {"885_Vehicles\textures\laat\Transport\Hull_CO.paa", "885_Vehicles\textures\laat\Transport\Wings_CO.paa", "885_Vehicles\textures\laat\Transport\Weapons_CO.paa", "885_Vehicles\textures\laat\Transport\Weapon_Details_CO.paa", "885_Vehicles\textures\laat\Transport\Interior_CO.paa"};
		hiddenUnderwaterSelections[] = {};
		hiddenUnderwaterSelectionsTextures[] = {};
		icon = "\3AS\3AS_Laat\LAATI\data\ui\Map_laat_CA.paa";
		mainBladeCenter = "rotor_center";
		LockDetectionSystem = "1 + 2 + 4 + 8 + 16 + 32";
		// Pilot loadout: 2x 885th AP 38-rocket pods (76) + 2x 3AS Torrent AGM (16) + 12 885th AA missiles (3x4)
		magazines[] = {"1000Rnd_20mm_shells", "Laserbatteries", "885th_38Rnd_Rocket_AP", "885th_38Rnd_Rocket_AP", "3AS_LAAT_8Rnd_Missile_AGM", "3AS_LAAT_8Rnd_Missile_AGM","885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells"};
		model = "3as\3AS_laat\LAATi\model\tcw_laat.p3d";
		nameSound = "veh_helicopter_s";
		picture = "3AS\3AS_Laat\LAATI\data\ui\LAAT_Profile_ca.paa";
		receiveRemoteTargets = true;
		reportRemoteTargets = true;
		reportOwnPosition = true;
		showAllTargets = 2;
		showCrewAim = 4;
		scope = 2;
		slingLoadMaxCargoMass = 50000;
		slingLoadMemoryPoint = "sling";
		slingLoadMinCargoMass = 0;
		typicalcargo[] = {"885th_Pilot"};
		weapons[] = {"3as_LAAT_Medium_Canon", "885th_RocketPod", "3AS_LAAT_Missile_AGM", "885th_AA_Launcher", "CMFlareLauncher","Laserdesignator_pilotCamera"};
		weaponsGroup1 = "1 + 2";
		weaponsGroup2 = 4;
		weaponsGroup3 = "8 + 	16 + 	32";
		weaponsGroup4 = "64 + 		128";
		weaponSlots = 0;
	};

	class 885th_LAAT_Gunship : 3AS_LAAT_Mk1
	{
		class EventHandlers
		{
			postInit = "if (isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')) then { [(_this select 0),""yes""] execVM '\FIR_AirWeaponSystem_US\Script\init\init.sqf'; };";	// FIR is optional: only runs when FIR AWS is loaded
		};
		class UserActions : UserActions
		{
			// FIR full AMS (needs class AMSData below)
			class AMSOpen
			{
				displayName = "<t color='#739eff'>Open AMS</t>";
				position = "pos cano";
				radius = 15;
				shortcut = "User3";
				condition = "player in this && {speed this < 1} && {isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')}";	// hidden when FIR AWS is not loaded
				statement = "this execVM '\FIR_AirWeaponSystem_US_Cfg\sqs\AMS\AMS_GUI_Open.sqf';";
				onlyforplayer = "false";
				priority = 6;
				hideOnUse = 1;
			};
			class ls_impulsor_impulse
			{
				displayName="Impulse";
				position="pilotview";
				radius=5;
				onlyForPlayer=0;
				condition="ls_player == currentPilot this and {this call ls_impulsor_fnc_canImpulse}";
				statement="[this, 1] call ls_impulsor_fnc_impulse";
			};
			class ls_impulsor_repulse: ls_impulsor_impulse
			{
				displayName="Repulse";
				statement="[this, -1] call ls_impulsor_fnc_impulse";
			};
			BPD_JUMPLIGHT_ACTIONS
			BPD_ATRTRACK_ACTIONS
		};
		// AT-RT rack (scripts\atrtrack): AT-RTs clamped in the troop bay
		BPD_atrtRackMax = 2;
		class ls_impulsor: ls_impulsor_base
		{
		};
		ls_hasImpulse = 1;
		_mainBladeCenter = "rotor_center";
		author = "3rd Army Studios + 885th BPD";
		// Heavy gunship handling: slower top speed, less pitch/roll authority than the transport (3AS defaults: 600 / 2.0 / 2.8)
		acceleration = 400;
		maxSpeed = 500;				// km/h
		cyclicForwardForceCoef = 1.8;
		cyclicAsideForceCoef = 2.4;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 8;
		ace_fastroping_enabled = 1;
		ace_interaction_bodyWidth = 3;
		ace_refuel_canReceive = 1;
		ace_refuel_flowRate = 8;
		ace_tagging_canTag = 1;
		attendant = 1;
		airBrakeFrictionCoef = 3;
		airCapacity = 10;
		// Pylons for FIR AMS: same 4 slots/positions as 3AS, but empty by default (no 3AS High Energy / Concussion missiles)
		// and with FIR + vanilla BLUFOR + 885th_LAAT_* hardpoints added so FIR and 885th weapons can be loaded. Displays inherited; sensors from laat_sensors.hpp.
		class Components: Components
		{
			class TransportPylonsComponent
			{
				UIPicture = "3as\3AS_LAAT\LAATI\data\ui\pylon_laat.paa";
				class pylons
				{
					class pylons1
					{
						hardpoints[] = {"B_BIM9X_DUAL_RAIL", "B_BIM9X_RAIL", "B_AMRAAM_D_RAIL", "B_AMRAAM_D_DUAL_RAIL", "B_AGM65_RAIL", "B_AGM65_DUAL_RAIL", "B_MISSILE_PYLON", "FIR_BLUFOR_AA_HP", "FIR_BLUFOR_Combined_HP", "885th_LAAT_AA_HP", "885th_LAAT_RKT_HP"};
						attachment = "";
						priority = 10;
						maxweight = 300;
						UIposition[] = {0.5, 0.25};
					};
					class pylons2: pylons1
					{
						UIposition[] = {0.15, 0.25};
						mirroredMissilePos = 1;
					};
					class pylons3
					{
						hardpoints[] = {"B_AMRAAM_D_RAIL", "B_AMRAAM_D_DUAL_RAIL", "B_AGM65_RAIL", "B_AGM65_DUAL_RAIL", "B_MISSILE_PYLON", "B_BOMB_PYLON", "FIR_BLUFOR_AG_HP", "FIR_BLUFOR_Combined_HP", "885th_LAAT_RKT_HP"};
						attachment = "";
						priority = 9;
						maxweight = 2500;
						UIposition[] = {0.55, 0.35};
					};
					class pylons4: pylons3
					{
						UIposition[] = {0.1, 0.35};
						mirroredMissilePos = 3;
					};
				};
				class presets
				{
					class empty
					{
						displayName = "$STR_empty";
						attachment[] = {};
					};
				};
			};
			#include "laat_sensors.hpp"	// 3AS IR/Visual are 0-range -> AGMs needed someone else's laser/datalink
		};
		// Heavier gunship plating: a bit tougher than the transport (250 / 1.6), trading speed for survivability
		armor = 280;
		armorLights = 0.8;
		armorStructural = 1.7;
		armorFuel = 2.5;
		armorEngine = 1.8;
		armorAvionics = 2.5;
		audible = 50;
		availableforsupporttypes[] = {"CAS_Heli", "Transport", "Drop"};
		commanderCanSee = 31;					// default
		gunnerCanSee = 1 + 2 + 4 + 8 + 16 + 32; // default
		driverCanSee = 2 + 8 + 16 + 32;			// default
		cost = 3000;
		camouflage = 10.0;
		canFloat = 1;
		crew = "885th_Pilot";
		crewCrashProtection = 0;
		crewVulnerable = 1;
		displayname = "[885th] LAAT/I Mk.2 Gunship";
		// FIR full AMS, generic mode (AMSEnabled = 0): builds the loadout menu from this vehicle's pylons
		class AMSData
		{
			AMSEnabled = 0;
			DialogClass = "AMS_New_GUI";
			AircraftBase = "885th_LAAT_Gunship";
			CustomPreset_Hashmap = "885th_LAAT_Gunship_CustomPreset_Hashmap";
		};
		driverAction = "LAAT_Pilot";
		driverCompartments = "Compartment1";
		editorpreview = "\3AS\3AS_Laat\LAATI\data\editorpreview\3AS_laat.jpg";
		enableGPS = 1;
		enableManualFire = 1;
		enableRadio = 1;
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thNS";
		gearDown[] = {"gearDownInt", "gearDownExt"};
		gearDownExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 1000};
		gearDownInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		gearUp[] = {"gearUpInt", "gearUpExt"};
		gearUpExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 0.8, 1000};
		gearUpInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		getOutAction = "GetOutLow";
		getInRadius = 10;
		hiddenSelections[] = {"camo", "camo1", "camo2", "camo3", "camo4"};
		hiddenSelectionsMaterials[] = {};
		hiddenSelectionsTextures[] = {"885_Vehicles\textures\laat\Gunship\Hull_CO.paa", "885_Vehicles\textures\laat\Gunship\Wings_CO.paa", "885_Vehicles\textures\laat\Gunship\Weapons_CO.paa", "885_Vehicles\textures\laat\Gunship\Weapon_Details_CO.paa", "885_Vehicles\textures\laat\Gunship\Interior_CO.paa"};
		hiddenUnderwaterSelections[] = {};
		hiddenUnderwaterSelectionsTextures[] = {};
		icon = "\3AS\3AS_Laat\LAATI\data\ui\Map_laat_CA.paa";
		mainBladeCenter = "rotor_center";
		LockDetectionSystem = "1 + 2 + 4 + 8 + 16 + 32";
		// Pilot loadout: 2x 885th HE 38-rocket pods (76) + 8 885th AA missiles (2x4)
		magazines[] = {"1000Rnd_20mm_shells", "1000Rnd_20mm_shells", "Laserbatteries", "885th_38Rnd_Rocket_HE", "885th_38Rnd_Rocket_HE", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells"};
		model = "3as\3AS_laat\LAATi\model\tcw_laat.p3d";
		nameSound = "veh_helicopter_s";
		picture = "3AS\3AS_Laat\LAATI\data\ui\LAAT_Profile_ca.paa";
		receiveRemoteTargets = true;
		reportRemoteTargets = true;
		reportOwnPosition = true;
		showAllTargets = 2;
		showCrewAim = 4;
		scope = 2;
		slingLoadMaxCargoMass = 50000;
		slingLoadMemoryPoint = "sling";
		slingLoadMinCargoMass = 0;
		typicalcargo[] = {"885th_Pilot"};
		weapons[] = {"3as_LAAT_Medium_Canon", "885th_RocketPod", "885th_AA_Launcher", "CMFlareLauncher","Laserdesignator_pilotCamera"};
		weaponsGroup1 = "1 + 2";
		weaponsGroup2 = 4;
		weaponsGroup3 = "8 + 	16 + 	32";
		weaponsGroup4 = "64 + 		128";
		weaponSlots = 0;
	};

	class 885th_Cerberus_LAAT_Gunship : 3AS_LAAT_Mk1
	{
		class EventHandlers
		{
			postInit = "if (isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')) then { [(_this select 0),""yes""] execVM '\FIR_AirWeaponSystem_US\Script\init\init.sqf'; };";	// FIR is optional: only runs when FIR AWS is loaded
		};
		class UserActions : UserActions
		{
			// FIR full AMS (needs class AMSData below)
			class AMSOpen
			{
				displayName = "<t color='#739eff'>Open AMS</t>";
				position = "pos cano";
				radius = 15;
				shortcut = "User3";
				condition = "player in this && {speed this < 1} && {isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')}";	// hidden when FIR AWS is not loaded
				statement = "this execVM '\FIR_AirWeaponSystem_US_Cfg\sqs\AMS\AMS_GUI_Open.sqf';";
				onlyforplayer = "false";
				priority = 6;
				hideOnUse = 1;
			};
			class ls_impulsor_impulse
			{
				displayName="Impulse";
				position="pilotview";
				radius=5;
				onlyForPlayer=0;
				condition="ls_player == currentPilot this and {this call ls_impulsor_fnc_canImpulse}";
				statement="[this, 1] call ls_impulsor_fnc_impulse";
			};
			class ls_impulsor_repulse: ls_impulsor_impulse
			{
				displayName="Repulse";
				statement="[this, -1] call ls_impulsor_fnc_impulse";
			};
			BPD_JUMPLIGHT_ACTIONS
			BPD_ATRTRACK_ACTIONS
		};
		// AT-RT rack (scripts\atrtrack): AT-RTs clamped in the troop bay
		BPD_atrtRackMax = 2;
		class ls_impulsor: ls_impulsor_base
		{
		};
		ls_hasImpulse = 1;
		_mainBladeCenter = "rotor_center";
		author = "3rd Army Studios + 885th BPD";
		// Heavy gunship handling: slower top speed, less pitch/roll authority than the transport (3AS defaults: 600 / 2.0 / 2.8)
		acceleration = 400;
		maxSpeed = 500;				// km/h
		cyclicForwardForceCoef = 1.8;
		cyclicAsideForceCoef = 2.4;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 8;
		ace_fastroping_enabled = 1;
		ace_interaction_bodyWidth = 3;
		ace_refuel_canReceive = 1;
		ace_refuel_flowRate = 8;
		ace_tagging_canTag = 1;
		attendant = 1;
		airBrakeFrictionCoef = 3;
		airCapacity = 10;
		// Pylons for FIR AMS: same 4 slots/positions as 3AS, but empty by default (no 3AS High Energy / Concussion missiles)
		// and with FIR + vanilla BLUFOR + 885th_LAAT_* hardpoints added so FIR and 885th weapons can be loaded. Displays inherited; sensors from laat_sensors.hpp.
		class Components: Components
		{
			class TransportPylonsComponent
			{
				UIPicture = "3as\3AS_LAAT\LAATI\data\ui\pylon_laat.paa";
				class pylons
				{
					class pylons1
					{
						hardpoints[] = {"B_BIM9X_DUAL_RAIL", "B_BIM9X_RAIL", "B_AMRAAM_D_RAIL", "B_AMRAAM_D_DUAL_RAIL", "B_AGM65_RAIL", "B_AGM65_DUAL_RAIL", "B_MISSILE_PYLON", "FIR_BLUFOR_AA_HP", "FIR_BLUFOR_Combined_HP", "885th_LAAT_AA_HP", "885th_LAAT_RKT_HP"};
						attachment = "";
						priority = 10;
						maxweight = 300;
						UIposition[] = {0.5, 0.25};
					};
					class pylons2: pylons1
					{
						UIposition[] = {0.15, 0.25};
						mirroredMissilePos = 1;
					};
					class pylons3
					{
						hardpoints[] = {"B_AMRAAM_D_RAIL", "B_AMRAAM_D_DUAL_RAIL", "B_AGM65_RAIL", "B_AGM65_DUAL_RAIL", "B_MISSILE_PYLON", "B_BOMB_PYLON", "FIR_BLUFOR_AG_HP", "FIR_BLUFOR_Combined_HP", "885th_LAAT_RKT_HP"};
						attachment = "";
						priority = 9;
						maxweight = 2500;
						UIposition[] = {0.55, 0.35};
					};
					class pylons4: pylons3
					{
						UIposition[] = {0.1, 0.35};
						mirroredMissilePos = 3;
					};
				};
				class presets
				{
					class empty
					{
						displayName = "$STR_empty";
						attachment[] = {};
					};
				};
			};
			#include "laat_sensors.hpp"	// 3AS IR/Visual are 0-range -> AGMs needed someone else's laser/datalink
		};
		// Heavier gunship plating: a bit tougher than the transport (250 / 1.6), trading speed for survivability
		armor = 280;
		armorLights = 0.8;
		armorStructural = 1.7;
		armorFuel = 2.5;
		armorEngine = 1.8;
		armorAvionics = 2.5;
		audible = 50;
		availableforsupporttypes[] = {"CAS_Heli", "Transport", "Drop"};
		commanderCanSee = 31;					
		gunnerCanSee = 1 + 2 + 4 + 8 + 16 + 32; 
		driverCanSee = 2 + 8 + 16 + 32;			
		cost = 3000;
		camouflage = 10.0;
		canFloat = 1;
		crew = "885th_Pilot";
		crewCrashProtection = 0;
		crewVulnerable = 1;
		displayname = "[885th] UMBRA LAAT/I Gunship";
		// FIR full AMS, generic mode (AMSEnabled = 0): builds the loadout menu from this vehicle's pylons
		class AMSData
		{
			AMSEnabled = 0;
			DialogClass = "AMS_New_GUI";
			AircraftBase = "885th_Cerberus_LAAT_Gunship";
			CustomPreset_Hashmap = "885th_Cerberus_LAAT_CustomPreset_Hashmap";
		};
		// 885th AA missiles x4, fired by 885th_AA_Launcher in weapons[] below; 6 mags = 24 missiles
		magazines[] = {"1000Rnd_20mm_shells", "1000Rnd_20mm_shells", "Laserbatteries", "885th_38Rnd_Rocket_HE", "885th_38Rnd_Rocket_HE", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "885th_4Rnd_AA_Missile", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "240Rnd_CMFlare_Chaff_Magazine", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells", "3as_LAAT_1000Rnd_Medium_shells"};
		driverAction = "LAAT_Pilot";
		driverCompartments = "Compartment1";
		editorpreview = "\3AS\3AS_Laat\LAATI\data\editorpreview\3AS_laat.jpg";
		enableGPS = 1;
		enableManualFire = 1;
		enableRadio = 1;
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thNS";
		gearDown[] = {"gearDownInt", "gearDownExt"};
		gearDownExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 1000};
		gearDownInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		gearUp[] = {"gearUpInt", "gearUpExt"};
		gearUpExt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 0.8, 1000};
		gearUpInt[] = {"3AS\3as_Laat\sounds\LaatdoorOPEN.ogg", 1, 1, 100};
		getOutAction = "GetOutLow";
		getInRadius = 10;
		hiddenSelections[] = {"camo", "camo1", "camo2", "camo3", "camo4"};
		// Own rvmats (NOHQ/AS/SMDI from the Substance export) for hull, wings, interior; weapons keep the 3AS materials ("" = model default)
		hiddenSelectionsMaterials[] =
		{
			"885_Vehicles\textures\laat\Cerberus\Hull.rvmat",
			"885_Vehicles\textures\laat\Cerberus\Wings.rvmat",
			"",
			"",
			"885_Vehicles\textures\laat\Cerberus\Interior.rvmat"
		};
		// Damage swaps match the current material, so the custom rvmats need their own entries (3AS damage/destruct mats reused)
		class Damage
		{
			tex[] = {};
			mat[] =
			{
				"3AS\3AS_Laat\LAATI\data\Hull.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Hull_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"885_Vehicles\textures\laat\Cerberus\Hull.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Hull_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"3AS\3AS_Laat\LAATI\data\Interior.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Int_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"885_Vehicles\textures\laat\Cerberus\Interior.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Int_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"3AS\3AS_Laat\LAATI\data\Weapon_Details.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Weapon_Details_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"3AS\3AS_Laat\LAATI\data\Weapons.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Weapons_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"3AS\3AS_Laat\LAATI\data\Wings.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Wings_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"885_Vehicles\textures\laat\Cerberus\Wings.rvmat",
				"3as\3AS_LAAT\LAATI\data\damage\LAAT_Wings_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_base_destruct.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_glass.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_glass_damage.rvmat",
				"A3\Air_F_Beta\Heli_Attack_01\Data\Heli_Attack_01_glass_damage.rvmat"
			};
		};
		hiddenSelectionsTextures[] =
		{
			"885_Vehicles\textures\laat\Cerberus\Hull_CO.paa",
			"885_Vehicles\textures\laat\Cerberus\Wings_CO.paa",
			"885_Vehicles\textures\laat\Cerberus\Weapons_CO.paa",
			"885_Vehicles\textures\laat\Cerberus\Weapon_Details_CO.paa",
			"885_Vehicles\textures\laat\Cerberus\Interior_CO.paa"
		};
		hiddenUnderwaterSelections[] = {};
		hiddenUnderwaterSelectionsTextures[] = {};
		icon = "\3AS\3AS_Laat\LAATI\data\ui\Map_laat_CA.paa";
		mainBladeCenter = "rotor_center";
		LockDetectionSystem = "1 + 2 + 4 + 8 + 16 + 32";
		model = "3as\3AS_laat\LAATi\model\tcw_laat.p3d";
		nameSound = "veh_helicopter_s";
		picture = "3AS\3AS_Laat\LAATI\data\ui\LAAT_Profile_ca.paa";
		receiveRemoteTargets = true;
		reportRemoteTargets = true;
		reportOwnPosition = true;
		showAllTargets = 2;
		showCrewAim = 4;
		scope = 2;
		slingLoadMaxCargoMass = 50000;
		slingLoadMemoryPoint = "sling";
		slingLoadMinCargoMass = 0;
		typicalcargo[] = {"885th_Pilot"};
		weapons[] = {"3as_LAAT_Medium_Canon", "885th_RocketPod", "885th_AA_Launcher", "CMFlareLauncher","Laserdesignator_pilotCamera"};
		weaponsGroup1 = "1 + 2";
		weaponsGroup2 = 4;
		weaponsGroup3 = "8 + 	16 + 	32";
		weaponsGroup4 = "64 + 		128";
		weaponSlots = 0;
	};

	class 3AS_LAAT_Cargo_Base;
	class 3AS_LAATC : 3AS_LAAT_Cargo_Base
	{
		class UserActions;
		class Components;
	};
	class 885th_LAATC_base_F : 3AS_LAATC
	{
		scope = 0;
		class textureSources
		{
			class 885th_LC
			{
				displayName = "885th Livery";
				author = "AifeSupport";
				textures[] = {
					"885_Vehicles\textures\LAATC\885_LAAT_C_Hull_co.paa",
					"885_Vehicles\textures\LAATC\885_LAAT_C_Wings_co.paa",
					"885_Vehicles\textures\LAATC\885_LAAT_C_Top_co.paa",
					"885_Vehicles\textures\LAATC\LAAT_C_Detail_Front_co.paa"};
				factions[] = {
					"885th_Faction"};
			};
		};
		// Inherit 3AS's Load Vehicle / Unload Vehicles (TAS_fnc_MagLift / MagDrop).
		// A bare "class UserActions {};" here used to wipe them. The 3AS afterburner
		// actions are still removed: the 885th LAAT/C uses the Legion Studios impulsor.
		class UserActions : UserActions
		{
			delete afterburnerMk1_turn_on;
			delete afterburnerMk1_turn_off;
		};
	};
	class 885th_LAAT_C : 885th_LAATC_base_F
	{
		class EventHandlers
		{
			postInit = "[(_this select 0)] spawn ls_vehicle_fnc_ImpulsorMonitor;";	// no FIR AMS on the LAAT/C
		};
		class UserActions : UserActions
		{
		};
		ls_impulsor_fuelDrain_1 = 0.0001;
		ls_impulsor_fuelDrain_2 = 0.0003;
		ls_impulsor_boostSpeed_1 = 400;
		ls_impulsor_boostSpeed_2 = 600;
		ls_hasImpulse = 1;
		ace_cargo_hasCargo = 0;
		ace_cargo_space = 0;
		// Armament: Medium Energy Cannons + countermeasures only.
		// 3AS gives it AGM + AA missiles, and 4 missile pylons from the LAAT/i base.
		weapons[] = {"3as_LAAT_Medium_Canon", "CMFlareLauncher"};
		magazines[] = {
			"3as_LAAT_1000Rnd_Medium_shells",
			"3as_LAAT_1000Rnd_Medium_shells",
			"3as_LAAT_1000Rnd_Medium_shells",
			"3as_LAAT_1000Rnd_Medium_shells",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine"};
		class Components : Components
		{
			// Replaces (not inherits) the LAAT/i base's 4 missile pylons with none,
			// so nothing can be mounted, from the editor or AMS.
			class TransportPylonsComponent
			{
				class pylons {};
				class presets {};
			};
		};
		author = "AifeSupport";
		scope = 2;
		scopeCurator = 2;
		displayname = "[885th] LAAT/C";
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytLogi";
		camouflage = 6.0;
		armor = 180;
		armorLights = 0.4;
		armorStructural = 1.5;
		armorFuel = 2.0;
		armorEngine = 1.5;
		armorAvionics = 2.0;
		crew = "885th_Pilot";
		cost = 1000;
		textureList[] = {
			"885th_LC",
			1,
		};
		hiddenselections[] = {"camo", "camo1", "camo2", "camo3"};
		hiddenSelectionsTextures[] = {
			"885_Vehicles\textures\LAATC\885_LAAT_C_Hull_co.paa",
			"885_Vehicles\textures\LAATC\885_LAAT_C_Wings_co.paa",
			"885_Vehicles\textures\LAATC\885_LAAT_C_Top_co.paa",
			"885_Vehicles\textures\LAATC\LAAT_C_Detail_Front_co.paa",
		};
	};
	class 3AS_LAS_Transport_Base_F;
	class 3AS_Rep_LAS_F: 3AS_LAS_Transport_Base_F
	{
		class UserActions;
	};
	class 885th_LAS_Base_F: 3AS_Rep_LAS_F
	{
		scope = 0;
		class TextureSources
		{
			class 885th_LC
			{
				displayName="";
				author="885th Bloodpack Division";
				textures[]=
				{
					"\885_Vehicles\texture\LAS\885th_LAS_Exterior_co.paa",
			        "\3AS\3AS_Republic_Heli\LAS\data\3AS_LAS_Interior_co.paa",
			        "\885_Vehicles\texture\LAS\885th_LAS_Wings_co.paa"
				};
				factions[] = {
					"885th_Faction"};
			};
		};
		// Inherit the 3AS actions (a bare "class UserActions {};" wiped them), minus the
		// 3AS impulse: the 885th LAS uses the Legion Studios impulsor instead.
		class UserActions : UserActions
		{
			delete impulseOn;
			delete impulseOff;
		};
	};

	class 885th_LAS_F: 885th_LAS_Base_F
	{
		class EventHandlers
		{
			postInit = "if (isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')) then { [(_this select 0),""yes""] execVM '\FIR_AirWeaponSystem_US\Script\init\init.sqf'; };";	// FIR is optional: only runs when FIR AWS is loaded
		};
		class UserActions : UserActions
		{
			class ls_impulsor_impulse
			{
				displayName="Impulse";
				position="pilotview";
				radius=5;
				onlyForPlayer=0;
				condition="ls_player == currentPilot this and {this call ls_impulsor_fnc_canImpulse}";
				statement="[this, 1] call ls_impulsor_fnc_impulse";
			};
			class ls_impulsor_repulse: ls_impulsor_impulse
			{
				displayName="Repulse";
				statement="[this, -1] call ls_impulsor_fnc_impulse";
			};
		};
		class ls_impulsor: ls_impulsor_base
		{
		};
		ls_hasImpulse = 1;
		ls_impulsor_impulseSpeed = 60;
        ls_impulsor_impulseCooldown = 3;
		author = "ONIBushido";
		scope = 2;
		scopeCurator = 2;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 10;
		displayname = "[885th] LAS QRF Mk 1";
		side = 1;
		faction = "885th_Faction";
		crew = "885th_Pilot";
		editorSubcategory = "Sub885thKraytLogi";
		camouflage = 4.5;
		armor = 155;
		armorLights = 0.6;
		armorStructural = 1.6;
		armorFuel = 2.0;
		armorEngine = 2.5;
		armorAvionics = 2.2;
		hiddenSelections[] = 
		{
			"camo0",
			"camo1",
			"camo2"
		};
		hiddenSelectionsTextures[] = 
		{
			"885_Vehicles\textures\LAS\885th_LAS_Exterior_co.paa",
			"\3AS\3AS_Republic_Heli\LAS\data\3AS_LAS_Interior_co.paa",
			"885_Vehicles\textures\LAS\885th_LAS_Wings_co.paa"
		};
		typicalcargo[]=
		{
			"885th_Pilot"
		};
		weapons[]=
		{
			"3AS_LAS_Energy_Cannons",
			"CMFlareLauncher"
		};
		magazines[]=
		{
			"3AS_LAS_30mm_MP_shells",
			"3AS_LAS_30mm_MP_shells",
			"3AS_LAS_30mm_MP_shells",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine"
		};
	};

	class 3AS_LAS_Z6_Base_F;
	class 3AS_Rep_LAS_Z6_F: 3AS_LAS_Z6_Base_F
	{
		class UserActions;
	};
	class 885th_LAS_Z6_Base_F: 3AS_Rep_LAS_Z6_F
	{
		scope = 0;
		class TextureSources
		{
			class 885th_LC
			{
				displayName="";
				author="885th Bloodpack Division";
				textures[]=
				{
					"\885_Vehicles\texture\LAS\885th_LAS_Exterior2_co.paa",
			        "\3AS\3AS_Republic_Heli\LAS\data\3AS_LAS_Interior_co.paa",
			        "\885_Vehicles\texture\LAS\885th_LAS_Wings2_co.paa"
				};
				factions[] = {
					"885th_Faction"};
			};
		};
		// See 885th_LAS_Base_F: inherit 3AS actions, drop only the 3AS impulse.
		class UserActions : UserActions
		{
			delete impulseOn;
			delete impulseOff;
		};
	};

	class 885th_LAS_Z6_F: 885th_LAS_Z6_Base_F
	{
		class EventHandlers
		{
			postInit = "if (isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')) then { [(_this select 0),""yes""] execVM '\FIR_AirWeaponSystem_US\Script\init\init.sqf'; };";	// FIR is optional: only runs when FIR AWS is loaded
		};
		class UserActions : UserActions
		{
			class ls_impulsor_impulse
			{
				displayName="Impulse";
				position="pilotview";
				radius=5;
				onlyForPlayer=0;
				condition="ls_player == currentPilot this and {this call ls_impulsor_fnc_canImpulse}";
				statement="[this, 1] call ls_impulsor_fnc_impulse";
			};
			class ls_impulsor_repulse: ls_impulsor_impulse
			{
				displayName="Repulse";
				statement="[this, -1] call ls_impulsor_fnc_impulse";
			};
		};
		class ls_impulsor: ls_impulsor_base
		{
		};
		ls_hasImpulse = 1;
		ls_impulsor_impulseSpeed = 60;
        ls_impulsor_impulseCooldown = 3;
		author = "ONIBushido";
		scope = 2;
		scopeCurator = 2;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 10;
		incomingMissileDetectionSystem="1 + 2 + 4 + 8 + 16";
		LockDetectionSystem="1 + 2 + 4 + 8 + 16";
		weaponLockSystem="1 + 2 + 4 + 8 + 16";
		displayname = "[885th] LAS QRF Mk 2";
		side = 1;
		faction = "885th_Faction";
		crew = "885th_Pilot";
		editorSubcategory = "Sub885thKraytLogi";
		camouflage = 4.5;
		armor = 165;
		armorLights = 0.6;
		armorStructural = 1.8;
		armorFuel = 2.5;
		armorEngine = 2.5;
		armorAvionics = 2.2;
		hiddenSelections[] = 
		{
			"camo0",
			"camo1",
			"camo2"
		};
		hiddenSelectionsTextures[] = 
		{
			"885_Vehicles\textures\LAS\885th_LAS_Exterior2_co.paa",
			"\3AS\3AS_Republic_Heli\LAS\data\3AS_LAS_Interior_co.paa",
			"885_Vehicles\textures\LAS\885th_LAS_Wings2_co.paa"
		};
		typicalcargo[]=
		{
			"885th_Pilot"
		};
		weapons[]=
		{
			"3AS_LAS_Energy_Cannons",
			"CMFlareLauncher"
		};
		magazines[]=
		{
			"3AS_LAS_30mm_MP_shells",
			"3AS_LAS_30mm_MP_shells",
			"3AS_LAS_30mm_MP_shells",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine",
			"240Rnd_CMFlare_Chaff_Magazine"
		};
	};

	class Plane_Fighter_03_dynamicLoadout_base_F;
	class 3AS_ARC_170_Base: Plane_Fighter_03_dynamicLoadout_base_F
	{
		class UserActions;
		class Components;	// reference: 885th_ARC170 extends it (keeps 3AS pylons/displays)
		#include "arc170_hud_base.hpp"	// 3AS HUD skeleton - arc170_hud.hpp extends it
	};
	class 885th_ARC170_Base: 3AS_ARC_170_Base
	{
		scope = 0;
		#include "arc170_hud.hpp"
		class textureSources
		{
			class 885th_LC
			{
				displayName = "885th Livery";
				author = "AifeSupport";
				textures[]=
				{
					"885_Vehicles\textures\ARC170\885th_Main_Frame_co.paa",
					"885_Vehicles\textures\ARC170\885th_Wings_Engines_co.paa",
					"3as\3AS_ARC170\Data\Guns_CO.paa"
				};
				factions[] = {
					"885th_Faction"};
			};
		};
	};
	class 885th_ARC170: 885th_ARC170_Base
	{
		class EventHandlers
		{
			postInit = "if (isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')) then { [(_this select 0),""yes""] execVM '\FIR_AirWeaponSystem_US\Script\init\init.sqf'; };";	// FIR is optional: only runs when FIR AWS is loaded
		};
		class UserActions : UserActions
		{
			// FIR full AMS (uses class AMSData below)
			class AMSOpen
			{
				displayName = "<t color='#739eff'>Open AMS</t>";
				position = "pos cano";
				radius = 15;
				shortcut = "User3";
				condition = "player in this && {speed this < 1} && {isClass (configFile >> 'CfgPatches' >> 'FIR_AirWeaponSystem_US')}";	// hidden when FIR AWS is not loaded
				statement = "this execVM '\FIR_AirWeaponSystem_US_Cfg\sqs\AMS\AMS_GUI_Open.sqf';";
				onlyforplayer = "false";
				priority = 6;
				hideOnUse = 1;
			};
			class deploySfoils
			{
				displayName="Fold S-Foils";
				position="action";
				radius=10;
				onlyForPlayer=0;
				condition="(this animationSourcePhase ""SFoil"" == 0) AND (currentPilot this isEqualTo player) AND (alive this)";
				statement="this animateSource [""SFoil"",1]";
			};
			class undeploySfoils: deploySfoils
			{
				displayName="Deploy S-Foils";
				condition="(this animationSourcePhase ""SFoil"" == 1) AND (currentPilot this isEqualTo player) AND (alive this)";
				statement="this animateSource [""SFoil"",0]";
			};
			class BPD_PowerBalanced
			{
				displayName="<t color='#9fdcff'>Power: Balanced</t>";
				position="action";
				radius=10;
				onlyForPlayer=0;
				shortcut="User11";
				priority=5;
				showWindow=0;
				hideOnUse=1;
				condition="(driver this isEqualTo player) && {alive this} && {(this getVariable ['BPD_arc_power',0]) != 0} && {missionNamespace getVariable ['AUX_885th_ARC_Enabled',true]}";
				statement="[this, 0] call BPD_fnc_arcSetPower";
			};
			class BPD_PowerShields: BPD_PowerBalanced
			{
				displayName="<t color='#40c8ff'>Power: Max Shields</t>";
				shortcut="User12";
				condition="(driver this isEqualTo player) && {alive this} && {(this getVariable ['BPD_arc_power',0]) != 1} && {missionNamespace getVariable ['AUX_885th_ARC_Enabled',true]}";
				statement="[this, 1] call BPD_fnc_arcSetPower";
			};
			class BPD_PowerEngines: BPD_PowerBalanced
			{
				displayName="<t color='#ffb030'>Power: Max Engines</t>";
				shortcut="User13";
				condition="(driver this isEqualTo player) && {alive this} && {(this getVariable ['BPD_arc_power',0]) != 2} && {missionNamespace getVariable ['AUX_885th_ARC_Enabled',true]}";
				statement="[this, 2] call BPD_fnc_arcSetPower";
			};
			// Emergency repair: patches hull + components up to the CBA cap (60%).
			// Bindable as Custom Controls "Use Action 14".
			class BPD_EmergencyRepair: BPD_PowerBalanced
			{
				displayName="<t color='#7dff9a'>Emergency Repair</t>";
				shortcut="User14";
				priority=4;
				condition="(driver this isEqualTo player) && {alive this} && {!(this getVariable ['BPD_arc_repairing',false])} && {(this getVariable ['BPD_arc_repairCharges',0]) > 0} && {missionNamespace getVariable ['AUX_885th_ARC_RepairEnabled',true]} && {missionNamespace getVariable ['AUX_885th_ARC_Enabled',true]}";
				statement="[this] call BPD_fnc_arcRepair";
			};
		};
		author = "ONIBushido";
		scope = 2;
		scopeCurator = 2;
		displayname = "[885th] ARC-170 Starfighter";
		// FIR full AMS, generic mode: builds the loadout menu from the ARC's 6 pylons.
		// Overrides the Gryphon AMSData FIR adds to the base so ARC presets are stored separately.
		class AMSData
		{
			AMSEnabled = 0;
			DialogClass = "AMS_New_GUI";
			AircraftBase = "885th_ARC170";
			CustomPreset_Hashmap = "885th_ARC170_CustomPreset_Hashmap";
			// AMS Refuel / Maintenance run this instead of a plain setFuel 1:
			// it refuels AND reloads the emergency repair charge.
			CustomFuelEnabled = 1;
			CustomFuelScript = "\885_Vehicles\scripts\arc170\fn_arcAMSRefuel.sqf";
		};
		// Fleet datalink, as the LAATs: shares and receives targets.
		receiveRemoteTargets = 1;
		reportRemoteTargets = 1;
		reportOwnPosition = 1;
		// CAS-tuned sensors so the pilot can find AGM targets alone. Changes from 3AS:
		// IR cone 50x37 fixed ahead -> 90x60 angled 15 deg down (covers a dive / the
		// ground under the nose), IR + Visual ground minRange 500 -> 0, and a datalink
		// sensor. The Torrent seeker still needs a HOT target 500 m+ out; infantry and
		// cold vehicles need a laser spot (the ARC's own targeting pod can lase).
		class Components: Components
		{
			class SensorsManagerComponent
			{
				class Components
				{
					class IRSensorComponent: SensorTemplateIR
					{
						class AirTarget { minRange=500; maxRange=5000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
						class GroundTarget { minRange=0; maxRange=4000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1; };
						angleRangeHorizontal=90;
						angleRangeVertical=60;
						aimDown=15;
						animDirection="";
						maxTrackableSpeed=100;
						typeRecognitionDistance=2000;
						maxFogSeeThrough=0.995;
						allowsMarking=1;
						groundNoiseDistanceCoef=-1;
						maxGroundNoiseDistance=-1;
						minSpeedThreshold=0;
						maxSpeedThreshold=0;
					};
					class VisualSensorComponent: SensorTemplateVisual
					{
						class AirTarget { minRange=500; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
						class GroundTarget { minRange=0; maxRange=3000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1; };
						angleRangeHorizontal=26;
						angleRangeVertical=20;
						maxTrackableSpeed=100;
						aimDown=1;
						animDirection="pilotCameraRotY";	// follows the targeting pod
					};
					class PassiveRadarSensorComponent: SensorTemplatePassiveRadar
					{
						class AirTarget { minRange=12000; maxRange=12000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=8000; maxRange=8000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						typeRecognitionDistance=8000;
						angleRangeHorizontal=150;
						angleRangeVertical=90;
						groundNoiseDistanceCoef=-1;
						maxGroundNoiseDistance=-1;
						minSpeedThreshold=0;
						maxSpeedThreshold=0;
						animDirection="";
						aimDown=0;
						allowsMarking=0;
					};
					class ActiveRadarSensorComponent: SensorTemplateActiveRadar
					{
						class AirTarget { minRange=10000; maxRange=10000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=8000; maxRange=8000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						typeRecognitionDistance=4000;
						angleRangeHorizontal=45;
						angleRangeVertical=45;
						groundNoiseDistanceCoef=0.2;
					};
					class AntiRadiationSensorComponent: SensorTemplateAntiRadiation
					{
						class AirTarget { minRange=6000; maxRange=6000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=6000; maxRange=6000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						maxTrackableATL=100;
						maxTrackableSpeed=60;
						angleRangeHorizontal=70;
						angleRangeVertical=60;
					};
					class LaserSensorComponent: SensorTemplateLaser {};
					class NVSensorComponent: SensorTemplateNV {};
					class DataLinkSensorComponent: SensorTemplateDataLink {};
				};
			};
		};
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thLWFighters";
		camouflage = 6.0;
		ejectSpeed[] = { 0, 60, 0 };
		maxSpeed = 738;                                                                      // 615
		envelope[] = {0.1,0.21,0.814,1.78,2.452,4,5.622,7.646,9.38,9.56,9.4,8.52,8.12,8,8,8}; // {0.1,0.19,0.29,1.6,1.9,2.59,4,5.3,6.91,8.75,9.8,9.5,9.4,8.6,8.2,8}
		thrustCoef[] = {1.8,1.91,1.97,2.3,2.9,3.5,2.4,1.88,1.58,1.18,1,1,1,1,1};              // {1.8,1.9,1.95,2,2.5,3,3.5,2.5,2,1.7,1.5,1.1,1,1,1}
		elevatorCoef[] = {0.2,0.414,0.546,0.648,0.736,0.8,0.86,0.836,0.476,0.3,0.3};          // {0.2,0.39,0.51,0.6,0.68,0.75,0.8,0.85,0.9,0.74,0.3}
		aileronCoef[] = {0.5,0.76,1,1.12,1.16,1.1,1.1};                                      // {0.5,0.7,1,1,1.2,1.15,1.1}
		rudderCoef[] = {1.6,2,2.36,2.84,2.16,1,1};                                           // {1.6,2,2,2.9,2.8,2,1}
		airFrictionCoefs1[] = {0.1,0.5,0.0055};                                              // {0.1,0.5,0.0066}
		airFrictionCoefs2[] = {0.001,0.005,0.0000472};                                       // {0.001,0.005,0.000068}
		magazines[] ={"885th_ARC170_1000Rnd_CAS_shells","885th_ARC170_1000Rnd_CAS_shells","3AS_PylonWeapon_Z95_240Rnd_Heavy_Shells","3AS_PylonWeapon_Z95_240Rnd_Heavy_Shells","3AS_PylonWeapon_Z95_240Rnd_Heavy_Shells","3AS_PylonWeapon_Z95_240Rnd_Heavy_Shells","3AS_PylonWeapon_Z95_240Rnd_Heavy_Shells","120Rnd_CMFlare_Chaff_Magazine","Laserbatteries","120Rnd_CMFlare_Chaff_Magazine","120Rnd_CMFlare_Chaff_Magazine","120Rnd_CMFlare_Chaff_Magazine","120Rnd_CMFlare_Chaff_Magazine"};
		armor = 180;
		armorLights = 0.5;
		armorStructural = 2.0;
		armorFuel = 2.0;
		armorEngine = 2.0;
		armorAvionics = 2.0;
		crew = "885th_Pilot";
		cost = 1000;
		weapons[] = {"885th_ARC170_CAS_Cannon", "3as_Z95_Heavy_Cannon", "CMFlareLauncher", "Laserdesignator_pilotCamera"};
		textureList[] = {
			"885th_LC",
			1,
		};
		hiddenselections[] = {"camo1", "camo2", "guns"};
		hiddenSelectionsTextures[] = {
			"885_Vehicles\textures\ARC170\885th_Main_Frame_co.paa",
			"885_Vehicles\textures\ARC170\885th_Wings_Engines_co.paa",
			"3as\3AS_ARC170\Data\Guns_CO.paa"
		};
	};
	class 3AS_ATTE_Base;
	class 885th_ATTE_base: 3AS_ATTE_Base
	{
		scope = 0;
		class textureSources
		{
			class 885th_LC
			{
				displayName = "885th Livery";
				author = "AifeSupport";
				textures[]=
				{	"885_Vehicles\textures\ATTE\885th_ATTE_Shell_co.paa",
					"3as\3AS_ATTE\data\Textures\3AS_ATTE_Cockpit_co.paa",
					"3as\3AS_ATTE\data\Textures\3AS_ATTE_Detail_co.paa",
					"885_Vehicles\textures\ATTE\885th_ATTE_Legs_co.paa",
					"3as\3AS_ATTE\data\Textures\3AS_ATTE_Glass_ca.paa",
					"3as\3as_atte\data\textures\3as_atte_armor_co.paa"
				};
				factions[] = {
					"885th_Faction"};
			};
		};
	};
	class 885th_ATTE: 885th_ATTE_base
	{
		author = "AifeSupport";
		scope = 2;
		scopeCurator = 2;
		displayname = "[885th] AT-TE Mk.1";
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytArmor";
		camouflage = 8.0;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 20;
		magazines[] ={"3AS_250Rnd_ATTE_30mm_MP_shells","3AS_250Rnd_ATTE_30mm_MP_shells","3AS_250Rnd_ATTE_30mm_MP_shells","3AS_250Rnd_ATTE_30mm_MP_shells","3AS_250Rnd_ATTE_30mm_MP_shells","3AS_250Rnd_ATTE_30mm_MP_shells"};
		armor = 525;
		armorStructural = 11.0;
		armorFuel = 6.0;
		armorEngine = 6.0;
		crew = "885th_Pilot";
		cost = 1000;
		weapons[] = {"3AS_ATTE_Turret"};
		textureList[] = {
			"885th_LC",
			1,
		};
		hiddenselections[] = {"camo1", "camo2", "camo3", "camo4", "camo5", "camo11"};
		hiddenSelectionsTextures[] = {
			"885_Vehicles\textures\ATTE\885th_ATTE_Shell_co.paa",
			"3as\3AS_ATTE\data\Textures\3AS_ATTE_Cockpit_co.paa",
			"3as\3AS_ATTE\data\Textures\3AS_ATTE_Detail_co.paa",
			"885_Vehicles\textures\ATTE\885th_ATTE_Legs_co.paa",
			"3as\3AS_ATTE\data\Textures\3AS_ATTE_Glass_ca.paa",
			"3as\3as_atte\data\textures\3as_atte_armor_co.paa"

		};
	};

	class Plane_Fighter_03_base_F;
	// Reference only: lets 885th_VWING extend the 3AS Components (sensors) and
	// inherit the base UserActions. Without "class UserActions;" here, the V-wing's
	// "class UserActions : UserActions" bound to the empty root stub and wiped the
	// vanilla Plane_Fighter_03_Eject action (driverCanEject=0, so no eject at all).
	class 3AS_Vwing_base: Plane_Fighter_03_base_F
	{
		class UserActions;
		class Components;
	};
	class 885th_VWING_Base: 3AS_Vwing_base
	{
		scope = 0;
		class textureSources
		{
			class 885th_LC
			{
				displayName = "885th Livery";
				author = "AifeSupport";
				textures[]=
				{
					"885_Vehicles\textures\VWING\Vwing_Main_co.paa",
					"3AS\3AS_Vwing\data\Vwing_AstromechDroid_co.paa",
					"885_Vehicles\textures\VWING\Vwing_Wings_co.paa"
				};
				factions[] = {
					"885th_Faction"};
			};
		};
	};
	class 885th_VWING: 885th_VWING_Base
	{
		author = "ONIBushido";
		scope = 2;
		scopeCurator = 2;
		// Lore: Kuat Systems Engineering Alpha-3 Nimbus-class V-wing. Short-range,
		// carrier-launched Republic interceptor: fastest and lightest Republic fighter,
		// twin laser cannons + short-range swarm missiles for dogfighting (no ground
		// attack), Q7 astromech. Flight model stays the 3AS one (maxSpeed 1100 vs ARC-170 738).
		displayname = "[885th] Alpha-3 Nimbus V-Wing";
		// The inherited Buzzard ejection seat (bis_fnc_planeEjection) needs seat-rail
		// animations and memory points the 3AS model doesn't have: the pilot got stuck
		// in a seat glued inside the jet. Disable it; BPD_fnc_vwingEject does the eject.
		class EjectionSystem
		{
			EjectionSeatEnabled = 0;
		};
		class UserActions : UserActions
		{
			// Same class name as the vanilla Buzzard action, so this replaces it
			// (keeps the default Eject key binding).
			class Plane_Fighter_03_Eject
			{
				priority = 0.05;
				shortcut = "Eject";
				displayName = "$STR_A3_action_eject";
				condition = "player in this && {speed this > 1}";
				statement = "[this, player] call BPD_fnc_vwingEject";
				position = "pilotcontrol";
				radius = 10;
				onlyForPlayer = 1;
				showWindow = 0;
				hideOnUse = 1;
			};
			// Emergency repair (scripts\arc170, shared with the ARC-170): patches hull +
			// components up to the CBA cap. 1 charge, reloaded by refueling while landed.
			// Shown as the Q7 astromech's damage control. Bindable as "Use Action 14".
			class BPD_EmergencyRepair
			{
				displayName="<t color='#7dff9a'>Q7 Damage Control</t>";
				position="action";
				radius=10;
				onlyForPlayer=0;
				shortcut="User14";
				priority=4;
				showWindow=0;
				hideOnUse=1;
				condition="(driver this isEqualTo player) && {alive this} && {!(this getVariable ['BPD_arc_repairing',false])} && {(this getVariable ['BPD_arc_repairCharges',0]) > 0} && {missionNamespace getVariable ['AUX_885th_ARC_RepairEnabled',true]}";
				statement="[this] call BPD_fnc_arcRepair";
			};
		};
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thLWFighters";
		camouflage = 6.0;
		ejectSpeed[] = { 0, 60, 0 };
		// Twin laser cannons (3 x 700) + swarm missiles (6 x 20, air only) + 2 flare mags. No AGM / bombs.
		magazines[] ={"3AS_Vwing_700Rnd_Medium_shells","3AS_Vwing_700Rnd_Medium_shells","3AS_Vwing_700Rnd_Medium_shells","885th_VWING_20Rnd_Swarm_Missile","885th_VWING_20Rnd_Swarm_Missile","885th_VWING_20Rnd_Swarm_Missile","885th_VWING_20Rnd_Swarm_Missile","885th_VWING_20Rnd_Swarm_Missile","885th_VWING_20Rnd_Swarm_Missile","120Rnd_CMFlare_Chaff_Magazine","120Rnd_CMFlare_Chaff_Magazine"};
		// Short-range, carrier-dependent: less fuel than the 3AS default (2000).
		// Refuelling while landed also reloads the Q7 damage-control charge.
		fuelCapacity = 1200;
		// No laser-guided weapons / ground designation on an interceptor
		laserScanner = 0;
		// Slightly more yaw (side-to-side, Y axis) damping than 3AS (0.2)
		draconicTorqueYCoef = 0.3;
		// Air-superiority sensors: longer air radar, radar blind to ground targets,
		// no laser sensor, datalink to the fleet. Other values as 3AS.
		class Components: Components
		{
			class SensorsManagerComponent
			{
				class Components
				{
					class IRSensorComponent: SensorTemplateIR
					{
						class AirTarget { minRange=8000; maxRange=8000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
						// look-down (aircraft seen against terrain): out to the 4 km
						// swarm range, not capped by the player's object view distance
						class GroundTarget { minRange=4000; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
						angleRangeHorizontal=360;
						angleRangeVertical=360;
						maxTrackableSpeed=2000;
						typeRecognitionDistance=2000;
						maxFogSeeThrough=0.995;
					};
					class VisualSensorComponent: SensorTemplateVisual
					{
						class AirTarget { minRange=10000; maxRange=10000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
						class GroundTarget { minRange=4000; maxRange=4000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1; };
						angleRangeHorizontal=360;
						angleRangeVertical=360;
						maxTrackableSpeed=2000;
						typeRecognitionDistance=2000;
					};
					class PassiveRadarSensorComponent: SensorTemplatePassiveRadar
					{
						class AirTarget { minRange=32000; maxRange=32000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=20000; maxRange=20000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						typeRecognitionDistance=12000;
						angleRangeHorizontal=360;
						angleRangeVertical=360;
					};
					class ActiveRadarSensorComponent: SensorTemplateActiveRadar
					{
						class AirTarget { minRange=18000; maxRange=18000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=0; maxRange=0; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						typeRecognitionDistance=12000;
						angleRangeHorizontal=180;
						angleRangeVertical=200;
						groundNoiseDistanceCoef=0.2;
						maxGroundNoiseDistance=200;
						minSpeedThreshold=30;
						maxSpeedThreshold=40;
					};
					class NVSensorComponent: SensorTemplateNV
					{
						class AirTarget { minRange=8000; maxRange=8000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						class GroundTarget { minRange=4000; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
						angleRangeHorizontal=90;
						angleRangeVertical=90;
					};
					class DataLinkSensorComponent: SensorTemplateDataLink {};
				};
			};
		};
		armor = 125;
		armorStructural = 1.0;
		armorFuel = 1.5;
		armorEngine = 1.5;
		armorAvionics = 1.0;
		crew = "885th_Pilot";
		cost = 1000;
		weapons[] = {"3AS_Vwing_Medium_Cannon", "885th_VWING_SwarmLauncher", "CMFlareLauncher"};
		textureList[] = {
			"885th_LC",
			1,
		};
		hiddenselections[] = {"camo1", "camo4", "camo5"};
		hiddenSelectionsTextures[] = {
			"885_Vehicles\textures\VWING\Vwing_Main_co.paa",
			"3AS\3AS_Vwing\data\Vwing_AstromechDroid_co.paa",
			"885_Vehicles\textures\VWING\Vwing_Wings_co.paa"
		};
	};

	class LSV_02_armed_base_F;
	class 885th_LSV_base_F : LSV_02_armed_base_F
	{
		scope = 0;
		class textureSources
		{
			class 885th_L
			{
				displayName = "885th Livery";
				author = "AifeSupport";
				textures[] = {"885_Vehicles\textures\LSV\885_LSV_01_black_CO.paa"};
				factions[] = {
					"885th_Faction"};
			};
		};
		class Turrets : Turrets
		{
			class MainTurret : MainTurret
			{
			};
		};
	};
	class 885th_LSV_EWeb : 885th_LSV_base_F
	{
		tas_canBlift = 1;
		tas_liftVars = "[[[[0,-4,-6.5]]], [-0.001], [-0.4]]";
		author = "AifeSupport";
		displayname = "[885th] Light Support Vehicle";
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thRecon";
		armor = 100;
		armorStructural = 5;
		accuracy = 0.25;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 2;
		ace_refuel_canReceive = 1;
		ace_refuel_flowRate = 1;
		ace_refuel_fuelCapacity = 60;
		ace_tagging_canTag = 1;
		ace_vehicles_engineStartDelay = 1.0;
		cost = 500;
		crew = "885th_Pilot";
		camouflage = 1.0;
		driverAction = "driver_lsv_02";
		driverCanSee = "1 + 2 + 4 + 8 + 32";
		driverCompartments = "Compartment1";
		driverLeftHandAnimName = "drivewheel";
		editorPreview = "\A3\EditorPreviews_F_Exp\Data\CfgVehicles\O_LSV_02_armed_F.jpg";
		enginePower = 350;
		engineStartSpeed = 1.5;
		getInAction = "GetInLow";
		getInRadius = 2.5;
		getOutAction = "GetOutLow";
		gunnerCanSee = "1 + 2 + 4 + 8 + 32";
		hasDriver = 1;
		hasGunner = 1;
		gunnerName = "Gunner";
		hiddenSelections[] = {"Camo1", "Camo2", "Camo3"};
		hiddenSelectionsMaterials[] = {};
		hiddenSelectionsTextures[] = {"885_Vehicles\textures\LSV\885_LSV_01_black_CO.paa", "885_Vehicles\textures\LSV\885_LSV_02_black_CO.paa", "885_Vehicles\textures\LSV\885_LSV_03_black_CO.paa"};
		hiddenUnderwaterSelections[] = {};
		hiddenUnderwaterSelectionsTextures[] = {};
		textureList[] = {
			"885th_L",
			1,
		};
		icon = "\A3\Soft_F_Exp\LSV_02\Data\UI\map_LSV_02_base_CA.paa";
		idleRpm = 400;
		incomingMissileDetectionSystem = 1;
		model = "\A3\Soft_F_Exp\LSV_02\LSV_02_F.p3d";
		nameSound = "veh_vehicle_armedcar_s";
		overviewPicture = "\A3\Data_F_Exp\Images\VehicleQilin_ca.paa";
		picture = "\A3\Soft_F_Exp\LSV_02\Data\UI\LSV_02_base_CA.paa";
		receiveRemoteTargets = true;
		reportRemoteTargets = true;
		reportOwnPosition = true;
		showAllTargets = 2;
		showCrewAim = 4;
		scope = 2;
		scopeCurator = 2;
		transportSoldier = 4;
		vehicleClass = "Light Recon";
		slingLoadCargoMemoryPoints[] = {"SlingLoadCargo1", "SlingLoadCargo2", "SlingLoadCargo3", "SlingLoadCargo4"};
		slingLoadCargoMemoryPointsDir[] = {};
		soundEngineOffExt[] = {"3AS\3AS_LightVics\3AS_BARC\sounds\eng_barcSpeeder_shutdown.ogg", 1, 1, 200};
		soundEngineOffInt[] = {"3AS\3AS_LightVics\3AS_BARC\sounds\eng_barcSpeeder_shutdown.ogg", 1, 1, 200};
		soundEngineOnExt[] = {"3AS\3AS_LightVics\3AS_BARC\sounds\eng_barcSpeeder_startup.ogg", 1, 1};
		soundEngineOnInt[] = {"3AS\3AS_LightVics\3AS_BARC\sounds\eng_barcSpeeder_startup.ogg", 1, 1};
		tf_hasLRradio = 1;
		tf_isolatedAmount = 0.1;
		tf_range = 30000;
		weapons[] = {"SportCarHorn"};
		weaponsGroup1 = 1;
		weaponsGroup2 = "2 + 4";
		weaponsGroup3 = "8 + 16 + 32";
		weaponsGroup4 = "64 + 128";
		wheelMask = "wheel_X_X";
		class Turrets : Turrets
		{
			class MainTurret : MainTurret
			{
				gunnerType = "885th_Pilot";
				weapons[] = {"885th_HRB_127"};
				magazines[] = {
					"885th_vehicle_battery", 
					"885th_vehicle_battery", 
					"885th_vehicle_battery", 
					"885th_vehicle_battery", 
					"885th_vehicle_battery", 
					"885th_vehicle_battery"
				};
				maxTurn = 360;
				minElev = -10;
				maxElev = 90;
				soundServo[]=
				{
					"A3\Sounds_F\vehicles\armor\noises\servo_armor_gunner",
					0.56234133,
					1,
					50
				};
				soundServoVertical[]=
				{
					"A3\Sounds_F\vehicles\armor\noises\servo_armor_gunner_vertical",
					0.56234133,
					1,
					50
				};
			};
		};
	};
	class 885th_Draco_BASE: APC_Wheeled_01_base_F
	{
		scope=1;
		scopeCurator=1;
		author="885th Bloodpack Division + LUCA";
		displayName="[885th] APC BASE";
		// LAAT/C mag-lift (3AS TAS_fnc_MagLift): 1 = must be the first vehicle clamped.
		// Hang offset [side, fwd/back, up/down] from the LAAT/C centre. -4,-7.5 hung it
		// behind the clamp and low in-game (2026-11-24); moved forward 1.75 m and up 1 m.
		tas_canBlift = 1;
		tas_liftVars = "[[[[0,-2.25,-6.5]]], [0], [0]]";
		side=1;
		faction = "885th_Faction";
		crew = "885th_Pilot";
		hiddenSelections[]=
		{
			"camo_body"
		};
		hiddenSelectionsTextures[]=
		{
			"885_Vehicles\textures\APC-IFV\885th_IFV_Black_co.paa"
		};
		model="\TKE_Ext_APC\data\apc.p3d";
		picture="TKE_Ext_Core_V\data\ui\apc_pic_ca.paa";
		icon="TKE_Ext_Core_V\data\ui\apc_map_icon_ca.paa";
		terrainCoef=1.5;
		turnCoef=2;
		precision=15;
		brakeDistance=1;
		acceleration=17;
		enableRadio=1;
		enableGPS=1;
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 10;
		ace_repair_canRepair=1;
		ace_repair_spareWheels=4;
		crewCrashProtection=0.6;
		crewExplosionProtection=0.01;
		crewVulnerable=0;
		damageResistance=0.02;
		armorGlass=0.5;
		armorWheels=0.5;
		armor=450;
		armorStructural=10;
		explosiveResistance = 15
		fuelExplosionPower= 0;
		cost=600000;
		transportMaxBackpacks=4;
		transportSoldier=8;
		hideWeaponsCargo=1;
		canFloat=1;
        waterSpeedCoef = 5.5;    // Multiplier for water propulsion speed (Default is usually 2.5 - 3.0)
        waterResistanceCoef = 0.04; // Reduces drag forces while swimming
		waterLinearDampingCoefY=7;
		waterLinearDampingCoefX=2;
		waterAngularDampingCoef=5;
		waterPPInVehicle=0;
		memoryPointsLeftWaterEffect="waterEffectL";
		memoryPointsRightWaterEffect="waterEffectR";
		memoryPointsLeftEngineEffect="EngineEffectL";
		memoryPointsRightEngineEffect="EngineEffectR";
		wheelDamageThreshold=0.69999999;
		wheelDestroyThreshold=0.99000001;
		wheelDamageRadiusCoef=0.94999999;
		wheelDestroyRadiusCoef=0.44999999;
		driverLeftHandAnimName="steering_wheel";
		driverRightHandAnimName="steering_wheel";
		driverAction="driver_hemtt";
		driverInAction="Driver_APC_Wheeled_03_cannon_F_in";
		viewDriverInExternal=1;
		cargoAction[]=
		{
			"passenger_generic01_leanleft",
			"passenger_apc_narrow_generic01",
			"passenger_apc_narrow_generic01",
			"passenger_apc_narrow_generic03",
			"passenger_apc_generic03",
			"passenger_apc_narrow_generic02",
			"passenger_generic01_foldhands",
			"passenger_generic01_foldhands"
		};
		getInAction="GetInLow";
		getOutAction="GetOutLow";
		cargoGetInAction[]=
		{
			"GetInLow"
		};
		cargoGetOutAction[]=
		{
			"GetOutLow"
		};
		memoryPointsGetInDriver="pos driver";
		memoryPointsGetInDriverDir="pos driver dir";
		memoryPointsGetInGunner="pos gunner";
		memoryPointsGetInGunnerDir="pos gunner dir";
		memoryPointsGetInCommander="pos commander";
		memoryPointsGetInCommanderDir="pos commander dir";
		driverForceOptics=1;
		driverOpticsModel="\a3\weapons_f\reticle\Optics_Driver_01_F";
		memoryPointDriverOptics="driverview";
		forceHideDriver=1;
		lockDetectionSystem="2+4";
		soundLocked[]=
		{
			"\A3\Sounds_F\weapons\Rockets\opfor_lock_1",
			1,
			1
		};
		soundIncommingMissile[]=
		{
			"\A3\Sounds_F\vehicles\air\noises\alarm_locked_by_missile_1",
			1,
			1
		};
		radarType=2;
		reportRemoteTargets=1;
		reportOwnPosition=1;
		receiveRemoteTargets=1;
		class TransportItems
		{
		};
		class TransportWeapons
		{
		};
		class TransportMagazines
		{
		};
		class TransportBackpacks
		{
		};
		weapons[]=
		{
			"TruckHorn2"
		};
		magazines[]={};
		class HitPoints: HitPoints
		{
			class HitHull: HitHull
			{
				name="hull";
				visual="body";
				armor=1;
				material=-1;
				passThrough=0.5;
				minimalHit=0.2;
				explosionShielding=0.8;
				radius=0.25;
			};
			class HitEngine: HitEngine
			{
				class DestructionEffects
				{
					ammoExplosionEffect="";
					class Engine_Smoke
					{
						simulation="particles";
						type="SmallWreckSmoke";
						position="engine_fire";
						intensity=0.5;
						interval=1;
						lifeTime=60;
					};
					class Engine_Fire: Engine_Smoke
					{
						type="SmallFireFPlace";
					};
				};
				name="engine";
				visual="";
			};
			class HitFuel: HitFuel
			{
				name="palivo";
				visual="";
			};
			class HitLFWheel: HitLFWheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_1_1_hide";
				name="wheel_1_1_steering";
				visual="wheel_1_1_hide";
			};
			class HitLF2Wheel: HitLF2Wheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_1_2_hide";
				name="wheel_1_2_steering";
				visual="wheel_1_2_hide";
			};
			class HitLF3Wheel: HitLF2Wheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_1_3_hide";
				name="wheel_1_3_steering";
				visual="wheel_1_3_hide";
			};
			class HitRFWheel: HitRFWheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_2_1_hide";
				name="wheel_2_1_steering";
				visual="wheel_2_1_hide";
			};
			class HitRF2Wheel: HitRF2Wheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_2_2_hide";
				name="wheel_2_2_steering";
				visual="wheel_2_2_hide";
			};
			class HitRF3Wheel: HitRF2Wheel
			{
				armor=10;
				explosionShielding=6;
				radius=0.33000001;
				passThrough=0;
				material=-1;
				minimalHit=-0.016000001;
				armorComponent="wheel_2_3_hide";
				name="wheel_2_3_steering";
				visual="wheel_2_3_hide";
			};
		};
		soundGetIn[]=
		{
			"A3\Sounds_F_EPC\Truck_03\int\getin",
			0.56234133,
			1
		};
		soundGetOut[]=
		{
			"A3\Sounds_F_EPC\Truck_03\int\getout",
			0.56234133,
			1,
			20
		};
		soundDammage[]=
		{
			"",
			0.56234133,
			1
		};
		soundEngineOnInt[]=
		{
			"A3\Sounds_F\vehicles\soft\MRAP_01\MRAP_01_int_start",
			0.3548134,
			1
		};
		soundEngineOnExt[]=
		{
			"A3\Sounds_F\vehicles\soft\MRAP_01\MRAP_01_ext_start",
			0.70794576,
			1,
			200
		};
		soundEngineOffInt[]=
		{
			"A3\Sounds_F\vehicles\soft\MRAP_01\MRAP_01_int_stop",
			0.3548134,
			1
		};
		soundEngineOffExt[]=
		{
			"A3\Sounds_F\vehicles\soft\MRAP_01\MRAP_01_ext_stop",
			0.70794576,
			1,
			200
		};
		buildCrash0[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_1",
			1,
			1,
			200
		};
		buildCrash1[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_2",
			1,
			1,
			200
		};
		buildCrash2[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_3",
			1,
			1,
			200
		};
		buildCrash3[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_4",
			1,
			1,
			200
		};
		soundBuildingCrash[]=
		{
			"buildCrash0",
			0.25,
			"buildCrash1",
			0.25,
			"buildCrash2",
			0.25,
			"buildCrash3",
			0.25
		};
		WoodCrash0[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_wood_ext_1",
			1,
			1,
			200
		};
		WoodCrash1[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_wood_ext_1",
			1,
			1,
			200
		};
		WoodCrash2[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_wood_ext_1",
			1,
			1,
			200
		};
		WoodCrash3[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_wood_ext_1",
			1,
			1,
			200
		};
		soundWoodCrash[]=
		{
			"woodCrash0",
			0.25,
			"woodCrash1",
			0.25,
			"woodCrash2",
			0.25,
			"woodCrash3",
			0.25
		};
		armorCrash0[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_1",
			1,
			1,
			200
		};
		armorCrash1[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_2",
			1,
			1,
			200
		};
		armorCrash2[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_3",
			1,
			1,
			200
		};
		armorCrash3[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_4",
			1,
			1,
			200
		};
		soundArmorCrash[]=
		{
			"ArmorCrash0",
			0.25,
			"ArmorCrash1",
			0.25,
			"ArmorCrash2",
			0.25,
			"ArmorCrash3",
			0.25
		};
		Crash0[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_1",
			1,
			1,
			200
		};
		Crash1[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_2",
			1,
			1,
			200
		};
		Crash2[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_3",
			1,
			1,
			200
		};
		Crash3[]=
		{
			"A3\Sounds_F\vehicles\crashes\cars\cars_coll_big_default_ext_4",
			1,
			1,
			200
		};
		soundCrashes[]=
		{
			"Crash0",
			0.25,
			"Crash1",
			0.25,
			"Crash2",
			0.25,
			"Crash3",
			0.25
		};
		class Sounds
		{
			soundSetsExt[]=
			{
				"APC_Wheeled_02_Engine_RPM0_EXT_SoundSet",
				"APC_Wheeled_02_Engine_RPM1_EXT_SoundSet",
				"APC_Wheeled_02_Engine_RPM2_EXT_SoundSet",
				"APC_Wheeled_02_Engine_RPM3_EXT_SoundSet",
				"APC_Wheeled_02_Engine_RPM4_EXT_SoundSet",
				"APC_Wheeled_02_Rattling_EXT_SoundSet",
				"APC_Wheeled_02_Stress_EXT_SoundSet",
				"APC_Wheeled_02_Rain_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Rock_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Grass_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Sand_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Gravel_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Mud_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Asphalt_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Water_Fast_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Rock_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Grass_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Sand_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Gravel_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Mud_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Asphalt_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Water_Slow_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Turn_Hard_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Turn_Soft_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Brake_Hard_EXT_SoundSet",
				"APC_Wheeled_02_Tires_Brake_Soft_EXT_SoundSet"
			};
			soundSetsInt[]=
			{
				"APC_Wheeled_02_Engine_RPM0_INT_SoundSet",
				"APC_Wheeled_02_Engine_RPM1_INT_SoundSet",
				"APC_Wheeled_02_Engine_RPM2_INT_SoundSet",
				"APC_Wheeled_02_Engine_RPM3_INT_SoundSet",
				"APC_Wheeled_02_Engine_RPM4_INT_SoundSet",
				"APC_Wheeled_02_Interior_Tone_Engine_Off_SoundSet",
				"APC_Wheeled_02_Interior_Tone_Engine_On_SoundSet",
				"APC_Wheeled_02_Rattling_INT_SoundSet",
				"APC_Wheeled_02_Stress_INT_SoundSet",
				"APC_Wheeled_02_Rain_INT_SoundSet",
				"APC_Wheeled_02_Tires_Rock_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Grass_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Sand_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Gravel_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Mud_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Asphalt_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Water_Fast_INT_SoundSet",
				"APC_Wheeled_02_Tires_Rock_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Grass_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Sand_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Gravel_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Mud_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Asphalt_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Water_Slow_INT_SoundSet",
				"APC_Wheeled_02_Tires_Turn_Hard_INT_SoundSet",
				"APC_Wheeled_02_Tires_Turn_Soft_INT_SoundSet",
				"APC_Wheeled_02_Tires_Brake_Hard_INT_SoundSet",
				"APC_Wheeled_02_Tires_Brake_Soft_INT_SoundSet"
			};
		};
		thrustDelay=0.25;
		brakeIdleSpeed=1.78;
		maxSpeed=115;
		fuelCapacity=60;
		wheelCircumference=3.8050001;
		waterLeakiness=2.5;
		normalSpeedForwardCoef=0.54000002;
		accelAidForceYOffset=-2.3;
		antiRollbarForceCoef=24;
		antiRollbarForceLimit=30;
		antiRollbarSpeedMin=15;
		antiRollbarSpeedMax=65;
		idleRpm=500;
		redRpm=2200;
		class complexGearbox
		{
			GearboxRatios[]=
			{
				"R1",
				-4.8400002,
				"N",
				0,
				"D1",
				3.4300001,
				"D2",
				2.01,
				"D3",
				1.42,
				"D4",
				1,
				"D5",
				0.82999998,
				"D6",
				0.58999997
			};
			TransmissionRatios[]=
			{
				"High",
				8
			};
			AmphibiousRatios[]=
			{
				"R1",
				-10,
				"N",
				0,
				"D1",
				25
			};
			gearBoxMode="auto";
			moveOffGear=1;
			driveString="D";
			neutralString="N";
			reverseString="R";
		};
		simulation="carx";
		dampersBumpCoef=3.3;
		differentialType="all_limited";
		frontRearSplit=0.5;
		frontBias=1.3;
		rearBias=1.3;
		centreBias=1.3;
		clutchStrength=35;
		enginePower=520;
		maxOmega=230;
		minOmega=50;
		peakTorque=2400;
		dampingRateFullThrottle=0.079999998;
		dampingRateZeroThrottleClutchEngaged=2;
		dampingRateZeroThrottleClutchDisengaged=0.34999999;
		torqueCurve[] = {
            { 0.00, 0.65 },      // Idle torque
            { 0.25, 0.90 },      // Low-end torque ramp
            { 0.50, 1.00 },      // Peak torque range (medium RPM)
            { 0.75, 0.95 },      // High RPM drop-off
            { 1.00, 0.75 }       // Redline
		};
		changeGearMinEffectivity[]={0.5,0.15000001,0.97000003,0.97000003,0.97000003,0.97000003,0.97000003,0.98500001};
		switchTime=0.1;
		latency=1.4;
		class Wheels
		{
			class L1
			{
				side="left";
				suspTravelDirection[]={-0.125,-1,0};
				boneName="wheel_1_1_damper";
				steering=1;
				center="wheel_1_1_center";
				boundary="wheel_1_1_bound";
				width="0.36";
				mass=187.5;
				MOI=60;
				dampingRate=0.1;
				dampingRateDamaged=1;
				dampingRateDestroyed=1000;
				maxBrakeTorque=45000;
				maxHandBrakeTorque=0;
				suspForceAppPointOffset="wheel_1_1_center";
				tireForceAppPointOffset="wheel_1_1_center";
				maxCompression=0.15000001;
				maxDroop=0.050000008;
				sprungMass=3100;
				springStrength=111090;
				springDamperRate=21275;
				longitudinalStiffnessPerUnitGravity=10000;
				latStiffX=25;
				latStiffY=180;
				frictionVsSlipGraph[]=
				{
					{0,1},
					{0.5,1},
					{1,1}
				};
			};
			class L2: L1
			{
				boneName="wheel_1_2_damper";
				steering=1;
				center="wheel_1_2_center";
				boundary="wheel_1_2_bound";
				suspForceAppPointOffset="wheel_1_2_center";
				tireForceAppPointOffset="wheel_1_2_center";
			};
			class L3: L1
			{
				boneName="wheel_1_3_damper";
				steering=0;
				center="wheel_1_3_center";
				boundary="wheel_1_3_bound";
				suspForceAppPointOffset="wheel_1_3_center";
				tireForceAppPointOffset="wheel_1_3_center";
				maxHandBrakeTorque=300000;
			};
			class R1: L1
			{
				side="right";
				suspTravelDirection[]={0.125,-1,0};
				boneName="wheel_2_1_damper";
				center="wheel_2_1_center";
				boundary="wheel_2_1_bound";
				suspForceAppPointOffset="wheel_2_1_center";
				tireForceAppPointOffset="wheel_2_1_center";
			};
			class R2: R1
			{
				boneName="wheel_2_2_damper";
				steering=1;
				center="wheel_2_2_center";
				boundary="wheel_2_2_bound";
				suspForceAppPointOffset="wheel_2_2_center";
				tireForceAppPointOffset="wheel_2_2_center";
			};
			class R3: R1
			{
				boneName="wheel_2_3_damper";
				steering=0;
				center="wheel_2_3_center";
				boundary="wheel_2_3_bound";
				suspForceAppPointOffset="wheel_2_3_center";
				tireForceAppPointOffset="wheel_2_3_center";
				maxHandBrakeTorque=300000;
			};
		};
		maxFordingDepth=2.3;
		class Exhausts
		{
			class Exhaust1
			{
				position="exhaust1_pos";
				direction="exhaust1_dir";
				effect="ExhaustsEffectAMV";
			};
			class Exhaust2
			{
				position="exhaust2_pos";
				direction="exhaust2_dir";
				effect="ExhaustsEffectAMV";
			};
		};
		class Reflectors
		{
			class LightCarHeadL01
			{
				color[]={1900,1800,1700};
				ambient[]={5,5,5};
				position="LightCarHeadL01";
				direction="LightCarHeadL01_end";
				hitpoint="Light_L";
				selection="Light_L";
				size=1;
				innerAngle=100;
				outerAngle=179;
				coneFadeCoef=10;
				intensity=1;
				useFlare=1;
				dayLight=0;
				flareSize=1;
				class Attenuation
				{
					start=0;
					constant=0;
					linear=1;
					quadratic=1;
					hardLimitStart=100;
					hardLimitEnd=200;
				};
			};
			class LightCarHeadR01: LightCarHeadL01
			{
				position="LightCarHeadR01";
				direction="LightCarHeadR01_end";
				hitpoint="Light_R";
				selection="Light_R";
			};
		};
		aggregateReflectors[]=
		{
			
			{
				"LightCarHeadL01",
				"LightCarHeadR01"
			}
		};
		driveOnComponent[]=
		{
			"wheel_1_1_damper_land",
			"wheel_1_2_damper_land",
			"wheel_1_3_damper_land",
			"wheel_2_1_damper_land",
			"wheel_2_2_damper_land",
			"wheel_2_3_damper_land"
		};
		maximumLoad=2000;
		attenuationEffectType="TankAttenuation";
		class RenderTargets
		{
		};
		slingLoadCargoMemoryPoints[]={};
		enableManualFire=0;
		class Damage
		{
			tex[]={};
			mat[]=
			{
				"TKE_Ext_APC\data\apc.rvmat",
				"TKE_Ext_Core_V\data\textures\damage.rvmat",
				"A3\Air_F_Gamma\Plane_Fighter_03\Data\Plane_Fighter_03_body_1_destruct.rvmat"
			};
		};
		class TextureSources
		{
			class Camo
			{
				displayName="885th-Camo";
				author="885TH Bloodpack Division";
				textures[]=
				{
					"885_Vehicles\textures\APC-IFV\885th_IFV_Black_co.paa"
				};
				factions[]={};
			};
		};
		textureList[]=
		{
			"885th-Camo",
			1
		};
		class AnimationSources: AnimationSources
		{
			class HitLFWheel
			{
				hitpoint="HitLFWheel";
				raw=1;
				source="Hit";
			};
			class HitLF2Wheel: HitLFWheel
			{
				hitpoint="HitLF2Wheel";
			};
			class HitLF3Wheel: HitLFWheel
			{
				hitpoint="HitLF3Wheel";
			};
			class HitRFWheel: HitLFWheel
			{
				hitpoint="HitRFWheel";
			};
			class HitRF2Wheel: HitLFWheel
			{
				hitpoint="HitRF2Wheel";
			};
			class HitRF3Wheel: HitLFWheel
			{
				hitpoint="HitRF3Wheel";
			};
		};
		animationList[]={};
		class UserActions: UserActions
		{
		};
		class EventHandlers: EventHandlers
		{
			init="if (local (_this select 0)) then { [(_this select 0), """", [], false] call BIS_fnc_initVehicle; };";
			fired="_this call (uinamespace getvariable 'BIS_fnc_effectFired');";
			killed="_this call (uinamespace getvariable 'BIS_fnc_effectKilled');";
		};
		ace_vehicle_damage_hullDetonationProb=0.2;
		ace_vehicle_damage_turretDetonationProb=0.2;
		ace_vehicle_damage_engineDetonationProb=0.2;
		ace_vehicle_damage_hullFireProb=0.30000001;
		ace_vehicle_damage_turretFireProb=0.2;
		ace_vehicle_damage_engineFireProb=0.5;
		ace_vehicle_damage_detonationDuringFireProb=0.30000001;
		ace_vehicle_damage_canHaveFireRing=0;
		ace_vehicle_damage_slatHitpoints[]={};
		ace_vehicle_damage_eraHitpoints[]={};
		ace_vehicle_damage_turret="";
		tf_RadioType="TFAR_anprc155";
		tf_hasLRradio=1;
		tf_isolatedAmount=0.80000001;
	};
	class 885th_Draco_Unarmed: 885th_Draco_BASE
	{
		scope=2;
		scopeCurator=2;
		author="885th Bloodpack Division + Luca";
		displayName="[885th] Draco APC";
		editorPreview="";
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytLogi";
		crew = "885th_Pilot";
		weapons[]=
		{
			"TruckHorn2",
			"SmokeLauncher"
		};
		magazines[]=
		{
			"SmokeLauncherMag"
		};
		smokeLauncherGrenadeCount=8;
		smokeLauncherVelocity=13;
		smokeLauncherOnTurret=0;
		smokeLauncherAngle=105;
		class Turrets
		{
			class CommanderOptics: CommanderOptics
			{
				body="obsTurret";
				gun="CommanderPeriscope";
				memoryPointGunnerOutOptics="commanderview";
				memoryPointGunnerOptics="commanderview";
				minElev=-10;
				maxElev=20;
				initElev=0;
				minTurn=-360;
				maxTurn=360;
				initTurn=0;
				minCamElev=-90;
				maxCamElev=90;
				weapons[]={};
				magazines[]={};
				soundServo[]=
				{
					"A3\Sounds_F\vehicles\soft\noises\servo_turret_MRAP01",
					0.17782794,
					1,
					10
				};
				soundServoVertical[]=
				{
					"A3\Sounds_F\vehicles\soft\noises\servo_turret_MRAP01",
					0.17782794,
					1,
					10
				};
				forceHideGunner=1;
				gunnerAction="driver_hemtt";
				gunnerInAction="Driver_APC_Wheeled_03_cannon_F_in";
				gunnerGetInAction="GetInLow";
				gunnerGetOutAction="GetOutLow";
				gunnerOpticsModel="\A3\weapons_f\reticle\Optics_Commander_02_F";
				gunnerOutOpticsModel="";
				gunnerOpticsEffect[]={};
				isPersonTurret=0;
				outGunnerMayFire=0;
				inGunnerMayFire=1;
				personTurretAction="vehicle_turnout_2";
				minOutElev=-45;
				maxOutElev=65;
				initOutElev=0;
				minOutTurn=-90;
				maxOutTurn=90;
				initOutTurn=0;
				gunnerForceOptics=1;
				class ViewGunner: ViewGunner
				{
				};
				class ViewOptics: ViewOptics
				{
					initAngleX=0;
					minAngleX=-30;
					maxAngleX=30;
					initAngleY=0;
					minAngleY=-100;
					maxAngleY=100;
					initFov=0.60000002;
					minFov=0.60000002;
					maxFov=0.60000002;
					visionMode[]=
					{
						"Normal",
						"NVG",
						"TI"
					};
					thermalMode[]={0,1};
				};
				class OpticsIn
				{
					class Wide: ViewOptics
					{
						initAngleX=0;
						minAngleX=-30;
						maxAngleX=30;
						initAngleY=0;
						minAngleY=-100;
						maxAngleY=100;
						initFov=0.60000002;
						minFov=0.60000002;
						maxFov=0.60000002;
						visionMode[]=
						{
							"Normal",
							"NVG",
							"TI"
						};
						thermalMode[]={0,1};
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_w_F.p3d";
						gunnerOpticsEffect[]={};
					};
					class Medium: Wide
					{
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_m_F.p3d";
						initFov=0.07;
						minFov=0.07;
						maxFov=0.07;
					};
					class Narrow: Wide
					{
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_n_F.p3d";
						initFov=0.028000001;
						minFov=0.028000001;
						maxFov=0.028000001;
					};
				};
				turretInfoType="RscOptics_MBT_01_commander";
				usePip=1;
				showCrewAim=1;
				startEngine=0;
				class HitPoints
				{
				};
				stabilizedInAxes=3;
				maxHorizontalRotSpeed=4;
				maxVerticalRotSpeed=4;
				gunnerHasFlares=0;
				viewGunnerInExternal=1;
			};
		};
	};
	class 885th_Draco_Autocannon: 885th_Draco_BASE
	{
		scope=2;
		scopeCurator=2;
		author="885th Bloodpack Division + Luca";
		displayName="[885th] Draco IFV";
		editorPreview="";
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytLogi";
		crew = "885th_Pilot";
		model="\TKE_Ext_APC\data\apc_a.p3d";
		class Reflectors
		{
			class LightCarHeadL01
			{
				color[]={1900,1800,1700};
				ambient[]={5,5,5};
				position="LightCarHeadL01";
				direction="LightCarHeadL01_end";
				hitpoint="Light_L";
				selection="Light_L";
				size=1;
				innerAngle=100;
				outerAngle=179;
				coneFadeCoef=10;
				intensity=1;
				useFlare=1;
				dayLight=0;
				flareSize=1;
				class Attenuation
				{
					start=0;
					constant=0;
					linear=1;
					quadratic=1;
					hardLimitStart=100;
					hardLimitEnd=200;
				};
			};
			class LightCarHeadR01: LightCarHeadL01
			{
				position="LightCarHeadR01";
				direction="LightCarHeadR01_end";
				hitpoint="Light_R";
				selection="Light_R";
			};
			class LightCarHeadL01_T: LightCarHeadL01
			{
				position="LightCarHeadL01_T";
				direction="LightCarHeadL01_end_T";
				hitpoint="Light_L_T";
				selection="Light_L_T";
				innerAngle=60;
				outerAngle=100;
				class Attenuation
				{
					start=0;
					constant=0;
					linear=1;
					quadratic=1;
					hardLimitStart=150;
					hardLimitEnd=300;
				};
			};
			class LightCarHeadR01_T: LightCarHeadL01_T
			{
				position="LightCarHeadR01_T";
				direction="LightCarHeadR01_end_T";
				hitpoint="Light_R_T";
				selection="Light_R_T";
			};
		};
		smokeLauncherGrenadeCount=8;
		smokeLauncherVelocity=13;
		smokeLauncherOnTurret=1;
		smokeLauncherAngle=125;
		enableManualFire=1;
		class Turrets: Turrets
		{
			class MainTurret: MainTurret
			{
				class Turrets: Turrets
				{
					class CommanderOptics: CommanderOptics
					{
						body="obsTurret";
						gun="CommanderPeriscope";
						memoryPointGunnerOutOptics="commanderview";
						memoryPointGunnerOptics="commanderview";
						minElev=-10;
						maxElev=20;
						initElev=0;
						minTurn=-360;
						maxTurn=360;
						initTurn=0;
						minCamElev=-90;
						maxCamElev=90;
						weapons[]=
						{
							"SmokeLauncher"
						};
						magazines[]=
						{
							"SmokeLauncherMag",
							"SmokeLauncherMag"
						};
						soundServo[]=
						{
							"A3\Sounds_F\vehicles\soft\noises\servo_turret_MRAP01",
							0.17782794,
							1,
							10
						};
						soundServoVertical[]=
						{
							"A3\Sounds_F\vehicles\soft\noises\servo_turret_MRAP01",
							0.17782794,
							1,
							10
						};
						forceHideGunner=1;
						gunnerAction="driver_hemtt";
						gunnerInAction="Driver_APC_Wheeled_03_cannon_F_in";
						gunnerGetInAction="GetInLow";
						gunnerGetOutAction="GetOutLow";
						gunnerOpticsModel="\A3\weapons_f\reticle\Optics_Commander_02_F";
						gunnerOutOpticsModel="";
						gunnerOpticsEffect[]={};
						isPersonTurret=0;
						outGunnerMayFire=0;
						inGunnerMayFire=1;
						personTurretAction="vehicle_turnout_2";
						minOutElev=-45;
						maxOutElev=65;
						initOutElev=0;
						minOutTurn=-90;
						maxOutTurn=90;
						initOutTurn=0;
						gunnerForceOptics=1;
						class ViewGunner: ViewGunner
						{
						};
						class ViewOptics: ViewOptics
						{
							initAngleX=0;
							minAngleX=-30;
							maxAngleX=30;
							initAngleY=0;
							minAngleY=-100;
							maxAngleY=100;
							initFov=0.60000002;
							minFov=0.60000002;
							maxFov=0.60000002;
							visionMode[]=
							{
								"Normal",
								"NVG",
								"TI"
							};
							thermalMode[]={0,1};
						};
						class OpticsIn
						{
							class Wide: ViewOptics
							{
								initAngleX=0;
								minAngleX=-30;
								maxAngleX=30;
								initAngleY=0;
								minAngleY=-100;
								maxAngleY=100;
								initFov=0.60000002;
								minFov=0.60000002;
								maxFov=0.60000002;
								visionMode[]=
								{
									"Normal",
									"NVG",
									"TI"
								};
								thermalMode[]={0,1};
								gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_w_F.p3d";
								gunnerOpticsEffect[]={};
							};
							class Medium: Wide
							{
								gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_m_F.p3d";
								initFov=0.07;
								minFov=0.07;
								maxFov=0.07;
							};
							class Narrow: Wide
							{
								gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Commander_01_n_F.p3d";
								initFov=0.028000001;
								minFov=0.028000001;
								maxFov=0.028000001;
							};
						};
						turretInfoType="RscOptics_MBT_01_commander";
						usePip=1;
						showCrewAim=1;
						startEngine=0;
						class HitPoints
						{
						};
						stabilizedInAxes=3;
						maxHorizontalRotSpeed=4;
						maxVerticalRotSpeed=4;
						gunnerHasFlares=0;
						viewGunnerInExternal=1;
					};
				};
				body="mainTurret";
				gun="mainGun";
				gunBeg="usti hlavne";
				gunEnd="konec hlavne";
				weapons[]=
				{
					"885th_IFV_Cannon",
					"885th_IFV_Coaxial"
				};
				magazines[]=
				{
					"885th_IFV_HEAT_Mag",
					"885th_IFV_HEAT_Mag",
					"885th_IFV_HEAT_Mag",
					"885th_IFV_HEAT_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag"
				};
				gunnerForceOptics=1;
				memoryPointGun="usti hlavne1";
				selectionFireAnim="zasleh";
				maxHorizontalRotSpeed=1;
				maxVerticalRotSpeed=1.2;
				soundServo[]=
				{
					"A3\Sounds_F\vehicles\armor\APC\noises\servo_APC_gunner",
					0.39810699,
					1,
					30
				};
				soundServoVertical[]=
				{
					"A3\Sounds_F\vehicles\armor\APC\noises\servo_APC_gunner_vertical",
					0.39810699,
					1,
					30
				};
				gunnerAction="driver_hemtt";
				gunnerInAction="Driver_APC_Wheeled_03_cannon_F_in";
				forceHideGunner=1;
				gunnerGetInAction="GetInLow";
				gunnerGetOutAction="GetOutLow";
				viewGunnerInExternal=1;
				castGunnerShadow=1;
				stabilizedInAxes=3;
				memoryPointGunnerOptics="gunnerview";
				gunnerOpticsModel="\A3\weapons_f\reticle\Optics_Gunner_02_F";
				discreteDistance[]={100,200,300,400,500,600,700,800,900,1000,1100,1200,1300,1400,1500,1600,1700,1800,1900,2000,2100,2200,2300,2400,2500,2600,2700,2800,2900,3000};
				discreteDistanceInitIndex=2;
				turretInfoType="RscOptics_APC_Wheeled_01_gunner";
				usePip=0;
				minElev=-10;
				maxElev=55;
				initElev=0;
				minTurn=-360;
				maxTurn=360;
				initTurn=0;
				isPersonTurret=0;
				personTurretAction="vehicle_turnout_1";
				class OpticsIn
				{
					class Wide: ViewOptics
					{
						initAngleX=0;
						minAngleX=-30;
						maxAngleX=30;
						initAngleY=0;
						minAngleY=-100;
						maxAngleY=100;
						initFov=0.5;
						minFov=0.5;
						maxFov=0.5;
						visionMode[]=
						{
							"Normal",
							"NVG",
							"TI"
						};
						thermalMode[]={0,1};
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Gunner_APC_01_w_F.p3d";
						gunnerOpticsEffect[]={};
					};
					class Medium: Wide
					{
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Gunner_APC_01_m_F.p3d";
						initFov=0.07;
						minFov=0.07;
						maxFov=0.07;
					};
					class Narrow: Wide
					{
						gunnerOpticsModel="\A3\Weapons_F\Reticle\Optics_Gunner_APC_01_n_F.p3d";
						initFov=0.028000001;
						minFov=0.028000001;
						maxFov=0.028000001;
					};
				};
				class ViewOptics: ViewOptics
				{
					initAngleX=0;
					minAngleX=-30;
					maxAngleX=30;
					initAngleY=0;
					minAngleY=-100;
					maxAngleY=100;
					initFov=0.5;
					minFov=0.5;
					maxFov=0.5;
					visionMode[]=
					{
						"Normal",
						"NVG"
					};
					thermalMode[]={0,1};
				};
				class ViewGunner: ViewOptics
				{
					initAngleX=0;
					minAngleX=-30;
					maxAngleX=15;
					initAngleY=0;
					minAngleY=-100;
					maxAngleY=100;
					minFov=0.25;
					maxFov=1.25;
					initFov=0.75;
					visionMode[]={};
				};
				class HitPoints: HitPoints
				{
					class HitTurret: HitTurret
					{
						armor="2*(19+2*19+19)/((18+2*9+9) + (19+2*19+19))";
						name="vez";
						visual="OtocVez";
					};
					class HitGun: HitGun
					{
						armor="4*100/((18+2*9+9) + (19+2*19+19))";
						name="zbranVelitele";
						visual="OtocHlaven";
					};
				};
				gunnerDoor="";
			};
		};
		class AnimationSources: AnimationSources
		{
			class muzzle_rot1
			{
				source="ammorandom";
				weapon="TKE_Ext_MG_Coax";
			};
			class recoil_source
			{
				source="reload";
				weapon="TKE_Ext_Autocannon_30mm";
			};
		};
	};


	class NewTurret;
	class Optics_Armored;
	class Optics_Gunner_APC_01 : Optics_Armored
	{
		class Wide;
		class Medium;
		class Narrow;
	};
	class 3AS_ITT_Base;
	class 885th_ITT_Base : 3AS_ITT_Base
	{
		scope = 1;
		scopeCurator = 1;
	};
	class 885th_ITT : 885th_ITT_Base
	{
		ace_cargo_hasCargo = 1;
		ace_cargo_space = 8;
		attendant = 1;
		scope = 2;
		scopeCurator = 2;
		displayname = "[885th] ITT";
		author = "3rd Army Studios + 885th Bloodpack Div";
		side = 1;
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytLogi";
		crew = "885th_Pilot";
		cost = 800;
		hiddenSelections[] = {"camo1", "camo2", "camo3", "camo4", "camo5", "camo6", "camo7"};
		hiddenSelectionsTextures[] = {"885_Vehicles\textures\ITT\885_ITT_CO.paa", "3as\3as_itt\data\glass_co.paa", "3as\3as_itt\data\itt_int_back_co.paa", "3as\3as_itt\data\itt_door_co.paa", "3as\3as_itt\data\itt_int_front_co.paa", "3as\3as_itt\data\itt_emiss_co.paa", "3as\3as_itt\data\itt_turret_co.paa"};
		editorPreview = "3AS\3as_ITT\data\ui\ITT_Side_ca.paa";
	};
	class 3AS_PX10_REP_R3;
	class 885th_Reaver_Base: 3AS_PX10_REP_R3
	{
		
		scope=1;
		scopeCurator=1;
		author="885th Bloodpack Division";
		displayName="[885th] Reaver BASE";
		side=1;
		faction = "885th_Faction";
		crew = "885th_Pilot";
		fuelCapacity=100;
		brakeIdleSpeed=2.78;
		maxSpeed=100;
		cost=2500000;
		threat[]={0.80000001,1,0.30000001};
		icon="3as\3AS_Rebel_Armor\PX10_Cav\data\ui\px10cav_top_ca.paa";
		picture="3as\3AS_Rebel_Armor\PX10_Cav\data\ui\px10cav_side_ca.paa";
		memoryPointTaskMarker="TaskMarker_1_pos";
		armor=150;
		armorStructural=7;
		crewExplosionProtection=0.99989998;
		damageResistance=0.0054700002;
		crewVulnerable=0;
		epeImpulseDamageCoef=18;
		ace_cookoff_probability=0.5;
		class HitPoints: HitPoints
		{
			class HitHull: HitHull
			{
				armor=5.0;
				material=-1;
				name="telo";
				visual="zbytek";
				passThrough=1;
				minimalHit=0.2;
				explosionShielding=0.4;
				radius=0.12;
			};
			class HitEngine: HitEngine
			{
				armor=0.75;
				material=-1;
				name="motor";
				convexComponent="Hit_engine";
				passThrough=0.2;
				minimalHit=0.23999999;
				explosionShielding=0.3;
				radius=0.33000001;
			};
			class HitLTrack: HitLTrack
			{
				armor=1.0;
				material=-1;
				name="pas_L";
				passThrough=0;
				minimalHit=0.079999998;
				explosionShielding=1.4400001;
				radius=0.30000001;
			};
			class HitRTrack: HitRTrack
			{
				armor=1.0;
				material=-1;
				name="pas_P";
				convexComponent="Hit_Fuel";
				passThrough=0;
				minimalHit=0.079999998;
				explosionShielding=1.4400001;
				radius=0.30000001;
			};
			class HitFuel: HitFuel
			{
				armor=2.0;
				material=-1;
				name="palivo";
				passThrough=0.1;
				minimalHit=0.1;
				explosionShielding=0.7;
				radius=0.25;
			};
		};
		class CargoTurret;
		class Turrets: Turrets
		{
			class MainTurret: MainTurret
			{
				class ViewGunner;
				class Turrets
				{
				};
				memoryPointGun="usti hlavne";
				gunBeg="usti hlavne";
				gunEnd="konec hlavne";
				weapons[]=
				{
					"885th_IFV_Coaxial",
					"SmokeLauncher"
				};
				magazines[]=
				{
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"885th_IFV_AP_Mag",
					"SmokeLauncherMag",
					"SmokeLauncherMag"
				};
				animationSourceBody="Mainturret";
				animationSourceGun="MainGun";
				body="Mainturret";
				gun="MainGun";
				minElev=-10;
				maxElev=20;
				initElev=0;
				maxTurn=360;
				minTurn=-360;
				initTurn=0;
				soundServo[]=
				{
					"A3\Sounds_F\vehicles\armor\noises\servo_best",
					"db-40",
					1,
					50
				};
				soundServoVertical[]=
				{
					"A3\Sounds_F\vehicles\armor\noises\servo_armor_gunner_vertical",
					0.56234133,
					1,
					50
				};
				startEngine=0;
				stabilizedInAxes=3;
				minOutElev=0;
				maxOutElev=0;
				initOutElev=0;
				minOutTurn=0;
				maxOutTurn=0;
				initOutTurn=0;
				turretInfoType="RscWeaponRangeZeroing";
				discreteDistance[]={100,200,300,400,500,600,700,800,900,1000,1100,1200,1300,1400,1500};
				selectionFireAnim="zasleh";
				discreteDistanceInitIndex=5;
				memoryPointGunnerOptics="gunnerview";
				gunnerOutOpticsModel="";
				gunnerOutOpticsEffect[]={};
				gunnerOpticsEffect[]={};
				gunnerForceOptics=0;
				visionMode[]=
				{
					"Normal"
				};
				thermalMode[]={};
				class OpticsIn: Optics_Gunner_APC_01
				{
					class Wide: Wide
					{
						initFov = 0.25;
						minFov = 0.25;
						maxFov = 0.25;
						visionMode[]= {"Normal", "NVG", "Ti"};
						thermalMode[] = {0, 1}; // WHOT and BHOT
        				gunnerOpticsModel = "\A3\weapons_f\reticle\Optics_Gunner_02_F";
					};
					class Medium: Medium
					{
						initFov = 0.05;
        				minFov = 0.05;
        				maxFov = 0.05;
        				visionMode[] = {"Normal", "NVG", "Ti"};
        				thermalMode[] = {0, 1};
        				gunnerOpticsModel = "\A3\weapons_f\reticle\Optics_Gunner_02_F";
					};
					class Narrow: Narrow
					{
						initFov = 0.0125;
        				minFov = 0.0125;
        				maxFov = 0.0125;
        				visionMode[] = {"Normal", "NVG", "Ti"};
        				thermalMode[] = {0, 1};
        				gunnerOpticsModel = "\A3\weapons_f\reticle\Optics_Gunner_02_F";
					};
				};
				class Components: Components
				{
					class VehicleSystemsDisplayManagerLeft: VehicleSystemsTemplateLeftGunner
					{
						defaultDisplay="EmptyDisplay";
						class components: components
						{
							class EmptyDisplay
							{
								componentType="EmptyDisplayComponent";
							};
							class MinimapDisplay
							{
								componentType="MinimapDisplayComponent";
								resource="RscCustomInfoMiniMap";
							};
							class UAVDisplay
							{
								componentType="UAVFeedDisplayComponent";
							};
							class SensorDisplay
							{
								componentType="SensorsDisplayComponent";
								range[]={800,400,200,1600};
								resource="RscCustomInfoSensors";
							};
						};
					};
					class VehicleSystemsDisplayManagerRight: VehicleSystemsTemplateRightGunner
					{
						defaultDisplay="EmptyDisplay";
						class components: components
						{
							class EmptyDisplay
							{
								componentType="EmptyDisplayComponent";
							};
							class MinimapDisplay
							{
								componentType="MinimapDisplayComponent";
								resource="RscCustomInfoMiniMap";
							};
							class UAVDisplay
							{
								componentType="UAVFeedDisplayComponent";
							};
							class SensorDisplay
							{
								componentType="SensorsDisplayComponent";
								range[]={800,400,200,1600};
								resource="RscCustomInfoSensors";
							};
						};
					};
				};
				usepip=2;
				gunnerAction="gunner_01_VTOL_01_armed";
				forceHideGunner=1;
				outGunnerMayFire=1;
				gunnerInAction="PX10_Gunner";
				gunnerRightHandAnimName="";
				gunnerLeftHandAnimName="";
				gunnerFireAlsoInInternalCamera=1;
				gunnerOutFireAlsoInInternalCamera=1;
				proxyIndex=1;
				viewGunnerInExternal=0;
				gunnerName="Gunner";
				proxytype="CPGunner";
				isPersonTurret=0;
				inGunnerMayFire=1;
				class HitPoints
				{
					class HitTurret
					{
						armor=0.80000001;
						material=-1;
						name="mainturret_hit";
						visual="vez";
						passThrough=0;
						minimalHit=0.02;
						explosionShielding=1;
						radius=0.15000001;
					};
					class HitGun
					{
						armor=0.75;
						material=-1;
						name="maingun_hit";
						visual="";
						passThrough=0;
						minimalHit=0;
						explosionShielding=1;
						radius=0.15000001;
					};
				};
			};
			class CargoTurret_01: CargoTurret
			{
				gunnerAction="vehicle_coshooter_1";
				canHideGunner=0;
				gunnerCompartments="Compartment2";
				memoryPointsGetInGunner="pos cargo";
				memoryPointsGetInGunnerDir="pos cargo dir";
				gunnerName="Exterior Gunner (Right 1)";
				proxyIndex=5;
				soundAttenuationTurret="HeliAttenuationGunner";
				isPersonTurret=1;
				ejectDeadGunner=1;
				class dynamicViewLimits
				{
					CargoTurret_04[]={-65,95};
				};
				playerPosition=4;
				gunnerGetInAction="GetInHeli_Light_01bench";
			};
			class CargoTurret_02: CargoTurret_01
			{
				gunnerAction="vehicle_coshooter_1";
				gunnerCompartments="Compartment2";
				memoryPointsGetInGunner="pos cargo";
				memoryPointsGetInGunnerDir="pos cargo dir";
				gunnerName="Exterior Gunner (Left 1)";
				proxyIndex=6;
				class dynamicViewLimits
				{
					CargoTurret_03[]={-65,95};
				};
			};
			class CargoTurret_03: CargoTurret_02
			{
				gunnerAction="passenger_inside_3";
				gunnerCompartments="Compartment2";
				gunnerName="Exterior Gunner (Left 2)";
				memoryPointsGetInGunner="pos cargo";
				memoryPointsGetInGunnerDir="pos cargo dir";
				proxyIndex=7;
				class dynamicViewLimits
				{
					CargoTurret_02[]={-95,65};
				};
			};
			class CargoTurret_04: CargoTurret_01
			{
				gunnerAction="passenger_inside_3";
				gunnerCompartments="Compartment2";
				gunnerName="Exterior Gunner (Right 2)";
				memoryPointsGetInGunner="pos cargo";
				memoryPointsGetInGunnerDir="pos cargo dir";
				proxyIndex=8;
				class dynamicViewLimits
				{
					CargoTurret_01[]={-95,65};
				};
			};
		};
		smokeLauncherGrenadeCount=8;
		smokeLauncherVelocity=14;
		smokeLauncherOnTurret=1;
		smokeLauncherAngle=120;
		class Components: Components
		{
			class VehicleSystemsDisplayManagerLeft: VehicleSystemsTemplateLeftDriver
			{
				defaultDisplay="EmptyDisplay";
				class components
				{
					class EmptyDisplay
					{
						componentType="EmptyDisplayComponent";
					};
					class MinimapDisplay
					{
						componentType="MinimapDisplayComponent";
						resource="RscCustomInfoMiniMap";
					};
					class UAVDisplay
					{
						componentType="UAVFeedDisplayComponent";
					};
					class SensorDisplay
					{
						componentType="SensorsDisplayComponent";
						range[]={800,400,200,1600};
						resource="RscCustomInfoSensors";
					};
				};
			};
			class VehicleSystemsDisplayManagerRight: VehicleSystemsTemplateRightDriver
			{
				defaultDisplay="EmptyDisplay";
				class components
				{
					class EmptyDisplay
					{
						componentType="EmptyDisplayComponent";
					};
					class MinimapDisplay
					{
						componentType="MinimapDisplayComponent";
						resource="RscCustomInfoMiniMap";
					};
					class UAVDisplay
					{
						componentType="UAVFeedDisplayComponent";
					};
					class SensorDisplay
					{
						componentType="SensorsDisplayComponent";
						range[]={800,400,200,1600};
						resource="RscCustomInfoSensors";
					};
				};
			};
			class SensorsManagerComponent
			{
				class Components
				{
					class DataLinkSensorComponent: SensorTemplateDataLink
					{
					};
					class ManSensorComponent: SensorTemplateMan
					{
						maxTrackableSpeed=15;
						angleRangeHorizontal=51;
						angleRangeVertical=37;
						animDirection="mainGun";
						aimDown=-0.5;
					};
					class IRSensorComponent: SensorTemplateIR
					{
						class AirTarget
						{
							minRange=0;
							maxRange=500;
							objectDistanceLimitCoef=-1;
							viewDistanceLimitCoef=1;
						};
						class GroundTarget
						{
							minRange=0;
							maxRange=250;
							objectDistanceLimitCoef=1;
							viewDistanceLimitCoef=1;
						};
						maxTrackableSpeed=35;
						angleRangeHorizontal=51;
						angleRangeVertical=37;
						animDirection="mainGun";
						aimDown=-0.5;
					};
					class VisualSensorComponent: SensorTemplateVisual
					{
						class AirTarget
						{
							minRange=0;
							maxRange=1000;
							objectDistanceLimitCoef=-1;
							viewDistanceLimitCoef=1;
						};
						class GroundTarget
						{
							minRange=0;
							maxRange=500;
							objectDistanceLimitCoef=1;
							viewDistanceLimitCoef=1;
						};
						maxTrackableSpeed=35;
						angleRangeHorizontal=90;
						angleRangeVertical=90;
						animDirection="mainGun";
						aimDown=-0.5;
					};
				};
			};
		};
		class Exhausts
		{
			class Exhaust_1
			{
				position="Exhaust_1_pos";
				direction="Exhaust_1_dir";
				effect="ExhaustsEffectHeliBig";
			};
			class Exhaust_2
			{
				position="Exhaust_2_pos";
				direction="Exhaust_2_dir";
				effect="ExhaustsEffectHeliBig";
			};
		};
		class Eventhandlers: Eventhandlers
		{
			// Second part: knock down trees/bushes while driving (runs on every machine, acts where the Reaver is local)
			postInit="if (local (_this select 0)) then { [(_this select 0), """", [], false] call BIS_fnc_initVehicle; }; [(_this select 0)] execVM '\885_Vehicles\scripts\reaver_bulldoze.sqf';";
		};
		class AnimationSources: AnimationSources
		{
			class Muzzle_flash
			{
				source="ammorandom";
				weapon="3AS_MK4ES_Medium_Cannon";
			};
			class HideAttachmentDozer
			{
				displayName="Hide Bulldozer";
				author="$STR_3AS_Studio";
				source="HideAttachmentDozer";
				initPhase=1;
				mass=-150;
			};
			class HideAttachmentFuel
			{
				displayName="Hide Fuel";
				author="$STR_3AS_Studio";
				source="user";
				initPhase=1;
				mass=-50;
				animPeriod=0.001;
				lockCargoAnimationPhase=0;
				lockCargo[]={4,5,6,7};
				onPhaseChanged="_this call TAS_fnc_handleRefuel;";
			};
			class HideAttachmentPlate
			{
				displayName="Hide Plate Armor";
				author="$STR_3AS_Studio";
				source="HideAttachmentPlate";
				initPhase=1;
				mass=-100;
			};
			class HideAttachmentRepair
			{
				displayName="Hide Repair Kit";
				author="$STR_3AS_Studio";
				source="HideAttachmentRepair";
				initPhase=1;
				lockCargoAnimationPhase=0;
				lockCargo[]={4,5,6,7};
				mass=-250;
				onPhaseChanged="_this call TAS_fnc_handleRepair;_this call TAS_fnc_handleRearm;";
			};
			class Moveplow
			{
				source="user";
				animPeriod=3;
				initPhase=0;
				soundPosition="plow_sound";
				sound="PlowSound";
			};
		};
		animationList[]=
		{
			"HideAttachmentDozer",
			0,
			"HideAttachmentFuel",
			0,
			"HideAttachmentPlate",
			1,
			"HideAttachmentRepair",
			0
		};
		ace_repair_canRepair=1;
		ace_repair_spareTracks=2;
		ace_repair_spareWheels=4;
		ace_rearm_defaultSupply=2000;
		ace_cargo_space=20;
		ace_refuel_fuelCargo=5000;
		ace_refuel_hooks[]=
		{
			{0.5,-3,-0.5},
			{-0.40000001,-3,-0.75}
		};
	};
	class CfgFunctions
	{
		class TAS
		{
			class PX10Fncs
			{
				file="\3as\3AS_Rebel_Armor\PX10_Cav\functions";
				class handleRearm
				{
				};
				class handleRefuel
				{
				};
				class handleRepair
				{
				};
			};
		};
	};
	class 885th_Reaver: 885th_Reaver_Base
	{
		scope=2;
		scopeCurator=2;
		author="885th Bloodpack Division";
		displayName="[885th] Reaver Techincal";
		side=1;
		editorPreview="";
		faction = "885th_Faction";
		editorSubcategory = "Sub885thKraytLogi";
		crew = "885th_Pilot";
		hiddenSelections[]=
		{
			"Camo",
			"camo2",
			"camo3",
			"camo_Fuel",
			"camo_repair"
		};
		hiddenSelectionsTextures[]=
		{
			"885_Vehicles\textures\REAVER\885th_Reaver_Hull_co.paa",
			"3as\3as_rebel_armor\px10_cav\textures\px10cavintback_co.paa",
			"3as\3as_rebel_armor\px10_cav\textures\px10cavintfront_co.paa",
			"885_Vehicles\textures\REAVER\885th_Reaver_Fuel_co.paa",
			"885_Vehicles\textures\REAVER\885th_Reaver_Crane_co.paa"
		};
	};
};

// ---------------------------------------------------------------------------
// LAAT jump light (RED stand by / GREEN dismount), see scripts\jumplight\
// ---------------------------------------------------------------------------
class CfgFunctions
{
	class BPD
	{
		tag = "BPD";
		class JumpLight
		{
			file = "885_Vehicles\scripts\jumplight";
			class jumpLightSet {};
			class jumpLightCanUse {};
			class jumpLightClient { postInit = 1; };
		};
		class ATRTRack
		{
			file = "885_Vehicles\scripts\atrtrack";
			class atrtRackSlots {};
			class atrtRackCan {};
			class atrtRackLoad {};
			class atrtRackAttach {};
			class atrtRackRelease {};
			class atrtRackDrop {};
		};
	};
};

class RscTitles
{
	class BPD_JumpLight_Indicator
	{
		idd = -1;
		movingEnable = 0;
		fadeIn = 0;
		fadeOut = 0;
		duration = 1e+011;
		onLoad = "uiNamespace setVariable ['BPD_JumpLight_Indicator', _this select 0]";
		onUnload = "uiNamespace setVariable ['BPD_JumpLight_Indicator', displayNull]";
		class Controls
		{
			// Top-centre banner, below the Clone HUD's top-centre readouts
			class Banner
			{
				type = 0;
				idc = 77010;
				style = 2;
				x = "0.4 * safezoneW + safezoneX";
				y = "0.17 * safezoneH + safezoneY";
				w = "0.2 * safezoneW";
				h = "0.035 * safezoneH";
				font = "RobotoCondensedBold";
				sizeEx = "0.028 * safezoneH";
				colorText[] = {1, 1, 1, 1};
				colorBackground[] = {0, 0, 0, 0.6};
				text = "";
				shadow = 1;
				fixedWidth = 0;
				lineSpacing = 1;
			};
		};
	};
};

// --- ARC-170 deflector shields / power routing / engine boost (scripts\arc170) ---
// Restored: this block was dropped when the ARC-170 and LAAT jump light branches
// were merged (both appended here). Without it no arc170 script ever runs.
class Extended_PreInit_EventHandlers
{
	class 885th_ARC170_PreInit
	{
		init = "call compile preprocessFileLineNumbers '\885_Vehicles\scripts\arc170\XEH_preInit.sqf'";
	};
};
class Extended_PostInit_EventHandlers
{
	class 885th_ARC170_PostInit
	{
		init = "call compile preprocessFileLineNumbers '\885_Vehicles\scripts\arc170\XEH_postInit.sqf'";
	};
};
class Extended_Init_EventHandlers
{
	class 885th_ARC170
	{
		class 885th_ARC170_Shields
		{
			init = "[_this select 0] call BPD_fnc_arcInit";
		};
	};
	class 885th_VWING
	{
		class 885th_VWING_Repair
		{
			init = "[_this select 0] call BPD_fnc_vwingInit";
		};
	};
};
// AI pilots: the vanilla hit handler's AI eject goes through the disabled
// Buzzard seat, so eject them here instead once the jet is badly damaged.
class Extended_Hit_EventHandlers
{
	class 885th_VWING
	{
		class 885th_VWING_AIEject
		{
			hit = "params ['_v']; private _d = driver _v; if (local _v && {alive _v} && {damage _v >= 0.75} && {alive _d} && {!isPlayer _d} && {speed _v > 1} && {!(_v getVariable ['BPD_vwing_aiEjected', false])}) then { _v setVariable ['BPD_vwing_aiEjected', true]; [_v, _d] call BPD_fnc_vwingEject; };";
		};
	};
};
// V-wing swarm missiles: every shot is a twin launch, left + right wing at once
class Extended_Fired_EventHandlers
{
	class 885th_VWING
	{
		class 885th_VWING_SwarmTwin
		{
			fired = "_this call BPD_fnc_vwingSwarmTwin;";
		};
	};
};
