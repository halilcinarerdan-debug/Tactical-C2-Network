/*
    Fonksiyon: TC2_fnc_debugNetLink
    Çalışma yeri: Her makine (debug konsolu "Local Exec" ya da "Server Exec")

    TEST YARDIMCISI: iki uç arasındaki bağlantı payını, engel kaybını ve kararı yazar. Tutarlılık testi için:
    aynı çift için TC2 kararı ile telsizdeki ses durumu karşılaştırılır.

    Parametreler:
        0: hedef <OBJECT | ARRAY ASL>   (varsayılan: oyuncunun en yakın başka oyuncusu)
        1: telsiz taban sınıfı <STRING> (varsayılan "ACRE_PRC343")
        2: kaynak <OBJECT | ARRAY ASL>  (varsayılan: oyuncu)

    Örnek:
        [cursorObject, "ACRE_PRC152"] call TC2_fnc_debugNetLink;

    Dönüş: satır <STRING>
*/

params [["_target", objNull, [objNull, []]], ["_base", "ACRE_PRC343", [""]], ["_source", objNull, [objNull, []]]];

if (_source isEqualType objNull && {isNull _source}) then {_source = if (hasInterface) then {ACE_player} else {objNull}};
if (_target isEqualType objNull && {isNull _target}) then {
    private _others = (allPlayers - [_source]) apply {[_source distance _x, _x]};
    _others sort true;
    _target = if (_others isEqualTo []) then {objNull} else {(_others select 0) select 1};
};

if (_target isEqualType objNull && {isNull _target}) exitWith {"hedef yok"};

private _posA = if (_source isEqualType objNull) then {getPosASL _source} else {_source};
private _posB = if (_target isEqualType objNull) then {getPosASL _target} else {_target};
private _core = [_posA, _posB, _base] call TC2_fnc_netLinkCore;
private _link = [_source, _target, _base] call TC2_fnc_netLink;

private _line = format [
    "[TC2][LINK] tip=%1 | model=%2 | mesafe=%3 m | menzil=%4 m | engel kaybi=%5 dB | margin=%6 dB | kalite=%7 | baglanti=%8 | ACRE kancasi=%9",
    _base,
    ["KLASIK", "ARAZI"] select ((missionNamespace getVariable ["TC2_net_model", 1]) min 1),
    round (_core select 2),
    [_base] call TC2_fnc_netRangeOf,
    (round ((_core select 1) * 10)) / 10,
    (round ((_core select 0) * 10)) / 10,
    (round ((_link select 2) * 100)) / 100,
    ["YOK", "VAR"] select (_link select 0),
    missionNamespace getVariable ["TC2_net_acreHooked", false]
];

diag_log _line;
_line
