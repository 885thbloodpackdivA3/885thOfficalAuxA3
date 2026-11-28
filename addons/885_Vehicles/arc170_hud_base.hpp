/*
    3AS ARC-170 HUD skeleton, included inside the 3AS_ARC_170_Base stub.

    arc170_hud.hpp extends the 3AS MFD with "class X: X" at every level, and the
    config loader can only resolve those bases if every parent on the path is
    declared here. 3AS defines MFD on 3AS_ARC_170_Base itself (no inheritance), so
    it's MFD > AirplaneHUD > Draw > the stock elements we keep. Bodied classes here
    must keep the 3AS base (only HMD_CMPilot has one: AirplaneHUD).

    Anything new that arc170_hud.hpp inherits with "class X: X" has to be added here too.
*/
class MFD
{
    class AirplaneHUD
    {
        class Draw
        {
            class VelocityLine;
            class HeadingNumber;
            class HeadingScale;
            class HorizonBanking;
            class RadarBoxes;
            class ThrustVectoring { class VectorigNumber; class VectoringArrow; };
            class ThrustVectoringAuto { class VectorigNumber; };
            class HeadingRotationArrow { class HeadingArrow; };
            class HeadingRotation { class HeadingHeadNumber; class HeadingArrow; };
            class LightsGroup { class LightsText; };
            class CollisionLights { class CollisionLightsText; };
            class WeaponsLocking { class Text; };
            class TargetInfo
            {
                class TargetLockedText;
                class TimeOfFlightText;
                class DistanceText;
                class TOF_source;
                class TargetDistance;
            };
            class IncomingMissile { class Text; };
            class GearGroup { class GearText; };
            class ILS { class Glideslope { class ILS; class airport; }; };
            class MGun { class Cross; class Circle; class Circle_Min_Range; class Distance; };
            class Rockets { class Cross; class Circle; class Circle_Min_Range; class Distance; };
            class BombCrosshairGroup { class BombCrosshair; class Distance; };
            class WP { class WPdist; class WPstatic; class WPIndex; class WP; };
            class TargetDiamond { class shape; };
            class TargetLocked { class shape; };
            class SpeedNumber;
            class CurrentWeapon;
            class CurrentAmmo;
        };
    };
    class HMD_CMPilot: AirplaneHUD
    {
        class Draw { class CMName; class CMCount; };
    };
};
