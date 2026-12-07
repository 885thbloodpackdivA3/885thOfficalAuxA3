/*
 * Author: Gundy
 *
 * Description:
 *   Process cached notifications
 *
 * Arguments:
 *   NONE
 *
 * Return Value:
 *   TRUE <BOOL>
 *
 * Example:
 *   [] call cTab885_devices_processNotifications;
 *
 * Public: No
 */

#include "\cTab885\shared\cTab885_gui_macros.hpp"

private ["_displayName","_display","_ctrl","_currentTime","_text","_notification","_decayTime"];
disableSerialization;

// make sure there is no PFH already, the interface is open and notifications are available
if (isNil "cTab885ProcessNotificationsPFH" && !(isNil "cTab885IfOpen") && count cTab885NotificationCache != 0) then {
	_displayName = cTab885IfOpen select 1;
	_display = uiNamespace getVariable _displayName;
	_ctrl = _display displayCtrl IDC_cTab885_NOTIFICATION;
	
	// only proceed if there is a notification control
	if (!isNull _ctrl) then {
		// run every 4 seconds
		cTab885ProcessNotificationsPFH = [{
			private ["_ctrl","_notification","_currentTime","_text"];
			
			if !(isNil "cTab885IfOpen") then {
				if (count cTab885NotificationCache != 0) then {
					// grab and delete the oldest notification
					_notification = cTab885NotificationCache deleteAt 0;
					_decayTime = _notification select 3;
					_currentTime = [] call cTab885_fnc_currentTime;
					// see if notification was issued in the same minute, if so, omit showing the time
					_text = if (_currentTime isEqualTo (_notification select 1)) then {
						format ["%1",_notification select 2];
					} else {
						format ["%1: %2",_notification select 1,_notification select 2];
					};
					// if the counter on the notification is greater than 1, append the counter to the notification text
					if ((_notification select 4) > 1) then {
						_text = format ["%1 (x%2)",_text,_notification select 4];
					};
					
					// show the notification
					_ctrl = _this select 0 select 0;
					_ctrl ctrlSetText _text;
					// make the control visible (it might have had its fade set to 1 before)
					_ctrl ctrlSetFade 0;
					_ctrl ctrlCommit 0;
					_ctrl ctrlShow true;
					
					// bring the control to the front. Enable is required before focus can be set
					_ctrl ctrlEnable true;
					ctrlSetFocus _ctrl;
					_ctrl ctrlEnable false;
					
					// make the control fade out
					_ctrl ctrlSetFade 1;
					_ctrl ctrlCommit _decayTime;
				} else {
					[_this select 1] call CBA_fnc_removePerFrameHandler;
					_ctrl ctrlShow false;
					cTab885ProcessNotificationsPFH = nil;
				};
			} else {
				[_this select 1] call CBA_fnc_removePerFrameHandler;
				cTab885ProcessNotificationsPFH = nil;
			};
		},4,[_ctrl]] call CBA_fnc_addPerFrameHandler;
	};
};

true