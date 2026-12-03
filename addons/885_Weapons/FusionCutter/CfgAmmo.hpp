// 885th Fusion Cutter - included inside class CfgAmmo in config.cpp
// The "beam" is a harmless dummy round: the Fired handler deletes it on the spot and does the work in script.
class 3AS_FusionCutter_Ammo;
class 885th_FusionCutter_Beam: 3AS_FusionCutter_Ammo
{
	hit = 0;
	indirectHit = 0;
	indirectHitRange = 0;
	explosive = 0;
	caliber = 0;
	timeToLive = 0.1;
	typicalSpeed = 60;
	ACE_caliber = 0;
	ACE_bulletMass = 0;
};
