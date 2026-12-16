import 'package:flutter_test/flutter_test.dart';
import 'package:monitoring_app/models/battery_data.dart';

void main() {
  test('Perhitungan error sesuai Tabel 4.1 laporan', () {
    // Sensor 25.49 V, multimeter 25.8 V -> 1,20 %
    expect(hitungError(25.49, 25.8)!.toStringAsFixed(2), '1.20');
    expect(hitungError(25.17, 25.7)!.toStringAsFixed(2), '2.06');
    expect(hitungError(25.0, null), isNull);
    expect(hitungError(25.0, 0), isNull);
  });

  test('Suhu aki dibaca dari suhu2 (ESP32), bukan suhu (PZEM)', () {
    final d = BatteryData.fromMap({'suhu': 40.6, 'suhu2': 28.1, 'tegangan': 25.2});
    expect(d.suhu, 28.1);
    expect(d.tegangan, 25.2);
  });
}
