/*
    Function: BPD_fnc_fusionTarget
    What is the player pointing the cutter at?

    Traces from the camera along the view direction (works in 1st and 3rd person),
    and accepts the first object whose surface is within _range of the player's eyes.
    Falls back to cursorObject (wrecks and some terrain buildings have no usable
    fire geometry).

    Params:  0: OBJECT unit, 1: NUMBER range (m)
    Returns: [OBJECT target or objNull, ARRAY hit position ASL or []]
*/

params ["_unit", "_range"];

private _eye  = eyePos _unit;
private _from = AGLToASL (positionCameraToWorld [0, 0, 0]);
private _to   = AGLToASL (positionCameraToWorld [0, 0, _range + 8]);

private _result = [objNull, []];
{
    _x params ["_pos", "_normal", "_obj", "_parent"];
    private _target = [_obj, _parent] select (!isNull _parent);
    if (!isNull _target && {_target != _unit} && {!(_target isKindOf "CAManBase")}) exitWith {
        if (_pos vectorDistance _eye <= _range) then { _result = [_target, _pos]; };
    };
} forEach (lineIntersectsSurfaces [_from, _to, _unit, vehicle _unit, true, 4, "FIRE", "GEOM"]);

if (isNull (_result select 0)) then {
    private _cur = cursorObject;
    if (!isNull _cur && {!(_cur isKindOf "CAManBase")} && {_unit distance _cur <= _range + ((boundingBoxReal _cur) select 2) * 0.75}) then {
        _result = [_cur, []];
    };
};

_result
