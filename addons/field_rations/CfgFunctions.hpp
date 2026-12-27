class CfgFunctions {
    class ace_field_rations {
        tag = "ace_field_rations";
        class ace_field_rations {
            class consumeItem {
                file = QPATHTOF(functions\fnc_consumeItemHijack.sqf);
            };
            class checkWater {
                file = QPATHTOF(functions\fnc_checkWaterHijack.sqf);
            };
            class drinkFromSource {
                file = QPATHTOF(functions\fnc_drinkFromSourceHijack.sqf);
            };
            class refillItem {
                file = QPATHTOF(functions\fnc_refillItemHijack.sqf);
            };
        };
    };
};
