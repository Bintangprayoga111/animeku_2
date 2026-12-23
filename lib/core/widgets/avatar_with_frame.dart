import 'package:material_ui/material_ui.dart';

import '../constants/level_table.dart';
import '../theme/app_theme.dart';

/// Avatar bundar dengan bingkai gradasi sesuai **Level Tonton** pengguna.
class AvatarWithFrame extends StatelessWidget {
  const AvatarWithFrame({
    super.key,
    required this.initials,
    required this.frameId,
    this.radius = 32,
    this.isGuest = false,
  });

  final String initials;
  final String frameId;
  final double radius;
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final colors = isGuest
        ? const [AppColors.borderSubtle, AppColors.surfaceVariant]
        : LevelTable.frameColorsById(frameId);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: isGuest
            ? const []
            : [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.30),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.surfaceVariant,
        child: isGuest
            ? Icon(
                Icons.person_outline_rounded,
                size: radius * 0.9,
                color: AppColors.textSecondary,
              )
            : Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.72,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
      ),
    );
  }
}
