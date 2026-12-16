import 'dart:async';

import 'package:flutter/material.dart';

import '../brand.dart';
import 'train_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const TrainListScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 4),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (_, t, child) => Transform.scale(
                  scale: 0.6 + 0.4 * t,
                  alignment: Alignment.centerLeft,
                  child: Opacity(opacity: t.clamp(0, 1), child: child),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(Brand.logoIcon, width: 84),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'TKA\nMonitoring',
                style: TextStyle(
                  fontFamily: Brand.fontAngka,
                  fontWeight: FontWeight.w700,
                  fontSize: 56,
                  height: 0.95,
                  color: Brand.ink,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Arus panel dan baterai kereta,\ndipantau langsung dari sensor.',
                style: TextStyle(
                  color: Brand.muted,
                  fontSize: 17,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    minHeight: 4,
                    color: Brand.kai,
                    backgroundColor: Brand.line,
                  ),
                ),
              ),
              const Spacer(flex: 5),
              Row(
                children: [
                  Image.asset(Brand.logoKai, width: 64),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Kerja praktik di UPT Depo Kereta\nSurabaya Pasarturi',
                      style: TextStyle(
                        color: Brand.muted,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
