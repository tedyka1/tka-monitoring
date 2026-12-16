import 'package:firebase_database/firebase_database.dart';

import '../config.dart';
import '../models/uji_coba.dart';
import 'sheet_service.dart';

/// Menyimpan hasil uji coba ke Firebase lalu mengirimkannya ke spreadsheet.
class UjiCobaService {
  UjiCobaService._();

  static DatabaseReference get _ref =>
      FirebaseDatabase.instance.ref(AppConfig.pathUjiCoba);

  /// Simpan ke Firebase (node /uji_coba), kirim ke spreadsheet,
  /// lalu tandai status pengirimannya.
  static Future<SimpanResult> simpanDanKirim(UjiCoba u) async {
    final node = _ref.push();
    await node.set(u.toFirebase());

    final hasil = await SheetService.kirimUjiCoba(u);
    await node.child('terkirim_sheet').set(hasil.ok);
    return SimpanResult(tersimpanFirebase: true, sheet: hasil);
  }

  /// Kirim ulang data yang sebelumnya gagal terkirim ke spreadsheet.
  static Future<SheetResult> kirimUlang(UjiCoba u) async {
    final hasil = await SheetService.kirimUjiCoba(u);
    if (u.id != null) {
      await _ref.child(u.id!).child('terkirim_sheet').set(hasil.ok);
    }
    return hasil;
  }

  static Future<void> hapus(String id) => _ref.child(id).remove();

  /// Riwayat uji coba terbaru (maksimal [limit] data).
  /// Hanya untuk pratinjau/tes tanpa Firebase.
  static Stream<List<UjiCoba>> Function()? overrideRiwayat;

  static Stream<List<UjiCoba>> riwayat({int limit = 100}) {
    final o = overrideRiwayat;
    if (o != null) return o();
    return _ref.orderByChild('timestamp').limitToLast(limit).onValue.map(
      (event) {
        final raw = event.snapshot.value;
        if (raw is! Map) return <UjiCoba>[];
        final list = <UjiCoba>[];
        raw.forEach((key, value) {
          if (value is Map) {
            list.add(UjiCoba.fromFirebase(
                key.toString(), Map<String, dynamic>.from(value)));
          }
        });
        list.sort((a, b) => b.waktu.compareTo(a.waktu)); // terbaru di atas
        return list;
      },
    );
  }
}

class SimpanResult {
  final bool tersimpanFirebase;
  final SheetResult sheet;
  const SimpanResult({required this.tersimpanFirebase, required this.sheet});
}
