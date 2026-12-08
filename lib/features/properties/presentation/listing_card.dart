// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/properties/presentation/property_action.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/compare_sheet.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/login_guard.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/property_image.dart';
// import '../../favourites/data/favourites_provider.dart';
// import '../models/listing_summary.dart';
//
// class ListingCard extends ConsumerWidget {
//   const ListingCard({
//     super.key,
//     required this.listing,
//     this.onTap,
//     this.showActions = false,
//   });
//
//   final ListingSummary listing;
//   final VoidCallback? onTap;
//   final bool showActions;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final saved = ref.watch(favouritesProvider).contains(listing.id);
//
//     final heart = IconButton(
//       tooltip: saved ? 'Remove from saved' : 'Save property',
//       visualDensity: VisualDensity.compact,
//       onPressed: () {
//         if (!ensureLoggedIn(context, ref, action: 'save favourites')) {
//           return;
//         }
//         ref.read(favouritesProvider.notifier).toggle(listing.id);
//       },
//       icon: Icon(
//         saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
//         color: AppColors.error,
//       ),
//     );
//
//     return showActions
//         ? _buildWithActions(context, ref, heart)
//         : _buildCompact(context, heart);
//   }
//
//   Widget _buildCompact(BuildContext context, Widget heart) {
//     return Material(
//       color: AppColors.surface,
//       borderRadius: BorderRadius.circular(16),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.border),
//           ),
//           child: Row(
//             children: [
//               SizedBox(
//                 width: 84,
//                 height: 84,
//                 child: PropertyImage(
//                   source: listing.imageAsset,
//                   icon: listing.category.icon,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Flexible(
//                           child: Text(
//                             listing.title,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(
//                                 fontWeight: FontWeight.w700, fontSize: 15),
//                           ),
//                         ),
//                         if (listing.verified) ...[
//                           const SizedBox(width: 6),
//                           const Icon(Icons.verified_rounded,
//                               size: 16, color: AppColors.green),
//                         ],
//                       ],
//                     ),
//                     const SizedBox(height: 2),
//                     Text(listing.locality,
//                         style: Theme.of(context).textTheme.bodySmall),
//                     const SizedBox(height: 4),
//                     Text(
//                       '${formatArea(listing.areaSqFt)} Sq.Ft  •  '
//                       '${listing.priceText}',
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.royalBlue),
//                     ),
//                   ],
//                 ),
//               ),
//               heart,
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildWithActions(BuildContext context, WidgetRef ref, Widget heart) {
//     return Material(
//       color: AppColors.surface,
//       borderRadius: BorderRadius.circular(16),
//       clipBehavior: Clip.antiAlias,
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Column(
//           children: [
//             InkWell(
//               onTap: onTap,
//               child: LayoutBuilder(
//                 builder: (context, constraints) {
//                   final imageWidth = (constraints.maxWidth * 0.38)
//                       .clamp(112.0, 170.0)
//                       .toDouble();
//                   return Padding(
//                     padding: const EdgeInsets.all(12),
//                     child: ConstrainedBox(
//                       constraints: const BoxConstraints(minHeight: 128),
//                       child: IntrinsicHeight(
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             SizedBox(
//                               width: imageWidth,
//                               child: Stack(
//                                 fit: StackFit.expand,
//                                 children: [
//                                   Positioned.fill(
//                                     child: ClipRRect(
//                                       borderRadius: BorderRadius.circular(12),
//                                       child: PropertyImage(
//                                         source: listing.imageAsset,
//                                         icon: listing.category.icon,
//                                         fit: BoxFit.cover,
//                                         width: double.infinity,
//                                         height: double.infinity,
//                                       ),
//                                     ),
//                                   ),
//                                   Positioned(
//                                     top: 4,
//                                     right: 4,
//                                     child: Material(
//                                       color:
//                                           Colors.white.withValues(alpha: 0.92),
//                                       shape: const CircleBorder(),
//                                       child: heart,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Flexible(
//                                         child: Text(
//                                           listing.title,
//                                           maxLines: 2,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(
//                                               fontWeight: FontWeight.w700,
//                                               fontSize: 15),
//                                         ),
//                                       ),
//                                       if (listing.verified) ...[
//                                         const SizedBox(width: 6),
//                                         const Icon(Icons.verified_rounded,
//                                             size: 16, color: AppColors.green),
//                                       ],
//                                     ],
//                                   ),
//                                   const SizedBox(height: 2),
//                                   Text(listing.locality,
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: Theme.of(context)
//                                           .textTheme
//                                           .bodySmall),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     listing.priceText,
//                                     style: const TextStyle(
//                                         fontSize: 20,
//                                         fontWeight: FontWeight.w900,
//                                         color: AppColors.royalBlue),
//                                   ),
//                                   Text(
//                                     '${formatArea(listing.areaSqFt)} Sq.Ft'
//                                     '${listing.ratePerSqFt > 0 ? '  •  ${formatRupees(listing.ratePerSqFt)}/Sq.Ft${listing.isRent ? '/mo' : ''}' : ''}',
//                                     style: const TextStyle(
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.textSecondary),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   MarketPriceLine(listing: listing),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const Divider(height: 1, color: AppColors.border),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: _CardAction(
//                       icon: Icons.compare_arrows_rounded,
//                       label: 'Best Price',
//                       onTap: () => showBestPriceSheet(context, listing),
//                     ),
//                   ),
//                   Expanded(
//                     child: _CardAction(
//                       icon: Icons.send_rounded,
//                       label: 'Send Enquiry',
//                       onTap: () => sendEnquiryFor(context, ref, listing),
//                     ),
//                   ),
//                   Expanded(
//                     child: _CardAction(
//                       icon: Icons.call_rounded,
//                       label: 'Call Enquiry',
//                       onTap: () => callEnquiry(context, listing),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Padding(
//             //   padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
//             //   child: SizedBox(
//             //     width: double.infinity,
//             //     child: FilledButton.icon(
//             //       onPressed: () => scheduleSiteVisit(
//             //           context, ref, listing.id, listing.title),
//             //       icon: const Icon(Icons.event_available_outlined, size: 18),
//             //       label: const Text('Schedule Site Visit'),
//             //     ),
//             //   ),
//             // ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _CardAction extends StatelessWidget {
//   const _CardAction({
//     required this.icon,
//     required this.label,
//     required this.onTap,
//   });
//
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(10),
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 22, color: AppColors.royalBlue),
//             const SizedBox(height: 3),
//             Text(
//               label,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 11.5,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/properties/data/property_compare_provider.dart';
import 'package:indo_estate/features/properties/presentation/property_action.dart';
import 'package:indo_estate/features/properties/presentation/widgets/compare_sheet.dart';
import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/login_guard.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/property_image.dart';
import '../../favourites/data/favourites_provider.dart';
import '../models/listing_summary.dart';

class ListingCard extends ConsumerWidget {
  const ListingCard({
    super.key,
    required this.listing,
    this.onTap,
    this.showActions = false,
  });

  final ListingSummary listing;
  final VoidCallback? onTap;
  final bool showActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favouritesProvider).contains(listing.id);

    final heart = IconButton(
      tooltip: saved ? 'Remove from saved' : 'Save property',
      visualDensity: VisualDensity.compact,
      onPressed: () {
        if (!ensureLoggedIn(context, ref, action: 'save favourites')) {
          return;
        }
        ref.read(favouritesProvider.notifier).toggle(listing.id);
      },
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: AppColors.error,
      ),
    );

    return showActions
        ? _buildWithActions(context, ref, heart)
        : _buildCompact(context, heart);
  }

  Widget _buildCompact(BuildContext context, Widget heart) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: PropertyImage(
                  source: listing.imageAsset,
                  icon: listing.category.icon,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            listing.title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                        if (listing.verified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded,
                              size: 16, color: AppColors.green),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(listing.locality,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '${formatArea(listing.areaSqFt)} Sq.Ft  •  '
                      '${listing.priceText}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.royalBlue),
                    ),
                  ],
                ),
              ),
              heart,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWithActions(BuildContext context, WidgetRef ref, Widget heart) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: onTap,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final imageWidth = (constraints.maxWidth * 0.38)
                      .clamp(112.0, 170.0)
                      .toDouble();
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 128),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: imageWidth,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: PropertyImage(
                                        source: listing.imageAsset,
                                        icon: listing.category.icon,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Material(
                                      color:
                                          Colors.white.withValues(alpha: 0.92),
                                      shape: const CircleBorder(),
                                      child: heart,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          listing.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15),
                                        ),
                                      ),
                                      if (listing.verified) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified_rounded,
                                            size: 16, color: AppColors.green),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(listing.locality,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                  const SizedBox(height: 6),
                                  Text(
                                    listing.priceText,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.royalBlue),
                                  ),
                                  Text(
                                    '${formatArea(listing.areaSqFt)} Sq.Ft'
                                    '${listing.ratePerSqFt > 0 ? '  •  ${formatRupees(listing.ratePerSqFt)}/Sq.Ft${listing.isRent ? '/mo' : ''}' : ''}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 6),
                                  MarketPriceLine(listing: listing),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: _CardAction(
                      icon: Icons.compare_arrows_rounded,
                      label: 'Best Price',
                      onTap: () => showBestPriceSheet(context, listing),
                    ),
                  ),
                  Expanded(
                    child: _CardAction(
                      icon: Icons.send_rounded,
                      label: 'Send Enquiry',
                      onTap: () => sendEnquiryFor(context, ref, listing),
                    ),
                  ),
                  Expanded(
                    child: _CardAction(
                      icon: Icons.call_rounded,
                      label: 'Call Enquiry',
                      onTap: () => callEnquiry(context, listing),
                    ),
                  ),
                  Expanded(
                    child: _CardAction(
                      icon: Icons.compare_arrows_rounded,
                      label: 'Compare',
                      onTap: () {
                        final error = ref
                            .read(propertyCompareProvider.notifier)
                            .add(listing);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content:
                              Text(error ?? 'Added to property comparison'),
                        ));
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Padding(
            //   padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            //   child: SizedBox(
            //     width: double.infinity,
            //     child: FilledButton.icon(
            //       onPressed: () => scheduleSiteVisit(
            //           context, ref, listing.id, listing.title),
            //       icon: const Icon(Icons.event_available_outlined, size: 18),
            //       label: const Text('Schedule Site Visit'),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.royalBlue),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
