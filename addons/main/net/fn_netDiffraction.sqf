/*
    Fonksiyon: TC2_fnc_netDiffraction
    Çalışma yeri: Her makine (saf hesap; netLinkCore çağırır)

    Bir yükseklik profilindeki knife-edge difraksiyon kaybını (dB) verir. ITU-R P.526 yaklaşımı, Deygout yöntemi:
        J(v) = 6,9 + 20·log10( sqrt((v-0,1)^2 + 1) + v - 0,1 ),  v > -0,78
    Ana engel (en büyük v) her zaman hesaba girer (v > -0,78: Fresnel bölgesini sıyırması da kayıp sayılır).
    İKİNCİL engeller (en çok 2) yalnızca hattı GERÇEKTEN kesiyorsa (v > 0) sayılır; aksi halde düz zeminde bile
    sıyırma noktaları üst üste toplanıp ~17 dB sahte kayıp doğurur.

    Parametreler:
        0: etkin yükseklikler, eşit aralıklı, uçlar dahil (arazi + eğrilik; uçlarda anten) <ARRAY of NUMBER>
        1: yatay mesafe, metre <NUMBER>
        2: dalga boyu, metre <NUMBER>

    Dönüş: kayıp dB <NUMBER>
*/

params [["_h", [], [[]]], ["_distance", 1, [0]], ["_lambda", 2, [0]]];

private _steps = (count _h) - 1;
if (_steps < 2) exitWith {0};

private _loss = 0;
private _edges = 0;
private _first = true;
private _stack = [[0, _steps]];

while {_edges < 3 && {count _stack > 0}} do {
    private _segment = _stack deleteAt (count _stack - 1);
    _segment params ["_i0", "_i1"];

    if (_i1 - _i0 >= 2) then {
        private _z0 = _h select _i0;
        private _z1 = _h select _i1;
        private _length = (_i1 - _i0) * (_distance / _steps);
        private _bestNu = -1000;
        private _bestK = -1;

        for "_k" from (_i0 + 1) to (_i1 - 1) do {
            private _frac = (_k - _i0) / (_i1 - _i0);
            private _s1 = _frac * _length;
            private _s2 = _length - _s1;
            private _clearance = (_h select _k) - (_z0 + _frac * (_z1 - _z0));
            private _nu = _clearance * (sqrt (2 * _length / (_lambda * _s1 * _s2)));
            if (_nu > _bestNu) then {
                _bestNu = _nu;
                _bestK = _k;
            };
        };

        private _threshold = if (_first) then {-0.78} else {0};
        if (_bestNu > _threshold) then {
            _loss = _loss + 6.9 + 20 * (log ((sqrt (((_bestNu - 0.1) ^ 2) + 1)) + _bestNu - 0.1));
            _edges = _edges + 1;
            _stack pushBack [_i0, _bestK];
            _stack pushBack [_bestK, _i1];
        };
        _first = false;
    };
};

_loss
