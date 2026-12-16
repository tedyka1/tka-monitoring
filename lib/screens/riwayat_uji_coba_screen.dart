import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/battery_data.dart';
import '../models/uji_coba.dart';
import '../services/uji_coba_service.dart';
import '../widgets/common.dart';

/// Riwayat hasil uji coba dari Firebase (/uji_coba) beserta ringkasan MAPE.
class RiwayatUjiCobaScreen extends StatelessWidget {
  const RiwayatUjiCobaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(
              title: 'Riwayat uji coba',
              subtitle: 'Tersimpan di Firebase',
            ),
            Expanded(
              child: StreamBuilder<List<UjiCoba>>(
                stream: UjiCobaService.riwayat(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return StreamState(
                        pesan: 'Riwayat tidak bisa dibaca dari Firebase.\n'
                            '${snapshot.error}');
                  }
                  if (!snapshot.hasData) return const StreamState();
                  final list = snapshot.data!;
                  if (list.isEmpty) {
                    return const StreamState(
                      pesan: 'Belum ada data uji coba.\n'
                          'Buka Uji coba sensor, isi nilai alat ukur, '
                          'lalu simpan.',
                      icon: Icons.inventory_2_outlined,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    children: [
                      _Ringkasan(list: list),
                      const SizedBox(height: 22),
                      SectionTitle('Semua pengujian',
                          trailing: Text('${list.length} data',
                              style: gayaLabel)),
                      for (var i = 0; i < list.length; i++)
                        _ItemUjiCoba(
                          key: ValueKey(list[i].id ?? i),
                          no: list.length - i,
                          u: list[i],
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ringkasan: jumlah data dan MAPE (rata-rata error) tegangan & suhu.
class _Ringkasan extends StatelessWidget {
  final List<UjiCoba> list;
  const _Ringkasan({required this.list});

  double? _mape(Iterable<double?> errors) {
    final e = errors.whereType<double>().toList();
    if (e.isEmpty) return null;
    return e.reduce((a, b) => a + b) / e.length;
  }

  @override
  Widget build(BuildContext context) {
    final mapeV = _mape(list.map((u) => u.errorTegangan));
    final mapeT = _mape(list.map((u) => u.errorSuhu));
    String f(double? v) => v == null ? '-' : v.toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: Brand.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rata-rata error (MAPE)',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _kolom('Tegangan', f(mapeV), '%'),
              Container(width: 1, height: 44, color: Brand.panelLine),
              const SizedBox(width: 16),
              _kolom('Suhu', f(mapeT), '%'),
              Container(width: 1, height: 44, color: Brand.panelLine),
              const SizedBox(width: 16),
              _kolom('Jumlah uji', '${list.length}', ''),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kolom(String judul, String nilai, String unit) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(TextSpan(children: [
                TextSpan(
                    text: nilai, style: gayaAngka(32, color: Colors.white)),
                if (unit.isNotEmpty && nilai != '-')
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ])),
            ),
            const SizedBox(height: 2),
            Text(
              judul,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
}

class _ItemUjiCoba extends StatefulWidget {
  final int no;
  final UjiCoba u;
  const _ItemUjiCoba({super.key, required this.no, required this.u});

  @override
  State<_ItemUjiCoba> createState() => _ItemUjiCobaState();
}

class _ItemUjiCobaState extends State<_ItemUjiCoba> {
  bool _mengirim = false;

  Future<void> _kirimUlang() async {
    setState(() => _mengirim = true);
    final hasil = await UjiCobaService.kirimUlang(widget.u);
    if (!mounted) return;
    setState(() => _mengirim = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(hasil.ok ? 'Terkirim ke spreadsheet' : hasil.pesan),
      backgroundColor: hasil.ok ? Brand.sinyalHijau : Brand.sinyalMerah,
    ));
  }

  Future<void> _hapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus data uji coba?'),
        content: const Text(
            'Data hanya dihapus dari Firebase. Baris di spreadsheet tetap ada.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              style: TextButton.styleFrom(foregroundColor: Brand.sinyalMerah),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && widget.u.id != null) {
      await UjiCobaService.hapus(widget.u.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    String v(double? x, int d) => x == null ? '-' : x.toStringAsFixed(d);
    String e(double? x) => x == null ? '-' : '${x.toStringAsFixed(2)}%';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
            child: Row(
              children: [
                Text('#${widget.no}', style: gayaAngka(20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    formatWaktu(u.waktu),
                    style: const TextStyle(
                      color: Brand.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_mengirim)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Brand.kai),
                    ),
                  )
                else if (u.terkirimSheet)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Tooltip(
                      message: 'Sudah terkirim ke spreadsheet',
                      child: Icon(Icons.cloud_done_rounded,
                          color: Brand.sinyalHijau),
                    ),
                  )
                else
                  IconButton(
                    tooltip: 'Kirim ulang ke spreadsheet',
                    icon: const Icon(Icons.cloud_upload_outlined,
                        color: Brand.kai),
                    onPressed: _kirimUlang,
                  ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Brand.muted),
                  onPressed: _hapus,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Brand.line),
          _baris('Tegangan', '${v(u.tegangan, 2)} V',
              'Multimeter ${v(u.multimeter, 2)} V', e(u.errorTegangan)),
          _baris('Suhu', '${v(u.suhu, 1)} °C',
              'Thermogun ${v(u.thermogun, 1)} °C', e(u.errorSuhu)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SOH ${v(u.soh, 1)}% (${teksStatus(u.statusSoh)}), '
                  'SOC ${v(u.soc, 1)}% (${teksStatus(u.statusSoc)})',
                  style: gayaLabel,
                ),
                if (u.catatan.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Catatan: ${u.catatan}', style: gayaLabel),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String sensor, String ref, String err) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Brand.ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                const SizedBox(height: 2),
                Text('Sensor $sensor, $ref', style: gayaLabel),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(err, style: gayaAngka(22)),
              const Text('error', style: gayaLabel),
            ],
          ),
        ],
      ),
    );
  }
}
