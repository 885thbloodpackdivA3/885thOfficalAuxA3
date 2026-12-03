// 885th Fusion Cutter - included inside class CfgWeapons in config.cpp
// Uses the 3AS fusion cutter model, sound and muzzle sparks, but none of its scripting:
//  - one muzzle, four fire modes (F to switch), all running off one self-charging cell
//  - the shot is a dummy; Extended_FiredBIS (config.cpp) calls BPD_fnc_fusionFired
class 3AS_FusionCutter_F;
class 885th_FusionCutter_F: 3AS_FusionCutter_F
{
	author = "885th Bloodpack Division (model: 3rd Army Studios)";
	scope = 2;
	scopeArsenal = 2;
	displayName = "[885th] Fusion Cutter";
	descriptionShort = "Rechargeable fusion cutter.<br/>F: Repair / Weld-Cut Door / Splice / Salvage Wreck.<br/>Hold fire on a vehicle to repair it.";
	magazines[] = {"885th_FusionCutter_Cell"};
	magazineWell[] = {};
	muzzles[] = {"this"};
	reloadAction = "";
	modes[] = {"BPD_Repair", "BPD_Door", "BPD_Splice", "BPD_Dewreck"};

	// 3AS hooks its own script here; replace the whole class so it never runs.
	class EventHandlers {};

	class BPD_Repair: Mode_FullAuto
	{
		displayName = "Repair";
		textureType = "fullAuto";
		autoFire = 1;
		reloadTime = 0.25;		// 4 pulses a second, 1% cell each
		dispersion = 0;
		recoil = "Empty";
		recoilProne = "Empty";
		minRange = 0;
		minRangeProbab = 0.01;
		midRange = 1;
		midRangeProbab = 0.01;
		maxRange = 2;
		maxRangeProbab = 0.01;
		aiRateOfFire = 0;
		showToPlayer = 1;
		soundContinuous = 0;
		soundBurst = 0;
		sounds[] = {"StandardSound", "SilencedSound"};
		class BaseSoundModeType;
		class StandardSound: BaseSoundModeType
		{
			soundSetShot[] = {"3as_FusionCutter_SoundSet"};
		};
		class SilencedSound: BaseSoundModeType
		{
			soundSetShot[] = {"3as_FusionCutter_SoundSet"};
		};
	};
	class BPD_Door: BPD_Repair
	{
		displayName = "Weld / Cut Door";
		textureType = "semi";
		autoFire = 0;
		reloadTime = 1;
	};
	class BPD_Splice: BPD_Door
	{
		displayName = "Splice";
	};
	class BPD_Dewreck: BPD_Door
	{
		displayName = "Salvage Wreck";
	};

	ace_overheating_mrbs = 10000000;
	ace_overheating_dispersion = 0;
	ace_overheating_slowdownFactor = 0;
	ace_overheating_allowSwapBarrel = 0;
};
