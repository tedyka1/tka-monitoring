import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../brand.dart';

// ============================================================
//  Tipografi
// ============================================================

/// Angka besar (Barlow Condensed) untuk pembacaan sensor.
TextStyle gayaAngka(double size, {Color color = Brand.ink}) => TextStyle(
      fontFamily: Brand.fontAngka,
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: 1.0,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

const TextStyle gayaLabel = TextStyle(
  color: Brand.muted,
  fontSize: 13,
  fontWeight: FontWeight.w500,
);

// ============================================================
//  Status & warna sinyal
// ============================================================

/// Aspek sinyal: aman (hijau), hati-hati (kuning), bahaya (merah).
enum Aspek { aman, hatiHati, bahaya }

extension AspekWarna on Aspek {
  Color get warna => switch (this) {
        Aspek.aman => Brand.sinyalHijau,
        Aspek.hatiHati => Brand.sinyalKuning,
        Aspek.bahaya => Brand.sinyalMerah,
      };
}

Aspek aspekSoh(String status) => switch (status) {
      'SANGAT_BAIK' || 'BAIK' => Aspek.aman,
      'CUKUP' => Aspek.hatiHati,
      _ => Aspek.bahaya,
    };

Aspek aspekSoc(double soc) => soc >= 80
    ? Aspek.aman
    : soc >= 50
        ? Aspek.hatiHati
        : Aspek.bahaya;

Aspek aspekUdara(String status) => switch (status) {
      'BAHAYA' => Aspek.bahaya,
      'WASPADA' => Aspek.hatiHati,
      _ => Aspek.aman,
    };

/// Warna kartu status SOH (dipertahankan untuk kompatibilitas).
Color warnaStatusSoh(String status) => aspekSoh(status).warna;

/// Warna SOC (dipertahankan untuk kompatibilitas).
Color warnaSoc(double soc) => aspekSoc(soc).warna;

/// "SANGAT_BAIK" -> "Sangat baik".
String teksStatus(String raw) {
  final t = raw.replaceAll('_', ' ').trim().toLowerCase();
  if (t.isEmpty) return '-';
  return t[0].toUpperCase() + t.substring(1);
}

// ============================================================
//  Kerangka halaman
// ============================================================

/// Header halaman: tombol kembali, judul, dan aksi opsional.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back_rounded, color: Brand.ink),
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Brand.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                if (subtitle != null)
                  Text(subtitle!, style: gayaLabel),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Penanda data langsung: titik hijau berdenyut + teks.
class LiveBadge extends StatefulWidget {
  final bool onDark;
  final String text;
  const LiveBadge({super.key, this.onDark = false, this.text = 'Langsung'});

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _c.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hormati pengaturan "kurangi animasi".
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teks = widget.onDark ? Colors.white : Brand.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: widget.onDark
            ? Colors.white.withValues(alpha: 0.08)
            : Brand.sinyalHijau.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 10,
            height: 10,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(
                painter: _PulsePainter(_c.value),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            widget.text,
            style: TextStyle(
              color: teks,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final double t;
  _PulsePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      3 + 5 * t,
      Paint()..color = Brand.sinyalHijau.withValues(alpha: 0.35 * (1 - t)),
    );
    canvas.drawCircle(c, 3.5, Paint()..color = Brand.sinyalHijau);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

/// Judul bagian (huruf biasa, tanpa kapital semua).
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Brand.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Permukaan putih berisi baris-baris pembacaan yang dipisah garis.
class ReadingList extends StatelessWidget {
  final List<Widget> children;
  const ReadingList({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(const Divider(height: 1, thickness: 1, color: Brand.line));
      }
      items.add(children[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: Brand.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Brand.line),
      ),
      child: Column(children: items),
    );
  }
}

/// Satu baris pembacaan: ikon, label, nilai besar + satuan.
class ReadingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final String? note;
  final Color? accent;

  const ReadingRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    this.note,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: accent ?? Brand.muted, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Brand.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (note != null) Text(note!, style: gayaLabel),
              ],
            ),
          ),
          Text(value, style: gayaAngka(30)),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              unit,
              style: const TextStyle(
                color: Brand.muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Instrumen
// ============================================================

/// Gauge busur 240° ala instrumen kabin. [value] 0–100.
class ArcGauge extends StatelessWidget {
  final double value;
  final Color color;
  final double size;
  final Widget center;

  const ArcGauge({
    super.key,
    required this.value,
    required this.color,
    required this.center,
    this.size = 220,
  });

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0, 100).toDouble();
    final reduce = MediaQuery.of(context).disableAnimations;
    return SizedBox(
      width: size,
      height: size * 0.86,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, anim, child) => CustomPaint(
          painter: _ArcPainter(anim / 100, color),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.only(top: size * 0.12),
          child: Center(child: center),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double frac;
  final Color color;
  _ArcPainter(this.frac, this.color);

  static const double _start = math.pi * 150 / 180; // 150°
  static const double _sweep = math.pi * 240 / 180; // 240°

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - 14;
    final c = Offset(size.width / 2, size.width / 2);
    final rect = Rect.fromCircle(center: c, radius: r);

    // Skala (tick) setiap 10%.
    final tick = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= 10; i++) {
      final a = _start + _sweep * i / 10;
      final dir = Offset(math.cos(a), math.sin(a));
      final major = i % 5 == 0;
      canvas.drawLine(
        c + dir * (r - 18),
        c + dir * (r - (major ? 30 : 24)),
        tick..strokeWidth = major ? 2.5 : 1.5,
      );
    }

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawArc(rect, _start, _sweep, false, track);

    if (frac > 0) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..color = color;
      canvas.drawArc(rect, _start, _sweep * frac, false, arc);

      // Jarum ujung busur.
      final a = _start + _sweep * frac;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawCircle(p, 9, Paint()..color = Brand.panel);
      canvas.drawCircle(p, 6, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.frac != frac || old.color != color;
}

/// Lampu sinyal tiga aspek (merah – kuning – hijau), satu menyala.
class SignalLamp extends StatelessWidget {
  final Aspek aspek;
  final double lamp;
  final Axis axis;

  const SignalLamp({
    super.key,
    required this.aspek,
    this.lamp = 18,
    this.axis = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    Widget bulb(Aspek a) {
      final on = a == aspek;
      return Container(
        width: lamp,
        height: lamp,
        margin: EdgeInsets.all(lamp * 0.18),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? a.warna : Colors.white.withValues(alpha: 0.08),
          boxShadow: on
              ? [
                  BoxShadow(
                    color: a.warna.withValues(alpha: 0.6),
                    blurRadius: lamp * 0.8,
                  ),
                ]
              : null,
        ),
      );
    }

    final lamps = [bulb(Aspek.bahaya), bulb(Aspek.hatiHati), bulb(Aspek.aman)];
    return Container(
      padding: EdgeInsets.all(lamp * 0.22),
      decoration: BoxDecoration(
        color: const Color(0xFF07123A),
        borderRadius: BorderRadius.circular(lamp),
      ),
      child: axis == Axis.vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: lamps)
          : Row(mainAxisSize: MainAxisSize.min, children: lamps),
    );
  }
}

/// Bar SOC berbentuk aki dengan isi sesuai persen.
class BatteryBar extends StatelessWidget {
  final double percent;
  final Color color;
  const BatteryBar({super.key, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    final f = (percent.clamp(0, 100) / 100).toDouble();
    final reduce = MediaQuery.of(context).disableAnimations;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 34,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Brand.ink, width: 2),
            ),
            child: LayoutBuilder(
              builder: (_, box) => Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  width: box.maxWidth * f,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: 5,
          height: 14,
          decoration: const BoxDecoration(
            color: Brand.ink,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(3)),
          ),
        ),
      ],
    );
  }
}

/// Chip status kecil berwarna sinyal.
class StatusChip extends StatelessWidget {
  final String text;
  final Aspek aspek;
  final bool onDark;
  const StatusChip({
    super.key,
    required this.text,
    required this.aspek,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: aspek.warna.withValues(alpha: onDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration:
                BoxDecoration(color: aspek.warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: onDark ? Colors.white : Brand.ink,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Tombol
// ============================================================

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Brand.kai,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Brand.kai.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: Brand.fontUi,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        onPressed: loading ? null : onTap,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Icon(icon),
        label: Text(label),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Brand.ink,
          side: const BorderSide(color: Brand.ink, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: Brand.fontUi,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}

// ============================================================
//  Lain-lain
// ============================================================

/// Penanda pembuat di bagian bawah.
class AppFooter extends StatelessWidget {
  final bool onDark;
  const AppFooter({super.key, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.asset(Brand.logoIcon, width: 18, height: 18),
        ),
        const SizedBox(width: 8),
        Text(
          Brand.credit,
          style: TextStyle(
            color: onDark ? Colors.white70 : Brand.muted,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// Tampilan saat menunggu / error data Firebase.
class StreamState extends StatelessWidget {
  final String? pesan;
  final IconData icon;
  const StreamState({
    super.key,
    this.pesan,
    this.icon = Icons.cloud_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    if (pesan == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Brand.kai,
                ),
              ),
              SizedBox(height: 14),
              Text('Menunggu data dari sensor…', style: gayaLabel),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Brand.muted, size: 40),
            const SizedBox(height: 12),
            Text(
              pesan!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Brand.ink, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
