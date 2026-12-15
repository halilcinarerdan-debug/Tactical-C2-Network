/*
    Fonksiyon: TC2_fnc_netInitSettings
    Çalışma yeri: TÜM makineler (XEH_preInit.sqf çağırır)

    Ağ (ACRE2) CBA ayarları. Sunucu da kaydeder; menzil kararını sunucu kendi değerleriyle verir.
*/

[
    "TC2_net_ranges",
    "EDITBOX",
    ["Telsiz menzil tablosu (metre)", "Biçim: TELSIZ_SINIFI:menzil,TELSIZ_SINIFI:menzil,...,default:menzil (virgülle ayırın; ';' ve '=' CBA ayar dosyasını (cba_settings.sqf) bozduğu için kullanılmaz, eski biçim de okunur). Terminaller arası mesaj yalnızca AYNI telsiz tipi ve AYNI kanalda, bu menzil içindeyse iletilir. Bu ACRE2'nin arazi modeli değil, sabit menzil tablosudur."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    "ACRE_PRC343:500,ACRE_PRC148:5000,ACRE_PRC152:8000,ACRE_PRC117F:20000,ACRE_PRC77:15000,ACRE_BF888S:1500,ACRE_SEM52SL:3000,ACRE_SEM70:10000,default:3000",
    true
] call CBA_settings_fnc_init;

// ---------------------------------------------------------------------------------------------------------
// Arazi / sinyal modeli (ses ve veri tutarlılığı). Ayrıntı: docs/ACRE_SINYAL.md
// ---------------------------------------------------------------------------------------------------------

[
    "TC2_net_model",
    "LIST",
    ["Sinyal modeli", "Klasik: yalnızca mesafe <= menzil (eski davranış). Arazi: mesafe kaybı + arazi (difraksiyon, dünya eğriliği) + bina engeli; ACRE2 kancası açıksa ses de aynı hesabı kullanır. Menzil tablosu her iki modelde 'engelsiz menzil' olarak esastır."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    [[0, 1], ["Klasik (yalnızca mesafe)", "Arazi (hat görüşü + engel)"], 1],
    true
] call CBA_settings_fnc_init;

[
    "TC2_net_acreHook",
    "CHECKBOX",
    ["ACRE2 sesini TC2 sinyal hesabına bağla (isteğe bağlı)", "VARSAYILAN KAPALI: ACRE2 kendi sinyal modelini kullanır, hiçbir şeyine dokunulmaz; TC2 verisi kendi modeliyle karar verir (sapmayı 'Sinyal payı ofseti' ile ölçerek kapatın, bkz. docs/ACRE_SINYAL.md). Açılırsa TC2 sinyal hesabı ACRE2'nin özel sinyal işlevi olarak kaydedilir (acre_api_fnc_setCustomSignalFunc): ses ve veri tam aynı kararı verir ama ACRE2'nin yerleşik modeli (LOS / Longley-Rice) DEVRE DIŞI kalır ve ses menzilleri TC2 menzil tablosuna göre kısalır. Mission'un kendi setCustomSignalFunc çağrısı bunu geçersiz kılar."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    false,
    true,
    {call TC2_fnc_netAcreHook}
] call CBA_settings_fnc_init;

[
    "TC2_net_terrain",
    "SLIDER",
    ["Arazi etkisi çarpanı", "Tepe/arazi engel kaybının (dB) çarpanı. 0 = arazi etkisiz, 1 = hesaplanan, 2 = iki katı. Yalnızca 'Arazi' modelinde."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    [0, 2, 1, 1],
    true
] call CBA_settings_fnc_init;

[
    "TC2_net_bldgLoss",
    "SLIDER",
    ["Bina kaybı (dB / bina)", "Hattı kesen her bina için eklenen kayıp (en çok 3 bina, yalnızca 2 km altı). 0 = bina etkisiz. Yalnızca 'Arazi' modelinde."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    [0, 15, 6, 0],
    true
] call CBA_settings_fnc_init;

[
    "TC2_net_freqs",
    "EDITBOX",
    ["Telsiz frekans tablosu (MHz)", "Biçim: TELSIZ_SINIFI:MHz,...,default:MHz. Yalnızca engel (difraksiyon) kaybında kullanılır; ses ve veri aynı tabloyu kullanır. Değerler yaklaşıktır (PRC-343 bandı doğrulanmadı), gerekirse düzeltin."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    "ACRE_PRC343:400,ACRE_PRC148:150,ACRE_PRC152:150,ACRE_PRC117F:150,ACRE_PRC77:50,ACRE_BF888S:440,ACRE_SEM52SL:50,ACRE_SEM70:50,default:150",
    true
] call CBA_settings_fnc_init;

[
    "TC2_net_offset",
    "SLIDER",
    ["Sinyal payı ofseti (dB)", "Kalibrasyon: TC2 modelinin ACRE2 sesine göre fazla cömert/sert olmasını tek sayıyla kapatır. Pozitif = bağlantı daha kolay kurulur (menzil uzar), negatif = daha zor. Değeri 'TC2_fnc_debugNetCalib' ölçümlerinden önerilen sayıyla girin (docs/ACRE_SINYAL.md). 0 = ayarsız."],
    ["Tactical C2 Network", "Ağ (ACRE2)"],
    [-30, 30, 0, 1],
    true
] call CBA_settings_fnc_init;
