import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class NextPrayerHero extends StatelessWidget {
  final String prayerName;
  final String countdown;
  final double progress;

  final bool isNight;

  const NextPrayerHero({
    super.key,
    required this.prayerName,
    required this.countdown,
    this.progress = 0.35,
    this.isNight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'بقي على',
                style: TextStyle(color: AppColors.textSoft, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                prayerName,
                style: const TextStyle(
                  color: AppColors.accentText,
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                countdown,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 50,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          SizedBox(
            width: 84,
            height: 84,
            child: CustomPaint(
              painter: _RingPainter(progress: progress),
              child: Center(
                child: isNight ? const _NightIcon() : const _DayIcon(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayIcon extends StatelessWidget {
  const _DayIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.wb_sunny_outlined,
      color: AppColors.accent,
      size: 34,
    );
  }
}

class _NightIcon extends StatelessWidget {
  const _NightIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 38,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 2,
            child: Icon(
              Icons.nightlight_round,
              color: AppColors.accent,
              size: 22,
            ),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            child: Icon(Icons.cloud, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;

  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF2A3350);
    canvas.drawCircle(center, radius, track);

    final value = progress.clamp(0.0, 1.0);
    final sweep = 2 * math.pi * value;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.accentText;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);

    final angle = -math.pi / 2 + sweep;
    final dot = center +
        Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    canvas.drawCircle(dot, 6, Paint()..color = AppColors.accentText);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
