/*
    Fonksiyon: TC2_fnc_netLink
    Çalışma yeri: Her makine (saf hesap; sunucuda TC2 veri kararı için çağrılır)

    İki uç arasında telsiz bağlantısı var mı? TC2'nin tüm "menzil içi mi" kararları (ağ eşleri, COP, işaretler, kask kamerası)
    artık bu tek kapıdan geçer; ACRE2 sesi de (netAcreHook açıksa) aynı hesabı (netLinkCore) kullanır.

    Parametreler:
        0: A ucu <OBJECT | ARRAY ASL>
        1: B ucu <OBJECT | ARRAY ASL>
        2: telsiz taban sınıfı / ağ anahtarı <STRING>  ("ACRE_PRC152" ya da "ACRE_PRC152|WEST")

    Dönüş: [bağlantı var mı <BOOL>, margin dB <NUMBER>, sinyal kalitesi 0..1 <NUMBER>]
        var mı  = margin > 0   (eski kuralla uyumlu: mesafe < menzil)
        kalite  = margin / 30 (0..1)  (ACRE2 sinyal yüzdesi olarak da bu verilir)
*/

params [["_a", objNull, [objNull, []]], ["_b", objNull, [objNull, []]], ["_base", "", [""]]];

private _posA = if (_a isEqualType objNull) then {getPosASL _a} else {+_a};
private _posB = if (_b isEqualType objNull) then {getPosASL _b} else {+_b};

// 2B konum gelirse arazi yüksekliği eklenir; geçersiz uç -> bağlantı yok.
if (count _posA == 2) then {_posA pushBack (getTerrainHeightASL _posA)};
if (count _posB == 2) then {_posB pushBack (getTerrainHeightASL _posB)};
if (count _posA < 3 || {count _posB < 3}) exitWith {[false, -99, 0]};

private _result = [_posA, _posB, _base] call TC2_fnc_netLinkCore;
private _margin = _result select 0;

[_margin > 0, _margin, ((_margin / 30) max 0) min 1]
