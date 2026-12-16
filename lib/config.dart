import 'brand.dart';

/// Konfigurasi aplikasi.
///
/// Ganti [sheetUrl] bila Google Apps Script di-deploy ulang dengan
/// deployment baru (URL berubah). URL ini sama dengan `scriptURL`
/// pada kode ESP32 (sketch_may25a.ino).
class AppConfig {
  AppConfig._();

  /// URL Web App Google Apps Script (akhiran /exec).
  static const String sheetUrl =
      'https://script.google.com/macros/s/AKfycbw-EhPI0N8hf7nvj2-tF95POAlkCcI1TGZCmw6rI_iPzRty0u64ivm6nnFVY7wZ1akOvg/exec';

  /// Node Firebase Realtime Database yang ditulis ESP32.
  static const String pathMonitoring = 'monitoring';

  /// Node Firebase untuk menyimpan hasil uji coba dari aplikasi.
  static const String pathUjiCoba = 'uji_coba';

  /// Penanda pembuat (lihat brand.dart).
  static const String footer = Brand.credit;
}
