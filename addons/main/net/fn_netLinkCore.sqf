/*
    Fonksiyon: TC2_fnc_netLinkCore
    Çalışma yeri: Her makine (saf hesap; TC2 verisi VE ACRE2 sesi bu fonksiyonu paylaşır)

    TEK SİNYAL HESABI. İki konum arasındaki bağlantı payını (margin) dB olarak verir:

        margin = 20 * log10(menzil / mesafe)  +  kalibrasyon ofseti  -  engel kaybı

    - Menzil: telsiz tipine göre CBA tablosu (netRangeOf). "Düz, engelsiz arazide bağlantının koptuğu mesafe".
      Engel yoksa margin > 0 <=> mesafe < menzil; yani eski "mesafe <= menzil" kuralıyla aynı sonuç.
    - Engel kaybı (yalnızca model = Arazi):
        * Arazi: hat boyunca yükseklik profili + dünya eğriliği (4/3 etkin yarıçap) -> knife-edge difraksiyon
          (netDiffraction: ITU-R P.526 yaklaşımı, Deygout, en çok 3 kenar). Kayıp, iki uç arasındaki DÜZ eğimli
          zemine göre ölçülür (düz arazide 0), arazi çarpanıyla ölçeklenir.
        * Bina: hattı kesen binalar (lineIntersectsSurfaces), bina başına sabit dB (en çok 3 bina, 2 km altında).
    - ACRE2'nin kendi arazi modeli DEĞİLDİR; aynı fizik yapısındadır (mesafe kaybı + arazi/bina engeli + eğrilik).
      ACRE2 sesi aynı fonksiyona kancalanırsa (netAcreHook) ses ve veri birebir aynı kararı verir.

    Parametreler:
        0: A konumu ASL <ARRAY>
        1: B konumu ASL <ARRAY>
        2: telsiz taban sınıfı <STRING>  ("ACRE_PRC152" ya da "ACRE_PRC152|WEST")
        3: tanı modu <BOOL> (varsayılan false; true = önbelleksiz, 4. öğe olarak profil ayrıntısı döner)

    Dönüş: [margin dB <NUMBER>, engel kaybı dB <NUMBER>, mesafe m <NUMBER>]
*/

params [["_posA", [0, 0, 0], [[]]], ["_posB", [0, 0, 0], [[]]], ["_base", "", [""]], ["_debug", false, [false]]];

private _class = _base;
if (_class find "|" >= 0) then {_class = (_class splitString "|") select 0};

private _distance = (_posA distance _posB) max 1;
private _range = [_class] call TC2_fnc_netRangeOf;
// Kalibrasyon ofseti (dB): TC2 modelini ACRE2 sesine ölçerek yaklaştırır (debugNetCalib önerir).
private _free = 20 * (log (_range / _distance)) + (missionNamespace getVariable ["TC2_net_offset", 0]);

// Klasik model, menzil dışı (engel yalnızca kötüleştirir) ya da çok yakın: örnekleme gerekmez.
private _model = missionNamespace getVariable ["TC2_net_model", 1];
if (_model == 0 || {_free <= 0} || {_distance < 30}) exitWith {[_free, 0, _distance]};

// Önbellek: konum çifti 10 m hücrelere yuvarlanır (arazi/bina sabit; 30 sn). missionNamespace değişkenleri + budama listesi.
private _var = format ["TC2_lc_%1_%2_%3", toLower _class, _posA apply {round (_x / 10)}, _posB apply {round (_x / 10)}];
private _now = diag_tickTime;
private _hit = missionNamespace getVariable [_var, []];
if (!_debug && {!(_hit isEqualTo [])} && {(_now - (_hit select 0)) < 30}) exitWith {[_free - (_hit select 1), _hit select 1, _distance]};

// Anten yüksekliği: konumun 1,5 m üstü.
private _a = _posA vectorAdd [0, 0, 1.5];
private _b = _posB vectorAdd [0, 0, 1.5];

// --- Arazi profili (etkin yükseklikler: arazi + dünya eğriliği şişkinliği) ---
private _frequency = [_class] call TC2_fnc_netFreqOf;
private _lambda = 299.792458 / _frequency;
private _earth = 8494667;                       // 4/3 * 6371000 m
private _steps = ((round (_distance / 40)) max 6) min 48;
private _h = [_a select 2];
private _ref = [_a select 2];                   // referans: iki uç arasında DÜZ eğimli zemin (+ eğrilik)
private _groundA = (getTerrainHeightASL _posA) max 0;
private _groundB = (getTerrainHeightASL _posB) max 0;

for "_i" from 1 to (_steps - 1) do {
    private _t = _i / _steps;
    private _x = (_a select 0) + _t * ((_b select 0) - (_a select 0));
    private _y = (_a select 1) + _t * ((_b select 1) - (_a select 1));
    private _bulge = (_t * _distance) * ((1 - _t) * _distance) / (2 * _earth);
    _h pushBack (((getTerrainHeightASL [_x, _y]) max 0) + _bulge);
    _ref pushBack (_groundA + _t * (_groundB - _groundA) + _bulge);
};
_h pushBack (_b select 2);
_ref pushBack (_b select 2);

// Engel kaybı = gerçek profilin kaybı - düz zemin referansının kaybı. Böylece menzil tablosu
// "düz, engelsiz arazide menzil" kalır ve düz arazide kayıp 0 olur (anten yüksekliği/Fresnel taban kaybı sayılmaz).
private _actual = [_h, _distance, _lambda, _debug] call TC2_fnc_netDiffraction;
private _flat = [_ref, _distance, _lambda, _debug] call TC2_fnc_netDiffraction;
private _lossActual = if (_debug) then {_actual select 0} else {_actual};
private _lossFlat = if (_debug) then {_flat select 0} else {_flat};
private _diffraction = _lossActual - _lossFlat;
private _extra = ((_diffraction max 0) min 45) * (missionNamespace getVariable ["TC2_net_terrain", 1]);

// --- Binalar ---
private _buildingLoss = missionNamespace getVariable ["TC2_net_bldgLoss", 6];
if (_buildingLoss > 0 && {_distance < 2000}) then {
    private _buildings = [];
    {
        private _object = _x select 2;
        if (!isNull _object && {_object isKindOf "Building"}) then {_buildings pushBackUnique _object};
    } forEach (lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 6, "VIEW", "NONE", true]);
    _extra = _extra + ((count _buildings) min 3) * _buildingLoss;
};

if (_debug) exitWith {
    [_free - _extra, _extra, _distance, [_lossActual, _lossFlat, _steps, _lambda, _actual select 1, _flat select 1, _h, _ref, _free]]
};

private _keys = missionNamespace getVariable ["TC2_net_linkKeys", []];
if (count _keys > 500) then {
    {missionNamespace setVariable [_x, nil]} forEach _keys;
    _keys = [];
};
if (_hit isEqualTo []) then {_keys pushBack _var};
missionNamespace setVariable ["TC2_net_linkKeys", _keys];
missionNamespace setVariable [_var, [_now, _extra]];

[_free - _extra, _extra, _distance]
