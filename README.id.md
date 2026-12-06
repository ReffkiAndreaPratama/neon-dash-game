# Neon Dash

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Web%20%7C%20Android%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

Endless runner arcade bertema synthwave: lari di jalanan kota neon, lompat dan double jump melewati turret, mobil, dan truk polisi, sambil mengumpulkan kristal energi. Dibuat sebagai prototipe game jam dengan Godot 4.7, target HTML5 supaya langsung bisa dimainkan di HP lewat browser.

![Judul](docs/screenshot-title.png)
![Gameplay](docs/screenshot-gameplay.png)

## Fitur

- Endless runner satu tombol: tap / klik / spasi untuk lompat, tap lagi di udara untuk double jump.
- Kecepatan & skor naik seiring waktu, skor terbaik tersimpan (`user://neon_dash.cfg`).
- Rintangan variatif: turret, turret ganda, mobil, dan truk polisi plus kristal bonus.
- Power-up shield langka (menahan satu tabrakan) dan combo kristal (x2..x5) untuk skor lebih besar.
- Banner "SPEED UP!" tiap 250 poin.
- Tombol pause dan mute di layar (ramah HP), plus shortcut keyboard.
- Karakter beranimasi (lari, lompat, hurt) dan ledakan saat kalah.
- Efek juice: squash & stretch, partikel, screen shake, kilatan layar, floating score.
- Musik latar synthwave prosedural (bass oktaf, pad akor, arpeggio) yang bisa di-mute.
- SFX prosedural (dibuat saat runtime, tanpa file audio).
- Latar kota neon berparalaks dari pixel-art "Warped City" + matahari bergaris dan grid lantai.
- Layout vertikal 480x800 dengan stretch `canvas_items`, aman untuk layar HP berbagai rasio.
- Pause otomatis saat jendela kehilangan fokus; tombol P / Esc untuk pause manual.

## Kontrol

| Aksi | Kontrol |
| --- | --- |
| Lompat / mulai / retry | Tap layar, klik kiri, Spasi, Enter, W, Panah Atas |
| Double jump | Tap lagi saat di udara |
| Lompat pendek | Lepas tombol lebih cepat |
| Pause | Tombol ⏸ di kiri atas, P, atau Esc |
| Mute | Tombol ♪ di kiri atas atau M |

## Menjalankan

1. Buka Godot 4.7, pilih **Import**, lalu pilih `neon-dash/project.godot`.
2. Tekan **F5**.

Atau dari terminal:

```powershell
godot --path neon-dash
```

### Mode demo (opsional)

Berguna untuk merekam trailer atau menguji gameplay secara otomatis:

```powershell
godot --path neon-dash -- --demo      # bot bermain otomatis (tidak pernah mati)
godot --path neon-dash -- --demo-die  # bot pasif, mati di rintangan pertama
```

## Struktur Proyek

```
neon-dash/
├─ project.godot          # setting proyek (480x800, GL Compatibility, filter nearest)
├─ icon.svg
├─ scenes/main.tscn       # scene utama (hanya Node2D + script)
├─ assets/warped-city/    # aset pixel-art CC0 dari ansimuz (lihat Kredit)
│  ├─ bg/                 # lapisan langit & gedung untuk parallax
│  ├─ player/             # animasi lari, lompat, hurt
│  ├─ enemies/            # turret, drone, ledakan
│  ├─ vehicles/           # mobil & truk polisi
│  ├─ fx/                 # kristal (proyektil neon)
│  └─ LICENSE.txt         # lisensi asli dari pembuat aset
└─ scripts/
   ├─ main.gd             # game loop, spawn, skor, input, save, demo bot
   ├─ player.gd           # gerak, gravity, lompat, double jump, animasi karakter
   ├─ obstacle.gd         # rintangan berbasis sprite + hitbox
   ├─ coin.gd             # kristal bonus
   ├─ background.gd       # parallax kota + langit & grid lantai
   ├─ hud.gd              # seluruh UI (judul, HUD, game over, pause)
   └─ sfx.gd              # synthesizer SFX sederhana
```

## Kredit Aset

- **Warped City** oleh [ansimuz](https://ansimuz.itch.io) - lisensi **CC0** (public domain), diunduh dari OpenGameArt.
  Karakter, gedung, kendaraan, turret, drone, dan efek ledakan memakai aset ini. Kredit tidak wajib untuk CC0, tapi tetap kami cantumkan. Teks lisensi asli ada di `assets/warped-city/LICENSE.txt`.
- Matahari bergaris, gradasi langit, bintang, dan grid lantai digambar lewat kode.
- SFX disintesis prosedural saat runtime; font UI memakai font bawaan Godot.

## Build Web (HTML5)

Export template untuk web belum terpasang di komputer ini, jadi langkah ini perlu dilakukan sekali:

1. Unduh **Export Templates** untuk Godot 4.7.2 (dari godotengine.org atau editor: **Editor > Manage Export Templates**).
2. Ekstrak sehingga muncul file `%APPDATA%\Godot\export_templates\4.7.2.stable\web_release.zip`
   (Windows: `C:\Users\<nama>\AppData\Roaming\Godot\export_templates\4.7.2.stable\`).
3. Di editor: **Project > Export > Add... > Web**, lalu **Export Project** ke folder `build/web`.
4. Hasilnya: `index.html`, `index.pck`, `index.wasm`, `index.js`, `index.audio.worklet.js`, dst.

Catatan: preset Web di proyek ini sengaja **tanpa thread support**, supaya tidak butuh header COOP/COEP dan bisa langsung jalan di itch.io. Untuk menguji hasil export secara lokal, jalankan `build/web` lewat server HTTP (bukan `file://`), misalnya `python -m http.server`.

## Publish ke itch.io

1. Zip **isi** folder `build/web` (bukan foldernya), sehingga `index.html` ada di root zip.
2. Di itch.io: **Create new project**, isi judul, lalu upload zip tadi.
3. Pilih **Kind of project: HTML**, centang **This file will be played in the browser**.
4. **Embed options**: atur ukuran viewport misalnya `480 x 800` dan centang fullscreen button.
5. Isi cover image, screenshot (`docs/`), tag `godot`, `arcade`, `endless-runner`, lalu publish.

Alternatif lewat CLI (butuh [butler](https://itch.io/docs/butler/) + API key itch.io):

```powershell
butler push build/web.zip <username>/neon-dash:html5
```

## Tuning Gameplay

Semua angka ada di dua file:

- `scripts/main.gd`: `BASE_SPEED`, `MAX_SPEED`, `SPEED_GAIN`, pola spawn dan jarak antar rintangan.
- `scripts/player.gd`: `GRAVITY`, `JUMP_VELOCITY`, `DOUBLE_JUMP_VELOCITY`.

## Ide Pengembangan Lanjutan

- Power-up: magnet kristal, shield, slow-motion.
- Variasi tema latar (hutan neon, kota siber) yang berganti tiap 500 poin.
- Musik synthwave loop dan leaderboard lokal.
- Daily seed / mode tantangan.

## Lisensi

MIT - lihat [LICENSE](LICENSE). Aset pihak ketiga tetap memakai lisensinya masing-masing (lihat Kredit).
