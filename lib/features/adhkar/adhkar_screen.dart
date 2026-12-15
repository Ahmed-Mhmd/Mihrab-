import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'adhkar_data.dart';
import 'adhkar_detail_screen.dart';
import 'adhkar_items.dart';

const Color _kCard = Color(0xFF394A66);

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  static const List<({String label, String asset})> _categories = [
    (label: 'الصباح', asset: 'adhkar_sabah'),
    (label: 'المساء', asset: 'adhkar_masa'),
    (label: 'النوم', asset: 'adhkar_nawm'),
    (label: 'الصلاة', asset: 'adhkar_salah'),
    (label: 'الطواف', asset: 'adhkar_tawaf'),
    (label: 'السفر', asset: 'adhkar_safar'),
  ];

  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  bool get _searching => _query.trim().isNotEmpty;

  List<AdhkarChapter> get _visibleChapters {
    final q = _query.trim();
    if (q.isEmpty) return adhkarChapters;
    return adhkarChapters.where((c) {
      if (c.title.contains(q)) return true;
      return itemsForChapter(c.number).any((item) => item.text.contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final chapters = _visibleChapters;
    final showCategories = !_searching;
    final extra = showCategories ? 1 : 0;
    final empty = _searching && chapters.isEmpty;

    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          _header(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              itemCount: chapters.length + extra + (empty ? 1 : 0),
              itemBuilder: (context, index) {
                if (showCategories && index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _categoriesGrid(context),
                  );
                }
                final afterGrid = index - extra;
                if (empty && afterGrid == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Text(
                      'مفيش نتائج لـ «${_query.trim()}»',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  );
                }
                final chapterIndex = afterGrid - (empty ? 1 : 0);
                return _chapterRow(context, chapters[chapterIndex]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'حصن المسلم',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.black, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      textDirection: TextDirection.rtl,
                      cursorColor: Colors.black,
                      style: const TextStyle(color: Colors.black, fontSize: 13),
                      decoration: const InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        hintText: 'البحث في الأبواب ومتن الأذكار',
                        hintStyle: TextStyle(color: Colors.black, fontSize: 13),
                      ),
                      onChanged: (v) {
                        _debounce?.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 250),
                          () {
                            if (mounted) setState(() => _query = v);
                          },
                        );
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _debounce?.cancel();
                      _search.clear();
                      setState(() => _query = '');
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.black,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: const Color(0xFF2A3550)),
        ],
      ),
    );
  }

  void _open(BuildContext context, String title, List<AdhkarItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdhkarDetailScreen(title: title, items: items),
      ),
    );
  }

  Widget _categoriesGrid(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
        children: [
          for (final c in _categories)
            GestureDetector(
              onTap: () => _open(context, c.label, itemsForCategory(c.asset)),
              child: Container(
                decoration: BoxDecoration(
                  color: _kCard,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/icons/${c.asset}.png',
                      width: 30,
                      height: 30,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chapterRow(BuildContext context, AdhkarChapter c) {
    return GestureDetector(
      onTap: () => _open(context, c.title, itemsForChapter(c.number)),
      child: Container(
        height: 48,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2D3C53),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              _OctagonBadge(number: c.number),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  c.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left,
                  color: Color(0xFF8A93A6),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OctagonBadge extends StatelessWidget {
  final int number;

  const _OctagonBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _OctagonPainter(),
        child: Center(
          child: Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _OctagonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final r = size.width / 2;
    final center = Offset(r, r);
    final path = Path();

    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 8 + i * math.pi / 4;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
