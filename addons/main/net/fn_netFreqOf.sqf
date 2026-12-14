/*
    Fonksiyon: TC2_fnc_netFreqOf
    Çalışma yeri: Her makine (saf fonksiyon)

    Telsiz tipinin yaklaşık çalışma frekansını (MHz) verir. Değerler CBA ayarı "TC2_net_freqs" tablosundan okunur
    ("TELSIZ_SINIFI:MHz,...,default:MHz"). Frekans yalnızca engel (difraksiyon) kaybında kullanılır:
    yüksek frekans tepe gölgesinde daha sert kesilir. Hem TC2 verisi hem ACRE2 sesi AYNI tabloyu kullanır (tutarlılık).

    Parametreler:
        0: telsiz taban sınıfı <STRING>  örn. "ACRE_PRC152" (taraf eki "|WEST" yok sayılır)

    Dönüş: frekans MHz <NUMBER> (en az 1)
*/

params [["_class", "", [""]]];

if (_class find "|" >= 0) then {_class = (_class splitString "|") select 0};

private _table = missionNamespace getVariable ["TC2_net_freqs", ""];
if (_table isEqualTo "") then {
    _table = "ACRE_PRC343:400,ACRE_PRC148:150,ACRE_PRC152:150,ACRE_PRC117F:150,ACRE_PRC77:50,ACRE_BF888S:440,ACRE_SEM52SL:50,ACRE_SEM70:50,default:150";
};

private _default = 150;
private _result = -1;

{
    private _pair = _x splitString "=: ";
    if (count _pair == 2) then {
        private _key = toLower (_pair select 0);
        private _value = parseNumber (_pair select 1);
        if (_key == "default") then {_default = _value};
        if (_key == toLower _class) then {_result = _value};
    };
} forEach (_table splitString ";,");

((if (_result < 0) then {_default} else {_result}) max 1)
