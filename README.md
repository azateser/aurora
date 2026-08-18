# Aurora

Linux için macOS benzeri bir masaüstü kabuğu. KWin compositor'ünün
üzerinde çalışır, arayüzün tamamı QML ile yazılmıştır.

<!-- Görseller docs/media/ altına eklendiğinde bu yorumu kaldırın.
![Aurora dock](docs/media/dock.png)
-->

## Amaç

Linux masaüstlerinin görünümünü beğenmeyip macOS'un arayüz kalitesini
isteyenler için, **işletim sistemini değiştirmeden** o deneyimi sunmak.

Aurora bir dağıtım ya da compositor değil — mevcut KDE Plasma kurulumunun
üzerine geçen bir arayüz katmanı. Alttaki sistem (KWin, Wayland, pencere
yönetimi) olduğu gibi kalır; Aurora yalnızca gördüğünüz ve dokunduğunuz
kısmı değiştirir.

Hedef "benzer" değil **birebir** olmak: ikon büyütme eğrisi, boşluk
oranları, animasyon süreleri ve renkler Apple'ın kendi ölçülerinden
türetilmiştir. Ayrıntılar aşağıdaki tasarım sistemi bölümünde.

---

## Kurulum

```
git clone <repo> aurora && cd aurora
./scripts/install.sh
```

Kurulum betiği şunları yapar:

- bağımlılıkları denetler
- yardımcı programı derler (küçültme animasyonu için, isteğe bağlı)
- Wayland protokol iznini ve KWin pencere kuralını ayarlar
- **her açılışta başlaması için** otomatik başlatma girdisi oluşturur
- **Plasma panelini gizler** (Aurora dock'u ile çakışmasın diye)
- SF Pro yazı tipini denetler, yoksa Inter'e düşeceğini bildirir

Kaldırmak ve sistemi eski haline döndürmek için:

```
./scripts/uninstall.sh
```

Plasma paneli geri gelir, otomatik başlatma kalkar, KWin kuralı silinir.
Ayarlarınız `~/.config/aurora/` altında korunur.

### SF Pro yazı tipi (isteğe bağlı)

macOS'un yazı tipi Apple'ın lisansı gereği pakete dahil edilemez.
Kendi makinenize kurmak isterseniz:

```
./scripts/install-font.sh
```

Apple'dan indirir (~207 MB) ve kullanıcı dizinine kurar. Kurulmazsa
Aurora açık lisanslı Inter'i kullanır.

**Gerekenler:** `quickshell` (Arch'ta `noctalia-qs`), `qt6-tools`,
KDE Plasma 6 (Wayland). İsteğe bağlı: `gcc` ve `wayland-scanner`
(küçültme animasyonunun dock ikonuna gitmesi için).

## Çalıştırma

Mevcut masaüstünün üzerinde yalnızca dock:

```
./scripts/dock.sh
```

Tam kabuk (duvar kağıdı + üst bar + dock) yalıtılmış bir KWin
oturumunda, hot reload ile:

```
./scripts/dev.sh
```

Ayarlar penceresi dock'taki ayarlar ikonuna sağ tıklayıp
**Aurora Ayarları** ile açılır.

---

<!-- Görseller docs/media/ altına eklendiğinde bu yorumu kaldırın.
     Hangi görsellerin gerektiği: docs/media/README.md

## Ekran görüntüleri

| | |
|---|---|
| ![Büyütme dalgası](docs/media/magnify.png) | ![Bağlam menüsü](docs/media/menu.png) |
| Büyütme dalgası | Bağlam menüsü ve pencere listesi |
| ![Sistem Ayarları](docs/media/settings.png) | ![Dikey dock](docs/media/vertical.png) |
| Sistem Ayarları | Sol kenarda dock |

Küçültme animasyonu ve büyütme dalgası hareketli:

![Genie ve büyütme](docs/media/demo.gif)

-->

## Şu an çalışanlar

**Dock** — macOS'un kosinüs büyütme dalgası, sürükle-bırak yeniden
sıralama, bağlam menüsü, tooltip, zıplama animasyonu, çalışan
göstergeleri, çöp kutusu. Dört ekran kenarında da çalışır.

**Ayarlar** — macOS System Settings düzeninde ayrı bir pencere:
kendi çizdiğimiz trafik ışıkları, yuvarlak köşeler, gölge, kenar çubuğu.
Masaüstü ve Dock paneli sekiz ayarı yönetir.

**Pencere yönetimi** — sağ tık menüsünde uygulamanın açık pencereleri
başlıklarıyla listelenir, tıklayınca o pencereye geçilir. İkona tıklayınca
uygulamanın tüm pencereleri öne gelir.

**Küçültme animasyonu** — Genie (magiclamp) efekti pencereyi uygulamanın
kendi dock ikonuna doğru büzer. Bunun için KWin'e ikon konumları
bildirilir; ayrıntısı aşağıda.

---

## Yol haritası

Sıralama kabaca öncelik sırasına göre.

### Sonraki

- **Üst bar** — şu an yalnızca saat var. Menü çubuğu, durum ikonları,
  kontrol merkezi gerekiyor.
- **Küçültülmüş pencere önizlemesi** — macOS küçültülen pencerenin
  görüntüsünü gösterir; biz uygulama ikonunu gösteriyoruz. KWin'in
  `ScreenShot2.CaptureWindow` metodu var ama ham piksel verisini dosya
  tanıtıcısıyla döndürüyor, ayrı bir yardımcı gerekiyor.
- **Ayarlar panelleri** — Görünüm, Duvar Kağıdı, Ekranlar panelleri
  kenar çubuğunda duruyor ama içleri boş.

### Sonra

- **Launchpad** — şu an Apps ikonu Vicinae'yi açıyor, kendi
  başlatıcımız olmalı.
- **Uygulama tasarım sistemi** — `Aurora/Controls/` altında dokuz kontrol
  var (slider, toggle, popup, checkbox…). Finder, Terminal gibi
  uygulamalar için genişletilmeli.
- **Bildirim merkezi** ve **Spotlight benzeri arama**.

### Bilinen kısıtlar

- **Çalışan uygulama tespiti** süreç listesine bakar; penceresi olmayan
  arka plan servisleri bazen görünebilir. `wlr-foreign-toplevel`
  KWin'de desteklenmediği için doğrudan pencere listesi alınamıyor.
- **Bellek tabanı ~110 MB** — Qt/Mesa GPU bağlamı. Qt'den ayrılmadan
  düşürülemiyor. İleride eklenecek uygulamalar aynı süreçte çalışacağı
  için bu maliyet bir kez ödenir.
- **Çoklu monitör** denenmedi.

---

## Dizin yapısı

```
shell/
  shell.qml              tam kabuk giriş noktası
  dock-only.qml          yalnızca dock (mevcut masaüstü üzerinde)
  Aurora/Design/         tasarım sistemi (Tokens, Config)
  Aurora/Services/       veri katmanı (Apps, Settings, WindowFx, AuroraApps)
  Aurora/Controls/       yeniden kullanılabilir kontroller
  modules/               Dock, TopBar, Wallpaper
  components/            ContextMenu, MenuPanel
  apps/settings/         Sistem Ayarları uygulaması
assets/icons/            dock ikonları (.desktop kimliğiyle adlandırılmış)
assets/settings-icons/   ayarlar paneli ikonları (512px)
assets/glyphs/           SF Symbols (tik, pencere)
helper/                  Wayland yardımcı programı (küçültme hedefi)
scripts/                 kurulum, çalıştırma ve geliştirme betikleri
```

---

## Tasarım sistemi

Tüm görsel değerler `shell/Aurora/Design/Tokens.qml` içindedir.
QML dosyalarında ham renk veya ölçü **yazılmaz**; her değer buradan
okunur. Bir token'ı değiştirmek tüm arayüze yansır.

### Ölçüler

Dock ölçüleri Apple'ın yayımladığı referans görselden ölçülüp
oranlanmıştır (referans: 110 px ikon):

| Değer | Oran | Token |
|---|---|---|
| İkon boyutu | 1.00 | `dockIcon` = 50 |
| İkonlar arası boşluk | 0.327 | `dockGap` = 16 |
| İkon köşe yarıçapı | 0.236 | `dockIconRadius` |
| Zemin köşe yarıçapı | 0.509 | `dockPlateRadius` |
| Yatay kenar boşluğu | 0.291 | `dockPadding` = 14 |
| Dikey kenar boşluğu | 0.309 | `dockPadY` = 15 |

Dikey boşluk üstte ve altta eşittir; gösterge noktası alt boşluğun
içinde yer alır, ek yükseklik istemez.

### Hareket

Büyütme eğrisi kosinüs tabanlıdır: `(1 - cos θ) / 2`. Bu, macOS'un
tersine mühendislikle çıkarılmış eğrisidir; doğrusal ölçekleme veya
`smoothstep` aynı hissi vermez.

`dockCurve` üssü eteklerin ne kadar düz kalacağını belirler. Düşük
değerlerde komşu ikonlar erken tepki verir, yüksek değerlerde yalnızca
imlecin altındaki ikon büyür.

### Renk

Açık ve koyu tema aynı token adlarını paylaşır; `Tokens.dark`
değiştirildiğinde tüm arayüz geçiş yapar. Cam yüzeyler yarı saydamdır
ve KWin'in blur efektiyle birlikte çalışacak şekilde ayarlanmıştır —
blur kapalıysa daha opak görünürler.

---

## Platform kısıtları ve çözümleri

Bu bölüm, geliştirme sırasında karşılaşılan ve kodun biçimini
belirleyen kısıtları kaydeder. Buradaki kararlar keyfi değildir;
değiştirmeden önce nedenini okuyun.

### KWin `wlr-foreign-toplevel-management` desteklemiyor

`ToplevelManager.toplevels` her zaman boştur — bu protokol wlroots'a
özgüdür, KDE'de yoktur. Bu yüzden:

- **Çalışan uygulama tespiti** süreç listesinden yapılır (`ps`).
  Pencere sahipliği bilinmediğinden arka plan servisleri de görünebilir.
- **Pencere işlemleri** (odakla, kapat, gizle) KWin'e geçici bir
  script yüklenerek yapılır. Süreç öldürmek (`pkill`) kullanılamaz:
  `.desktop` dosyasındaki `Exec` adı çoğu zaman gerçek süreç adıyla
  eşleşmez, kalıp genişler ve başka uygulamaları da kapatır.

Süreç adı eşleştirmesi dört yolla denenir: tam ad, `ps` tarafından
15 karaktere kesilmiş hal, ilk parça (`helium-browser` → `helium`),
ve `.desktop` kimliğinin son parçası (`org.kde.konsole` → `konsole`).

### KWin küçültme animasyonunun hedefini bilmiyor

Genie (magiclamp) efekti pencereyi `Window.iconGeometry`'ye doğru büzer.
Bu değer salt okunur ve yalnızca `org_kde_plasma_window_management`
protokolünden doldurulur. Hedef yoksa efekt imleç konumuna gider.

Protokol Wayland registry'sinde **görünmez** — KWin onu bir global filtre
ile gizler. `wayland-info` çıktısında olmaması "derlenmemiş" izlenimi
verir, oysa açılması mümkündür: uygulamanın `.desktop` dosyasına

```
X-KDE-Wayland-Interfaces=org_kde_plasma_window_management
```

anahtarı eklenip `kbuildsycoca6` çalıştırılır. `Exec` yolu ikilinin
gerçek (canonical) yolu olmalıdır.

İki incelik daha: `set_minimized_geometry` KWin'in tanıdığı bir yüzey
ister (yardımcı kendi layer-shell yüzeyini açar), ve yüzey kapanınca
KWin geometriyi düşürür (süreç açık kalmalı).

`helper/README.md` derleme ve kurulum ayrıntılarını içerir.

### Quickshell'in `DesktopEntries` API'si boş dönüyor

Kullanılan pakette (`noctalia-qs`) bu API çalışmıyor. Uygulama
listesi `.desktop` dosyaları doğrudan taranarak oluşturulur.

### `Region` yalnızca dikdörtgen ve elips destekliyor

Blur bölgesi için yuvarlatılmış dikdörtgen yoktur. İki dikdörtgen
(yatay + dikey gövde) ve dört köşe elipsi birleştirilerek kurulur.
Düz bir dikdörtgen kullanılırsa alt köşelerde kare blur taşması
görünür.

### QML tuzakları

- `scale` ve `transform` birlikte tanımlanırsa `scale` yok sayılır.
  Her ikisi de gerekiyorsa tek bir `transform` listesinde verilmelidir.
- `Behavior` bir `readonly property` üzerine konulamaz.
- Bir bileşen kendi içinde örneklenemez; bu yüzden `ContextMenu` ile
  `MenuPanel` ayrı dosyalardadır (alt menü aynı paneli ikinci kez
  kullanır).
- `Process` nesnelerinin `command` bağlaması, nesne kurulurken diğer
  özellikleri henüz göremeyebilir; `Component.onCompleted` içinde
  açıkça atanır.
- JS nesnelerindeki değişiklik QML'e bildirilmez. `entries`,
  `localIcons` gibi sözlükler için ayrı bir sayaç (`revision`)
  tutulur ve bağlamalar onu okur.
- `native` ayrılmış bir kelimedir, özellik adı olarak kullanılamaz.

### Yerleşim hesabı

Dock yerleşimi tek geçişte hesaplanır ve `layout` içinde önbelleğe
alınır. Boyut ve konum ayrı kaynaklardan okunursa (biri ham indeks,
diğeri sıralanmış indeks) ikonlar üst üste biner.

İki indeksleme vardır ve karıştırılmamalıdır:

- **ham indeks** — ikonun modeldeki yeri; *boyutu* buradan okunur
- **sıralanmış indeks** (`order(i)`) — ikonun görsel yuvası;
  *konumu* buradan okunur

Sürükleme sırasında takas eşikleri sabit dinlenme konumlarından
alınır. `centerOf` gibi canlı değerlere bağlanırsa `dropIndex` kendi
kendini besler ve hızlı harekette ikonlar aynı yuvaya düşer.

### Performans

Bellek kullanımı ~140 MB (PSS), boşta CPU %0.3. Bunun ~110 MB'ı
Qt/Mesa'nın GPU bağlamıdır — uygulama kodunun payı ~20 MB'dır.
İkonları küçültmek bu tabanı değiştirmez; ölçülerek doğrulanmıştır.

Süreç taraması boştayken 1500 ms, bir uygulama açılır veya
kapanırken 180 ms aralıkla yapılır. Tarama sonucu `Process.onExited`
içinde hemen uygulanır; bir sonraki tura bırakılırsa tepki süresi
iki katına çıkar.

---

## Kalıcı ayarlar

`~/.config/aurora/dock.json`

```json
{
  "removed": {},   // dock'tan kaldırılan uygulamalar
  "order":   [],   // kullanıcının belirlediği sıra
  "extra":   []    // sabit listede olmayıp eklenen uygulamalar
}
```

Oturum açılışında başlatma ayrı çalışır: `~/.config/autostart` altına
uygulamanın `.desktop` dosyası kopyalanır.

---

## İkonlar

`assets/icons/` altındaki dosyalar sistem temasından önce gelir.
Dosya adı `.desktop` kimliğiyle eşleşmelidir:

```
org.kde.konsole.png      Terminal
aurora.trash.png         Çöp (boş)
aurora.trash-full.png    Çöp (dolu)
_blank.png               tema ikonlarının oturduğu boş macOS karesi
```

İkonlar 256 px'e ölçeklenmiştir; dock en fazla 93 px gösterir.

macOS formatındaki ikonlar kendi squircle şekilleriyle gelir ve
doğrudan çizilir. Sistem temasından gelen ikonlar `_blank.png`
karesinin içine oturtulur, böylece dock boyunca görünüm tutarlı kalır.

---

## Lisans

**Tüm hakları saklıdır.** Aurora ücretsiz kullanılabilir ancak yeniden
dağıtım, değiştirme ve ticari kullanım izne tabidir. Ayrıntılar için
`LICENSE` dosyasına bakın.

Kaynak kod pakette bulunur çünkü QML yorumlanan bir dildir ve yazılımın
çalışması için gereklidir. Görünür olması kullanım koşullarını
değiştirmez.

**Varlıklar ayrıca kapsam dışıdır.** `assets/` altındaki ikonların telif
hakkı Apple Inc.'e aittir.

SF Pro yazı tipi pakete **dahil değildir**. Sisteminizde kuruluysa Aurora
onu kullanır, değilse açık lisanslı Inter'e düşer (`Tokens.qml` içinde
`hasSF`).

Aurora, Apple Inc. ile ilişkili değildir.
