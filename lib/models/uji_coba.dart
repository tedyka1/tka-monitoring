import 'battery_data.dart';

/// Satu baris hasil uji coba: pembacaan sensor dibandingkan dengan
/// alat ukur pembanding (multimeter untuk tegangan, thermogun untuk suhu).
class UjiCoba {
  final String? id; // key Firebase
  final DateTime waktu;
  final double tegangan; // sensor INA219 (V)
  final double? multimeter; // referensi tegangan (V)
  final double suhu; // sensor DS18B20 (°C)
  final double? thermogun; // referensi suhu (°C)
  final double arus;
  final double soh;
  final double soc;
  final String statusSoh;
  final String statusSoc;
  final String catatan;
  final bool terkirimSheet;

  const UjiCoba({
    this.id,
    required this.waktu,
    required this.tegangan,
    required this.multimeter,
    required this.suhu,
    required this.thermogun,
    required this.arus,
    required this.soh,
    required this.soc,
    required this.statusSoh,
    required this.statusSoc,
    required this.catatan,
    this.terkirimSheet = false,
  });

  double? get errorTegangan => hitungError(tegangan, multimeter);
  double? get errorSuhu => hitungError(suhu, thermogun);

  factory UjiCoba.dariSensor({
    required BatteryData data,
    double? multimeter,
    double? thermogun,
    String catatan = '',
  }) {
    return UjiCoba(
      waktu: DateTime.now(),
      tegangan: data.tegangan,
      multimeter: multimeter,
      suhu: data.suhu,
      thermogun: thermogun,
      arus: data.arus,
      soh: data.soh,
      soc: data.soc,
      statusSoh: data.statusSoh,
      statusSoc: data.statusSoc,
      catatan: catatan,
    );
  }

  /// Data untuk Firebase Realtime Database.
  Map<String, dynamic> toFirebase() => {
        'timestamp': waktu.millisecondsSinceEpoch,
        'waktu': formatWaktu(waktu),
        'tegangan': tegangan,
        'multimeter': multimeter,
        'error_tegangan': errorTegangan,
        'suhu': suhu,
        'thermogun': thermogun,
        'error_suhu': errorSuhu,
        'arus': arus,
        'soh': soh,
        'soc': soc,
        'status_soh': statusSoh,
        'status_soc': statusSoc,
        'catatan': catatan,
        'terkirim_sheet': terkirimSheet,
      };

  factory UjiCoba.fromFirebase(String id, Map<String, dynamic> m) {
    double? opt(dynamic v) => v == null ? null : safeDouble(v);
    final ts = m['timestamp'];
    return UjiCoba(
      id: id,
      waktu: ts is int
          ? DateTime.fromMillisecondsSinceEpoch(ts)
          : DateTime.fromMillisecondsSinceEpoch(safeDouble(ts).toInt()),
      tegangan: safeDouble(m['tegangan']),
      multimeter: opt(m['multimeter']),
      suhu: safeDouble(m['suhu']),
      thermogun: opt(m['thermogun']),
      arus: safeDouble(m['arus']),
      soh: safeDouble(m['soh']),
      soc: safeDouble(m['soc']),
      statusSoh: m['status_soh']?.toString() ?? '-',
      statusSoc: m['status_soc']?.toString() ?? '-',
      catatan: m['catatan']?.toString() ?? '',
      terkirimSheet: m['terkirim_sheet'] == true,
    );
  }

  /// Parameter untuk Google Apps Script (mode=ujicoba).
  Map<String, String> toSheetQuery() {
    String f(double? v, [int d = 2]) => v == null ? '' : v.toStringAsFixed(d);
    return {
      'mode': 'ujicoba',
      'waktu': formatWaktu(waktu),
      'tegangan': f(tegangan),
      'multimeter': f(multimeter),
      'error_tegangan': f(errorTegangan),
      'suhu': f(suhu, 1),
      'thermogun': f(thermogun, 1),
      'error_suhu': f(errorSuhu),
      'arus': f(arus, 3),
      'soh': f(soh, 1),
      'soc': f(soc, 1),
      'status_soh': statusSoh,
      'status_soc': statusSoc,
      'catatan': catatan,
    };
  }
}
