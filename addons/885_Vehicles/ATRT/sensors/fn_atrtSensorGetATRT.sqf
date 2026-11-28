/*
	885th AT-RT Sensor Suite - which 885th AT-RT is the local player driving?

	Legion Studios AT-RTs are ridden, not entered: the trooper stays "player",
	attaches to the walker and remoteControls it, with the walker stored in
	the rider's "ls_vehicles_atrt_riding" variable. Also accepts the player
	being the AT-RT unit directly (e.g. playable AT-RT slot).

	Returns the AT-RT object, or objNull.
*/
private _atrt = player getVariable ["ls_vehicles_atrt_riding", objNull];
if (isNull _atrt && {player isKindOf "885th_ATRT"}) then { _atrt = player; };
if (!isNull _atrt && {alive _atrt} && {_atrt isKindOf "885th_ATRT"}) then { _atrt } else { objNull }
