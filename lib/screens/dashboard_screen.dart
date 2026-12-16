import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/battery_data.dart';
import '../services/monitoring_service.dart';
import '../widgets/common.dart';

/// Dashboard Sistem Monitoring Arus Panel Kereta Gerbong (PZEM).
/// Membaca node /monitoring: asap, suhu, status, p1–p4.
class DashboardScreen extends StatelessWidget {
  final String trainName;

  const DashboardScreen({super.key, required this.trainName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: MonitoringService.stream(),
          builder: (context, snapshot) {
            final raw = snapshot.data;
            final ada = raw != null;

            Widget isi;
            if (snapshot.hasError) {
              isi = StreamState(
                  pesan: 'Data tidak bisa dibaca dari Firebase.\n'
                      'Periksa koneksi internet, lalu buka halaman ini lagi.\n\n'
                      '${snapshot.error}');
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              isi = const StreamState();
            } else if (!ada) {
              isi = const StreamState(
                  pesan: 'Belum ada data dari sensor PZEM.\n'
                      'Pastikan alat menyala dan terhubung ke internet.',
                  icon: Icons.sensors_off_rounded);
            } else {
              isi = _Isi(data: raw);
            }

            return Column(
              children: [
                PageHeader(
                  title: trainName,
                  subtitle: 'Panel listrik kereta gerbong',
                  trailing: ada ? const LiveBadge() : null,
                ),
                Expanded(child: isi),
                const Padding(
                  padding: EdgeInsets.only(bottom: 14, top: 6),
                  child: AppFooter(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  final Map<String, dynamic> data;
  const _Isi({required this.data});

  @override
  Widget build(BuildContext context) {
    final status = data['status']?.toString() ?? '-';
    final aspek = aspekUdara(status);
    final asap = (data['asap'] ?? 0).toString();
    final suhu = safeDouble(data['suhu']);

    const keys = ['p1', 'p2', 'p3', 'p4'];
    final arus = [for (final k in keys) safeDouble(data[k])];
    final total = arus.fold<double>(0, (a, b) => a + b);
    // Skala bar: 125% dari arus tertinggi, minimal 1 A.
    final skala = math.max(1.0, arus.reduce(math.max) * 1.25);

    final pesanStatus = switch (aspek) {
      Aspek.aman => 'Tidak terdeteksi asap berbahaya.',
      Aspek.hatiHati => 'Kadar asap naik. Periksa panel.',
      Aspek.bahaya => 'Asap terdeteksi. Segera periksa panel!',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      children: [
        // ---------- Panel sinyal kondisi udara ----------
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Brand.panel,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SignalLamp(aspek: aspek, lamp: 26),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kondisi udara panel',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      teksStatus(status),
                      style: gayaAngka(42, color: aspek.warna),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pesanStatus,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(height: 1, color: Brand.panelLine),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DarkStat(asap, '', 'Asap'),
                        ),
                        Expanded(
                          child: _DarkStat(
                              suhu.toStringAsFixed(1), '°C', 'Suhu'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ---------- Arus per panel ----------
        SectionTitle(
          'Arus per panel',
          trailing: Text.rich(TextSpan(children: [
            const TextSpan(text: 'Total ', style: gayaLabel),
            TextSpan(
                text: total.toStringAsFixed(2), style: gayaAngka(22)),
            const TextSpan(text: ' A', style: gayaLabel),
          ])),
        ),
        ReadingList(children: [
          for (var i = 0; i < keys.length; i++)
            _BarisArus(no: i + 1, nilai: arus[i], skala: skala),
        ]),
      ],
    );
  }
}

class _DarkStat extends StatelessWidget {
  final String value;
  final String unit;
  final String label;
  const _DarkStat(this.value, this.unit, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: value, style: gayaAngka(26, color: Colors.white)),
          TextSpan(
            text: unit.isEmpty ? '' : ' $unit',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ])),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

/// Baris arus satu panel: nomor, bar perbandingan, nilai.
class _BarisArus extends StatelessWidget {
  final int no;
  final double nilai;
  final double skala;
  const _BarisArus({
    required this.no,
    required this.nilai,
    required this.skala,
  });

  @override
  Widget build(BuildContext context) {
    final f = (nilai / skala).clamp(0.0, 1.0);
    final reduce = MediaQuery.of(context).disableAnimations;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Brand.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('P$no', style: gayaAngka(18)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel $no',
                  style: const TextStyle(
                    color: Brand.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 8,
                    color: Brand.bg,
                    alignment: Alignment.centerLeft,
                    child: LayoutBuilder(
                      builder: (_, box) => AnimatedContainer(
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        width: box.maxWidth * f,
                        color: Brand.kai,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 82,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: nilai.toStringAsFixed(2), style: gayaAngka(28)),
                const TextSpan(
                  text: ' A',
                  style: TextStyle(
                    color: Brand.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ]),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
