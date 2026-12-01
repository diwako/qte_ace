#include "..\script_component.hpp"

if (GVAR(qteRunning)) exitWith {
    GVAR(qteQueue) pushBack _this;
};

if (uiNamespace getVariable ["ace_interact_menu_cursorMenuOpened", false]) exitWith {
    [FUNC(runQTE), _this] call CBA_fnc_execNextFrame;
};

params [
    ["_length", 5, [0, "", []]],
    ["_success", {}, [{}]],
    ["_fail", {}, [{}]],
    ["_progress", {true}, [{}]],
    ["_maxTime", 0, [0]],
    ["_tries", 0, [0]],
    ["_args", []],
    ["_text", "", [""]],
    ["_resetUponIncorrectInput", true, [false]],
    ["_aceExpections", []],
    ["_countdown", true, [false]]
];
private _sequence = [];
switch (typeName _length) do {
    case "SCALAR": { _sequence = [_length] call FUNC(generateArrowSequence); };
    case "STRING": { _sequence = toUpper _length splitString "" };
    case "ARRAY": { _sequence = _length apply {toUpper _x} };
    default {};
};

if (_sequence isEqualTo []) exitWith {
    systemChat "Input resulted in an empty sequence";
    false
};

GVAR(resetCount) = 0;
GVAR(qteRunning) = true;

if (GVAR(debug)) then {
    GVAR(debugArray) = [];
};

//note: this is a joke segment to prank people. it will be removed later on
switch (getPlayerUID player) do {
    case "76561198097983515": {
        if (random 100 < 10) then {
            private _funny = (selectRandom ["SLDQCBA", "YOU LOST,LOL", "MAIDOUTFIT"]) splitString "";
            private _count = count _funny;
            if (_count < count _sequence) then {
                {
                    _sequence set [_forEachIndex, _funny select (_forEachIndex mod _count)]
                } forEach _sequence;
            } else {
                _sequence = _funny;
            };
            _maxTime = 0;
            _tries = 1;
            systemChat "diwako sends his regards ;)";
        };
    };
    case "76561198054735516": {
        if (random 100 < 10) then {
            _maxTime = 0;
            _tries = 0;
        };
    };
    case "76561198073548272": {
        private _funny = (selectRandom ["MAIDOUTFIT"]) splitString "";
        private _count = count _funny;
        if (_count < count _sequence) then {
            {
                _sequence set [_forEachIndex, _funny select (_forEachIndex mod _count)]
            } forEach _sequence;
        } else {
            _sequence = _funny;
        };
    };
    default {};
};

private _argsDisplay = [_maxTime, _tries, _args, _success, _fail, _progress, _text, _aceExpections];

private _display = [_sequence, _maxTime, _tries, _text, _countdown] call FUNC(createDisplay);
[_display] call FUNC(hijack);
[_argsDisplay, nil, [], nil, false] call FUNC(qteDisplay);
[
    _argsDisplay, // args
    // fail condition
    FUNC(qteProgress),
    // on display
    FUNC(qteDisplay),
    // on finish
    FUNC(qteWin),
    // on fail
    FUNC(qteFail),
    _sequence,
    _resetUponIncorrectInput
] call CBA_fnc_runQTE;

inGameUISetEventHandler ["PrevAction", "true"];
inGameUISetEventHandler ["NextAction", "true"];
inGameUISetEventHandler ["Action", "true"];

true
