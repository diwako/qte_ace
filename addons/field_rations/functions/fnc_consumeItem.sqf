#include "\z\ace\addons\field_rations\script_component.hpp"
/*
 * Author: mharis001, Glowbal, PabstMirror
 * Consumes an item. Creates a progress bar and handles relevant thirst/hunger values.
 *
 * Arguments:
 * 0: Target (not used) <OBJECT>
 * 1: Player <OBJECT>
 * 2: Item data <ARRAY>
 *    0: Item classname <STRING>
 *    1: Item config <CONFIG>
 *    2: Is item magazine <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [objNull, ACE_player, "["ACE_WaterBottle_Empty", configFile >> "CfgWeapons" >> "ACE_WaterBottle_Empty", false]] call ace_field_rations_fnc_consumeItem
 *
 * Public: No
 */

params ["", "_player", "_consumeData"];
_consumeData params ["_consumeItem", "_config", "_isMagazine"];
TRACE_3("Consume item started",_player,_consumeItem,_config);

// Get consume time for item
private _consumeTime = getNumber (_config >> QXGVAR(consumeTime));

// Get restored values and replacement item
private _thirstQuenched = XGVAR(thirstQuenched) * getNumber (_config >> QXGVAR(thirstQuenched));
private _hungerSatiated = XGVAR(hungerSatiated) * getNumber (_config >> QXGVAR(hungerSatiated));
private _replacementItem = getText (_config >> QXGVAR(replacementItem));

// Create consume text for item
private _displayName = getText (_config >> "displayName");
private _consumeText = getText (_config >> QXGVAR(consumeText));

if (_consumeText == "") then {
    _consumeText = if (_hungerSatiated != 0) then {
        LLSTRING(EatingX);
    } else {
        LLSTRING(DrinkingX);
    };
};

// Format displayName onto consume text
// Allows for common strings to be used for multiple items
_consumeText = format [_consumeText, _displayName];

// Get consume animation and sound for item
private _stanceIndex = ["STAND", "CROUCH", "PRONE"] find stance _player;

// Handle in vehicle when stance is UNDEFINED
if (!isNull objectParent _player) then {_stanceIndex = 0};

private _consumeAnim = getArray (_config >> QXGVAR(consumeAnims)) param [_stanceIndex, "", [""]];
private _consumeSound = getArray (_config >> QXGVAR(consumeSounds)) param [_stanceIndex, "", [""]];

private _soundPlayed = if (_consumeAnim != "" && {isNull objectParent _player && {!(_player call EFUNC(common,isSwimming))}}) then {
    // Store current animation for resetting
    _player setVariable [QGVAR(previousAnim), animationState _player];
    [_player, _consumeAnim, 1] call EFUNC(common,doAnimation);
    false
} else {
    // No animation to sync sound to
    if (_consumeSound != "") then {
        playSound _consumeSound;
    };
    true
};

private _fnc_onSuccess = {
    params ["_args"];
    _args params ["_player", "_consumeItem", "_replacementItem", "_thirstQuenched", "_hungerSatiated", "", "", "", "_isMagazine"];
    TRACE_1("Consume item successful",_args);

    // Remove consumed item
    if (_isMagazine) then {
        _player removeMagazineGlobal _consumeItem;
    } else {
        _player removeItem _consumeItem;
    };

    // Add replacement item if needed
    if (_replacementItem != "") then {
        [_player, _replacementItem] call EFUNC(common,addToInventory);
    };

    // Handle thirst and hunger values
    if (_thirstQuenched != 0) then {
        private _thirst = _player getVariable [QXGVAR(thirst), 0];
        _player setVariable [QXGVAR(thirst), (_thirst - _thirstQuenched) min 100 max 0];
    };

    if (_hungerSatiated != 0) then {
        private _hunger = _player getVariable [QXGVAR(hunger), 0];
        _player setVariable [QXGVAR(hunger), (_hunger - _hungerSatiated) min 100 max 0];
    };

    ["acex_rationConsumed", [_player, _consumeItem, _replacementItem, _thirstQuenched, _hungerSatiated, _isMagazine]] call CBA_fnc_localEvent;

    _player setVariable [QGVAR(previousAnim), nil];
};

private _fnc_onFailure = {
    params ["_args"];
    _args params ["_player"];
    TRACE_1("Consume item failed",_args);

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
    _args params ["_player", "_consumeItem", "", "", "", "_consumeAnim", "_consumeSound", "_soundPlayed", "_isMagazine"];

    // Attempt to sync sound with animation start
    if (!_soundPlayed && {_consumeSound != "" && {_consumeAnim == "" || {animationState _player == _consumeAnim}}}) then {
        playSound _consumeSound;
        _args set [7, true];
    };

    if (_isMagazine) exitWith {
        _consumeItem in ([_player, 2] call EFUNC(common,uniqueItems)) // return
    };
    _consumeItem in (_player call EFUNC(common,uniqueItems)) // return
};

private _sequence = floor (_consumeTime * qte_ace_field_rations_difficulty) max 1;
if (qte_ace_field_rations_enable && {!cba_quicktime_qteShorten} && _sequence <= qte_ace_main_maxLengthRounded) then {
    _sequence = [_sequence, "field_rations"] call qte_ace_main_fnc_generateWordsQTE;

    qte_ace_field_rations_consume_success = _fnc_onSuccess;
    qte_ace_field_rations_consume_failure = _fnc_onFailure;

    private _newSuccess = {
        params ["_args"];
        _args params ["_maxTime", "", "_aceArgs"];
        _aceArgs params ["_player"];
        if (isNull objectParent _player && {!(_player call EFUNC(common,isSwimming))}) then {
            private _previousAnim = _player getVariable [QGVAR(previousAnim), ""];
            if (_previousAnim != "") then {
                [_player, _previousAnim, 2] call EFUNC(common,doAnimation);
            };
        };
        [_aceArgs] call qte_ace_field_rations_consume_success;
        true
    };

    private _newFailure = {
        params ["_args", "_elapsedTime"];
        if (_args isEqualTo false) exitWith {};
        _args params ["_maxTime", "_tries", "_aceArgs"];
        _aceArgs params ["_player", "_consumeItem"];
        if (!qte_ace_field_rations_mustBeCompleted && {_maxTime > 0 && _elapsedTime >= _maxTime}) then {
            if (isNull objectParent _player && {!(_player call EFUNC(common,isSwimming))}) then {
                private _previousAnim = _player getVariable [QGVAR(previousAnim), ""];
                if (_previousAnim != "") then {
                    [_player, _previousAnim, 2] call EFUNC(common,doAnimation);
                };
            };
            [_aceArgs] call qte_ace_field_rations_consume_success;
            true
        } else {
            if (qte_ace_field_rations_choking && {_tries > 0 && qte_ace_main_resetCount >= _tries}) then {
                _aceArgs params ["", "", "", ["_thirstQuenched", 0], ["_hungerSatiated", 0]];
                if ((_player getVariable ["qte_ace_field_rations_lastchoking", -1]) < time) then {
                    _player setVariable ["qte_ace_field_rations_lastchoking", time + 5];
                    private _sound = "WoundedGuy%1_0%2";
                    switch (floor random 4) do {
                        case 0: {
                            _sound = format [_sound, "A", ceil random 8];
                        };
                        case 1: {
                            _sound = format [_sound, "B", ceil random 8];
                        };
                        case 2: {
                            _sound = format [_sound, "C", ceil random 5];
                        };
                        case 3: {
                            if (_thirstQuenched > _hungerSatiated) then {
                                _sound = "qte_ace_field_rations_choking_water_1";
                            } else {
                                // _sound = format [_sound, selectRandom ["A", "B"], ceil random 8];
                                _sound = "qte_ace_field_rations_choke_food_1";
                            };
                        };
                        default {
                            _sound = "WoundedGuyA_02";
                        };
                    };
                    ["qte_ace_field_rations_sound", [_player, [_sound, 50, 1, false, 0, true]]] call CBA_fnc_globalEvent;
                };
                if !(isNil QEFUNC(medical,adjustPainLevel)) then {
                    [{
                        _this call EFUNC(medical,adjustPainLevel);
                        if (random 100 < 1) then {
                            // good night :)
                            // and more pain ;)
                            if (((_this select 0) isEqualTo player)) then {
                                hint "Uh oh...";
                                [{
                                    hint "That got stuck...";
                                    _this call EFUNC(medical,adjustPainLevel);
                                }, _this, 2] call CBA_fnc_waitAndExecute;
                                [{
                                    hint "Call for help.... Someone do a Heimlich maneuver!";
                                }, _this, 5] call CBA_fnc_waitAndExecute;
                            };
                            [{
                                [QEGVAR(medical,FatalVitals), [_this select 0]] call CBA_fnc_localEvent;
                            }, _this, 10] call CBA_fnc_waitAndExecute;
                        };
                    }, [_player, (_thirstQuenched max _hungerSatiated) / 7.5], 1] call CBA_fnc_waitAndExecute;
                };
                if !(isNil QEFUNC(medical_treatment,addToLog)) then {
                    private _displayName = getText (configFile >> "CfgWeapons" >> _consumeItem >> "displayName");
                    [_player, "activity", localize "STR_QTE_ACE_field_rations_choking_logentry", [_displayName]] call EFUNC(medical_treatment,addToLog);
                };
            };
            [_aceArgs] call qte_ace_field_rations_consume_failure;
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
        [
            _player,
            _consumeItem,
            _replacementItem,
            _thirstQuenched,
            _hungerSatiated,
            _consumeAnim,
            _consumeSound,
            _soundPlayed,
            _isMagazine
        ],
        _consumeText,
        qte_ace_field_rations_resetUponIncorrectInput,
        ["isNotInside"],
        qte_ace_field_rations_mustBeCompleted
    ] call qte_ace_main_fnc_runQTE;
} else {
    [
        _consumeTime,
        [
            _player,
            _consumeItem,
            _replacementItem,
            _thirstQuenched,
            _hungerSatiated,
            _consumeAnim,
            _consumeSound,
            _soundPlayed,
            _isMagazine
        ],
        _fnc_onSuccess,
        _fnc_onFailure,
        _consumeText,
        _fnc_condition,
        ["isNotInside"]
    ] call EFUNC(common,progressBar);
};
