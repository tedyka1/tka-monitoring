import 'package:flutter/material.dart';

import '../brand.dart';
import '../widgets/common.dart';

/// Halaman "Tentang Aplikasi": identitas pengembang dan proyek KP.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Tentang aplikasi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(Brand.logoIcon, width: 76),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              Brand.appName,
                              style: TextStyle(
                                fontFamily: Brand.fontAngka,
                                fontWeight: FontWeight.w700,
                                fontSize: 32,
                                height: 1.0,
                                color: Brand.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Versi ${Brand.version}', style: gayaLabel),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    Brand.tagline,
                    style: TextStyle(
                      color: Brand.ink,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ReadingList(children: [
                    _info(Icons.person_rounded, 'Dikembangkan oleh',
                        Brand.developer,
                        tebal: true),
                    _info(Icons.school_rounded, 'Program studi',
                        Brand.institusi),
                    _info(Icons.train_rounded, 'Lokasi kerja praktik',
                        Brand.lokasiKp),
                    _info(Icons.supervisor_account_rounded,
                        'Dosen pembimbing', Brand.dosenPembimbing),
                    _info(Icons.engineering_rounded, 'Pembimbing lapangan',
                        Brand.pembimbingLapangan),
                  ]),
                  const SizedBox(height: 22),
                  const SectionTitle('Teknologi'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in const [
                        'ESP32',
                        'INA219',
                        'DS18B20',
                        'ACS712',
                        'PZEM',
                        'Flutter',
                        'Firebase Realtime Database',
                        'Google Apps Script',
                      ])
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Brand.surface,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: Brand.line),
                          ),
                          child: Text(
                            t,
                            style: const TextStyle(
                              color: Brand.ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Center(child: Image.asset(Brand.logoKai, width: 80)),
                  const SizedBox(height: 10),
                  Text(
                    '© ${DateTime.now().year} ${Brand.developer}',
                    textAlign: TextAlign.center,
                    style: gayaLabel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String judul, String isi, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Brand.kai, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: gayaLabel),
                const SizedBox(height: 2),
                Text(
                  isi,
                  style: TextStyle(
                    color: Brand.ink,
                    fontSize: tebal ? 17 : 15,
                    fontWeight: tebal ? FontWeight.w700 : FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
