// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';
//
// import '../../../../app/router/app_router.dart';
// import '../../../../app/theme/app_colors.dart';
// import '../../../../core/utils/number_format.dart';
// import '../../../../core/widgets/property_image.dart';
// import '../../data/property_api_repository.dart';
// import '../../data/similar_properties.dart';
// import '../../models/listing_summary.dart';
//
// Future<void> showBestPriceSheet(BuildContext context, ListingSummary listing) {
//   return showModalBottomSheet<void>(
//     context: context,
//     isScrollControlled: true,
//     showDragHandle: true,
//     useSafeArea: true,
//     builder: (_) => DraggableScrollableSheet(
//       expand: false,
//       initialChildSize: 0.8,
//       minChildSize: 0.5,
//       maxChildSize: 0.95,
//       builder: (ctx, scroll) =>
//           _BestPriceSheet(listing: listing, scrollController: scroll),
//     ),
//   );
// }
//
// class _BestPriceSheet extends ConsumerWidget {
//   const _BestPriceSheet(
//       {required this.listing, required this.scrollController});
//
//   final ListingSummary listing;
//   final ScrollController scrollController;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final async = ref.watch(publicListingsProvider);
//
//     return async.when(
//       loading: () => const Center(child: CircularProgressIndicator()),
//       error: (e, _) => Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Text('Could not load properties to compare: $e',
//               textAlign: TextAlign.center),
//         ),
//       ),
//       data: (all) {
//         final similar = similarListingsFor(listing, all, limit: 8);
//         final rows = [listing, ...similar]
//           ..sort((a, b) => _rate(a).compareTo(_rate(b)));
//         final priced = rows.where((l) => l.ratePerSqFt > 0);
//         final bestId = priced.isEmpty ? '' : priced.first.id;
//
//         return ListView(
//           controller: scrollController,
//           padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
//           children: [
//             const Text('Compare prices',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
//             const SizedBox(height: 4),
//             Text(
//               'Same type of property, lowest price per Sq.Ft first.',
//               style: Theme.of(context).textTheme.bodySmall,
//             ),
//             const SizedBox(height: 12),
//             _Summary(listing: listing, similar: similar),
//             const SizedBox(height: 12),
//             if (similar.isEmpty)
//               const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 24),
//                 child: Center(
//                   child: Text('No similar properties to compare yet.',
//                       style: TextStyle(color: AppColors.textSecondary)),
//                 ),
//               )
//             else
//               for (final l in rows)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 10),
//                   child: _CompareRow(
//                     item: l,
//                     isCurrent: l.id == listing.id,
//                     isBest: l.id == bestId,
//                   ),
//                 ),
//           ],
//         );
//       },
//     );
//   }
//
//   static int _rate(ListingSummary l) =>
//       l.ratePerSqFt > 0 ? l.ratePerSqFt : 1 << 40;
// }
//
// class _Summary extends StatelessWidget {
//   const _Summary({required this.listing, required this.similar});
//
//   final ListingSummary listing;
//   final List<ListingSummary> similar;
//
//   @override
//   Widget build(BuildContext context) {
//     final rates = similar.map((l) => l.ratePerSqFt).where((r) => r > 0).toList()
//       ..sort();
//     String text;
//     Color color = AppColors.royalBlue;
//     if (listing.ratePerSqFt <= 0 || rates.isEmpty) {
//       text = 'This property: ${formatRupeesShort(listing.askingPrice)}';
//     } else {
//       final median = rates[rates.length ~/ 2];
//       final diff = ((listing.ratePerSqFt - median) / median * 100).round();
//       if (diff.abs() < 3) {
//         text =
//             'This property is priced about the same as similar properties (${formatRupees(median)}/Sq.Ft).';
//       } else if (diff < 0) {
//         text =
//             'This property is ${diff.abs()}% cheaper per Sq.Ft than similar properties (${formatRupees(median)}/Sq.Ft).';
//         color = AppColors.green;
//       } else {
//         text =
//             'This property is $diff% costlier per Sq.Ft than similar properties (${formatRupees(median)}/Sq.Ft).';
//         color = const Color(0xFFEF6C00);
//       }
//     }
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.10),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(text,
//           style: TextStyle(fontWeight: FontWeight.w700, color: color)),
//     );
//   }
// }
//
// class _CompareRow extends StatelessWidget {
//   const _CompareRow({
//     required this.item,
//     required this.isCurrent,
//     required this.isBest,
//   });
//
//   final ListingSummary item;
//   final bool isCurrent;
//   final bool isBest;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: isCurrent
//           ? AppColors.royalBlue.withValues(alpha: 0.06)
//           : AppColors.surface,
//       borderRadius: BorderRadius.circular(14),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: isCurrent
//             ? null
//             : () {
//                 final router = GoRouter.of(context);
//                 Navigator.of(context).pop();
//                 router.push(AppRoutes.propertyDetailsPath(item.id));
//               },
//         child: Container(
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(
//               color: isBest ? AppColors.green : AppColors.border,
//               width: isBest ? 1.5 : 1,
//             ),
//           ),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 width: 72,
//                 height: 72,
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: PropertyImage(
//                     source: item.imageAsset,
//                     icon: item.category.icon,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (isBest || isCurrent)
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 4),
//                         child: Wrap(spacing: 6, children: [
//                           if (isBest)
//                             const _Badge('BEST PRICE', AppColors.green),
//                           if (isCurrent)
//                             const _Badge('THIS PROPERTY', AppColors.royalBlue),
//                         ]),
//                       ),
//                     Text(item.title,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w700, fontSize: 14)),
//                     Text(
//                       '${item.locality}  •  ${formatArea(item.areaSqFt)} Sq.Ft',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: Theme.of(context).textTheme.bodySmall,
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       formatRupeesShort(item.askingPrice),
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w900,
//                           fontSize: 16,
//                           color: AppColors.royalBlue),
//                     ),
//                     if (item.ratePerSqFt > 0)
//                       Text('${formatRupees(item.ratePerSqFt)}/Sq.Ft',
//                           style: const TextStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textSecondary)),
//                     const SizedBox(height: 4),
//                     MarketPriceLine(listing: item),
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
//
// class _Badge extends StatelessWidget {
//   const _Badge(this.text, this.color);
//
//   final String text;
//   final Color color;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Text(text,
//           style: const TextStyle(
//               color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/widgets/property_image.dart';
import '../../data/property_api_repository.dart';
import '../../data/similar_properties.dart';
import '../../models/listing_summary.dart';

Future<void> showBestPriceSheet(BuildContext context, ListingSummary listing) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scroll) =>
          _BestPriceSheet(listing: listing, scrollController: scroll),
    ),
  );
}

class _BestPriceSheet extends ConsumerWidget {
  const _BestPriceSheet(
      {required this.listing, required this.scrollController});

  final ListingSummary listing;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(publicListingsProvider);

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Could not load properties to compare: $e',
              textAlign: TextAlign.center),
        ),
      ),
      data: (all) {
        final similar = similarListingsFor(listing, all, limit: 8);
        final rows = [listing, ...similar]
          ..sort((a, b) => _rate(a).compareTo(_rate(b)));
        final priced = rows.where((l) => l.ratePerSqFt > 0);
        final bestId = priced.isEmpty ? '' : priced.first.id;

        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Compare prices',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              'Same type of property, lowest price per Sq.Ft first.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            _Summary(listing: listing, similar: similar),
            const SizedBox(height: 12),
            if (similar.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No similar properties to compare yet.',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              for (final l in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CompareRow(
                    item: l,
                    isCurrent: l.id == listing.id,
                    isBest: l.id == bestId,
                  ),
                ),
          ],
        );
      },
    );
  }

  static int _rate(ListingSummary l) =>
      l.ratePerSqFt > 0 ? l.ratePerSqFt : 1 << 40;
}

class _Summary extends StatelessWidget {
  const _Summary({required this.listing, required this.similar});

  final ListingSummary listing;
  final List<ListingSummary> similar;

  @override
  Widget build(BuildContext context) {
    final rates = similar.map((l) => l.ratePerSqFt).where((r) => r > 0).toList()
      ..sort();
    String text;
    Color color = AppColors.royalBlue;
    if (listing.ratePerSqFt <= 0 || rates.isEmpty) {
      text = 'This property: ${listing.priceText}';
    } else {
      final median = rates[rates.length ~/ 2];
      final diff = ((listing.ratePerSqFt - median) / median * 100).round();
      if (diff.abs() < 3) {
        text =
            'This property is priced about the same as similar properties (${formatRupees(median)}/Sq.Ft).';
      } else if (diff < 0) {
        text =
            'This property is ${diff.abs()}% cheaper per Sq.Ft than similar properties (${formatRupees(median)}/Sq.Ft).';
        color = AppColors.green;
      } else {
        text =
            'This property is $diff% costlier per Sq.Ft than similar properties (${formatRupees(median)}/Sq.Ft).';
        color = const Color(0xFFEF6C00);
      }
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text,
          style: TextStyle(fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.item,
    required this.isCurrent,
    required this.isBest,
  });

  final ListingSummary item;
  final bool isCurrent;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isCurrent
          ? AppColors.royalBlue.withValues(alpha: 0.06)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isCurrent
            ? null
            : () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push(AppRoutes.propertyDetailsPath(item.id));
              },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isBest ? AppColors.green : AppColors.border,
              width: isBest ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: PropertyImage(
                    source: item.imageAsset,
                    icon: item.category.icon,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isBest || isCurrent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Wrap(spacing: 6, children: [
                          if (isBest)
                            const _Badge('BEST PRICE', AppColors.green),
                          if (isCurrent)
                            const _Badge('THIS PROPERTY', AppColors.royalBlue),
                        ]),
                      ),
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(
                      '${item.locality}  •  ${formatArea(item.areaSqFt)} Sq.Ft',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.priceText,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppColors.royalBlue),
                    ),
                    if (item.ratePerSqFt > 0)
                      Text('${formatRupees(item.ratePerSqFt)}/Sq.Ft',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    MarketPriceLine(listing: item),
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

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}
