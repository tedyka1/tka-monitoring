import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/battery_data.dart';
import '../services/monitoring_service.dart';
import '../widgets/common.dart';
import 'riwayat_uji_coba_screen.dart';
import 'uji_coba_screen.dart';

/// Dashboard Sistem Monitoring Baterai (SOH & SOC aki).
/// Data dari ESP32: tegangan (INA219), suhu2 (DS18B20), soh, soc, status.
class DashboardScreen2 extends StatelessWidget {
  final String trainName;

  const DashboardScreen2({super.key, required this.trainName});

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
                  pesan: 'Belum ada data dari ESP32.\n'
                      'Pastikan alat menyala dan terhubung ke internet.',
                  icon: Icons.sensors_off_rounded);
            } else {
              isi = _Isi(d: BatteryData.fromMap(raw));
            }

            return Column(
              children: [
                PageHeader(
                  title: trainName,
                  subtitle: 'Aki kereta, sensor ESP32',
                  trailing: ada ? const LiveBadge() : null,
                ),
                Expanded(child: isi),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: PrimaryButton(
                          label: 'Mulai uji coba',
                          icon: Icons.science_rounded,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const UjiCobaScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SecondaryButton(
                          label: 'Riwayat',
                          icon: Icons.history_rounded,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RiwayatUjiCobaScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),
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
  final BatteryData d;
  const _Isi({required this.d});

  @override
  Widget build(BuildContext context) {
    final aSoh = aspekSoh(d.statusSoh);
    final aSoc = aspekSoc(d.soc);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      children: [
        // ---------- Panel instrumen SOH ----------
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          decoration: BoxDecoration(
            color: Brand.panel,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Kesehatan aki',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  StatusChip(
                    text: teksStatus(d.statusSoh),
                    aspek: aSoh,
                    onDark: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ArcGauge(
                value: d.soh,
                color: aSoh.warna,
                size: 230,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      d.soh.toStringAsFixed(1),
                      style: gayaAngka(64, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '% State of Health',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ---------- SOC ----------
        SectionTitle(
          'Muatan aki (SOC)',
          trailing: StatusChip(text: teksStatus(d.statusSoc), aspek: aSoc),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: BoxDecoration(
            color: Brand.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: d.soc.toStringAsFixed(1), style: gayaAngka(40)),
                const TextSpan(
                  text: ' %',
                  style: TextStyle(
                    color: Brand.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ])),
              const SizedBox(height: 12),
              BatteryBar(percent: d.soc, color: aSoc.warna),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ---------- Pembacaan sensor ----------
        const SectionTitle('Pembacaan sensor'),
        ReadingList(children: [
          ReadingRow(
            icon: Icons.bolt_rounded,
            label: 'Tegangan',
            note: 'INA219',
            value: d.tegangan.toStringAsFixed(2),
            unit: 'V',
            accent: Brand.kai,
          ),
          ReadingRow(
            icon: Icons.thermostat_rounded,
            label: 'Suhu aki',
            note: 'DS18B20',
            value: d.suhu.toStringAsFixed(1),
            unit: '°C',
            accent: Brand.kai,
          ),
          ReadingRow(
            icon: Icons.electric_meter_rounded,
            label: 'Arus',
            value: d.arus.toStringAsFixed(2),
            unit: 'A',
            accent: Brand.kai,
          ),
        ]),
      ],
    );
  }
}
