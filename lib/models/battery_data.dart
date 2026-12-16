/// Mengubah nilai apa pun dari Firebase menjadi double dengan aman.
double safeDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  return double.tryParse(value.toString()) ?? 0.0;
}

/// Data monitoring aki yang dikirim ESP32 ke node `/monitoring`.
///
/// Field yang ditulis ESP32 (sketch_may25a.ino):
/// tegangan, arus, suhu2, soh, soc, status_soh, status_soc.
/// Node yang sama juga dipakai sistem PZEM (asap, suhu, status, p1–p4),
/// sehingga suhu aki dibaca dari `suhu2` terlebih dahulu.
class BatteryData {
  final double tegangan;
  final double arus;
  final double suhu;
  final double soh;
  final double soc;
  final String statusSoh;
  final String statusSoc;

  const BatteryData({
    required this.tegangan,
    required this.arus,
    required this.suhu,
    required this.soh,
    required this.soc,
    required this.statusSoh,
    required this.statusSoc,
  });

  factory BatteryData.fromMap(Map<String, dynamic> m) {
    return BatteryData(
      tegangan: safeDouble(m['tegangan']),
      arus: safeDouble(m['arus']),
      suhu: safeDouble(m.containsKey('suhu2') ? m['suhu2'] : m['suhu']),
      soh: safeDouble(m['soh']),
      soc: safeDouble(m['soc']),
      statusSoh: m['status_soh']?.toString() ?? 'UNKNOWN',
      statusSoc: m['status_soc']?.toString() ?? 'UNKNOWN',
    );
  }
}

/// Persentase error terhadap alat ukur pembanding:
/// Error (%) = |Sensor − Referensi| / Referensi × 100%
/// Mengembalikan null bila referensi kosong atau nol.
double? hitungError(double sensor, double? referensi) {
  if (referensi == null || referensi == 0) return null;
  return (sensor - referensi).abs() / referensi.abs() * 100.0;
}

String formatWaktu(DateTime t) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(t.day)}/${dua(t.month)}/${t.year} '
      '${dua(t.hour)}:${dua(t.minute)}:${dua(t.second)}';
}
