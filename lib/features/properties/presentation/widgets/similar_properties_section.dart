// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../../app/router/app_router.dart';
// import '../../../../app/theme/app_colors.dart';
// import '../../../../core/utils/number_format.dart';
// import '../../../../core/widgets/property_image.dart';
// import '../../data/property_api_repository.dart';
// import '../../data/similar_properties.dart';
// import '../../models/listing_summary.dart';
// import 'market_price_widgets.dart';
//
// class SimilarPropertiesSection extends ConsumerWidget {
//   const SimilarPropertiesSection({super.key, required this.listing});
//
//   final ListingSummary listing;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final all = ref.watch(publicListingsProvider).valueOrNull ??
//         const <ListingSummary>[];
//     final similar = similarListingsFor(
//       listing,
//       all,
//       limit: 10,
//       includeOtherTypes: true,
//     );
//     if (similar.isEmpty) return const SizedBox.shrink();
//
//     final screenWidth = MediaQuery.sizeOf(context).width;
//     final cardWidth = (screenWidth * 0.58).clamp(180.0, 260.0);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text('Similar properties',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
//         const SizedBox(height: 4),
//         Text('Tap a property to see its details and price.',
//             style: Theme.of(context).textTheme.bodySmall),
//         const SizedBox(height: 12),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           clipBehavior: Clip.none,
//           child: IntrinsicHeight(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 for (final item in similar)
//                   Padding(
//                     padding: const EdgeInsets.only(right: 12),
//                     child: SizedBox(
//                       width: cardWidth,
//                       child: _SimilarCard(base: listing, item: item),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _SimilarCard extends StatelessWidget {
//   const _SimilarCard({required this.base, required this.item});
//
//   final ListingSummary base;
//   final ListingSummary item;
//
//   @override
//   Widget build(BuildContext context) {
//     final saving = item.category == base.category &&
//             base.ratePerSqFt > 0 &&
//             item.ratePerSqFt > 0
//         ? base.ratePerSqFt - item.ratePerSqFt
//         : 0;
//
//     return Material(
//       color: AppColors.surface,
//       borderRadius: BorderRadius.circular(14),
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: () => context.push(AppRoutes.propertyDetailsPath(item.id)),
//         child: Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: AppColors.border),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               AspectRatio(
//                 aspectRatio: 4 / 3,
//                 child: Stack(
//                   fit: StackFit.expand,
//                   children: [
//                     PropertyImage(
//                       source: item.imageAsset,
//                       icon: item.category.icon,
//                     ),
//                     if (item.verified)
//                       const Positioned(
//                         top: 8,
//                         left: 8,
//                         child: CircleAvatar(
//                           radius: 11,
//                           backgroundColor: Colors.white,
//                           child: Icon(Icons.verified_rounded,
//                               size: 16, color: AppColors.green),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(10),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(item.title,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w700, fontSize: 14)),
//                     const SizedBox(height: 2),
//                     Text(
//                       item.locality.isEmpty
//                           ? item.category.label.replaceAll('\n', ' ')
//                           : item.locality,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: Theme.of(context).textTheme.bodySmall,
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       formatRupeesShort(item.askingPrice),
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w900,
//                           fontSize: 18,
//                           color: AppColors.royalBlue),
//                     ),
//                     Text(
//                       '${formatArea(item.areaSqFt)} Sq.Ft'
//                       '${item.ratePerSqFt > 0 ? '  •  ${formatRupees(item.ratePerSqFt)}/Sq.Ft' : ''}',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textSecondary),
//                     ),
//                     const SizedBox(height: 6),
//                     MarketPriceLine(listing: item),
//                     if (saving != 0) ...[
//                       const SizedBox(height: 6),
//                       Text(
//                         saving > 0
//                             ? '${formatRupees(saving)}/Sq.Ft cheaper than this property'
//                             : '${formatRupees(saving.abs())}/Sq.Ft costlier than this property',
//                         style: TextStyle(
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                           color: saving > 0
//                               ? AppColors.green
//                               : const Color(0xFFEF6C00),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/widgets/property_image.dart';
import '../../data/property_api_repository.dart';
import '../../data/similar_properties.dart';
import '../../models/listing_summary.dart';
import 'market_price_widgets.dart';

class SimilarPropertiesSection extends ConsumerWidget {
  const SimilarPropertiesSection({super.key, required this.listing});

  final ListingSummary listing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(publicListingsProvider).valueOrNull ??
        const <ListingSummary>[];
    final similar = similarListingsFor(
      listing,
      all,
      limit: 10,
      includeOtherTypes: true,
    );
    if (similar.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = (screenWidth * 0.58).clamp(180.0, 260.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Similar properties',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text('Tap a property to see its details and price.',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in similar)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: cardWidth,
                      child: _SimilarCard(base: listing, item: item),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimilarCard extends StatelessWidget {
  const _SimilarCard({required this.base, required this.item});

  final ListingSummary base;
  final ListingSummary item;

  @override
  Widget build(BuildContext context) {
    final saving = item.category == base.category &&
            base.ratePerSqFt > 0 &&
            item.ratePerSqFt > 0
        ? base.ratePerSqFt - item.ratePerSqFt
        : 0;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.propertyDetailsPath(item.id)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PropertyImage(
                      source: item.imageAsset,
                      icon: item.category.icon,
                    ),
                    if (item.verified)
                      const Positioned(
                        top: 8,
                        left: 8,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.verified_rounded,
                              size: 16, color: AppColors.green),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      item.locality.isEmpty
                          ? item.category.label.replaceAll('\n', ' ')
                          : item.locality,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.priceText,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: AppColors.royalBlue),
                    ),
                    Text(
                      '${formatArea(item.areaSqFt)} Sq.Ft'
                      '${item.ratePerSqFt > 0 ? '  •  ${formatRupees(item.ratePerSqFt)}/Sq.Ft' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    MarketPriceLine(listing: item),
                    if (saving != 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        saving > 0
                            ? '${formatRupees(saving)}/Sq.Ft cheaper than this property'
                            : '${formatRupees(saving.abs())}/Sq.Ft costlier than this property',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: saving > 0
                              ? AppColors.green
                              : const Color(0xFFEF6C00),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
