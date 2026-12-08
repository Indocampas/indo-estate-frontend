import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../features/properties/models/property_category.dart';

class ListingPhoto extends StatelessWidget {
  const ListingPhoto({
    super.key,
    required this.listingId,
    required this.category,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.iconSize = 32,
  });

  final String listingId;
  final PropertyCategory category;
  final BorderRadius borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.expand(
        child: Image.asset(
          'assets/images/listings/$listingId.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/categories/${category.name}.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _Placeholder(
              category: category,
              iconSize: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.category, required this.iconSize});

  final PropertyCategory category;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.skyBlue, Color(0xFFBFE3B8)],
        ),
      ),
      child: Center(
        child: Icon(category.icon, size: iconSize, color: AppColors.royalBlue),
      ),
    );
  }
}
