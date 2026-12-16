import 'dart:async';

import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/battery_data.dart';
import '../models/uji_coba.dart';
import '../services/monitoring_service.dart';
import '../services/uji_coba_service.dart';
import '../widgets/common.dart';
import 'riwayat_uji_coba_screen.dart';

/// Halaman uji coba: membandingkan pembacaan sensor (real-time dari Firebase)
/// dengan alat ukur pembanding, lalu menyimpan hasilnya ke Firebase
/// (/uji_coba) dan mengirimkannya ke Google Spreadsheet (sheet "UjiCoba").
class UjiCobaScreen extends StatefulWidget {
  const UjiCobaScreen({super.key});

  @override
  State<UjiCobaScreen> createState() => _UjiCobaScreenState();
}

class _UjiCobaScreenState extends State<UjiCobaScreen> {
  final _multimeterCtrl = TextEditingController();
  final _thermogunCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  StreamSubscription<Map<String, dynamic>?>? _sub;
  BatteryData? _data;
  String? _errorFirebase;
  bool _menyimpan = false;
  int _jumlahTersimpan = 0;

  @override
  void initState() {
    super.initState();
    _sub = MonitoringService.stream().listen((raw) {
      if (raw != null && mounted) {
        setState(() {
          _data = BatteryData.fromMap(raw);
          _errorFirebase = null;
        });
      }
    }, onError: (Object e) {
      if (mounted) setState(() => _errorFirebase = e.toString());
    });
    _multimeterCtrl.addListener(_refresh);
    _thermogunCtrl.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _sub?.cancel();
    _multimeterCtrl.dispose();
    _thermogunCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  double? _angka(TextEditingController c) {
    final t = c.text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  Future<void> _simpan() async {
    final data = _data;
    if (data == null) {
      _snack('Data sensor belum diterima dari Firebase', Brand.sinyalMerah);
      return;
    }
    final mm = _angka(_multimeterCtrl);
    final tg = _angka(_thermogunCtrl);
    if (mm == null && tg == null) {
      _snack('Isi minimal salah satu: nilai multimeter atau thermogun',
          Colors.orange);
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final uji = UjiCoba.dariSensor(
        data: data,
        multimeter: mm,
        thermogun: tg,
        catatan: _catatanCtrl.text.trim(),
      );
      final hasil = await UjiCobaService.simpanDanKirim(uji);
      if (!mounted) return;
      setState(() => _jumlahTersimpan++);
      if (hasil.sheet.ok) {
        _snack('Tersimpan di Firebase & terkirim ke spreadsheet', Brand.sinyalHijau);
      } else {
        _snack(
            'Tersimpan di Firebase, tetapi gagal ke spreadsheet: '
            '${hasil.sheet.pesan}. Bisa dikirim ulang dari Riwayat.',
            Colors.orange);
      }
    } catch (e) {
      if (mounted) _snack('Gagal menyimpan: $e', Brand.sinyalMerah);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  void _snack(String pesan, Color warna) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan), backgroundColor: warna));
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final mm = _angka(_multimeterCtrl);
    final tg = _angka(_thermogunCtrl);
    final errV = d == null ? null : hitungError(d.tegangan, mm);
    final errT = d == null ? null : hitungError(d.suhu, tg);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Uji coba sensor',
              subtitle: 'Bandingkan sensor dengan alat ukur',
              trailing: IconButton(
                tooltip: 'Riwayat uji coba',
                icon: const Icon(Icons.history_rounded, color: Brand.ink),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RiwayatUjiCobaScreen()),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  if (_errorFirebase != null)
                    StreamState(
                        pesan: 'Data sensor tidak bisa dibaca dari Firebase.\n'
                            '$_errorFirebase')
                  else if (d == null)
                    const StreamState()
                  else ...[
                    SectionTitle('Pembacaan sensor saat ini',
                        trailing: const LiveBadge()),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Brand.panel,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          _mini('Tegangan', d.tegangan.toStringAsFixed(2), 'V'),
                          _mini('Suhu', d.suhu.toStringAsFixed(1), '°C'),
                          _mini('SOH', d.soh.toStringAsFixed(1), '%'),
                          _mini('SOC', d.soc.toStringAsFixed(1), '%'),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const SectionTitle('Nilai alat ukur pembanding'),
                  _input(
                    controller: _multimeterCtrl,
                    label: 'Tegangan dari multimeter',
                    satuan: 'V',
                    icon: Icons.electrical_services_rounded,
                    hasil: errV,
                  ),
                  const SizedBox(height: 12),
                  _input(
                    controller: _thermogunCtrl,
                    label: 'Suhu dari thermogun',
                    satuan: '°C',
                    icon: Icons.device_thermostat_rounded,
                    hasil: errT,
                  ),
                  const SizedBox(height: 12),
                  _input(
                    controller: _catatanCtrl,
                    label: 'Catatan (opsional)',
                    icon: Icons.notes_rounded,
                    angka: false,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Brand.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Brand.line),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.functions_rounded,
                            color: Brand.muted, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Error = |sensor − alat ukur| ÷ alat ukur × 100%',
                            style: TextStyle(color: Brand.muted, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_jumlahTersimpan > 0) ...[
                    const SizedBox(height: 14),
                    StatusChip(
                      text: '$_jumlahTersimpan data tersimpan di sesi ini',
                      aspek: Aspek.aman,
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Simpan dan kirim ke spreadsheet',
                  icon: Icons.cloud_upload_rounded,
                  loading: _menyimpan,
                  onTap: _simpan,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mini(String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(TextSpan(children: [
              TextSpan(text: value, style: gayaAngka(24, color: Colors.white)),
              TextSpan(
                text: ' $unit',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ])),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? satuan,
    double? hasil,
    bool angka = true,
  }) {
    final field = TextField(
      controller: controller,
      keyboardType: angka
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(
        color: Brand.ink,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      cursorColor: Brand.kai,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Brand.muted),
        suffixText: satuan,
        suffixStyle: const TextStyle(
          color: Brand.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (hasil == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 0, 0),
          child: Text.rich(TextSpan(children: [
            const TextSpan(text: 'Error  ', style: gayaLabel),
            TextSpan(
                text: '${hasil.toStringAsFixed(2)}%', style: gayaAngka(20)),
          ])),
        ),
      ],
    );
  }
}
