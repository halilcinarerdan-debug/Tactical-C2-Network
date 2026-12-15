/*
    Fonksiyon: TC2_fnc_netAcreHook
    Çalışma yeri: TÜM makineler (XEH_postInit; CBA ayarı değişince de çalışır)

    İSTEĞE BAĞLI (varsayılan KAPALI): TC2 sinyal hesabını ACRE2'nin özel sinyal işlevi olarak kaydeder (acre_api_fnc_setCustomSignalFunc, "Public: Yes").
    Ayar "TC2_net_acreHook" kapalıysa (varsayılan) (ve kanca bizden gelmişse) kaldırılır; ACRE2 kendi modeline döner.

    ACRE2 yüklü değilse hiçbir şey yapmaz (yumuşak bağımlılık).
    Not: Atama yerel bir değişkendir (yayılmaz); bu yüzden her makinede çağrılır. Mission'un kendi
    setCustomSignalFunc çağrısı bunu geçersiz kılar.

    Parametreler: yok
    Dönüş: kanca etkin mi <BOOL>
*/

if (isNil "acre_api_fnc_setCustomSignalFunc") exitWith {false};

private _want = missionNamespace getVariable ["TC2_net_acreHook", false];
private _hooked = missionNamespace getVariable ["TC2_net_acreHooked", false];

if (_want) then {
    [{_this call TC2_fnc_netAcreSignal}] call acre_api_fnc_setCustomSignalFunc;
    missionNamespace setVariable ["TC2_net_acreHooked", true];
} else {
    if (_hooked) then {
        [{}] call acre_api_fnc_setCustomSignalFunc;
        missionNamespace setVariable ["TC2_net_acreHooked", false];
    };
};

_want
