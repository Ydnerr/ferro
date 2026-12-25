<div align="center">
  <img src="docs/icon.svg" alt="Ikon Ferro" width="96">
  <h1>Ferro</h1>
  <p>
    <a href="https://github.com/Ydnerr/ferro/releases/latest"><img src="https://img.shields.io/github/v/release/Ydnerr/ferro?label=Download&color=4f7f78" alt="Download rilis terbaru"></a>
    <img src="https://img.shields.io/badge/Android-8%2B-4f7f78" alt="Android 8 ke atas">
    <a href="LICENSE"><img src="https://img.shields.io/badge/lisensi-GPL--3.0-4f7f78" alt="GPL-3.0"></a>
  </p>
  <p><a href="README.md">English</a> · <b>Bahasa Indonesia</b></p>
</div>

Ferro adalah klien musik open source nggak resmi untuk Android, ditulis dengan Rust. Ferro versi ubahan dari [Aeri](https://github.com/grapedjuice/ytm-rs) buatan grapedjuice dan kontributornya, diubah sejak Desember 2026. Bagian Android-nya berawal dari [port buatan jekooo2814](https://github.com/grapedjuice/ytm-rs/pull/1172). Ubahan Ferro sendiri dibuat dengan Claude Opus 5.6.

Ferro nggak dibuat atau didukung oleh proyek Aeri, YouTube, maupun Google.

<p align="center">
  <img src="docs/screenshots/home.webp" width="32%" alt="Beranda, lagu yang terakhir diputar ada di atas">
  <img src="docs/screenshots/now-playing.webp" width="32%" alt="Pemutar: cover, garis waktu, dan tombolnya">
  <img src="docs/screenshots/lyrics.webp" width="32%" alt="Lirik yang ngikutin lagunya">
</p>
<p align="center">
  <img src="docs/screenshots/up-next.webp" width="32%" alt="Selanjutnya, urutannya bisa digeser">
  <img src="docs/screenshots/related.webp" width="32%" alt="Terkait: lagu lain yang mirip">
</p>
<p align="center"><sub>Cover dan lirik di gambar ini dibuat khusus buat contoh.</sub></p>

## Cara pasang

Butuh HP ARM 64-bit dengan Android 8 ke atas.

1. Download `ferro-android-arm64-….apk` dari [rilis terbaru](https://github.com/Ydnerr/ferro/releases/latest).
2. Buka filenya. Pertama kali, Android minta izin pasang aplikasi dari browser atau file manager. Izinkan.
3. Kalau Play Protect nawarin scan, biarkan dia scan. Ferro nggak ada di Play Store, jadi Google mungkin belum kenal.

Sehari sekali Ferro nyari versi baru dan ngabarin kalau ada. Tombol Unduh ngambil APK-nya lewat browser, tinggal dibuka di atas Ferro yang lama. Login dan setelannya tetap ada. Pengecekan ini bisa dimatikan di Pengaturan › Tentang. [Obtainium](https://github.com/ImranR98/Obtainium) juga bisa: tambahkan `https://github.com/Ydnerr/ferro`.

## Bisa apa aja

- Cari dan putar lagu, dengan atau tanpa akun. Kalau login, playlist, lagu yang disukai, dan riwayatmu ikut masuk.
- Lagu tetap jalan waktu layar mati atau buka aplikasi lain. Tombolnya ada di notifikasi, layar kunci, dan headset.
- Berhenti dulu kalau ada telepon atau video dari aplikasi lain, terus lanjut sendiri.
- Kualitas suara diatur terpisah buat data seluler dan Wi-Fi.
- Beranda dibuka dengan **Mix lagu**, 20 lagu yang terakhir kamu putar.
- Lirik, antrean, lagu terkait, lagu yang disimpan offline, equalizer, tema, dan warna aksen dari Android 12 ke atas.
- 23 bahasa.

## Perlu tahu

- Kalau YouTube mengubah sesuatu, sebagian Ferro bisa berhenti jalan sampai ada versi baru.
- Video musik sengaja nggak ada. Ferro cuma mutar suaranya.
- Lagu yang disimpan offline ada di folder aplikasinya. Kalau Ferro dihapus, lagunya ikut hilang.
- Login berarti pakai akun Google di aplikasi nggak resmi. Kalau ragu, pakai aja tanpa akun.
- Ferro nggak punya analitik atau server sendiri. Semua layanan yang dihubungi ditulis di [PRIVACY.md](PRIVACY.md) (bahasa Inggris).

## Kalau ada masalah

- **Lagu berhenti waktu layar mati.** Sebagian HP menutup aplikasi yang dikira nganggur. Izinkan Ferro jalan di latar belakang lewat pengaturan baterai HP.
- **"YouTube menolak alamat internet ini."** YouTube minta sebagian alamat login dulu, pakai VPN atau nggak. Biasanya alamat yang dipakai bareng banyak orang, kayak di sebagian Wi-Fi dan provider. Masuk ke akun, atau coba jaringan lain.
- **Masalah lain.** Buka Pengaturan › Tentang › Berkas log › Buka, lalu kirim bareng [laporan di sini](https://github.com/Ydnerr/ferro/issues/new/choose), boleh pakai bahasa Indonesia. Log itu nggak berisi password atau data login. Jangan lapor ke Aeri.

## Lisensi

[GNU General Public License 3.0](LICENSE), sama seperti Aeri.
