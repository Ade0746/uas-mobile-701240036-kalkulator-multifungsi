# Kalkulator Multifungsi

Aplikasi Android berbasis Flutter yang menggabungkan kalkulator, konversi satuan,
kalkulator BMI, dan kalkulator diskon, dilengkapi catatan perhitungan yang
tersimpan permanen di SQLite.

**Masalah yang diselesaikan:** hasil perhitungan sehari-hari (belanja, kesehatan,
satuan) biasanya langsung hilang setelah dihitung. Aplikasi ini memungkinkan
pengguna menyimpan hasilnya sebagai catatan yang bisa dicari, diubah, dan dihapus.

## Identitas

- Nama: Ade Henry Febrian
- NIM: 701240036
- Kelas: SI 5C
- Mata kuliah: Pemrograman Mobile
- Dosen pengampu: Ahmad Nasukha, S.Hum., M.S.I

## Fitur

- Kalkulator dasar dengan urutan operasi yang benar dan penanganan error
- Konversi satuan: panjang, berat, suhu, dan waktu
- Kalkulator BMI dengan kategori
- Kalkulator diskon dengan format Rupiah
- Catatan perhitungan dengan CRUD lengkap (tambah, lihat, ubah, hapus)
- Form dengan validasi dan dialog konfirmasi sebelum hapus
- Pencarian dan filter catatan berdasarkan jenis
- Penanganan keadaan loading, data kosong, dan error
- Dark mode yang tersimpan setelah aplikasi ditutup

## Screenshot

| Kalkulator | Konversi | BMI | Diskon |
|---|---|---|---|
| ![Kalkulator](screenshots/01_kalkulator.jpg) | ![Konversi](screenshots/02_konversi.jpg) | ![BMI](screenshots/03_bmi.jpg) | ![Diskon](screenshots/04_diskon.jpg) |

| Catatan | Form validasi | Hapus | Mode terang |
|---|---|---|---|
| ![Catatan](screenshots/05_catatan.jpg) | ![Form](screenshots/06_form_validasi.jpg) | ![Hapus](screenshots/07_hapus.jpg) | ![Terang](screenshots/08_mode_terang.jpg) |

## Teknologi dan paket

- Flutter 3.47.2 dan Dart 3.13.2 (Material 3)
- [provider](https://pub.dev/packages/provider): state management
- [sqflite](https://pub.dev/packages/sqflite) dan [path](https://pub.dev/packages/path): database SQLite
- [shared_preferences](https://pub.dev/packages/shared_preferences): menyimpan pilihan tema
- [math_expressions](https://pub.dev/packages/math_expressions): evaluasi ekspresi matematika
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons): pembuat ikon aplikasi
- Ikon aplikasi dibuat dengan bantuan AI (Claude)
- Backend: tidak ada (data tersimpan lokal di SQLite)

## Struktur folder

```
lib/
├── models/       class model (CalcRecord)
├── services/     akses database SQLite
├── providers/    state management (ThemeProvider, RecordProvider)
├── screens/      halaman aplikasi
├── widgets/      komponen yang dipakai ulang
└── utils/        fungsi bantu (format Rupiah, tanggal, simpan catatan)
test/             unit test
screenshots/      tangkapan layar aplikasi
```

## Cara menjalankan

1. Pastikan Flutter sudah terpasang dan perangkat Android (HP atau emulator) tersedia
2. Clone repositori:
   ```
   git clone https://github.com/Ade0746/uas-mobile-701240036-kalkulator-multifungsi.git
   cd uas-mobile-701240036-kalkulator-multifungsi
   ```
3. Ambil dependensi: `flutter pub get`
4. Jalankan di perangkat Android: `flutter run`
5. (Opsional) Jalankan unit test: `flutter test`

Catatan: aplikasi harus dijalankan di Android, bukan di Chrome, karena SQLite
(`sqflite`) tidak mendukung web.

## Unduh APK

[KalkulatorMultifungsi_701240036_v1.0.0.apk](https://github.com/Ade0746/uas-mobile-701240036-kalkulator-multifungsi/releases/download/v1.0.0/KalkulatorMultifungsi_701240036_v1.0.0.1.apk)

Halaman rilis: [v1.0.0](https://github.com/Ade0746/uas-mobile-701240036-kalkulator-multifungsi/releases/tag/v1.0.0)

## Video penjelasan

[Tautan video akan ditambahkan setelah video selesai]

## Catatan pemakaian AI

Sebagian kode dan dokumentasi proyek ini dibantu oleh Claude (Anthropic).
Seluruh kode telah dipelajari dan dapat dijelaskan oleh penulis.