import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 1; i <= total; i++) {
      final done = i < current;
      final active = i == current;
      children.add(
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (done || active) ? AppColors.royalBlue : AppColors.surface,
            border: Border.all(
              color: (done || active) ? AppColors.royalBlue : AppColors.border,
              width: 2,
            ),
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
              : Text(
                  '$i',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : AppColors.textSecondary,
                  ),
                ),
        ),
      );
      if (i != total) {
        children.add(
          Expanded(
            child: Container(
              height: 2,
              color: i < current ? AppColors.royalBlue : AppColors.border,
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }
}
