# Görseller

README'de kullanılan ekran görüntüleri ve demo videosu.

## Gerekli dosyalar

| Dosya | İçerik |
|---|---|
| `dock.png` | Üstteki ana görsel — dock, tercihen duvar kağıdı üzerinde |
| `magnify.png` | Fare bir ikonun üzerindeyken büyütme dalgası |
| `menu.png` | Sağ tık menüsü açık, pencere listesi görünür |
| `settings.png` | Sistem Ayarları penceresi, Masaüstü ve Dock paneli |
| `vertical.png` | Dock sol kenarda |
| `demo.gif` | Küçültme (Genie) ve büyütme dalgası hareketli |

## Alma

Ekran görüntüsü:

```
spectacle -b -r -o docs/media/dock.png     # bölge seç
spectacle -b -a -o docs/media/settings.png # etkin pencere
```

Video kaydı (Spectacle'ın kayıt kipi ya da OBS), sonra GIF'e çevirme:

```
ffmpeg -i kayit.mp4 -vf "fps=20,scale=900:-1:flags=lanczos,\
split[a][b];[a]palettegen[p];[b][p]paletteuse" \
  -loop 0 docs/media/demo.gif
```

GIF'i 8 MB altında tutun; gerekirse `fps` ve `scale` değerlerini düşürün.
