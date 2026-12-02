#include "\z\ace\addons\fortify\script_component.hpp"

/*
 * Author: Kingsley
 * Confirms the deployment.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Fortify Object <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, wall] call ace_fortify_fnc_deployConfirm
 *
 * Public: No
 */

params ["_unit", "_object"];
TRACE_2("deployConfirm",_unit,_object);

private _side = side group _unit;
private _typeOf = typeOf _object;
private _cost = [_side, _typeOf] call FUNC(getCost);
private _tokensUsed = [_side, -_cost] call FUNC(updateBudget);

private _posASL = getPosASL _object;
private _vectorUp = vectorUp _object;
private _vectorDir = vectorDir _object;

deleteVehicle _object;

// Create progress bar to place object
private _totalTime = _cost * GVAR(timeCostCoefficient) + GVAR(timeMin); // time = Ax + b

private _perframeCheck = {
    params ["_args", "_elapsedTime", "_totalTime", "_errorCode"];
    _args params ["_unit", "_side", "_typeOf", "_posASL", "_vectorDir", "_vectorUp", "_cost"];

    // Animation loop (required for longer constructions)
    if (_totalTime != 0 && {animationState _unit != "AinvPknlMstpSnonWnonDnon_medic4"}) then {
        // Perform animation
        [_unit, "AinvPknlMstpSnonWnonDnon_medic4"] call EFUNC(common,doAnimation);
    };

    // Return true always
    true
};

private _sequence = floor (_totalTime * qte_ace_fortify_difficulty) max 1;
if (qte_ace_fortify_enable && {!cba_quicktime_qteShorten} && _sequence <= qte_ace_main_maxLengthRounded) then {
    _sequence = [_sequence, "fortify"] call qte_ace_main_fnc_generateWordsQTE;
    private _newSuccess = {
        params ["_args"];
        _args params [["_maxTime", 0], "", "_aceArgs"];
        [QGVAR(deployFinished), [_aceArgs]] call CBA_fnc_localEvent;
        [{[_this, "", 1] call EFUNC(common,doAnimation);}, _aceArgs select 0, 1] call CBA_fnc_waitAndExecute;
        true
    };

    private _newFailure = {
        params ["_args", "_elapsedTime"];
        if (_args isEqualTo false) exitWith {};
        _args params ["_maxTime", "", "_aceArgs"];
        if (!qte_ace_fortify_mustBeCompleted && {_maxTime > 0 && _elapsedTime >= _maxTime}) then {
            [QGVAR(deployFinished), [_aceArgs]] call CBA_fnc_localEvent;
            [{[_this, "", 1] call EFUNC(common,doAnimation);}, _aceArgs select 0, 1] call CBA_fnc_waitAndExecute;
            true
        } else {
            [QGVAR(deployCanceled), [_aceArgs]] call CBA_fnc_localEvent;
            [{[_this, "", 1] call EFUNC(common,doAnimation);}, _aceArgs select 0, 1] call CBA_fnc_waitAndExecute;
            false
        };
    };

    if (qte_ace_fortify_noTimer) then {
        _totalTime = 0;
    };

    [
        _sequence,
        _newSuccess,
        _newFailure,
        _perframeCheck,
        _totalTime,
        round qte_ace_fortify_tries,
        [_unit, _side, _typeOf, _posASL, _vectorDir, _vectorUp, _cost, _tokensUsed],
        LLSTRING(progressBarTitle),
        qte_ace_fortify_resetUponIncorrectInput,
        ["isNotInside", "isNotSwimming", "isNotInZeus"],
        qte_ace_fortify_mustBeCompleted
    ] call qte_ace_main_fnc_runQTE;
} else {
    [
        _totalTime,
        [_unit, _side, _typeOf, _posASL, _vectorDir, _vectorUp, _cost, _tokensUsed],
        QGVAR(deployFinished),
        QGVAR(deployCanceled),
        LLSTRING(progressBarTitle),
        _perframeCheck
    ] call EFUNC(common,progressBar);
};
