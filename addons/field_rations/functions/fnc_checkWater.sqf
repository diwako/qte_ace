#include "\z\ace\addons\field_rations\script_component.hpp"
/*
 * Author: mharis001
 * Displays the remaining water in the given water source.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Water source <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_player, _source] call ace_field_rations_fnc_checkWater
 *
 * Public: No
 */

params ["_player", "_source"];

private _sequence = floor (CHECK_WATER_TIME * qte_ace_field_rations_difficulty) max 1;
if (qte_ace_field_rations_enable && {!cba_quicktime_qteShorten} && _sequence <= qte_ace_main_maxLengthRounded) then {
    _sequence = [_sequence, "field_rations"] call qte_ace_main_fnc_generateWordsQTE;
    private _consumeTime = CHECK_WATER_TIME;

    qte_ace_field_rations_checkwater_success = {
        params ["_args"];
        _args params ["", "", "_aceArgs"];
        _aceArgs params ["_player", "_source"];

        private _water = _source call FUNC(getRemainingWater);

        if (_water > 0) then {
            [[LSTRING(RemainingWater), _water], 1.5, _player] call EFUNC(common,displayTextStructured);
        } else {
            [LSTRING(NoWaterRemaining), 1.5, _player] call EFUNC(common,displayTextStructured);
        };
    };

    private _newFailure = {
        params ["_args", "_elapsedTime"];
        if (_args isEqualTo false) exitWith {};
        _args params ["_maxTime"];
        if (!qte_ace_field_rations_mustBeCompleted && {_maxTime > 0 && _elapsedTime >= _maxTime}) then {
            _this call qte_ace_field_rations_checkwater_success;
            true
        } else {
            false
        };
    };

    if (qte_ace_field_rations_noTimer) then {
        _consumeTime = 0;
    };

    [
        _sequence,
        qte_ace_field_rations_checkwater_success,
        _newFailure,
        {true},
        _consumeTime,
        round qte_ace_field_rations_tries,
        [_player, _source],
        LLSTRING(CheckingWater),
        qte_ace_field_rations_resetUponIncorrectInput,
        ["isNotInside"],
        qte_ace_field_rations_mustBeCompleted
    ] call qte_ace_main_fnc_runQTE;
} else {
    [
        CHECK_WATER_TIME,
        [_player, _source],
        {
            params ["_args"];
            _args params ["_player", "_source"];

            private _water = _source call FUNC(getRemainingWater);

            if (_water > 0) then {
                [[LSTRING(RemainingWater), _water], 1.5, _player] call EFUNC(common,displayTextStructured);
            } else {
                [LSTRING(NoWaterRemaining), 1.5, _player] call EFUNC(common,displayTextStructured);
            };
        },
        {},
        LLSTRING(CheckingWater),
        {true},
        ["isNotInside"]
    ] call EFUNC(common,progressBar);
};
