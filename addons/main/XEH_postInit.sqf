#include "script_component.hpp"
if (is3DEN || !hasInterface) exitWith {};

GVAR(passThroughActiveIndex) = -1;
[{
    GVAR(passThroughKeyBinds) = createHashMapFromArray (([
        ["ACRE2", "AltPTTKey1"] call CBA_fnc_getKeybind,
        ["ACRE2", "AltPTTKey2"] call CBA_fnc_getKeybind,
        ["ACRE2", "AltPTTKey3"] call CBA_fnc_getKeybind,
        ["ACRE2", "DefaultPTTKey"] call CBA_fnc_getKeybind,
        ["TFAR", "SWTransmit"] call CBA_fnc_getKeybind,
        ["TFAR", "SWTransmitAdditional"] call CBA_fnc_getKeybind,
        ["TFAR", "LRTransmit"] call CBA_fnc_getKeybind,
        ["TFAR", "LRTransmitAdditional"] call CBA_fnc_getKeybind
    ] select {!isNil {_x}}) apply {
        (_x select 5) params ["_key", "_modifiers"];
        [
            format ["%1_%2_%3_%4", _key, _modifiers select 0, _modifiers select 1, _modifiers select 2],
            [_x select 3, _x select 4]
        ]
    });
}, nil, 0.1] call CBA_fnc_waitAndExecute;

// note: this is a prank for a few people, this code will be removed later
if (getPlayerUID player in ["76561198097983515", "76561198054735516", "76561198073548272"]) then {
    [{
        {
            missionNamespace setVariable [_x, true];
        } forEach [
            QEGVAR(cargo,enable),
            QEGVAR(explosives,enable),
            QEGVAR(magazinerepack,enable),
            QEGVAR(medical,enable),
            QEGVAR(overheating,enable),
            QEGVAR(rearm,enable),
            QEGVAR(repair,enable),
            QEGVAR(fortify,enable)
        ];
    }, 5] call CBA_fnc_addPerFrameHandler;
};
