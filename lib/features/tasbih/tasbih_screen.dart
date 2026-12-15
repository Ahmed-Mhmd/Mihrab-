import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/hive_service.dart';
import '../../core/theme/app_colors.dart';

const Color _kRingSelected = Color(0xFF2E9FE6);

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const List<String> _adhkar = <String>[
    'سُبْحَانَ اللَّهِ',
    'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ',
    'سُبْحَانَ اللَّهِ الْعَظِيمِ وَبِحَمْدِهِ',
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
  ];

  static const List<int> _targets = <int>[33, 100, 1000, 0];

  late int _dhikr;
  late int _count;
  late int _target;
  late int _streak;

  @override
  void initState() {
    super.initState();
    final hive = HiveService.instance;
    _dhikr = hive.tasbihDhikr;
    _count = hive.tasbihCount;
    _target = hive.tasbihTarget;
    _streak = hive.tasbihStreak;
  }

  void _save() {
    HiveService.instance.saveTasbih(
      dhikr: _dhikr,
      count: _count,
      target: _target,
    );
  }

  void _touchStreak() {
    final hive = HiveService.instance;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (hive.tasbihLastDay == today) return;

    final yesterday = now.subtract(const Duration(days: 1));
    final yKey = '${yesterday.year}-${yesterday.month}-${yesterday.day}';
    final next = hive.tasbihLastDay == yKey ? hive.tasbihStreak + 1 : 1;
    _streak = next;
    hive.saveStreak(next, today);
  }

  void _increment() {
    _touchStreak();
    setState(() {
      _count++;
      if (_target > 0 && _count > _target) _count = 1;
    });
    HapticFeedback.selectionClick();
    _save();
  }

  void _reset() {
    setState(() => _count = 0);
    HapticFeedback.mediumImpact();
    _save();
  }

  void _pickDhikr(int i) {
    setState(() {
      _dhikr = i;
      _count = 0;
    });
    _save();
  }

  void _pickTarget(int value) {
    setState(() {
      _target = value;
      _count = 0;
    });
    _save();
  }

  Future<void> _openPicker() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF26314A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _adhkar.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => Navigator.of(context).pop(i),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _adhkar[i],
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (picked != null) _pickDhikr(picked);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            _header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: GestureDetector(
                onTap: _openPicker,
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.pill,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chevron_left,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _adhkar[_dhikr],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderDim),
                ),
                child: Row(
                  children: [
                    const Text(
                      'ننهي بعد:',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    for (final t in _targets)
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: GestureDetector(
                          onTap: () => _pickTarget(t),
                          child: _targetRing(t),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _increment,
                child: Center(
                  child: Text(
                    '$_count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 96,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderDim),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'أطول مدة مواصلة على التسبيح دون انقطاع\n$_streak يوم',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$_streak',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.local_fire_department,
                      color: AppColors.accent,
                      size: 26,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text(
            'السبحة',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: _reset,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 1.6),
                ),
                child: const Icon(
                  Icons.refresh,
                  color: AppColors.accent,
                  size: 19,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _targetRing(int value) {
    final selected = _target == value;
    final color = selected ? _kRingSelected : AppColors.textMuted;
    return SizedBox(
      width: 52,
      height: 52,
      child: CustomPaint(
        painter: _RingPainter(color: color, selected: selected),
        child: Center(
          child: Text(
            value == 0 ? '∞' : '$value',
            style: TextStyle(
              color: color,
              fontSize: value == 0 ? 18 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color color;
  final bool selected;

  const _RingPainter({required this.color, required this.selected});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 3 : 1.8
      ..strokeCap = StrokeCap.round;

    const start = -1.4;
    const sweep = 5.0;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      stroke,
    );

    final end = start + sweep;
    final point = center + Offset(math.cos(end) * radius, math.sin(end) * radius);
    final tangent = Offset(-math.sin(end), math.cos(end));
    final normal = Offset(math.cos(end), math.sin(end));
    final head = 6.0;

    final arrow = Path()
      ..moveTo(point.dx + tangent.dx * head, point.dy + tangent.dy * head)
      ..lineTo(point.dx + normal.dx * 4, point.dy + normal.dy * 4)
      ..lineTo(point.dx - normal.dx * 4, point.dy - normal.dy * 4)
      ..close();

    canvas.drawPath(arrow, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.color != color || old.selected != selected;
}
