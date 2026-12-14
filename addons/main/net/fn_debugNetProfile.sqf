/*
    Fonksiyon: TC2_fnc_debugNetProfile
    Çalışma yeri: Her makine (debug konsolu "Local Exec")

    TANI: bir bağlantının engel kaybının NEDENİNİ gösterir: uç yükseklikleri, arazi aralığı, gerçek ve düz-referans kaybı,
    ve hesaba giren her engel kenarı (başlangıçtan mesafe, hat üstü yükseklik, v, J). Sonuç panoya kopyalanır.

    Parametreler:
        0: hedef <OBJECT | ARRAY ASL>
        1: telsiz taban sınıfı <STRING>  (varsayılan "ACRE_PRC152")
        2: kaynak <OBJECT | ARRAY ASL>   (varsayılan: oyuncu)

    Örnek (yönde 500 m):
        private _p = player getPos [500, 90]; _p set [2, getTerrainHeightASL _p];
        [_p, "ACRE_PRC152"] call TC2_fnc_debugNetProfile;

    Dönüş: satırlar <STRING> (yeni satırla birleşik)
*/

params [["_target", objNull, [objNull, []]], ["_base", "ACRE_PRC152", [""]], ["_source", objNull, [objNull, []]]];

if (_source isEqualType objNull && {isNull _source}) then {_source = player};

private _posA = if (_source isEqualType objNull) then {getPosASL _source} else {+_source};
private _posB = if (_target isEqualType objNull) then {getPosASL _target} else {+_target};
if (count _posA == 2) then {_posA pushBack (getTerrainHeightASL _posA)};
if (count _posB == 2) then {_posB pushBack (getTerrainHeightASL _posB)};

private _r = [_posA, _posB, _base, true] call TC2_fnc_netLinkCore;
if (count _r < 4) exitWith {
    private _short = format ["[TC2][PROFIL] erken cikis (model klasik / menzil disi / <30 m): margin=%1 dB mesafe=%2 m", round (_r select 0), round (_r select 2)];
    diag_log _short;
    _short
};

_r params ["_margin", "_extra", "_distance", "_d"];
_d params ["_lossActual", "_lossFlat", "_steps", "_lambda", "_edgesActual", "_edgesFlat", "_h", "", "_free"];

private _terrain = _h select [1, (count _h) - 2];
private _lines = [
    format ["mesafe=%1 m | menzil=%2 m | serbest uzay payi=%3 dB | adim=%4 | dalga boyu=%5 m", round _distance, [_base] call TC2_fnc_netRangeOf, (round (_free * 10)) / 10, _steps, (round (_lambda * 100)) / 100],
    format ["A: unit z=%1 | arazi=%2 | anten=%3", (round ((_posA select 2) * 10)) / 10, (round ((getTerrainHeightASL _posA) * 10)) / 10, (round (((_posA select 2) + 1.5) * 10)) / 10],
    format ["B: unit z=%1 | arazi=%2 | anten=%3", (round ((_posB select 2) * 10)) / 10, (round ((getTerrainHeightASL _posB) * 10)) / 10, (round (((_posB select 2) + 1.5) * 10)) / 10],
    format ["profil ortasi: en dusuk=%1 | en yuksek=%2 (etkin yukseklik, ASL)", round (selectMin _terrain), round (selectMax _terrain)],
    format ["kayip: gercek=%1 dB | duz referans=%2 dB | ENGEL KAYBI=%3 dB | margin=%4 dB", (round (_lossActual * 10)) / 10, (round (_lossFlat * 10)) / 10, (round (_extra * 10)) / 10, (round (_margin * 10)) / 10],
    format ["gercek profil kenarlari [mesafe m, hat ustu m, v, J dB]: %1", _edgesActual],
    format ["duz referans kenarlari [mesafe m, hat ustu m, v, J dB]: %1", _edgesFlat]
];

private _text = _lines joinString endl;
diag_log ("[TC2][PROFIL]" + endl + _text);
copyToClipboard _text;
_text
