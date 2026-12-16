import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/uji_coba.dart';

/// Mengirim hasil uji coba ke Google Spreadsheet melalui Google Apps Script.
///
/// Memakai GET + query parameter (sama seperti ESP32), karena Web App
/// Apps Script membalas dengan redirect yang otomatis diikuti untuk GET.
class SheetService {
  SheetService._();

  static Future<SheetResult> kirimUjiCoba(UjiCoba u) async {
    try {
      final uri = Uri.parse(AppConfig.sheetUrl)
          .replace(queryParameters: u.toSheetQuery());
      final res = await http.get(uri).timeout(const Duration(seconds: 25));

      if (res.statusCode != 200) {
        return SheetResult(false, 'HTTP ${res.statusCode}');
      }
      try {
        final body = jsonDecode(res.body);
        if (body is Map && body['status'] == 'error') {
          return SheetResult(false, body['message']?.toString() ?? 'error');
        }
      } catch (_) {
        // Balasan bukan JSON (Apps Script versi lama) – tetap dianggap terkirim.
      }
      return const SheetResult(true, 'Terkirim ke spreadsheet');
    } on TimeoutException {
      return const SheetResult(false, 'Waktu habis, periksa koneksi internet');
    } catch (e) {
      return SheetResult(false, e.toString());
    }
  }
}

class SheetResult {
  final bool ok;
  final String pesan;
  const SheetResult(this.ok, this.pesan);
}
