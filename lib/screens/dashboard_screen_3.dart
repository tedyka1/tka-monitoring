import 'package:flutter/material.dart';

import '../brand.dart';
import '../widgets/common.dart';

/// Dashboard Sistem Monitoring Lanjutan (masih dalam pengembangan).
class DashboardScreen3 extends StatelessWidget {
  final String trainName;

  const DashboardScreen3({super.key, required this.trainName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: trainName),
            const Spacer(),
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Brand.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Brand.line),
              ),
              child: const Icon(Icons.construction_rounded,
                  size: 44, color: Brand.kai),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sedang dikembangkan',
              style: TextStyle(
                fontFamily: Brand.fontAngka,
                fontWeight: FontWeight.w700,
                fontSize: 30,
                color: Brand.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Sistem ini disiapkan untuk fitur monitoring lanjutan '
                'dan akan aktif di versi berikutnya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Brand.muted, fontSize: 15, height: 1.4),
              ),
            ),
            const Spacer(flex: 2),
            const AppFooter(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
