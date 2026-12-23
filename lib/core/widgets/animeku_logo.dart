import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Lambang dan wordmark **AnimeKu** bergaya gelap biru langit.
class AnimeKuLogo extends StatelessWidget {
  const AnimeKuLogo({
    super.key,
    this.iconSize = 52,
    this.showWordmark = true,
    this.axis = Axis.horizontal,
  });

  final double iconSize;
  final bool showWordmark;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(iconSize * 0.30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: iconSize * 0.45,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.play_arrow_rounded,
          color: AppColors.background,
          size: iconSize * 0.68,
        ),
      ),
    );

    if (!showWordmark) return mark;

    final wordmark = RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: iconSize * 0.56,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          color: AppColors.textPrimary,
        ),
        children: const [
          TextSpan(text: 'Anime'),
          TextSpan(
            text: 'Ku',
            style: TextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );

    if (axis == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [mark, const SizedBox(height: 14), wordmark],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [mark, const SizedBox(width: 12), wordmark],
    );
  }
}
