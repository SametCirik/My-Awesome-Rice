# SC-AwesomeWM Rice

<p align="center">
  <a href="./README.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg)" alt="English" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_tr.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg)" alt="Türkçe" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_ja.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg)" alt="日本語" width="40">
  </a>
</p>

<p align="center">
  <img src="[https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white)" alt="Arch Linux">
  <img src="[https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white](https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white)" alt="AwesomeWM">
  <img src="[https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white](https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white)" alt="Java">
</p>

Bu depo, sıfırdan inşa edilmiş, ultra düşük bellek tüketimine (~108 MB RSS / ~6.5 MB Lua Heap) sahip yüksek performanslı bir **AwesomeWM** yapılandırmasını içerir. Karanlık arayüz (`#111111`), neon turuncu vurgular (`#FF8800`) ve **Courier Prime / Noto Sans JP** fontları etrafında şekillenen bu rice; estetikten ödün vermeden sistem kaynaklarını (RAM/CPU) en verimli şekilde kullanmak üzere tasarlanmıştır.

---

## 1. AwesomeWM Nedir?

AwesomeWM, X Pencere Sistemi (X11) için geliştirilmiş, yüksek oranda yapılandırılabilir bir dinamik pencere yöneticisidir (Tiling Window Manager).

- Diğer masaüstü ortamlarının aksine devasa arka plan servisleri barındırmaz.
- Yapılandırması ve genişletilmesi tamamen **Lua** programlama dili ile yapılır. Sistemi bir LEGO gibi parçalarına ayırıp, sadece ihtiyaç duyulan bileşenlerle sıfırdan kendi arayüzünüzü inşa etmenize olanak tanır.

---

## 2. Öne Çıkan Özellikler

Standart bir AwesomeWM kurulumunun çok ötesine geçerek sisteme özel masaüstü widget'ları, sıfır bellek sızıntılı (zero-leak) önbellekleme ve harici yönetim araçları entegre edildi:

- **Tag #1 Akıllı Uyku Mimarisi (Zero Background Load):** Tüm masaüstü widget'ları, animasyonlar ve sensör okuyucular **yalnızca Tag #1 aktifken** çalışır. Tag #2 ve diğer çalışma alanlarına geçtiğiniz anda tüm zamanlayıcılar (`gears.timer`) durdurulur, GIF kare tamponları RAM'den boşaltılır ve `cava` gizlenir. Arka planda %0 CPU yükü garanti edilir.
- **Donanım Hızlandırmalı Sistem Monitörü (`desktop_sysmon.lua`):** CPU, RAM (gerçek `MemAvailable` hesabı), Disk ve Sıcaklık değerlerini dairesel grafiklerle (`arcchart`) gösteren, 80°C üstü tehlike ve 100°C üstü için **"Meltdown" (Çekirdek Erimesi)** görsel uyarılı özel widget.
- **Pure Lua + Pango/Cairo Matrix Yağmuru (`desktop_matrix.lua`):** Harici terminal kullanmadan doğrudan Cairo tuvali üzerine çizilen, 11x38 grid sınırlı, sabit bellekli Japonca Katakana/Hiragana dijital yağmur animasyonu.
- **Özel Günler Destekli GIF Motoru (`desktop_gif.lua`):** `GdkPixbuf` tabanlı özel GIF oynatıcı. `Awesome-JSONs/special_days.json` dosyasını kontrol ederek özel günlerde (örn. yılbaşı, doğum günü) o güne özel GIF'i, diğer günlerde ise varsayılan animasyonu oynatır.
- **JSON Tabanlı Kısayol Mimarisi & Java Swing GUI (`ShortcutManager.java`):** `rc.lua` içindeki karmaşık kısayol kodları tamamen tasfiye edilerek `Awesome-JSONs/shortcuts.json` dosyasına taşındı. Yanında gelen bağımlılıksız **Java Swing arayüzü** ile kısayolları görsel olarak ekleyebilir, düzenleyebilir, tuş yakalayabilir (key capture) ve çakışmaları (`Check Conflicts`) kontrol edebilirsiniz.
- **İkili Ada Wibar & Katlanabilir Sistem Tepsisi (Collapsible Systray):** Üst bar iki bağımsız adaya bölünmüştür. Sistem tepsisi (`systray`) varsayılan olarak gizlidir; yeni bildirim geldiğinde turuncu uyarı verir ve `>` butonuyla genişletilebilir.
- **Zero-Fork Üst Bar Widget'ları:** Wi-Fi (`/proc/net/wireless`), Pil (`/sys/class/power_supply/BAT0/capacity`) ve Uptime (`/proc/uptime`) verileri alt kabuk (`bash` fork) oluşturmadan doğrudan Lua dosya G/Ç ile okunur; tüm ikonlar Cairo yüzey önbelleğinde (`icon_cache`) tutulur.
- **Bağımsız Masaüstü Saat, Takvim ve Medya Paneli:** `playerctl` entegreli müzik kontrol kutusu (`desktop_music.lua`), dijital saat (`desktop_clock.lua`), metin tabanlı takvim (`desktop_calendar.lua`) ve Berserk Kurban Damgalı sistem bilgi paneli (`desktop_info.lua`).
- **SC-Rofi Kontrol Merkezi & Siberpunk Başlatıcı:** Kafein Modu, Ağ, Ses ve Dinamik Duvar Kağıdı yönetimini barındıran yarı şeffaf kontrol merkezi.
- **Gömülü Terminal İllüzyonu (Cava) & SC-Avatar:** Masaüstüne sabitlenmiş çerçevesiz ses spektrumu ve her zaman üstte kalan (`sticky`) `sc-avatar` BongoCat pencere kuralları.

---

## 3. Kurulum

Bu yapılandırma Arch Linux tabanlı sistemler için hazırlanmıştır.

### A. Bağımlılıkları Kurun

Resmi depolardan (`pacman`) gerekli paketleri kurun:

```bash
sudo pacman -S alacritty awesome brightnessctl cava earlyoom fcitx5 file-roller gvfs jdk-openjdk playerctl picom rofi spectacle thunar tumbler udiskie wireplumber xautolock yazi zram-generator
```

AUR üzerinden (`yay` veya `paru`) kilit ekranını kurun:

```bash
yay -S betterlockscreen
```

### B. Temayı Sisteme Aktarın

```bash
# Mevcut yapılandırmanızı yedekleyin
mv ~/.config/awesome ~/.config/awesome.bak

# Repoyu klonlayın ve .config dizinine taşıyın
git clone https://github.com/SametCirik/SC-AwesomeWM.git ~/SC-AwesomeWM
mv ~/SC-AwesomeWM ~/.config/awesome
```

AwesomeWM'i `Super (Windows tuşu) + Ctrl + R` ile yeniden başlattığınızda tema aktif olacaktır.

---

## 4. Özel Modüllerin Kullanımı

### A. Kısayol Yöneticisi (Java Swing GUI & JSON)

Kısayollar başlangıçta `rc.lua` içine tanımlıydı. Bu versiyonda ise kısayol verileri `Awesome-JSONs/shortcuts.json` dosyasında tutulur ve `shortcut_manager.lua` tarafından çalışma zamanında yüklenir. Kısayolları grafiksel arayüzle düzenlemek için:

```bash
cd ~/.config/awesome
javac ShortcutManager.java
java ShortcutManager
```

- **Add / Edit / Delete:** Yeni kısayol ekleyin, mevcutları düzenleyin veya silin.
- **Capture Key:** Tuş kombinasyonunu klavyeden basarak otomatik yakalayın.
- **Check Conflicts:** Aynı kapsamda (`global` veya `client`) çakışan tuş atamalarını tek tıkla tespit edin.
- Kaydettikten sonra `Super + Ctrl + R` ile AwesomeWM'i yenilemeniz yeterlidir.

### B. Özel Günler GIF Yapılandırması (`special_days.json`)

Masaüstündeki GIF widget'ı, `~/.config/awesome/Awesome-GIFs/` klasöründeki animasyonları oynatır. Belirli tarihlerde otomatik olarak farklı bir GIF oynatılmasını istiyorsanız `Awesome-JSONs/special_days.json` dosyasını `"AA-GG": "dosya_adi.gif"` formatında düzenleyebilirsiniz:

```json
{
  "01-01": "ascii-donut.gif",
  "10-10": "ascii-fire.gif"
}
```

O gün özel bir gün değilse `desktop_gif.lua` içindeki `GIF_FILE = "fire.gif"` varsayılan olarak oynatılır.

### C. SC-Rofi Kontrol Merkezi (`Super + Shift + D`)

- **Kafein Modu:** Tek tıklamayla `xautolock` sayacını ve X11 ekran kararma (DPMS) modlarını bloke eder.
- **Ağ ve Ses Yönetimi:** Wi-Fi ağlarına bağlanmanızı ve ses çıkış cihazlarınızı yönetmenizi sağlar.
- **Dinamik Duvar Kağıdı Motoru:** `~/.config/awesome/Awesome-Wallpapers/` dizinini tarar; seçtiğiniz görsel anında arka plan olarak uygulanır.

---

## 5. RAM ve Kernel Optimizasyon Rehberi (Önerilen)

AwesomeWM'in kendi Lua çöp toplayıcısı (`collectgarbage`) bu yapılandırmada her 30 saniyede bir otomatik çalışacak şekilde ayarlanmıştır. Sistem genelinde takılmaları (swap/I/O darboğazını) tamamen sıfırlamak için aşağıdaki çekirdek (sysctl) optimizasyonunu uygulamanız önerilir:

### A. Swappiness ve Önbellek Basıncı Ayarı

ZRAM ve disk takas alanı (swap) bulunan sistemlerde çekirdeğin erken sıkıştırma/yazma yapıp CPU'yu kilitlemesini önlemek için `/etc/sysctl.d/99-swappiness.conf` dosyasını oluşturun:

```bash
sudo nano /etc/sysctl.d/99-swappiness.conf
```

İçerisine aşağıdaki parametreleri ekleyin:

```ini
vm.swappiness=15
vm.vfs_cache_pressure=50
vm.page-cluster=0
```

Ayarları anında devreye alın:

```bash
sudo sysctl --system
```

### B. Cava Kare Hızı (Framerate) Optimizasyonu

Masaüstü arka planında çalışan `cava` sürecinin Xorg ve Picom üzerindeki render yükünü düşürmek için `~/.config/cava/config` dosyasında kare hızını 30 FPS ile sınırlandırın ve renkleri senkronize edin:

```ini
[general]
framerate = 30

[color]
gradient = 1
gradient_color_1 = '#FF8800'
gradient_color_2 = '#aa5500'
```

Değişikliği anında uygulamak için `pkill -USR1 cava` komutunu çalıştırın.

---

## 6. Opsiyonel Bileşen Yapılandırmaları

### A. Alacritty (`~/.config/alacritty/alacritty.toml`)

```toml
[window]
padding = { x = 12, y = 12 }
opacity = 0.85
blur = true

[font]
normal = { family = "Courier Prime", style = "Regular" }
size = 10.0

[colors.cursor]
text = "#111111"
cursor = "#FF8800"
```

### B. Picom (`~/.config/picom/picom.conf`)

```ini
backend = "glx";
glx-no-stencil = true;
glx-copy-from-front = false;

corner-radius = 10;

blur-method = "dual-kawase";
blur-strength = 5;
blur-background = true;
```

---

## 7. Varsayılan Kısayollar

Ana yönlendirici tuşunuz `Super (Mod4 / Windows)` tuşudur. Tüm kısayollar `Awesome-JSONs/shortcuts.json` üzerinden özelleştirilebilir.

| Kısayol | İşlev | Kapsam |
| :--- | :--- | :--- |
| `Super + Return` | Terminali açar | Global |
| `Super + D` | Rofi uygulama başlatıcıyı açar | Global |
| `Super + Shift + D` | SC-Rofi Kontrol Merkezini açar | Global |
| `Super + E` | Thunar dosya yöneticisini (GUI) açar | Global |
| `Super + Shift + E` | Yazi dosya yöneticisini (TUI) açar | Global |
| `Super + W` | AwesomeWM ana menüsünü açar | Global |
| `Super + P` | Menubar başlatıcıyı gösterir | Global |
| `Super + R` | Komut çalıştırma istemini (Run Prompt) açar | Global |
| `Super + X` | Lua kod çalıştırma istemini açar | Global |
| `Print` veya `Super + F12` | Ekran görüntüsü alır (`spectacle`) | Global |
| `F1` | Aktif tüm kısayolların yardım menüsünü gösterir | Global |
| `F9` / `F10` / `F11` | Sesi Kapat / Azalt / Artır (`XF86Audio*` destekli) | Global |
| `Super + F6` / `Super + F8` | Ekran parlaklığını Azalt / Artır (`brightnessctl`) | Global |
| `Super + Ctrl + Shift + J` | Japonca klavye geçişi (`fcitx5-remote -t`) | Global |
| `Super + J` / `Super + K` | Sonraki / Önceki pencereye odaklan | Global |
| `Super + Shift + J` / `K` | Pencereyi sonraki / önceki ile yer değiştir | Global |
| `Super + H` / `Super + L` | Ana pencere (Master) genişlik oranını azalt / artır | Global |
| `Super + Space` | Sonraki yerleşim düzenine (Layout) geç | Global |
| `Super + 1..9` | İlgili çalışma alanına (Tag #1 - #9) geç | Global |
| `Super + Shift + 1..9` | Aktif pencereyi ilgili çalışma alanına taşı | Global |
| `Super + F` | Pencereyi tam ekran yap / çıkar | Client |
| `Super + M` | Pencereyi büyüt (Maximize) / küçült | Client |
| `Super + N` / `Super + Ctrl + N` | Pencereyi simge durumuna küçült / geri yükle | Client |
| `Super + Ctrl + Space` | Pencereyi yüzer (Floating) moda al / çıkar | Client |
| `Super + T` | Pencereyi her zaman üstte tut (Keep on top) | Client |
| `Super + Shift + C` | Aktif pencereyi kapat | Client |
| `Super + Ctrl + R` | AwesomeWM'i yeniden yükler | Global |
| `Super + Shift + Q` | AwesomeWM'den çıkış yapar | Global |

---

## 8. Kaldırma (Uninstall)

```bash
rm -rf ~/.config/awesome
# Yedek aldıysanız geri yükleyin:
mv ~/.config/awesome.bak ~/.config/awesome
```

---

## 9. Fork & Katkı

Bu yapılandırmayı kendi zevkinize göre çatallayabilir (fork) veya doğrudan katkıda bulunabilirsiniz:

- **Wi-Fi Menüsü Geliştirmeleri:** Sağ adada yer alan açılır Wi-Fi menü arayüzü için geliştirmelerinizi `wifi-bug-fix` dalına (branch) Pull Request olarak gönderebilirsiniz.
- **SC-Rofi Modülleri:** SC-Rofi kontrol merkezine yeni betikler eklemek isterseniz katkılarınızı `sc-rofi-modules` dalına iletebilirsiniz.

---

## 10. Lisans

Bu proje **MIT Lisansı** ile lisanslanmıştır. Detaylar için `LICENCE` dosyasına göz atabilirsiniz.

---

## 11. Ekran Görüntüleri

<p align="center">
  <img width="1920" height="1080" alt="Screenshot 1" src="[https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5](https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 2" src="[https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441](https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 3" src="[https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293](https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 4" src="[https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd](https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 5" src="[https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d](https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d)" />
</p>
