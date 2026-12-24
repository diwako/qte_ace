#include "script_component.hpp"
if (is3DEN || !hasInterface) exitWith {};

GVAR(passThroughActiveIndex) = -1;
[{
    GVAR(passThroughKeyBinds) = createHashMap;
    (([
        ["ACRE2", "AltPTTKey1"] call CBA_fnc_getKeybind,
        ["ACRE2", "AltPTTKey2"] call CBA_fnc_getKeybind,
        ["ACRE2", "AltPTTKey3"] call CBA_fnc_getKeybind,
        ["ACRE2", "DefaultPTTKey"] call CBA_fnc_getKeybind,
        ["TFAR", "SWTransmit"] call CBA_fnc_getKeybind,
        ["TFAR", "SWTransmitAdditional"] call CBA_fnc_getKeybind,
        ["TFAR", "LRTransmit"] call CBA_fnc_getKeybind,
        ["TFAR", "LRTransmitAdditional"] call CBA_fnc_getKeybind
    ] select {!isNil {_x}}) select {
        private _entry = _x;
        {
            _x params ["_key", "_modifiers"];
            GVAR(passThroughKeyBinds) set [
                format ["%1_%2_%3_%4", _key, _modifiers select 0, _modifiers select 1, _modifiers select 2],
                [_entry select 3, _entry select 4]
            ];
        } forEach (_x select 8);
    });
}, nil, 0.1] call CBA_fnc_waitAndExecute;
