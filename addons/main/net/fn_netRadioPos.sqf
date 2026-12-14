/*
    Fonksiyon: TC2_fnc_netRadioPos
    Çalışma yeri: Her makine (ACRE2 sinyal kancası burada çağırır)

    Bir ACRE2 telsiz kimliğinin ("ACRE_PRC152_ID_3") bulunduğu konumu verir. İki kaynak, sırayla:
      1. acre_sys_radio_fnc_getRadioPos (ACRE2'nin DAHİLİ işlevi; ACRE2'nin özel sinyal işlevi belgesi de bunu kullanır). Tanımsızsa
         ya da [0,0,0] dönerse (ör. sunucuda kayıt tablosu yok) bir sonrakine geçilir.
      2. Birimlerin envanterinde kimliği ara (allUnits). Telsiz kimliği benzersiz bir envanter eşyasıdır.
    Sonuç 2 sn önbelleğe alınır (özel sinyal işlevi sık çağrılabilir); önbellek missionNamespace değişkenleridir.

    Parametreler:
        0: telsiz kimliği <STRING>

    Dönüş: konum ASL <ARRAY>; bulunamadıysa []
*/

params [["_id", "", [""]]];

if (_id isEqualTo "") exitWith {[]};

private _now = diag_tickTime;
private _var = "TC2_rp_" + toLower _id;
private _hit = missionNamespace getVariable [_var, []];
if (!(_hit isEqualTo []) && {(_now - (_hit select 0)) < 2}) exitWith {_hit select 1};

private _pos = [];

if (!isNil "acre_sys_radio_fnc_getRadioPos") then {
    private _p = [_id] call acre_sys_radio_fnc_getRadioPos;
    if (_p isEqualType [] && {count _p >= 3} && {!(_p isEqualTo [0, 0, 0])}) then {_pos = _p};
};

if (_pos isEqualTo []) then {
    private _key = toLower _id;
    {
        if (_key in ((items _x) apply {toLower _x})) exitWith {_pos = getPosASL _x};
    } forEach allUnits;
};

private _keys = missionNamespace getVariable ["TC2_net_radioPosKeys", []];
if (count _keys > 300) then {
    {missionNamespace setVariable [_x, nil]} forEach _keys;
    _keys = [];
};
if (_hit isEqualTo []) then {_keys pushBack _var};
missionNamespace setVariable ["TC2_net_radioPosKeys", _keys];
missionNamespace setVariable [_var, [_now, _pos]];

_pos
