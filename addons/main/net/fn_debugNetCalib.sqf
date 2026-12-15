/*
    Fonksiyon: TC2_fnc_debugNetCalib
    Çalışma yeri: İSTEMCİ (debug konsolu "Local Exec"). İki gerçek oyuncu gerekir.

    KALİBRASYON: TC2 modelini ACRE2 sesine ölçerek yaklaştırır; ACRE2'ye dokunmaz. Ses kesilince / geri gelince komutu çalıştırın,
    TC2'nin o andaki ham payı (ofsetsiz margin, dB) kaydedilir. Yeterli örnekten sonra "OZET" önerilen ofseti verir.

    Kullanım:
        [false] call TC2_fnc_debugNetCalib;      // telsizde SES KESİLDİ (karşı oyuncu artık duyulmuyor)
        [true]  call TC2_fnc_debugNetCalib;      // telsizde SES VAR (karşı oyuncu duyuluyor, sınırda)
        ["OZET"] call TC2_fnc_debugNetCalib;     // önerilen CBA "Sinyal payı ofseti" değeri
        ["SIL"]  call TC2_fnc_debugNetCalib;     // kayıtları sil

    Parametreler:
        0: ses var mı <BOOL>  ya da komut <STRING> ("OZET" | "SIL")
        1: karşı oyuncu <OBJECT>   (varsayılan: en yakın diğer oyuncu)
        2: telsiz taban sınıfı <STRING> (varsayılan: aktif ACRE telsizinden okunur)

    Not: örnekleri menzil İÇİNDE (telsiz menzilinin altında) alın; menzil dışında engel kaybı hesaplanmadığı için pay eksik görünür.

    Dönüş: açıklama <STRING> (panoya da kopyalanır)
*/

params [["_mode", true, [true, ""]], ["_target", objNull, [objNull]], ["_base", "", [""]]];

private _log = missionNamespace getVariable ["TC2_net_calibLog", []];
private _offset = missionNamespace getVariable ["TC2_net_offset", 0];

if (_mode isEqualType "") exitWith {
    if ((toUpper _mode) isEqualTo "SIL") exitWith {
        missionNamespace setVariable ["TC2_net_calibLog", []];
        "kalibrasyon kayitlari silindi"
    };

    private _cut = (_log select {!(_x select 0)}) apply {_x select 3};
    private _heard = (_log select {_x select 0}) apply {_x select 3};
    private _text = "";

    if (_cut isEqualTo [] || {_heard isEqualTo []}) then {
        _text = format ["Yetersiz ornek: ses KESILDI=%1, ses VAR=%2. Her ikisinden de en az bir ornek gerekir (ideal: 3'er).", count _cut, count _heard];
    } else {
        private _maxCut = selectMax _cut;
        private _minHeard = selectMin _heard;
        private _lines = [
            format ["ornek: ses kesildi=%1 (ham pay en yuksek %2 dB) | ses var=%3 (ham pay en dusuk %4 dB) | mevcut ofset=%5 dB", count _cut, (round (_maxCut * 10)) / 10, count _heard, (round (_minHeard * 10)) / 10, _offset]
        ];
        if (_maxCut < _minHeard) then {
            private _suggest = round (-((_maxCut + _minHeard) / 2));
            _lines pushBack format ["TUTARLI. Onerilen CBA 'Sinyal payi ofseti' = %1 dB (kesilme ile ses-var arasi orta nokta).", _suggest];
        } else {
            _lines pushBack format ["CAKISMA: ses kesilen bir ornegin payi (%1 dB), ses duyulan bir ornegin payindan (%2 dB) yuksek. Tek ofset yetmez: arazi carpanini/menzil tablosunu ayri ayri ayarlayin ya da ornekleri tekrarlayin (hep ayni telsiz tipi ve benzer yerler).", (round (_maxCut * 10)) / 10, (round (_minHeard * 10)) / 10];
        };
        _text = _lines joinString endl;
    };

    diag_log ("[TC2][KALIB] " + _text);
    copyToClipboard _text;
    _text
};

// --- Örnek kaydı ---
if (_base isEqualTo "") then {_base = (call TC2_fnc_netGetRadioState) select 2};
if (_base isEqualTo "") exitWith {"telsiz tipi okunamadi: aktif ACRE telsizi gerekir ya da 3. parametre olarak verin"};

if (isNull _target) then {
    private _others = (allPlayers - [ACE_player]) apply {[ACE_player distance _x, _x]};
    _others sort true;
    if (_others isEqualTo []) exitWith {};
    _target = (_others select 0) select 1;
};
if (isNull _target) exitWith {"karsi oyuncu bulunamadi"};

private _core = [getPosASL ACE_player, getPosASL _target, _base] call TC2_fnc_netLinkCore;
private _raw = (_core select 0) - _offset;
private _heardNow = _mode;
_log pushBack [_heardNow, _base, _core select 2, _raw, _core select 1];
missionNamespace setVariable ["TC2_net_calibLog", _log];

private _line = format [
    "[TC2][KALIB] ornek #%1: ses=%2 | tip=%3 | mesafe=%4 m | engel kaybi=%5 dB | ham pay=%6 dB | TC2 karari (ofset %7)=%8",
    count _log, ["KESILDI", "VAR"] select _heardNow, _base, round (_core select 2), (round ((_core select 1) * 10)) / 10, (round (_raw * 10)) / 10, _offset, ["YOK", "VAR"] select ((_raw + _offset) > 0)
];
diag_log _line;
_line
