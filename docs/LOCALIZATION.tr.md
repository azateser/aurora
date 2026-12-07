# Aurora yerelleştirme

[English](LOCALIZATION.md)

## Genel bakış

Aurora, arayüz metinlerini çevirmek için `shell/Aurora/Services/qmldir` dosyasında kayıtlı `I18n` adlı bir QML singleton bileşeni kullanır. Quickshell'in `FileView` bileşeni UTF-8 kodlu JSON çeviri dosyalarını ek çalışma zamanı bağımlılığı olmadan okur. Altı dil desteklenir: İngilizce (`en`), İtalyanca (`it`), Fransızca (`fr`), Almanca (`de`), İspanyolca (`es`) ve Türkçe (`tr`). Her dosyada 97 anahtar bulunur.

## Dil seçimi ve varsayılan dile dönüş

Varsayılan olarak `I18n.language` değeri `auto` şeklindedir. Servis sırasıyla `LC_ALL`, `LC_MESSAGES`, `LANG` değişkenlerini (boş değerleri atlayarak), son olarak da `Qt.locale().name` değerini kontrol eder. Küçük harfli dil kodunu çıkarır ve `supportedLanguages` listesini kontrol eder. Desteklenmeyen diller için İngilizce seçilir. `I18n.tr(key)` her anahtar için önce seçili dildeki çeviriyi, sonra İngilizce karşılığını, her iki dosyada da metin bulunamazsa anahtarın kendisini döndürür. Geçersiz JSON için günlük kaydı oluşturulur ve sözlük boş kabul edilir. Dil, işlemin ortam değişkenlerinden belirlenir; ortam değişkenlerini veya çeviri dosyalarını değiştirdikten sonra Aurora'yı yeniden başlatın. Kullanıcı arayüzünde ayrı bir dil seçici yoktur.

## Çeviri ekleme ve düzenleme

1. Çeviri dosyaları `shell/Aurora/Services/translations/` dizinindedir. `en.json` dosyasını referans alın ve yeni dil koduyla adlandırılmış bir dosyaya, örneğin `pt.json` dosyasına kopyalayın.
2. Anahtarları değil, değerleri çevirin. UTF-8 kodlamasını ve geçerli JSON biçimini koruyun. Varsa yer tutucuları ve biçimlendirmeyi koruyun; tanımlayıcıları ve komutları değiştirmeyin.
3. Yeni dil kodunu `shell/Aurora/Services/I18n.qml` dosyasındaki `supportedLanguages` listesine ekleyin.
4. Yeni arayüz metinleri için ilgili QML bileşeninde `Aurora.Services` modülünü içe aktarın ve açıklayıcı, sabit bir anahtar kullanın: örneğin `I18n.tr("common.open")`. Anahtarı İngilizce ve diğer çeviri dosyalarına ekleyin. Çevrilmiş etiketleri işlem veya kategori tanımlayıcısı ya da kaydedilen ayar değeri olarak kullanmayın.
5. Aşağıdaki yöntemle yeni dili ve İngilizceye dönüş davranışını test edin. Uzun metinleri, menü genişliklerini, araç ipuçlarını ve iletişim kutularını kontrol edin.

`Apps.qml` içindeki uygulama tarayıcısı ayrıca masaüstü dosyalarının `[Desktop Entry]` bölümündeki yerelleştirilmiş `Name[...]` alanlarını arar. Önce yerel ayara özgü seçenekleri, ardından `Name` alanını kullanır. Bu nedenle Aurora arayüzü İngilizceye dönse bile uygulama adları sistem dilinde görünebilir.

## Geçici dil değişkenleriyle dock testi

Aşağıdaki komutları terminalde Aurora deposunun kök dizininden çalıştırın. Komutlar yalnızca başlatılan işlemi ve alt işlemlerini etkiler; masaüstünün kalıcı dil ayarlarını değiştirmez. Mevcut `scripts/dock.sh` betiği `QML_IMPORT_PATH` değişkenini ayarlar. Dock'u başlatmak için doğrudan Quickshell yerine bu betiği kullanın.

`locale -a` komutuyla sistemdeki yerel ayarları kontrol edin. Test edilen yerel ayar kurulu değilse özel çeviri servisi ortam değişkenini yine okuyabilir; ancak Qt veya diğer uygulamalar uyarı verebilir ya da farklı bir yerel ayar kullanabilir. Tam kapsamlı bir test için kurulu bir yerel ayar kullanın.

**Her testten önce** çalışan dock'u durdurun:

```sh
quickshell kill --path "$PWD/shell/dock-only.qml"
```

Ardından test etmek istediğiniz dile ait **tek bir** komutu çalıştırın:

```sh
# İngilizce
 env LC_ALL=en_US.UTF-8 LC_MESSAGES=en_US.UTF-8 LANG=en_US.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# İtalyanca
 env LC_ALL=it_IT.UTF-8 LC_MESSAGES=it_IT.UTF-8 LANG=it_IT.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Fransızca
 env LC_ALL=fr_FR.UTF-8 LC_MESSAGES=fr_FR.UTF-8 LANG=fr_FR.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Almanca
 env LC_ALL=de_DE.UTF-8 LC_MESSAGES=de_DE.UTF-8 LANG=de_DE.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# İspanyolca
 env LC_ALL=es_ES.UTF-8 LC_MESSAGES=es_ES.UTF-8 LANG=es_ES.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Türkçe
 env LC_ALL=tr_TR.UTF-8 LC_MESSAGES=tr_TR.UTF-8 LANG=tr_TR.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
# Desteklenmeyen dil: Aurora arayüzü İngilizceye dönmelidir
 env LC_ALL=pt_PT.UTF-8 LC_MESSAGES=pt_PT.UTF-8 LANG=pt_PT.UTF-8 nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
```

Her testte dock bağlam menülerini, araç ipuçlarını, ayarları ve arama alanındaki yer tutucu metni inceleyin. İşlemlerin çalıştığını ve metin yerine çeviri anahtarlarının görünmediğini kontrol edin. Hatalar için `/tmp/aurora-dock.log` dosyasını inceleyin. Tek bir eksik anahtarı test etmek için geçici bir test kopyasında İngilizce dışındaki bir çeviri dosyasından bir anahtarı kaldırıp yeniden başlatın; İngilizce karşılığı görünmelidir. Testten sonra dosyayı eski haline getirin.

Normal sistem diline dönmek için dock'u tekrar durdurun ve normal oturum ortamına sahip bir terminalden dil değişkenlerini değiştirmeden başlatın:

```sh
quickshell kill --path "$PWD/shell/dock-only.qml"
nohup ./scripts/dock.sh > /tmp/aurora-dock.log 2>&1 &
```

## Doğrulama ve sınırlamalar

Çeviri dosyalarının anahtar kümeleri aynıdır. CachyOS/KDE Plasma ve Quickshell 0.3.2 üzerinde dock modunda yapılan ön testler İtalyanca, İngilizce, Fransızca ve Türkçeyi kapsadı; Almanca ayarlar görsel olarak, İspanyolca ise kısmen kontrol edildi. Desteklenmeyen dil ve eksik anahtar davranışları ayrıca doğrulanmalıdır. Uygulama başlatıcı, yığın paneli ve üst çubuk dahil tam kabuk bileşenlerinin çalışma zamanı testleri henüz tamamlanmamıştır. Özellikle Türkçe için ana dili konuşan kişilerin incelemesi memnuniyetle karşılanır. Yalnızca dock modundaki Çöp Kutusunu Boşalt sinyaliyle ilgili ayrı hata düzeltmesi bu yerelleştirme katkısına dahil değildir. Mevcut devre dışı ayar bölümleri devre dışı kalır. Çeviri dosyalarının çalışma sırasında otomatik olarak yeniden yüklenmesi garanti edilmez; güvenilir testler için yeniden başlatın.
