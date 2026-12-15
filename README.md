# kvara dotfiles

CachyOS (Arch) + Hyprland 0.57 masaüstü ayarları. Lavanta & altın tema
(Catppuccin Mocha tabanlı), iki monitör (eDP-1 + DP-1); HDMI-A-1'e takılan
ekran eDP-1'i yansıtır.

## İçerik

| Klasör | Ne |
|---|---|
| `config/hypr` | Hyprland (`hyprland.lua`), hyprlock, yardımcı betikler (`scripts/`), duvar kağıtları |
| `config/waybar` | Üst bar — [mechabar](https://github.com/sejjy/mechabar) temeli üzerine özelleştirilmiş |
| `config/swaync` | Bildirim servisi + sağdan açılan **Control Panel** |
| `config/swayosd` | Ses / parlaklık / Caps Lock ekran göstergesi |
| `config/rofi` | Uygulama başlatıcı |
| `config/hyprwhspr` | Sesle yazma (dikte) ayarları |
| `config/gtk-4.0` | Catppuccin temasını içe aktarır; Rnote renk kutuları için istisna (`~/.config/gtk-4.0/gtk.css`) |
| `config/easyeffects` | Mikrofon efekt ayarları (`db/` → `~/.config/easyeffects/db/`) |
| `config/wireplumber` | Bluetooth kulaklık Discord açılınca hands-free (HFP) moduna geçmesin |
| `config/kitty` | Terminal |
| `config/zed` | Zed editör ayarları (`settings.json`) |
| `config/fish` | Kabuk (`fish_variables` bilerek dahil değil) |
| `config/qt6ct` | Qt uygulamalarının teması |
| `config/autostart` | Blueman otomatik başlatmasını kapatır (Bluetooth'u KDE bluedevil yönetiyor) |
| `zen/` | Zen Browser: pencere sürüklemeyi ve kapat/küçült/büyüt butonlarını kapatır. Profil klasörüne kopyalanır: `userChrome.css` → `chrome/`, `user.js` → profil köküne (Flatpak'te `~/.var/app/app.zen_browser.zen/.zen/<profil>/`) |
| `system/` | Sistem dosyaları (`/etc` altına gider, `sudo` gerekir) |

## Control Panel (swaync)

Waybar'ın en sağındaki butonla açılır (SUPER+N de olur), tıklanan monitörde
sağdan kayarak gelir. Bildirim varsa Waybar butonu altın renge döner.

- Bilgisayar adının solundaki güneş (󰖙) güç butonu: panelin soluna mini bir
  güç menüsü açar (kilit, uyku, çıkış, yeniden başlat, kapat; son üçü onay ister)
- Wi-Fi, Bluetooth, Rahatsız Etme, oyun modu, parlaklık
- **Mullvad** butonu: yeşil = bağlı, kırmızı = daemon açık / VPN kapalı,
  gri = daemon kapalı, altın = bağlanıyor. Yanındaki mini buton daemon'u açar/kapatır.
- MSI Center (MControlCenter), Razer (Polychromatic)
- Medya, bildirimler. NOTIFICATIONS solundaki çark, panelin soluna açılan mini
  panelde hangi uygulamaların bildirim
  gönderebileceğini seçtirir. Bildirim gönderen
  uygulamalar `~/.local/state/swaync/known-apps`'e kaydedilir; kapatılanlar
  `config.json` → `notification-visibility` altına `block: <ad>` olarak yazılır.
  `config.json`'daki `scripts` girdisi tam yol kullanır (`/home/kuyash/...`):
  SwayNC script komutlarında `sh -c` ve `$HOME` çalışmıyor.
- Mini paneller `scripts/minipanel.py` (GTK4 + gtk4-layer-shell, Python).
  Oturum açılınca arka planda başlar (`mini-panel.sh daemon`, cairo ile çizim,
  ~75 MB); butonlar `mini-panel.sh power|notif` ile sinyal gönderir, böylece
  menü ~50 ms'de açılır. Ekranı kaplayan şeffaf bir katmanda menü
  panelin kenarından sola kayar; dışarı tıklama / Esc / panelin kapanması
  menüyü kapatır. Konumlar ölçülmüş sabitler (ölçek 1.25, panel 458px);
  panel boyutu değişirse `minipanel.py`'nin başındaki değerler güncellenmeli
  (çarkın yüksekliği medya kartına göre değiştiği için ekrandan okunuyor).
  Gereken paketler: `python-gobject`, `gtk4-layer-shell`.

Betikler: `config/swaync/scripts/` (`mullvad.sh`, `power.sh`, `toggle.sh`,
`mcontrolcenter.sh`). `config/swaync/mullvad-state.css` `mullvad.sh`
tarafından otomatik yazılır.

## Oyun modu

Control Panel'deki oyun kolu butonu (veya SUPER+SHIFT+G) Hyprland kısayollarını
kapatır, CTRL+SPACE gibi tuşlar doğrudan oyuna gider; açıkken buton lavanta olur.
`hyprland.lua`'daki `gaming` submap'i; ses / parlaklık / medya tuşları
`submap_universal` ile çalışmaya devam eder. Betik: `hypr/scripts/gaming.sh`.

## Tekerlek = sol / sağ tık

`scroll-click on` / `scroll-click off` fare tekerleğini geçici olarak tıklamaya
çevirir: yukarı = sol tık, aşağı = sağ tık. SUPER+SHIFT+C de aç / kapat yapar.
Kısayollar config'e yazılmaz; Hyprland yeniden başlayınca ya da config yenilenince
normale döner. Komut için bağlantı gerekir:
`ln -s ~/.config/hypr/scripts/scroll-click.sh ~/.local/bin/scroll-click`

## Makro (orta tık kombinasyonları + fare yan tuşları)

`macro-hy on` / `macro-hy off` (argümansız: değiştir), tuş listesi `macro-hy help`;
ekranda sadece "macro-hy aktif / kapalı" bildirimi çıkar. Hepsi oyun modunda da
çalışır; basılı tutanlar aynı tuşa tekrar basınca bırakır:

- ALT + orta tık: W + D + sol tık'ı basılı tutar
- SHIFT + orta tık: sadece sol tık'ı basılı tutar
- Üst yan tuş (`mouse:276`): sol tık tutuluyorsa hepsini bırakır; değilse
  basılı her şeyi bırakır, 1'e basar ve sol tık'ı basılı tutar
- Alt yan tuş (`mouse:275`): 2'ye basar, ardından SHIFT + sağ tık (tek sefer)

Makro açıkken yan tuşların normal işlevi (tarayıcıda geri / ileri) çalışmaz.

Sol tıka kısayol bağlanmıyor: sanal sol tık basılıyken gerçek sol tık
yutuluyor ve bırakmak imkansızlaşıyordu.
Basılı tutma Hyprland kısayoluyla yapılamadığı için `hypr/scripts/macro-hy.py`
sanal klavye + fare (python-evdev, `/dev/uinput`, `input` grubu) oluşturuyor.
Kapatınca basılı tuş kalmaz. Komut için bağlantı gerekir:
`ln -s ~/.config/hypr/scripts/macro-hy.sh ~/.local/bin/macro-hy`

## Dikte (hyprwhspr)

SUPER+ALT+D kaydı başlatır, tekrar basınca konuşma imlecin olduğu yere yazılır;
oyun modunda kapalıdır. Waybar'da ses modülünün yanındaki simge durumu gösterir
(kayıtta kırmızı); sol tık kayıt, sağ tık servisi yeniden başlatır. Model yerel:
faster-whisper `large-v3-turbo`, dil Türkçe (`config/hyprwhspr/config.json`).
Waybar'a `hyprwhspr waybar` ile değil elle eklendi, çünkü o komut modülü sağ
bölümün sonuna ekliyor ve `config.jsonc`'i yeniden yazıyor.

```fish
paru -S hyprwhspr
hyprwhspr setup    # Whisper, large-v3-turbo; Waybar entegrasyonuna hayır
```

## Mikrofon efektleri (EasyEffects)

EasyEffects açılışta penceresiz başlar (`hyprland.lua` autostart). Seiren'in
sesi RNNoise → Gate → Compressor → Limiter zincirinden geçer; sistemin
varsayılan mikrofonu **Easy Effects Source** (`pactl set-default-source
easyeffects_source`, WirePlumber hatırlıyor). EasyEffects kapalıyken bu kaynak
kaybolur ve uygulamalar efektsiz mikrofona düşer.

Bluetooth kulaklık (soundcore Liberty 5) her zaman A2DP'de kalır:
`config/wireplumber/.../51-bluetooth-no-autoswitch.conf` WirePlumber'ın
"kayıt başlayınca kulaklığı HFP'ye al" davranışını kapatır (HFP'de ses 16 kHz
mono'ya düşüyordu).

```fish
sudo pacman -S easyeffects lsp-plugins-lv2 calf
```

## Zed

Catppuccin Espresso (Blur) [Heavy] teması, Catppuccin Mocha simgeleri; AI,
telemetri, sekme çubuğu, minimap ve kaydırma çubukları kapalı. Tema ve simgeler
eklenti olarak kurulur (Zed → Extensions): **Catppuccin Blur**, **Catppuccin
Icons**. Temada odak gidince başlık çubuğu mat renge dönüyordu;
`theme_overrides` ile `title_bar.inactive_background` saydam yapıldı. Tema
ayarındaki değişiklikler Zed yeniden başlatılınca uygulanıyor.

```fish
sudo pacman -S zed
```

## Kilit ve giriş ekranı

hyprlock (`config/hypr/hyprlock.conf`) ve SDDM (`system/usr/share/sddm/themes/kvara`)
aynı tasarımı kullanır: blur'suz `tower.png`, sol sütunda saat + cam kart.
Arka plan, solu hafif karartılmış bir kopya (`lock-bg.png`); duvar kağıdı
değişirse `config/hypr/scripts/lock-bg.py` ile yeniden üretilip SDDM temasının
`assets/background.png`'sine de kopyalanmalı. Boyutlar 1920x1080 fiziksel
piksel (hyprlock ölçek uygulamıyor). SDDM teması pixie'nin yerine geçti:
pixie avatarı gösteremiyordu (uzantısız yolu reddediyordu) ve paket
güncellemesinde elle yapılan değişiklikler silinirdi.

```fish
sudo cp -r system/usr/share/sddm/themes/kvara /usr/share/sddm/themes/
sudo sed -i 's/^Current=.*/Current=kvara/' /etc/sddm.conf /etc/sddm.conf.d/theme.conf
```

Test (kurmadan): `sddm-greeter-qt6 --test-mode --theme system/usr/share/sddm/themes/kvara`

## Gerekli paketler

Depodan:

```fish
sudo pacman -S hyprland hyprlock hyprpolkitagent hyprshot uwsm \
    waybar swaync swayosd rofi kitty fish qt6ct \
    awww waypaper cliphist wl-clipboard grim fzf jq \
    brightnessctl playerctl pavucontrol otf-commit-mono-nerd
```

AUR'dan: `mullvad-vpn-bin`, `mcontrolcenter-git`, `polychromatic`,
`bibata-cursor-theme-bin`, `hyprwhspr`.

## Kurulum

Var olan ayarların üzerine yazar — önce yedek al.

```fish
cp -r config/* ~/.config/
sudo install -m 644 system/etc/polkit-1/rules.d/50-mullvad-daemon.rules /etc/polkit-1/rules.d/
```

`50-mullvad-daemon.rules` kullanıcı adına (`kuyash`) bağlıdır; başka bir
kullanıcıda dosyadaki adı değiştir.

## Notlar

- **Hyprland 0.57+ sadece Lua config okur.** `hyprland.lua` asıl config;
  `hyprland.conf` 0.56 ve öncesi için arşiv olarak duruyor. `hyprland.lua`
  yoksa Hyprland varsayılan bir config üretip onunla açılır (Waybar, Türkçe
  klavye vb. olmadan). `hyprctl dispatch` de artık Lua bekler:
  `hyprctl dispatch 'hl.dsp.exit()'`. Doğrulamak için:
  `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`
- **Blur (GTK 4.24 + Hyprland 0.56):** GTK4 uygulamalarında layerrule'daki
  `blur = on` tek başına yetmez; GTK blur alanını kendisi bildirir. CSS'te
  `backdrop-filter` olmayan yüzey için alan boş kalır ve blur olmaz
  (bkz. `swaync/style.css` sonu).
- **Mini Mullvad butonu ve kullanıcı adı** CSS `transform` ile
  yerleştirildi (SwayNC ızgara butonlarına sabit minimum genişlik veriyor).
  Panel genişliği (572px) değişirse bu değerlerin yeniden ayarlanması gerekir.
- Waybar teması [sejjy/mechabar](https://github.com/sejjy/mechabar) (MIT)
  üzerine kuruludur; lisansı `config/waybar/LICENSE`.
