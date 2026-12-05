// LAAT/i sensors. #included inside "class Components: Components" of each 885th LAAT/i.
//
// Why: 3AS ships the LAAT/i with IR and Visual sensors set to minRange = maxRange = 0,
// so the LAAT can't detect anything by itself. Its only own sensor is the active radar,
// which is off until the pilot turns it on. So the AGMs (3AS Torrent = vanilla Skalpel
// seeker, FIR Mavericks) could only lock targets that SOMEONE ELSE supplied: a ground
// laser spot, or a datalink report from another vehicle. That is the "needs another
// party / not consistent" bug.
//
// Fix: real IR + Visual ranges, a wide forward/downward cone (no "mainGun" anim, which
// the pilot doesn't control), and a datalink sensor. Radar values are kept as 3AS has them.
class SensorsManagerComponent
{
	class Components
	{
		class IRSensorComponent: SensorTemplateIR
		{
			class AirTarget { minRange=0; maxRange=5000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
			class GroundTarget { minRange=0; maxRange=4000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1; };
			maxTrackableSpeed=150;
			angleRangeHorizontal=120;
			angleRangeVertical=90;
			aimDown=20;
			animDirection="";
			typeRecognitionDistance=2000;
			maxFogSeeThrough=0.995;
		};
		class VisualSensorComponent: SensorTemplateVisual
		{
			class AirTarget { minRange=0; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1; };
			class GroundTarget { minRange=0; maxRange=3000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1; };
			maxTrackableSpeed=150;
			angleRangeHorizontal=120;
			angleRangeVertical=90;
			aimDown=20;
			animDirection="";
			typeRecognitionDistance=1500;
		};
		class ActiveRadarSensorComponent: SensorTemplateActiveRadar
		{
			class AirTarget { minRange=5000; maxRange=5000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
			class GroundTarget { minRange=4000; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1; };
			maxTrackableSpeed=125;
			angleRangeHorizontal=180;
			angleRangeVertical=90;
			groundNoiseDistanceCoef=-1;
			maxGroundNoiseDistance=-1;
			minSpeedThreshold=0;
			maxSpeedThreshold=0;
			aimDown=30;
		};
		class PassiveRadarSensorComponent: SensorTemplatePassiveRadar {};
		class LaserSensorComponent: SensorTemplateLaser {};
		class NVSensorComponent: SensorTemplateNV {};
		class DataLinkSensorComponent: SensorTemplateDataLink {};
	};
};
