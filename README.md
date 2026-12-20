# TKA Monitoring

**Monitoring Arus Panel & Baterai Kereta Berbasis IoT**

TKA Monitoring adalah aplikasi Android (Flutter) untuk memantau **kondisi aki kereta** (SOH, SOC, tegangan, arus, suhu) dan **arus panel listrik gerbong** secara *realtime*. Data dikirim sensor berbasis ESP32 ke Firebase Realtime Database, lalu ditampilkan langsung di aplikasi. Data juga dicatat ke Google Spreadsheet lewat Google Apps Script.

Proyek ini dibuat sebagai bagian dari kerja praktik di **UPT Depo Kereta Surabaya Pasarturi, PT KAI (Persero) Daop 8 Surabaya**.

<p align="center">
  <img src="docs/screenshots/02_beranda.png" width="200" alt="Beranda">
  <img src="docs/screenshots/03_baterai.png" width="200" alt="Dashboard baterai">
  <img src="docs/screenshots/04_arus_panel.png" width="200" alt="Dashboard arus panel">
  <img src="docs/screenshots/05_uji_coba.png" width="200" alt="Uji coba sensor">
</p>

<sub>Tangkapan layar memakai data contoh.</sub>

---

## Fitur

- **Sistem Monitoring Baterai**: SOH dalam bentuk gauge, SOC dalam bentuk bar aki, serta tegangan (INA219), suhu (DS18B20), dan arus (ACS712). Status ditandai warna sinyal kereta: hijau aman, kuning hati-hati, merah bahaya.
- **Sistem Monitoring Arus Panel**: arus 4 panel gerbong (PZEM), total arus, suhu panel, dan kondisi udara/asap dengan lampu sinyal tiga aspek.
- **Data realtime**: aplikasi langsung berubah setiap kali ESP32 mengirim data ke Firebase (badge "Langsung").
- **Uji coba sensor**: membandingkan nilai sensor dengan alat ukur (multimeter dan thermogun), menghitung persen error, lalu menyimpan hasilnya ke Firebase dan Google Spreadsheet.
- **Riwayat uji coba**: daftar pengujian beserta rata-rata error (MAPE) untuk tegangan dan suhu.
- **Pencatatan ke Google Spreadsheet**: ESP32 mengirim log berkala ke sheet `DataLogger`, dan hasil uji coba masuk ke sheet `UjiCoba`.

## Arsitektur

```
 ┌──────────────────────┐      update (PATCH) /monitoring       ┌──────────────────────────┐
 │ ESP32 baterai        │ ────────────────────────────────────▶ │                          │
 │ INA219·ACS712·DS18B20│                                       │  Firebase Realtime DB    │
 └──────────┬───────────┘                                       │  /monitoring             │
            │                    update /monitoring             │  /uji_coba               │
 ┌──────────┼───────────┐ ────────────────────────────────────▶ │                          │
 │ Alat panel (PZEM)    │                                       └────────────┬─────────────┘
 └──────────┼───────────┘                                                    │ stream (onValue)
            │ HTTP GET (log berkala)                                         ▼
            ▼                                                   ┌──────────────────────────┐
 ┌──────────────────────┐   HTTP GET mode=ujicoba               │  Aplikasi Flutter        │
 │ Google Apps Script   │ ◀──────────────────────────────────── │  TKA Monitoring          │
 │ → Google Spreadsheet │                                       └──────────────────────────┘
 └──────────────────────┘
```

Node `/monitoring` dipakai bersama oleh alat baterai dan alat panel. Karena itu setiap alat **wajib** menulis dengan `update`/PATCH, bukan `set`/PUT, supaya data alat lain tidak terhapus.

### Format data `/monitoring`

| Field | Sumber | Keterangan |
|---|---|---|
| `tegangan` | ESP32 baterai (INA219) | Volt |
| `arus` | ESP32 baterai (ACS712) | Ampere |
| `suhu2` | ESP32 baterai (DS18B20) | °C |
| `soh`, `soc` | ESP32 baterai | Persen |
| `status_soh` | ESP32 baterai | `SANGAT_BAIK` / `BAIK` / `CUKUP` / `BURUK` |
| `status_soc` | ESP32 baterai | `FULL` / `MEDIUM` / `LOW` / `CRITICAL` |
| `p1` … `p4` | Alat panel (PZEM) | Arus tiap panel (A) |
| `suhu` | Alat panel | Suhu panel (°C) |
| `asap` | Alat panel | Nilai sensor asap (mentah) |
| `status` | Alat panel | Kondisi udara: `WASPADA` atau `BAHAYA`, nilai lain dianggap aman |

## Struktur folder

```
├── lib/                     Kode aplikasi Flutter
│   ├── screens/             Halaman (beranda, dashboard, uji coba, riwayat, tentang)
│   ├── widgets/common.dart  Komponen UI (gauge, lampu sinyal, bar aki, dll.)
│   ├── services/            Akses Firebase & Google Sheet
│   ├── models/              Model data
│   ├── brand.dart           Warna, font, dan teks merek
│   ├── config.dart          URL Apps Script & nama node Firebase
│   └── firebase_options.dart
├── android/                 Proyek Android (package com.tedykhoirul.tkamonitoring)
├── esp32/monitoring_baterai Sketch Arduino untuk ESP32 baterai
├── apps_script/Code.gs      Google Apps Script (penerima data → Spreadsheet)
├── firebase/                Rules Realtime Database
├── assets/                  Logo dan font (Barlow, Barlow Condensed)
├── branding/                Logo sumber (SVG/PNG) dan brand guide
├── docs/screenshots/        Tangkapan layar untuk README
├── CARA_MENJALANKAN.md      Panduan lengkap menjalankan & build aplikasi
└── TUTORIAL_FIREBASE.md     Panduan membuat proyek Firebase sendiri
```

## Teknologi

| Bagian | Yang dipakai |
|---|---|
| Aplikasi | Flutter (Dart ≥ 3.4), `firebase_core`, `firebase_database`, `http` |
| Database | Firebase Realtime Database (region `asia-southeast1`) |
| Pencatatan | Google Apps Script + Google Spreadsheet |
| Perangkat keras | ESP32, INA219, ACS712, DS18B20, PZEM |
| Firmware | Arduino: Adafruit INA219, OneWire, DallasTemperature, Firebase Arduino Client (Mobizt) |

## Menjalankan aplikasi

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install) (diuji dengan Flutter 3.50.3) dan Android SDK. Android Studio tidak wajib.

```bash
git clone https://github.com/USERNAME/tka-monitoring.git
```

```bash
cd tka-monitoring
```

```bash
flutter pub get
```

```bash
flutter run
```

Membuat APK:

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk` (minimal Android 7.0).

Panduan lengkap dan solusi masalah umum ada di **[CARA_MENJALANKAN.md](CARA_MENJALANKAN.md)**.

## Konfigurasi

### 1. Firebase

Aplikasi saat ini terhubung ke proyek Firebase `tka-monitoring`. Untuk memakai Firebase sendiri, ikuti **[TUTORIAL_FIREBASE.md](TUTORIAL_FIREBASE.md)**. Singkatnya:

1. Buat proyek Firebase dan Realtime Database.
2. Pasang rules dari `firebase/database.rules.json`.
3. Daftarkan aplikasi Android dengan package `com.tedykhoirul.tkamonitoring`.
4. Perbarui `lib/firebase_options.dart`, bisa juga dengan `flutterfire configure`.
5. Aktifkan **Authentication → Sign-in method → Anonymous**. Ini dibutuhkan ESP32.

### 2. Google Spreadsheet (Apps Script)

1. Buat Google Spreadsheet, lalu buka **Extensions → Apps Script**.
2. Tempel isi `apps_script/Code.gs`, lalu simpan.
3. Pilih **Deploy → New deployment → Web app**, dengan *Execute as*: **Me** dan *Who has access*: **Anyone**.
4. Salin URL yang berakhiran `/exec` ke:
   - `lib/config.dart` → `sheetUrl`
   - `esp32/monitoring_baterai/monitoring_baterai.ino` → `scriptURL`

Sheet `DataLogger`, `UjiCoba`, dan `Ringkasan` (MAPE) dibuat otomatis saat data pertama masuk.

### 3. ESP32 (baterai)

1. Buka `esp32/monitoring_baterai/monitoring_baterai.ino` di Arduino IDE.
2. Salin `secrets.example.h` menjadi `secrets.h`, lalu isi nama dan password WiFi. File ini tidak ikut ter-upload ke GitHub.
3. Sesuaikan `API_KEY` dan `DATABASE_URL` dengan proyek Firebase-mu.
4. Pasang library: *Adafruit INA219*, *OneWire*, *DallasTemperature*, *Firebase Arduino Client Library for ESP8266 and ESP32*.
5. Pilih board **ESP32 Dev Module**, lalu upload. Jika muncul "Sketch too big", pilih **Partition Scheme → Huge APP**.

Pin yang dipakai: INA219 di SDA 21 / SCL 22, ACS712 di GPIO 34, DS18B20 di GPIO 4.

> Kode untuk alat panel (PZEM) belum termasuk di repositori ini.

## Tampilan

| Splash | Beranda | Baterai | Arus panel |
|---|---|---|---|
| <img src="docs/screenshots/01_splash.png" width="180"> | <img src="docs/screenshots/02_beranda.png" width="180"> | <img src="docs/screenshots/03_baterai.png" width="180"> | <img src="docs/screenshots/04_arus_panel.png" width="180"> |

| Uji coba | Riwayat | Tentang |
|---|---|---|
| <img src="docs/screenshots/05_uji_coba.png" width="180"> | <img src="docs/screenshots/06_riwayat.png" width="180"> | <img src="docs/screenshots/07_tentang.png" width="180"> |

## Catatan keamanan

Rules di `firebase/database.rules.json` masih **terbuka**: siapa pun yang tahu URL database bisa membaca dan menulis. Itu cukup untuk tahap uji coba. Untuk pemakaian sungguhan, batasi akses, misalnya dengan `"auth != null"`. ESP32 sudah login anonim, tetapi aplikasi Flutter belum, jadi aplikasi juga perlu ditambah login (misalnya Firebase Auth anonim) sebelum rules diperketat.

`firebase_options.dart` dan API key Firebase **bukan rahasia**. Keduanya memang tertanam di aplikasi, dan keamanan Firebase diatur lewat Rules. Yang tidak boleh ter-upload hanyalah password WiFi (`secrets.h`) dan keystore Android, dan keduanya sudah dikecualikan di `.gitignore`.

## Pengembang

**Tedy Khoirul Abidin**
D3 Teknik Informatika, Politeknik Elektronika Negeri Surabaya (PENS)

- Dosen pembimbing: Agung Teguh Setyadi, S.Kom., M.Kom.
- Pembimbing lapangan: Virgian Asgaf Nugraha
- Lokasi kerja praktik: UPT Depo Kereta Surabaya Pasarturi, PT KAI (Persero) Daop 8 Surabaya

Logo KAI adalah milik PT Kereta Api Indonesia (Persero). Font Barlow dipakai di bawah SIL Open Font License (`assets/fonts/OFL.txt`).
