import 'package:material_ui/material_ui.dart';


class Brand {
  Brand._();

  // ---------------- Nama ----------------
  static const String appName = 'TKA Monitoring';
  static const String tagline = 'Monitoring Arus Panel & Baterai Kereta Berbasis IoT';
  static const String developer = 'Tedy Khoirul Abidin';
  static const String credit = 'Developed by $developer';
  static const String version = '1.0.0';

  static const String institusi =
      'D3 Teknik Informatika\nPoliteknik Elektronika Negeri Surabaya';
  static const String lokasiKp =
      'UPT Depo Kereta Surabaya Pasarturi\nPT KAI (Persero) Daop 8 Surabaya';
  static const String dosenPembimbing = 'Agung Teguh Setyadi, S.Kom., M.Kom.';
  static const String pembimbingLapangan = 'Virgian Asgaf Nugraha';

  // ---------------- Warna ----------------
  static const Color navy = Color(0xFF0B1E5B); // warna utama (gelap)
  static const Color blue = Color(0xFF1F56E0); // warna utama (terang)
  static const Color amber = Color(0xFFFF8A00); // aksen energi
  static const Color amberLight = Color(0xFFFFB347); // aksen teks
  static const Color teal = Color(0xFF14B8A6); // kesehatan / SOH

  static const List<Color> gradient = [navy, blue];

  // ------------- Palet UI (tema "panel instrumen depo") -------------
  static const Color bg = Color(0xFFEEF1F5); // abu aluminium, latar utama
  static const Color surface = Color(0xFFFFFFFF); // permukaan kartu/daftar
  static const Color ink = Color(0xFF0B1E5B); // teks utama = navy brand
  static const Color muted = Color(0xFF5B6785); // teks sekunder
  static const Color line = Color(0xFFD8DEE8); // garis pemisah
  static const Color panel = Color(0xFF0B1E5B); // panel instrumen (gelap)
  static const Color panelLine = Color(0xFF233A80); // garis di panel gelap
  static const Color kai = Color(0xFFF26B1D); // oranye KAI, aksi utama

  // Warna sinyal kereta: aman / hati-hati / berhenti
  static const Color sinyalHijau = Color(0xFF1FA463);
  static const Color sinyalKuning = Color(0xFFF5A524);
  static const Color sinyalMerah = Color(0xFFE5484D);

  static const String fontUi = 'Barlow';
  static const String fontAngka = 'BarlowCondensed';

  // ---------------- Aset ----------------
  static const String logoIcon = 'assets/images/logo_tka_icon.png';
  static const String logoMark = 'assets/images/logo_tka_mark.png';
  static const String logoLockup = 'assets/images/logo_tka_lockup.png';
  static const String logoKai = 'assets/images/logo_kai.png';
}
