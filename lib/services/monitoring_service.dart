import 'package:firebase_database/firebase_database.dart';

import '../config.dart';

/// Sumber data node /monitoring (ditulis ESP32 / PZEM).
///
/// [override] hanya dipakai untuk pratinjau/tes tanpa Firebase.
class MonitoringService {
  MonitoringService._();

  static Stream<Map<String, dynamic>?> Function()? override;

  /// Data terbaru; `null` bila node kosong atau formatnya tidak valid.
  static Stream<Map<String, dynamic>?> stream() {
    final o = override;
    if (o != null) return o();
    return FirebaseDatabase.instance
        .ref(AppConfig.pathMonitoring)
        .onValue
        .map((event) {
      final raw = event.snapshot.value;
      return raw is Map ? Map<String, dynamic>.from(raw) : null;
    });
  }
}
