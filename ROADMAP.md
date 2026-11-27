# Roadmap — Manokwari (Reborn)

Fork independen dari [BlankOn/manokwari](https://github.com/BlankOn/manokwari), tidak
berafiliasi dengan proyek/distro BlankOn. Proyek pribadi/hobi oleh
[@cho2](https://github.com/cho2). Kerja aktif ada di branch **`reborn`**, bukan `master`.

Dokumen ini dimutakhirkan seiring progres — checklist yang sudah selesai dicoret,
bukan dihapus, supaya keputusan lama tetap terlihat alasannya.

## Keputusan Arsitektur (terkunci, jangan diubah tanpa alasan kuat)

- **Application ID:** `io.github.cho2.Manokwari`
- **Display server: X11 saja.** Wayland sengaja di luar scope untuk sekarang — lihat
  diskusi pros/cons di riwayat proyek; bisa direvisit kalau ekosistem compositor
  wlroots makin matang dan proyek masih aktif.
- **Lepas dari GNOME:** ganti dependensi yang GNOME-lock dengan implementasi generik/
  freedesktop-standard (UPower, systemd-logind, GDesktopAppInfo, dst) — bukan sekadar
  port dependensi versi baru.
- **Window manager: Openbox, compositor: picom.** Menggantikan gnome-session+mutter
  sepenuhnya (Milestone 3). Dipilih dari 3 kandidat (Marco, Xfwm4, Openbox) — lihat
  riwayat diskusi untuk perbandingan pros/cons lengkap. Xfwm4 sebagai cadangan kalau
  kombinasi ini ada kendala tak terduga.
- **Frontend: native GTK3, bukan WebKit.** Opsi B dari 2 opsi WebKit yang dipertimbangkan
  (A: port ke webkit2gtk-4.1, B: rewrite native). Alasan utama: footprint & beban
  maintenance patch keamanan WebKit tidak sepadan untuk hobby project solo.
- **Target OBS: openSUSE Tumbleweed dulu, satu-satunya prioritas saat ini.**
  openSUSE Leap, Debian, dan Fedora **sengaja ditunda**, bukan dibatalkan.
  Alasan Leap ditunda: Leap 16.0 (versi aktif saat ini — Leap 15.6 sudah EOL
  30 April 2026) ternyata tidak punya paket resmi `vala` maupun `gtk3`, dan tidak
  ada repo backports/legacy untuk Leap 16 yang bisa menambal itu.

## Status Milestone

### ✅ Milestone 0 — Housekeeping & Identitas (Selesai)
- [x] README + MAINTAINERS: deklarasi fork independen, kredit penuh ke BlankOn
- [x] Application ID diganti di kode (`main.vala`)
- [x] `INVENTORY.md` — audit lengkap semua titik coupling ke GNOME (file + baris),
      jadi peta jalan konkret untuk Milestone 3

### ✅ Milestone 1 — Compile Baseline (Selesai)
- [x] `meson.build`: `gee-1.0` → `gee-0.8` (port penuh, bukan stub), dependency
      `unique-3.0` dan `webkitgtk-3.0` dihapus dari build (keduanya sudah tidak ada
      paketnya di distro manapun)
- [x] **Temuan:** pemakaian JSCore ternyata jauh lebih luas dari dugaan awal — bukan
      cuma 2 file `*-html.vala`, tapi 6 file lain (`utils.vala`, `panel-user.vala`,
      `panel-desktop-data.vala`, `xdg-data.vala`, `panel-places.vala`,
      `panel-session-manager.vala`). Semua sudah di-guard dengan marker
      `STUB (Milestone 1)`, logic non-JS di file yang sama dibiarkan utuh.
- [x] `panel-html-stubs.vala` (baru): placeholder `Gtk.Label` untuk `PanelMenuHTML`/
      `PanelDesktopHTML` supaya UI lain tetap compile & link
- [x] Fix kompatibilitas Vala modern: 3 error generic-ownership `Gee.HashMap` di
      `panel-window.vala` (Vala 0.56 lebih strict dari compiler saat kode ini ditulis)
- [x] Diverifikasi **build hijau di dua toolchain**: Ubuntu 24.04 (proxy awal) dan
      openSUSE Tumbleweed
- [x] `BUILDING.md` — daftar paket zypper terverifikasi (lewat `pkgconfig(...)`
      lookup, bukan tebakan nama paket) + troubleshooting (paket devel yang beda
      konvensi penamaan, `libgio-2.0.so.0` yang sempat corrupt di openSUSE Tumbleweed)
- Dikirim sebagai 4 commit terpisah (lihat riwayat git branch `reborn`):
  `build: bump gee to 0.8, drop dead unique-3.0/webkitgtk-3.0 deps` ·
  `refactor(main): guard out Unique.App single-instance check` ·
  `refactor: guard out WebKit/JSCore bridge, add native placeholder views` ·
  `fix(panel-window): resolve Gee.HashMap generic ownership errors`

### ✅ Milestone 2 — Setup OBS & Loop Packaging (Selesai)
*(scope: openSUSE Tumbleweed saja dulu — bukan multi-distro sekaligus)*
- [x] Home project `home:cho2`, package `manokwari` dibuat via `osc mkpac`
- [x] `manokwari.spec` — `BuildRequires` pakai pola `pkgconfig(<module>)`, bukan nama
      paket RPM literal, supaya tidak rapuh terhadap perbedaan penamaan antar
      snapshot/distro (pelajaran dari drama nama paket di Milestone 1)
- [x] Fix "directories not owned by a package" — `%dir` eksplisit untuk
      `/usr/share/gnome-session/sessions` dan 3 direktori locale daerah
      (`gay`, `jv`, `su`) yang tidak ter-cover paket dasar sistem
- [x] Tarball sumber dibuat manual dulu (`git archive`) untuk percobaan pertama,
      bukan langsung pakai `_service`/`tar_scm` otomatis — mengurangi jumlah
      mekanisme baru yang belum teruji sekaligus
- [x] **Build sukses di server OBS**: `openSUSE_Tumbleweed x86_64: succeeded`
      (arch `i586` sengaja tidak diaktifkan — tidak relevan untuk target ini)
- **Status `_service` (tar_scm otomatis):** file-nya sudah pernah dirancang (draft),
  tapi **belum pernah dipakai atau diuji sama sekali** — build yang berhasil di atas
  pakai tarball manual (`git archive`), bukan `_service` ini. Belum di-`osc add`,
  belum masuk checkout OBS, belum masuk git repo. Kalau nanti mau otomasi
  "auto-fetch dari GitHub" (ganti tarball manual → `tar_scm`), ini titik mulainya —
  tapi anggap sebagai pekerjaan baru dari nol, bukan sesuatu yang tinggal
  diaktifkan begitu saja.

### ✅ Milestone 3 — Lepas Dependensi GNOME-Lock (Selesai)
Semua item selesai. Tidak ada satu pun paket berlabel GNOME tersisa di dependency Manokwari.

- [x] ~~`gee-1.0` → `gee-0.8`~~ — selesai di Milestone 1
- [x] `unique-3.0` → `GLib.Application` — `register()`/`get_is_remote()` lewat D-Bus,
      app id sama (`io.github.cho2.Manokwari`)
- [x] `gnome-settings-daemon` (brightness) → `org.freedesktop.login1.Session.SetBrightness`
      + baca nilai langsung dari `/sys/class/backlight` (logind sengaja cuma sediakan
      setter, pola sama seperti `brightnessctl`)
- [x] `libgnome-menu-3.0` → `GLib.AppInfo`/`GLib.DesktopAppInfo` — tuntas sebagai bagian
      dari rewrite menu native (lihat WebKit di bawah), bukan dikerjakan terpisah
- [x] `libwnck-3.0` — dipertahankan sesuai keputusan pragmatis awal, tidak disentuh
- [x] **WebKit/JSCore → native GTK penuh (Opsi B)**, dua fase:
  - Fase 1 (menu): `menu.html` → `src/panel-menu-native.vala`. Header user
    (`PanelUser`, sudah live sejak Milestone 1), search + app list
    (`GLib.AppInfo`), Places (Home/folder XDG/mount via `VolumeMonitor`),
    4 tombol sesi disambung langsung ke `PanelSessionManager` yang backend-nya
    ternyata sudah hidup sejak awal (cuma dulu dipanggil dari JS)
  - Fase 2 (desktop): `desktop.html` → `src/panel-desktop-native.vala`, cuma jam
    (posisi kanan-bawah, format sama, locale-aware ke sistem — bukan hardcode
    Indonesia). Semua yang lain (bookmark BlankOn, music player, widget cuaca
    "Tekukur", grid 14 ikon settings) **didrop**, bukan ditunda
  - Bonus: folder `system/` (jQuery, moment.js, aset widget cuaca) dikeluarkan
    dari install — sudah 100% dead weight begitu kedua konsumen HTML diganti native
- [x] **Session manager + requirement `mutter`** → diganti **Openbox + picom**
      (lihat perbandingan kandidat WM di riwayat diskusi — Openbox dipilih karena
      paket sudah tersedia di Tumbleweed, filosofi minimalis paling sesuai,
      preseden kuat di LXQt; picom untuk compositing yang dibutuhkan widget jam)
  - `files/sessions/` dihapus total, `files/bin/blankon-session` →
    `manokwari-session` (`picom & manokwari & exec openbox`),
    `files/xsessions/blankon.desktop` → `manokwari.desktop`
    (`DesktopNames` GNOME dibuang, teks BlankOn dibersihkan — ini yang
    ditunda dari Milestone 0)
  - `panel-session-manager.vala`: `org.gnome.SessionManager` → `org.freedesktop.login1`
    (reboot/shutdown/can_shutdown) + `openbox --exit` (logout, tidak ada
    padanan logind untuk konsep "logout sesi GUI")
  - `PanelShell` (penyamaran jadi `org.gnome.Shell`) dihapus; `PanelEndSessionDialog`
    disimpan tidak terpakai — kandidat bagus untuk dialog konfirmasi lokal
    sebelum logout/shutdown, belum disambung (lihat "Belum dikerjakan" di bawah)

**Bonus fix di luar scope asli, ditemukan lewat testing end-to-end:**
- `Utils.ungrab()` di `utils.vala` — null-device guard yang hilang (padahal
  `grab()` pasangannya sudah punya), menyebabkan 3 `Gdk-CRITICAL` tiap menu
  ditutup. Dikonfirmasi bug pre-existing lewat testing nyata di Tumbleweed,
  bukan cuma sandbox — root cause ketemu, ditambal.

**Known issue, sengaja tidak dikejar:** `Gtk-CRITICAL: gtk_widget_get_preferred_height`
muncul konsisten di 3 kali run terpisah (sandbox, mesin nyata, run ulang) —
polanya menunjuk ke area `PanelWindowHost`/Tray, bukan kode Fase 1/2 kita, tapi
belum dibuktikan 100%. Non-fatal, tidak menghalangi apa pun. Selidiki lagi kalau
mulai mengganggu.

**Belum dikerjakan (bukan bug, follow-up kecil opsional):** sambungkan ulang
`PanelEndSessionDialog` sebagai dialog konfirmasi ("yakin mau logout/shutdown?")
sebelum tombol sesi di menu native benar-benar eksekusi aksinya.

### ✅ Milestone 4 — Finalisasi Identitas & Branding (Selesai)
- [x] ~~Rename D-Bus service name (`org.gnome.Panel` claim)~~ — dihapus total (bukan
      di-rename, memang sudah tidak relevan tanpa gnome-session)
- [x] ~~Rename `blankon.desktop` → `manokwari.desktop`, `blankon-session` →
      `manokwari-session`~~ — selesai sebagai bagian dari rework session manager
- [x] GSettings schema ID — tidak ada schema milik sendiri untuk di-rename, tidak
      ada tindakan yang diperlukan (lihat `INVENTORY.md` bagian 4)
- [x] Icon — dipertahankan `distributor-logo` (sudah generik/freedesktop-standard,
      bukan branded BlankOn — resolve otomatis ke logo distro apa pun yang jalan).
      Tidak ada icon custom baru.
- [x] Cleanup aset mati yang ditemukan lewat audit: `data/manokwari.desktop.in`
      (`NoDisplay=true`, satu-satunya fungsinya key autostart gnome-session yang
      sudah tidak relevan), 3 PNG (`bg.png`, `entry-bg.png`, `entry-hover-bg.png`),
      dan `manokwari.css.in` (ternyata tidak pernah di-load kode manapun, dari
      sebelum kerja kita mulai) — semua dihapus, folder `data/` ikut hilang
- [x] Keputusan kategori menu `Geo.BlankOn` (+ submenu `Debian`) — **`manokwari-applications.menu`
      berhenti diinstal sama sekali** (bukan cuma bersihkan 2 kategori itu), karena
      ternyata sudah tidak dikonsumsi kode apa pun sejak menu native Fase 1 pakai
      `GLib.AppInfo` langsung. File tetap ada di repo sebagai referensi, tidak dihapus.
- [x] **Revisit bevel/sidebar desktop** (setelah sempat cuma disisakan jam di
      Milestone 3 Fase 2): **dihapus total**, termasuk jamnya. Alasan: taskbar
      (`PanelClock`, pre-existing, tidak ada hubungan dengan kerja WebKit-rewrite
      kita) sudah punya jam sendiri dengan format sama — jam di bevel genuinely
      duplikat, bukan cuma opsional. `PanelDesktopHTML`/`panel-desktop-native.vala`
      dihapus sepenuhnya; peran lain `PanelDesktop` (window transparan penangkap
      klik untuk auto-tutup menu) dipindah ke window itu sendiri, tetap berfungsi.
- [x] **Keputusan: widget cuaca tidak dibawa kembali.** Kode HTML/JS aslinya sudah
      mati (`system/` tidak lagi di-install) — "mengembalikan" berarti tulis ulang
      dari nol (HTTP client, parsing JSON, UI kota/prakiraan) melawan API yang
      statusnya tidak diketahui, skala sebanding Fase 1 menu, untuk fitur yang
      bukan inti desktop shell dan menambah titik gagal (dependency layanan
      eksternal) di komponen panel. Tetap terbuka sebagai fitur baru yang
      disengaja di masa depan, bukan "revival".

### 🔜 Milestone 5 — Uji Lintas-Distro & Stabilisasi (Sedang berjalan)
Skup (direvisi): Tumbleweed prioritas tinggi, Debian 13 sedang, Leap rendah (perlu
revisit paket), Fedora di-drop. Uji nyata pertama di Tumbleweed (build dari source)
menghasilkan daftar temuan kosmetik dan fungsi, dikerjakan bertahap di bawah.

**Tahap 1 — selesai**
- [x] Dialog konfirmasi Restart/Shutdown (`PanelEndSessionDialog`, countdown 10 dtk,
      dipakai ulang dari Milestone 3). Logout dan Lock sengaja tanpa konfirmasi.
- [x] Logo taskbar: rantai fallback nama icon-theme → file
      `/usr/share/pixmaps/distribution-logos/square-hicolor.svg` (openSUSE) → `start-here`.
      Terkonfirmasi tampil di Tumbleweed.

**Tahap 2 — selesai**
- [x] **Lock**: `org.freedesktop.login1.Session.Lock()` + `light-locker` (butuh LightDM).
      Tiga penyebab berlapis ditemukan lewat log debug, bukan tebakan: (1) komit awal
      hanya mengubah komentar `manokwari-session`, baris `light-locker &` tidak pernah
      ditambahkan; (2) `--no-late-locking` perlu agar prompt tidak tertunda;
      (3) menu memegang grab keyboard/pointer X11 sehingga light-locker gagal
      (`AlreadyGrabbed`) → tombol Lock kini menutup menu dulu (`dismiss_requested`).
- [x] **Wallpaper**: ternyata `gnome-settings-daemon` yang dihapus di Milestone 3 diam-diam
      mengurus wallpaper. `nitrogen` dipakai sebagai pemilih gambar; `PanelDesktop`
      membaca `~/.config/nitrogen/bg-saved.cfg` dan menggambar sendiri via Cairo
      (cover/crop, `FileMonitor` untuk update langsung). Percobaan pertama (mengganti
      type hint `DESKTOP`) menyebabkan layar hitam total dan sudah di-revert; type hint
      `DESKTOP` dipertahankan karena picom memperlakukannya khusus.
      Batasan: hanya baris `file=` pertama, tanpa per-monitor, mengabaikan `mode=`.
      nitrogen tetap mencetak "UNKNOWN ROOT WINDOW TYPE" saat menerapkan gambar baru
      (tidak berbahaya, tidak bisa disembunyikan dari sisi kita).

**Tahap 3 — selesai (restyle menu mengikuti Manokwari pra-fork)**
- [x] 3a: header avatar/nama/hostname dihapus; label seksi (Applications, Places &
      Settings, Sessions); menu setinggi layar mulai tepat di bawah bar (akar masalah:
      `set_resizable(false)` mengabaikan `get_preferred_height()`; `bar_height` masih
      di-hardcode 24); font Aurulent Sans dipasang ke `datadir/fonts/manokwari` dengan
      `fc-cache` di `%post`/`%postun`.
- [x] 3b: Locations bisa dilipat (`Gtk.Revealer`), berisi Home, folder XDG yang ada, dan mount.
- [x] 3c: aplikasi dikelompokkan per kategori (Accessories … Universal, Other di akhir,
      urut alfabet, kategori kosong disembunyikan). Geo.BlankOn dan Debian dibuang,
      Islamic Software dipertahankan, **YaST ditambahkan** (cocok `X-SuSE-YaST`, diperiksa
      lebih dulu agar tidak diambil Administration). Mengetik di search beralih ke daftar
      datar; ikon per kategori; panah ▾/▴ di kanan.
- [x] 3d: baris Settings membuka `lxappearance` (`obconf` + `lxappearance-obconf` jadi
      `Requires`; yang terakhir plugin, bukan binary sendiri); placeholder "Type to
      search..." (perlu `can_focus` + `focus_sink` supaya tidak tertutup fokus otomatis).

**Belum / terbuka**
- [ ] **Uji bersih** di fresh install Tumbleweed dan Debian 13 (`TESTING.md`). Debian
      belum pernah di-build sama sekali; nama icon/path logo Debian belum diverifikasi.
- [ ] Locations: klik Desktop tidak membuka file manager di beberapa setup; folder XDG
      hanya muncul kalau direktorinya ada. Periksa di instalasi baru.
- [ ] **Logo distro** (sedang dibahas): usulan membundel SVG logo per distro dipilih lewat
      `/etc/os-release`, dengan fallback bawaan sendiri. Perlu cek lisensi tiap logo dulu.
- [ ] `panel-user.vala` (`PanelUser`) kini tanpa pemakai hidup sejak header dihapus;
      keputusan hapus atau pertahankan menunggu.
- [ ] `bar_height = 24` di-hardcode di `panel-menu-box.vala`.
- [ ] String baru belum masuk `po/` (tampil bahasa Inggris dulu).
- [ ] Pertanyaan terbuka: apakah `picom` masih berfungsi secara visual setelah bevel dihapus.
- [ ] Known issue lama `Gtk-CRITICAL get_preferred_height` (lihat Milestone 3), non-fatal.
- [ ] **Tahap 4 (milestone tersendiri)**: tray applet (jaringan, baterai, volume, bluetooth).
      `PanelTray` baru mendukung XEmbed; aplikasi modern butuh StatusNotifierItem, jadi
      perlu host SNI dulu, baru numpang `nm-applet`/`blueman-applet`/dst.
- [ ] Leap: audit paket ulang (`vala`/`gtk3` belum resmi di Leap 16.0/16.1); `osdiff` untuk
      membandingkan versi paket.
- [x] ~~Fedora~~ di-drop.

### ⏳ Milestone 6 — Rilis & Maintenance (Belum mulai)

## Referensi
- `INVENTORY.md` — audit lengkap dependensi GNOME (file + baris)
- `BUILDING.md` — cara build di openSUSE Tumbleweed + troubleshooting
- Proyek asal: [BlankOn/manokwari](https://github.com/BlankOn/manokwari)
- Penerus resmi BlankOn (arah berbeda — GNOME Shell extension, bukan shell mandiri):
  [Praya](https://github.com/BlankOn/praya-gnome-shell-extension)