import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/battery_data.dart';
import '../services/monitoring_service.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'dashboard_screen.dart';
import 'dashboard_screen_2.dart';
import 'dashboard_screen_3.dart';

const String judulArusPanel = 'Sistem Monitoring Arus Panel';
const String judulBaterai = 'Sistem Monitoring Baterai';
const String judulLanjutan = 'Sistem Monitoring Lanjutan';

/// Beranda: daftar sistem monitoring dengan pratinjau data langsung.
class TrainListScreen extends StatelessWidget {
  const TrainListScreen({super.key});

  void _buka(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: MonitoringService.stream(),
          builder: (context, snap) {
            final data = snap.data;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                // ---------- Bilah atas ----------
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(Brand.logoIcon, width: 40),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Brand.appName,
                            style: TextStyle(
                              color: Brand.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                          Text('by ${Brand.developer}', style: gayaLabel),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tentang aplikasi',
                      icon: const Icon(Icons.info_outline_rounded,
                          color: Brand.ink),
                      onPressed: () => _buka(context, const AboutScreen()),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ---------- Judul ----------
                const Text(
                  'Dashboard\nmonitoring kereta api',
                  style: TextStyle(
                    fontFamily: Brand.fontAngka,
                    fontWeight: FontWeight.w700,
                    fontSize: 40,
                    height: 1.0,
                    color: Brand.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilih sistem yang ingin dipantau.',
                        style: TextStyle(color: Brand.muted, fontSize: 15),
                      ),
                    ),
                    if (data != null) const LiveBadge(),
                  ],
                ),
                const SizedBox(height: 22),

                // ---------- Sistem arus panel ----------
                _SystemPanel(
                  icon: Icons.electrical_services_rounded,
                  title: judulArusPanel,
                  subtitle: 'Arus 4 panel gerbong (PZEM), asap, dan suhu',
                  onTap: () => _buka(
                    context,
                    const DashboardScreen(trainName: judulArusPanel),
                  ),
                  preview: data == null
                      ? null
                      : _PreviewArus(data: data),
                ),
                const SizedBox(height: 14),

                // ---------- Sistem baterai ----------
                _SystemPanel(
                  icon: Icons.battery_charging_full_rounded,
                  title: judulBaterai,
                  subtitle: 'Kesehatan (SOH) dan muatan (SOC) aki',
                  onTap: () => _buka(
                    context,
                    const DashboardScreen2(trainName: judulBaterai),
                  ),
                  preview: data == null
                      ? null
                      : _PreviewBaterai(d: BatteryData.fromMap(data)),
                ),
                const SizedBox(height: 14),

                // ---------- Sistem lanjutan (belum aktif) ----------
                _FuturePanel(
                  onTap: () => _buka(
                    context,
                    const DashboardScreen3(trainName: judulLanjutan),
                  ),
                ),

                const SizedBox(height: 36),
                Center(child: Image.asset(Brand.logoKai, width: 72)),
                const SizedBox(height: 12),
                const Center(child: AppFooter()),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Panel sistem berwarna navy (panel instrumen) dengan pratinjau data.
class _SystemPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? preview;
  final VoidCallback onTap;

  const _SystemPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.preview,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Brand.panel,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Brand.kai,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white70),
                ],
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: Brand.panelLine),
              const SizedBox(height: 14),
              preview ??
                  Text(
                    'Menunggu data sensor…',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Angka kecil di panel gelap: nilai + label di bawahnya.
class _Stat extends StatelessWidget {
  final String value;
  final String unit;
  final String label;
  const _Stat(this.value, this.unit, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: value, style: gayaAngka(28, color: Colors.white)),
              TextSpan(
                text: ' $unit',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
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

class _PreviewArus extends StatelessWidget {
  final Map<String, dynamic> data;
  const _PreviewArus({required this.data});

  @override
  Widget build(BuildContext context) {
    final total = ['p1', 'p2', 'p3', 'p4']
        .map((k) => safeDouble(data[k]))
        .fold<double>(0, (a, b) => a + b);
    final status = data['status']?.toString() ?? '-';
    return Row(
      children: [
        Expanded(child: _Stat(total.toStringAsFixed(2), 'A', 'Total arus')),
        Expanded(
          child: _Stat(
              safeDouble(data['suhu']).toStringAsFixed(1), '°C', 'Suhu panel'),
        ),
        SignalLamp(aspek: aspekUdara(status), lamp: 12, axis: Axis.horizontal),
      ],
    );
  }
}

class _PreviewBaterai extends StatelessWidget {
  final BatteryData d;
  const _PreviewBaterai({required this.d});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _Stat(d.soh.toStringAsFixed(1), '%', 'SOH')),
        Expanded(child: _Stat(d.soc.toStringAsFixed(1), '%', 'SOC')),
        StatusChip(
          text: teksStatus(d.statusSoh),
          aspek: aspekSoh(d.statusSoh),
          onDark: true,
        ),
      ],
    );
  }
}

/// Panel sistem yang belum aktif: garis tepi saja.
class _FuturePanel extends StatelessWidget {
  final VoidCallback onTap;
  const _FuturePanel({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Brand.line, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Brand.line,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.construction_rounded,
                    color: Brand.muted),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judulLanjutan,
                      style: TextStyle(
                        color: Brand.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('Sedang dikembangkan', style: gayaLabel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
