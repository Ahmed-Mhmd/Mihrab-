import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'adhkar_items.dart';

const Color _kCardFill = Color(0xFF1E2A3E);
const Color _kBorder = Color(0xFF3A4A66);
const Color _kAccent = Color(0xFFE4474E);
const Color _kQuranText = Color(0xFFCC5A60);

class AdhkarDetailScreen extends StatefulWidget {
  final String title;
  final List<AdhkarItem> items;

  const AdhkarDetailScreen({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  State<AdhkarDetailScreen> createState() => _AdhkarDetailScreenState();
}

class _AdhkarDetailScreenState extends State<AdhkarDetailScreen> {
  late final PageController _controller =
      PageController(viewportFraction: 0.88);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: widget.items.isEmpty
                    ? _empty()
                    : PageView.builder(
                        controller: _controller,
                        itemCount: widget.items.length,
                        itemBuilder: (_, i) => _card(widget.items[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF394A66),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(Icons.chevron_right, color: Colors.white, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.title,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'أذكار الباب ده لسه مش مضافة',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF8A93A6), fontSize: 16),
        ),
      ),
    );
  }

  Widget _card(AdhkarItem item) {
    return Container(
      margin: const EdgeInsets.fromLTRB(4, 6, 4, 14),
      decoration: BoxDecoration(
        color: _kCardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 26),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: item.isQuran ? _kQuranText : Colors.white,
                          fontSize: 19,
                          height: 2.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (item.source.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Container(height: 1, color: _kBorder),
                        const SizedBox(height: 14),
                        Text(
                          item.source,
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                            color: Color(0xFFC9CFDA),
                            fontSize: 13,
                            height: 1.9,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              children: [
                _CounterButton(total: item.count),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: '${item.text}\n\n${item.source}'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ الذكر'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'مشاركة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

class _CounterButton extends StatefulWidget {
  final int total;

  const _CounterButton({required this.total});

  @override
  State<_CounterButton> createState() => _CounterButtonState();
}

class _CounterButtonState extends State<_CounterButton> {
  late int _left = widget.total;

  void _tap() {
    if (_left == 0) return;
    setState(() => _left--);
    if (_left == 0) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        widget.total == 0 ? 0.0 : (widget.total - _left) / widget.total;

    return GestureDetector(
      onTap: _tap,
      child: SizedBox(
        width: 58,
        height: 58,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(58, 58),
              painter: _DashedRingPainter(progress: progress),
            ),
            Text(
              '$_left',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  final double progress;

  _DashedRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    final solid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = _kAccent.withOpacity(0.55);
    canvas.drawCircle(center, radius, solid);

    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = _kAccent;

    const segments = 24;
    const sweep = (2 * math.pi) / segments;
    for (var i = 0; i < segments; i++) {
      final start = -math.pi / 2 + i * sweep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep * 0.55,
        false,
        dash,
      );
    }

    if (progress > 0) {
      final done = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = _kAccent;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        done,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter old) =>
      old.progress != progress;
}
