import 'package:material_ui/material_ui.dart';

class InfoNote extends StatelessWidget {
  const InfoNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          Text(
            'اختلاف المواقيت بدقيقة أو اثنين',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'قد تظهر بعض الاختلافات الطفيفة بين مواقيت الصلاة التي يعرضها التطبيق وبين المواقيت في التقويم المطبوع؛ فالتقويم يُحسب حسب وسط المدينة، أما التطبيق فيحسبها بناءً على موقعك الجغرافي معتمدًا على خطي الطول والعرض بشكل دقيق للغاية. لذا ستجد اختلافًا طفيفًا يتراوح ما بين دقيقة أو اثنين في المدن الكبيرة.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF8E97A8),
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
