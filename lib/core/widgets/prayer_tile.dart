import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum PrayerState { passed, current, upcoming, secondary }

class PrayerTile extends StatelessWidget {
  final String name;
  final String time;
  final PrayerState state;
  final bool approximate;

  const PrayerTile({
    super.key,
    required this.name,
    required this.time,
    this.state = PrayerState.upcoming,
    this.approximate = false,
  });

  @override
  Widget build(BuildContext context) {
    Color fill = Colors.transparent;
    Color borderColor = AppColors.borderBright;
    Color textColor = Colors.white;
    double borderWidth = 1.5;

    if (state == PrayerState.passed) {
      fill = AppColors.card;
      borderColor = Colors.transparent;
      textColor = AppColors.textSoft;
      borderWidth = 0;
    } else if (state == PrayerState.current) {
      fill = AppColors.accentFill;
      borderColor = Colors.transparent;
      textColor = Colors.white;
      borderWidth = 0;
    } else if (state == PrayerState.secondary) {
      borderColor = AppColors.borderDim;
      textColor = AppColors.textMuted;
      borderWidth = 1;
    }

    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: state == PrayerState.current
            ? const [
                BoxShadow(
                  color: Color(0x4DB2373C),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              approximate ? '$time ≈' : time,
              style: TextStyle(color: textColor, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
class PrayerTime {
  final String name;
  final String time;
  final PrayerState state;
  final bool approximate;

  const PrayerTime({
    required this.name,
    required this.time,
    this.state = PrayerState.upcoming,
    this.approximate = false,
  });
}
