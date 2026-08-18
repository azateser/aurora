# Aurora

Linux için macOS benzeri bir masaüstü kabuğu. KWin compositor'ünün
üzerinde çalışır, arayüzün tamamı QML ile yazılmıştır.

Şu an dock katmanı tamamlanmıştır: büyütme dalgası, sürükle-bırak,
bağlam menüsü, gerçek uygulama entegrasyonu, cam efekti ve blur.

---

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

---

## Dizin yapısı

```
shell/
  shell.qml              tam kabuk giriş noktası
  dock-only.qml          yalnızca dock (mevcut masaüstü üzerinde)
  Aurora/Design/         tasarım sistemi (Tokens, Config)
  Aurora/Services/       veri katmanı (Apps)
  modules/               Dock, TopBar, Wallpaper
  components/            ContextMenu, MenuPanel
assets/icons/            macOS ikonları (.desktop kimliğiyle adlandırılmış)
scripts/                 çalıştırma ve geliştirme betikleri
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

## Lisans notu

`assets/icons/` altındaki ikonlar Apple'ın tasarımlarının
kopyalarıdır ve yalnızca kişisel kullanım içindir. Proje
dağıtılacaksa bu klasör değiştirilmelidir; kod bunu destekler,
dosya adları aynı kaldığı sürece başka bir set sorunsuz çalışır.
