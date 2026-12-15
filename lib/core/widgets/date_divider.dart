import 'package:material_ui/material_ui.dart';

class DateDivider extends StatelessWidget {
  final String text;
  const DateDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          const Expanded(
            child: Divider(color: Color(0xFF3A4560), thickness: 1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFFE5EBF7), fontSize: 13),
            ),
          ),
          const Expanded(
            child: Divider(color: Color(0xFF3A4560), thickness: 1),
          ),
        ],
      ),
    );
  }
}
