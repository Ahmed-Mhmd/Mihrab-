import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class LocationPill extends StatelessWidget {
  final String city;
  final VoidCallback? onTap;

  const LocationPill({super.key, required this.city, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.pill,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 10),
              Text(
                city,
                style: const TextStyle(
                  color: Color(0xFFE8EDF7),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sync, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
