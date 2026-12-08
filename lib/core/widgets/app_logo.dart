import 'package:flutter/material.dart';

import '../../app/constants/app_strings.dart';
import '../../app/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 72,
    this.showName = true,
    this.showTagline = false,
    this.onDark = false,
  });

  final double size;
  final bool showName;
  final bool showTagline;

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final main = onDark ? Colors.white : AppColors.royalBlueDark;
    final accent = onDark ? const Color(0xFF9BE58F) : AppColors.green;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size * 1.2,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.home_rounded, size: size, color: main),
              Positioned(
                right: 0,
                top: 0,
                child: Icon(Icons.eco_rounded, size: size * 0.38, color: accent),
              ),
            ],
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Indo ',
                  style: TextStyle(
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w900,
                    color: main,
                    height: 1.1,
                  ),
                ),
                TextSpan(
                  text: 'Estate',
                  style: TextStyle(
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w900,
                    color: accent,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          if (showTagline)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                AppStrings.brandBottom,
                style: TextStyle(
                  fontSize: size * 0.17,
                  fontWeight: FontWeight.w600,
                  color: onDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
