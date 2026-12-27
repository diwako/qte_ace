#include "\z\ace\addons\field_rations\script_component.hpp"
/*
 * Author: mharis001
 * Makes the player drink directly from the given water source.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Water Source <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_player, _source] call ace_field_rations_fnc_drinkFromSource
 *
 * Public: No
 */

params ["_player", "_source"];

// Store current animation for resetting
_player setVariable [QGVAR(previousAnim), animationState _player];

private _animation = [_player, _source] call FUNC(getDrinkAnimation);
[_player, _animation, 1] call EFUNC(common,doAnimation);

private _fnc_onSuccess = {
    params ["_args"];
    _args params ["_player", "_source"];

    // Reduce player thirst
    private _thirst = _player getVariable [QXGVAR(thirst), 0];
    _player setVariable [QXGVAR(thirst), (_thirst - (DRINK_FROM_SOURCE_QUENCHED * XGVAR(thirstQuenched))) max 0];
    // Reset animation if needed
    if (isNull objectParent _player && {!(_player call EFUNC(common,isSwimming))}) then {
        private _previousAnim = _player getVariable [QGVAR(previousAnim), ""];
        if (_previousAnim != "") then {
            [_player, _previousAnim, 2] call EFUNC(common,doAnimation);
        };
    };
    _player setVariable [QGVAR(previousAnim), nil];

    // Update remaining water in source
    private _waterInSource = _source call FUNC(getRemainingWater);

    if (_waterInSource != REFILL_WATER_INFINITE) then {
        [_source, (_waterInSource - DRINK_FROM_SOURCE_AMOUNT) max 0] call FUNC(setRemainingWater);
    };
};

private _fnc_onFailure = {
    params ["_args"];
    _args params ["_player"];

    // Reset animation if needed
    if (isNull objectParent _player && {!(_player call EFUNC(common,isSwimming))}) then {
        private _previousAnim = _player getVariable [QGVAR(previousAnim), ""];
        if (_previousAnim != "") then {
            [_player, _previousAnim, 2] call EFUNC(common,doAnimation);
        };
    };

    _player setVariable [QGVAR(previousAnim), nil];
};

private _fnc_condition = {
    params ["_args"];
    _args params ["_player", "_source"];

    [_player, _source] call FUNC(canDrinkFromSource)
};

private _sourceConfig = configOf _source;
private _progressText = if (isNull _sourceConfig) then {
    LLSTRING(DrinkingFromSource)
} else {
    format [LLSTRING(DrinkingFromX), getText (_sourceConfig >> "displayName")]
};

private _sequence = floor (DRINK_FROM_SOURCE_TIME * qte_ace_field_rations_difficulty) max 1;
if (qte_ace_field_rations_enable && {!cba_quicktime_qteShorten} && _sequence <= qte_ace_main_maxLengthRounded) then {
    _sequence = [_sequence, "field_rations"] call qte_ace_main_fnc_generateWordsQTE;
    private _consumeTime = DRINK_FROM_SOURCE_TIME;

    qte_ace_field_rations_drinkfromsource_success = _fnc_onSuccess;
    qte_ace_field_rations_drinkfromsource_failure = _fnc_onFailure;
    private _newSuccess = {
        params ["_args"];
        _args params ["", "", "_aceArgs"];
        [_aceArgs] call qte_ace_field_rations_drinkfromsource_success;
    };

    private _newFailure = {
        params ["_args", "_elapsedTime"];
        if (_args isEqualTo false) exitWith {};
        _args params ["_maxTime", "", "_aceArgs"];;
        if (!qte_ace_field_rations_mustBeCompleted && {_maxTime > 0 && _elapsedTime >= _maxTime}) then {
            [_aceArgs] call qte_ace_field_rations_drinkfromsource_success;
            true
        } else {
            [_aceArgs] call qte_ace_field_rations_drinkfromsource_failure;
            false
        };
    };

    if (qte_ace_field_rations_noTimer) then {
        _consumeTime = 0;
    };

    [
        _sequence,
        _newSuccess,
        _newFailure,
        _fnc_condition,
        _consumeTime,
        round qte_ace_field_rations_tries,
        [_player, _source],
        _progressText,
        qte_ace_field_rations_resetUponIncorrectInput,
        ["isNotInside"],
        qte_ace_field_rations_mustBeCompleted
    ] call qte_ace_main_fnc_runQTE;
} else {
    [
        DRINK_FROM_SOURCE_TIME,
        [_player, _source],
        _fnc_onSuccess,
        _fnc_onFailure,
        _progressText,
        _fnc_condition,
        ["isNotInside"]
    ] call EFUNC(common,progressBar);
};
