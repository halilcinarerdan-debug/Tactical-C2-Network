# ACRE2 ile tutarlı sinyal / arazi modeli

**Amaç:** telsizde ses kesildiğinde TC2 tabletinde de veri kesilsin (ve tersi).

**Varsayılan çalışma biçimi (ACRE2'ye DOKUNMAZ):** ACRE2 sesi kendi modeliyle çalışır; TC2 verisi kendi bağımsız modeliyle (`netLinkCore`) karar verir. İkisi ayrı hesap olduğu için eşikte küçük sapma olabilir; bunu **ölçerek** tek bir sayıyla (*Sinyal payı ofseti*) kapatırsınız (aşağıda "Kalibrasyon").
**İsteğe bağlı tam tutarlılık:** *ACRE2 sesini TC2 sinyal hesabına bağla* açılırsa ses de aynı hesabı kullanır (ACRE2'nin yerleşik modeli devre dışı kalır, ses menzilleri TC2 tablosuna göre kısalır).

## Nasıl çalışır

```
                 netLinkCore  (tek hesap)
                  /          \
 TC2 verisi: netLink          ACRE2 sesi: netAcreSignal
 (ağ eşleri, COP, işaretler,   (acre_api_fnc_setCustomSignalFunc ile kayıtlı)
  kask kamerası)
```

`TC2_fnc_netLinkCore [konumA, konumB, telsiz]` bağlantı payını (margin, dB) verir:

```
margin = 20·log10(menzil / mesafe)  −  engel kaybı
```

* **Menzil:** mevcut CBA tablosu (PRC-343 500 m … PRC-117F 20 km) = "engelsiz menzil". Engel yoksa `margin > 0 ⇔ mesafe < menzil` (eski kuralla aynı).
* **Arazi:** hat boyunca 6–48 yükseklik örneği + dünya eğriliği (4/3 etkin yarıçap); knife-edge difraksiyon (`netDiffraction`: ITU-R P.526 yaklaşımı, Deygout, en çok 3 kenar, üst sınır 45 dB). Telsiz frekansı tablosundan ( `TC2_net_freqs` ) hesaplanır.
  **Kalibrasyon:** kayıp, iki uç arasındaki *düz eğimli zemine* göre ölçülür (`gerçek profil − düz referans`), böylece düz arazide engel kaybı **0**'dır ve menzil tablosu "düz arazide menzil" olarak kalır. İkincil engeller yalnızca hattı gerçekten kesiyorsa sayılır. (İlk sürümde bu kalibrasyon yoktu: düz zeminde bile ~17 dB sahte kayıp çıkıyor ve 3 km'de tavana çarpıyordu; ilk testte bulundu ve düzeltildi.)
  Yaklaşık beklenen ek kayıplar (PRC-152, ~150 MHz, hat ortasında sırt): 10 m sırt ≈ 2–7 dB, 40 m ≈ 9–19 dB, 80 m ≈ 14–25 dB; mesafe arttıkça aynı sırt daha az kayıp ekler.
* **Bina:** hattı kesen binalar (`lineIntersectsSurfaces`), bina başına sabit dB (varsayılan 6, en çok 3 bina, yalnızca 2 km altı).
* **Karar:** TC2 `margin > 0` ise bağlantı var. ACRE2'ye sinyal yüzdesi `margin / 30` (0..1) olarak verilir; `margin ≤ 0` ⇒ yüzde 0 ⇒ ses yok. İkisi aynı eşikte kesilir.

## CBA ayarları (`Tactical C2 Network > Ağ (ACRE2)`)

| Ayar | Varsayılan | Anlamı |
|------|-----------|--------|
| Sinyal modeli | Arazi | *Klasik* = yalnızca mesafe (eski davranış), *Arazi* = engel dahil |
| ACRE2 sesini TC2 sinyal hesabına bağla | **kapalı** | Açılırsa ses de TC2 hesabını kullanır (tam tutarlı ama ACRE2'nin kendi modeli devre dışı). Kapalıyken ACRE2'ye hiç dokunulmaz |
| Sinyal payı ofseti (dB) | 0 | Kalibrasyon: modelin ses karşısında fazla cömert/sert olmasını tek sayıyla kapatır (`debugNetCalib` önerir) |
| Arazi etkisi çarpanı | 1 | 0 = arazi etkisiz, 2 = iki katı |
| Bina kaybı (dB / bina) | 6 | 0 = bina etkisiz |
| Telsiz frekans tablosu (MHz) | bkz. ayar | Yalnızca difraksiyonda kullanılır; **yaklaşık değerler** |
| Telsiz menzil tablosu (m) | bkz. Aşama 3 | Engelsiz menzil |

Hızlı geri alma: *Sinyal modeli = Klasik* ⇒ TC2 verisi eski (yalnızca mesafe) davranışa döner. ACRE2 kancası zaten varsayılan kapalıdır.

## Kalibrasyon (ACRE2'ye dokunmadan, ölçerek; iki gerçek oyuncu, ~10–15 dk)

Amaç: ACRE2 sesinin kesildiği yerle TC2 modelinin kestiği yeri tek bir ofsetle hizalamak. Aynı telsiz tipini (ör. PRC-152) iki oyuncu da alsın, aynı kanalda olsun. Debug konsolu **Local Exec**.

1. Biriniz sabit durur, diğeri uzaklaşır / bir dünün arkasına geçer. Telsizle konuşurken **ses kesildiği anda**: `[false] call TC2_fnc_debugNetCalib;`
2. Geri yaklaşıp **ses geri geldiği (sınırdaki) anda**: `[true] call TC2_fnc_debugNetCalib;`
3. En az **3 kesilme + 3 ses-var** örneği alın; farklı mesafe ve arazi koşullarında (açık arazi, dünün arkası). Örnekleri menzilin **altında** alın.
4. `["OZET"] call TC2_fnc_debugNetCalib;` ⇒ önerilen **Sinyal payı ofseti** (dB) verilir (panoya da kopyalanır). CBA ayarına girin.
5. `["SIL"] call TC2_fnc_debugNetCalib;` ile kayıtları temizleyip kontrol örnekleri alın (ofset artık 0'a yakın hata vermeli).

Çıktı "ÇAKIŞMA" derse tek ofset yetmiyor demektir (ör. açık arazide cömert, dünün arkasında sert): önce *Arazi etkisi çarpanını* değiştirin, sonra tekrar ölçün.

**Beklenen doğruluk:** net durumlarda ses ve veri aynı karar verir; kesilme eşiğinin ±birkaç dB civarında farklı anlarda geçiş yapabilirler (ACRE2'nin yansıma ve anten hesabı modelde yok).

## Test (iki oyuncu ya da bir oyuncu + simüle eş)

Debug konsolu, **Local Exec** (sunucuda tutarlılık için **Server Exec** de dene):

```sqf
[cursorObject, "ACRE_PRC152"] call TC2_fnc_debugNetLink;   // mesafe / menzil / engel kaybı / margin / karar
```

**Engel kaybı beklenenden çok yüksek çıkarsa** kenar kenar dökümü alın (panoya da kopyalanır):

```sqf
private _p = player getPos [500, 90]; _p set [2, getTerrainHeightASL _p];
[_p, "ACRE_PRC152"] call TC2_fnc_debugNetProfile;
```

Çıktıda uç yükseklikleri, profilin en düşük/en yüksek noktası, gerçek ve düz-referans kayıp ve hesaba giren her engel kenarı (başlangıçtan mesafe, hat üstü yükseklik m, v, J dB) görünür.

1. **Açık arazi:** iki oyuncu menzilin yarısı kadar uzakta, arada engel yok. Beklenen: `engel kaybi = 0`, `baglanti = VAR`; telsizde ses var; tablette (COP) dost görünür.
2. **Tepe gölgesi:** aynı mesafe, arada bir tepe/sırt olacak şekilde yer değiştirin. Beklenen: `engel kaybi` yükselir, `margin ≤ 0` ise `baglanti = YOK`; **telsizde ses kesilir** ve **tablette dost kaybolur** (en geç 5 sn: sekme verisi 5 sn'de bir yenilenir).
3. **Bina:** menzil içinde, hattı bir bina kesecek şekilde durun. Beklenen: bina başına kayıp eklenir (bina sayısı en çok 3).
4. **Menzil aşımı:** menzil dışına çıkın. Beklenen: `margin < 0`, ses ve veri birlikte kesilir.
5. **Ses = veri:** kancayı kapatın (`ACRE2 sesini ... = kapalı`). Aynı yerde ses ACRE2'nin kendi modeline döner; TC2 verisi aynı kalır. Farklı karar görürseniz bu, kancanın tutarlılığı sağladığının kanıtıdır.
6. **Kanca etkin mi:** `debugNetLink` çıktısındaki `ACRE kancasi=true` (ACRE2 yoksa `false`).
7. **RPT:** `[TC2][NET] ACRE2 sinyal kancasi: konum bulunamadi ...` görürseniz o telsiz için konum çözülemedi; ses bozulmasın diye tam sinyal verildi (aşağıya bak).

## Bilinen sınırlar (dürüstçe)

* **Oyun içi doğrulanmadı.** Yalnızca `sqflint` ve ACRE2 kaynağının (GitHub, `master`) okunmasıyla yazıldı. Bütün ses tarafı testi sizde.
* **ACRE2'nin yerleşik sinyal modeli devre dışı kalır** (kanca açıkken): ACRE2'nin Longley-Rice / çok yollu hesabı, güç ve duyarlılık değerleri kullanılmaz. Ses, TC2 tablosundaki menzil ve frekanslara göre kesilir. Yani "ACRE2 ile aynı sayılar" değil, "ACRE2 ile aynı **karar**" garanti edilir.
* **ACRE2'nin kodunda doğrulanamayanlar:** özel işlevin sunucuda mı istemcide mi çalıştığı ve ACRE2'nin çok düşük yüzdeyi nasıl ele aldığı. Bu yüzden kanca her makinede kurulur. Konum, ACRE2'nin **dahili** `acre_sys_radio_fnc_getRadioPos` işleviyle (ACRE2'nin özel sinyal belgesi de bunu kullanır) ya da envanter taramasıyla bulunur; ACRE2 güncellemesi dahili işlevi değiştirirse envanter taraması devreye girer.
* **Argümanlar:** ACRE2 `[frekans MHz, güç mW, alıcı kimliği, verici kimliği]` verir. Frekans ve güç **kullanılmaz** (TC2 tabloları esas); dBm çıktısı `-100 + margin` ile yaklaşıktır.
* **Konum bulunamazsa** ses bozulmasın diye tam sinyal verilir (RPT'ye bir kez yazılır).
* **Mission'un kendi `setCustomSignalFunc` çağrısı** kancayı geçersiz kılar; iki mod da kullanırsa son kuran kazanır.
* **Ağaçlar ve harita bitki örtüsü** hesaba katılmaz; yalnızca arazi ve binalar. Dedicated sunucuda harita binalarının `lineIntersectsSurfaces` ile görünmesi doğrulanmadı (*Bina kaybı = 0* ile kapatılabilir).
* **Frekans tablosu yaklaşıktır** (özellikle PRC-343 bandı doğrulanmadı) ve yalnızca engel kaybının sertliğini etkiler.
* **Gecikme:** veri sekme açıkken 5 sn'de bir yenilendiği için kopuş tabletlerde en çok ~5 sn geç yansır. Ses anında kesilebilir. Başka oyuncunun saha kaydı 25 sn tazedir ama bağlantı kararı o oyuncunun **canlı** konumuyla verilir.
* **OPORD/belgeler** fiziksel terminalde telsizsiz de okunur (tasarım kararı, `opordPoll`/`opordEdit`); bu, sinyal modelinden bağımsızdır.
