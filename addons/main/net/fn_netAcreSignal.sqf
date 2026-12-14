/*
    Fonksiyon: TC2_fnc_netAcreSignal
    Çalışma yeri: ACRE2'nin sinyal hesabını yaptığı makine (kanca TÜM makinelerde kurulur; hangisinin çağırdığı ACRE2 kaynağında doğrulanmadı)

    ACRE2 "özel sinyal işlevi" (acre_api_fnc_setCustomSignalFunc) olarak kaydedilir. TC2 veri kararıyla AYNI hesabı (netLinkCore) kullanır,
    böylece telsizde ses kesildiğinde TC2 tabletinde de veri kesilir ve tersi.

    ACRE2 bu işlevi şu argümanlarla çağırır (acre2/addons/sys_signal/fnc_getSignalCore.sqf başlığı):
        0: frekans MHz <NUMBER>            (kullanılmaz: TC2 frekans tablosu esas, bkz. netFreqOf)
        1: verici gücü mW <NUMBER>         (kullanılmaz: menzil tablosu telsiz tipine bağlıdır)
        2: alıcı telsiz kimliği <STRING>   ("ACRE_PRC152_ID_3")
        3: verici telsiz kimliği <STRING>
    Dönüş (ACRE2 belgesi): [sinyal yüzdesi 0..1, sinyal dBm]
        yüzde = margin / 30 (margin <= 0 -> 0 -> ses yok); dBm = -100 + margin (görüntü/gürültü için yaklaşık).

    Konum bulunamazsa (telsiz kimliği hiçbir birimde yok) ACRE2'nin sesi bozulmasın diye TAM sinyal döner ve RPT'ye bir kez yazılır.
*/

// 0 (frekans) ve 1 (güç) bilerek okunmaz: TC2 tabloları esastır.
params ["", "", ["_receiverId", "", [""]], ["_transmitterId", "", [""]]];

private _rx = [_receiverId] call TC2_fnc_netRadioPos;
private _tx = [_transmitterId] call TC2_fnc_netRadioPos;

if (_rx isEqualTo [] || {_tx isEqualTo []}) exitWith {
    if !(missionNamespace getVariable ["TC2_net_acreWarned", false]) then {
        missionNamespace setVariable ["TC2_net_acreWarned", true];
        diag_log format ["[TC2][NET] ACRE2 sinyal kancasi: konum bulunamadi (alici=%1 verici=%2); tam sinyal donuldu. Bu uyari bir kez yazilir.", _receiverId, _transmitterId];
    };
    [1, -70]
};

// "ACRE_PRC152_ID_3" -> "ACRE_PRC152"
private _at = _transmitterId find "_ID_";
private _base = if (_at > 0) then {_transmitterId select [0, _at]} else {_transmitterId};

private _margin = ([_tx, _rx, _base] call TC2_fnc_netLinkCore) select 0;

[((_margin / 30) max 0) min 1, ((-100 + _margin) max -130) min -30]
