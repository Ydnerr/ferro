# Catatan Ferro

Tulis setiap perubahan di sini, yang terbaru paling atas.

## 2026-12-26: versi desktop (Windows), branch `desktop`
- `src/main.rs`: nama, alamat repo, dan file log desktop jadi Ferro.
- `src/update.rs`: updater ambil rilis dari `Ydnerr/ferro`, file `ferro-setup-*`.
- `src/ui/mod.rs`, `src/ui/integrations.rs`: judul window ikut nama app.
- `build.rs`: nama dan ikon `.exe` jadi Ferro.
- `installer/ytm-rs.iss`: installer atas nama Ferro, AppId baru.
- `.github/workflows/windows.yml`: build installer di GitHub Actions.

- `assets/icon/icon.ico`, `icon.png`, `site/badge/classic.png`: diganti logo Ferro.
- `src/tray.rs`: tooltip dan judul tray jadi Ferro.

## Lanjutan: ikon dan server Aeri
- Ikon desktop dirender dari `android/ferro.svg`. Ikon alternatif Aeri dibuang.
- Server `aerimusic.app` (lirik, tema, dengar bareng, gambar Discord) tidak dipakai lagi.

## Discord dan channel update
- Rich Presence mati dan pengaturannya disembunyikan.
- Pilihan "Update channel" dibuang, selalu Stable.

## Belum beres
- Belum pernah di-compile atau dites.
- Folder data masih `%APPDATA%\ytm-rs` (berbagi dengan Aeri).
- `windows.yml` baru jalan saat rilis kalau `desktop` sudah digabung ke `main`.
- Commit lewat Termux tidak Verified.
