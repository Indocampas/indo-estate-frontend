// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/properties/presentation/property_action.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/similar_properties_section.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/login_guard.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/widgets/property_image.dart';
// import '../../favourites/data/favourites_provider.dart';
// import '../../history/data/history_provider.dart';
// import '../data/property_api_repository.dart';
// import 'widgets/property_boundary_map.dart';
//
// class PropertyDetailsScreen extends ConsumerWidget {
//   const PropertyDetailsScreen({super.key, required this.propertyId});
//
//   final String propertyId;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     ref.watch(recordPropertyViewProvider(propertyId));
//     final listingAsync = ref.watch(propertyDetailsProvider(propertyId));
//     final listing = listingAsync.asData?.value;
//     if (listing == null) {
//       return Scaffold(
//         appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
//         body: Center(
//             child: listingAsync.isLoading
//                 ? const CircularProgressIndicator()
//                 : Text(
//                     listingAsync.error?.toString() ?? 'Property not found.')),
//       );
//     }
//
//     final isFavourite = ref.watch(favouritesProvider).contains(listing.id);
//     final textTheme = Theme.of(context).textTheme;
//     final perSqFt = listing.areaSqFt > 0
//         ? (listing.askingPrice / listing.areaSqFt).round()
//         : 0;
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       body: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           LayoutBuilder(
//             builder: (context, constraints) {
//               final screenWidth = MediaQuery.sizeOf(context).width;
//
//               final galleryHeight = (screenWidth * 0.62).clamp(210.0, 360.0);
//
//               return SizedBox(
//                 width: double.infinity,
//                 height: galleryHeight,
//                 child: Stack(
//                   fit: StackFit.expand,
//                   children: [
//                     _PropertyGallery(
//                       images: listing.imageUrls,
//                       fallbackAsset: listing.imageAsset,
//                     ),
//                     IgnorePointer(
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             begin: Alignment.topCenter,
//                             end: Alignment.bottomCenter,
//                             colors: [
//                               Colors.black.withValues(alpha: 0.24),
//                               Colors.transparent,
//                               Colors.black.withValues(alpha: 0.22),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     SafeArea(
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 8),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             CircleAvatar(
//                               backgroundColor: Colors.white,
//                               child: IconButton(
//                                 icon: const Icon(Icons.arrow_back_rounded),
//                                 onPressed: () => context.pop(),
//                               ),
//                             ),
//                             const Spacer(),
//                             CircleAvatar(
//                               backgroundColor: Colors.white,
//                               child: IconButton(
//                                 icon: const Icon(Icons.share_outlined),
//                                 onPressed: () {
//                                   Clipboard.setData(
//                                     ClipboardData(
//                                       text:
//                                           '${listing.title} - ${listing.locality} - ${listing.priceText}${listing.isRent ? ' (for rent)' : ''}',
//                                     ),
//                                   );
//
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                       content: Text('Property details copied'),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (listing.verified)
//                       Positioned(
//                         left: 16,
//                         bottom: 14,
//                         child: IgnorePointer(
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 5,
//                             ),
//                             decoration: BoxDecoration(
//                               color: AppColors.green,
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: const Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Icon(
//                                   Icons.verified_rounded,
//                                   size: 16,
//                                   color: Colors.white,
//                                 ),
//                                 SizedBox(width: 4),
//                                 Text(
//                                   'Verified',
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               );
//             },
//           ),
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   listing.title,
//                   style: textTheme.headlineSmall?.copyWith(fontSize: 22),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(listing.isRent ? 'Monthly rent' : 'Seller\'s asking price',
//                     style: textTheme.bodySmall),
//                 Text(
//                   listing.priceTextFull,
//                   style: const TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w800,
//                     color: AppColors.royalBlue,
//                   ),
//                 ),
//                 Text(
//                   '(${formatRupees(perSqFt)}/Sq.Ft${listing.isRent ? '/month' : ''})',
//                   style: const TextStyle(
//                     color: AppColors.green,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 if (listing.hasMarketPrice) ...[
//                   const SizedBox(height: 14),
//                   MarketPriceCard.forListing(listing),
//                 ],
//                 const SizedBox(height: 10),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Icon(
//                       Icons.location_on_rounded,
//                       size: 20,
//                       color: AppColors.royalBlue,
//                     ),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         listing.locality.trim().isEmpty
//                             ? 'Location not provided'
//                             : listing.locality.trim(),
//                         style: const TextStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 18),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _InfoTile(
//                         icon: Icons.square_foot_rounded,
//                         label: 'Area',
//                         value: '${formatArea(listing.areaSqFt)} Sq.Ft',
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: _InfoTile(
//                         icon: listing.category.icon,
//                         label: listing.isRent ? 'For Rent' : 'Type',
//                         value: listing.category.label.replaceAll('\n', ' '),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: _InfoTile(
//                         icon: Icons.verified_user_outlined,
//                         label: 'Verification',
//                         value: listing.verified ? 'Verified' : 'Not verified',
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 PropertyBoundaryMap(listing: listing),
//                 if (listing.description.trim().isNotEmpty) ...[
//                   const SizedBox(height: 20),
//                   const Text(
//                     'Property Description',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w900,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     listing.description,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       height: 1.6,
//                       color: AppColors.textSecondary,
//                     ),
//                   ),
//                 ],
//                 const SizedBox(height: 10),
//                 const Text(
//                   'A Verified badge means our team has checked the listing. '
//                   'It is not proof of legal ownership.',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//                 const SizedBox(height: 18),
//                 SizedBox(
//                   height: 40,
//                   child: ListView(
//                     scrollDirection: Axis.horizontal,
//                     children: [
//                       _ActionChip(
//                         icon: Icons.event_available_outlined,
//                         label: 'Schedule Site Visit',
//                         onTap: () => scheduleSiteVisit(
//                             context, ref, listing.id, listing.title),
//                       ),
//                       _ActionChip(
//                         icon: Icons.local_offer_outlined,
//                         label: 'Make Offer',
//                         onTap: () => runMessageFlow(
//                           context,
//                           ref,
//                           action: 'make an offer',
//                           title: 'Make an Offer',
//                           hint: 'Your offer amount',
//                           numeric: true,
//                           doneTitle: 'Offer Submitted!',
//                           doneMessage:
//                               'Your offer on ${listing.title} has been sent to the Indo Estate team. They will review it and get back to you.',
//                           propertyId: listing.id,
//                           propertyTitle: listing.title,
//                         ),
//                       ),
//                       _ActionChip(
//                         icon: Icons.account_balance_outlined,
//                         label: 'Loan Support',
//                         onTap: () => context.push(AppRoutes.loanSupport),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 SimilarPropertiesSection(listing: listing),
//               ],
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               OutlinedButton.icon(
//                 onPressed: () {
//                   if (!ensureLoggedIn(context, ref,
//                       action: 'save favourites')) {
//                     return;
//                   }
//                   ref.read(favouritesProvider.notifier).toggle(listing.id);
//                 },
//                 icon: Icon(
//                   isFavourite
//                       ? Icons.favorite_rounded
//                       : Icons.favorite_border_rounded,
//                   color: AppColors.error,
//                 ),
//                 label: Text(
//                   isFavourite ? 'Added to Favourites' : 'Add to Favourites',
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const Padding(
//                 padding: EdgeInsets.only(bottom: 8),
//                 child: Text(
//                   'Our team handles every enquiry. Seller and buyer details are never shared directly.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//               ),
//               PrimaryButton(
//                 label: 'Send Enquiry',
//                 onPressed: () => runMessageFlow(
//                   context,
//                   ref,
//                   action: 'send an enquiry',
//                   title: 'Send Enquiry',
//                   hint: 'Tell us what you would like to know',
//                   doneTitle: 'Enquiry Sent!',
//                   doneMessage:
//                       'Your enquiry about ${listing.title} has been sent to the Indo Estate team. We will contact you shortly.',
//                   propertyId: listing.id,
//                   propertyTitle: listing.title,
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
// class _InfoTile extends StatelessWidget {
//   const _InfoTile({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });
//
//   final IconData icon;
//   final String label;
//   final String value;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//       decoration: BoxDecoration(
//         color: AppColors.background,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: AppColors.royalBlue),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
//           ),
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 11,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _ActionChip extends StatelessWidget {
//   const _ActionChip({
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
//     return Padding(
//       padding: const EdgeInsets.only(right: 8),
//       child: ActionChip(
//         avatar: Icon(icon, size: 18, color: AppColors.royalBlue),
//         label: Text(label),
//         onPressed: onTap,
//       ),
//     );
//   }
// }
//
// class _PropertyGallery extends StatefulWidget {
//   const _PropertyGallery({
//     required this.images,
//     required this.fallbackAsset,
//   });
//
//   final List<String> images;
//   final String? fallbackAsset;
//
//   @override
//   State<_PropertyGallery> createState() => _PropertyGalleryState();
// }
//
// class _PropertyGalleryState extends State<_PropertyGallery> {
//   int _currentIndex = 0;
//
//   @override
//   void didUpdateWidget(covariant _PropertyGallery oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     if (oldWidget.images != widget.images) {
//       _currentIndex = 0;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final images = widget.images;
//
//     if (images.isEmpty) {
//       return PropertyImage(
//         source: widget.fallbackAsset,
//         fallbackAsset: 'assets/images/villa.jpg',
//         fit: BoxFit.cover,
//       );
//     }
//
//     return Stack(
//       fit: StackFit.expand,
//       children: [
//         PageView(
//           scrollDirection: Axis.horizontal,
//           physics: const PageScrollPhysics(),
//           onPageChanged: (index) {
//             setState(() => _currentIndex = index);
//           },
//           children: [
//             for (final image in images)
//               PropertyImage(
//                 source: image,
//                 fallbackAsset: 'assets/images/villa.jpg',
//                 fit: BoxFit.cover,
//               ),
//           ],
//         ),
//         if (images.length > 1)
//           Positioned(
//             right: 14,
//             bottom: 14,
//             child: IgnorePointer(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 7,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black87,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   '${_currentIndex + 1}/${images.length}',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/network/api_client.dart';
import 'package:indo_estate/features/properties/presentation/property_action.dart';
import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';
import 'package:indo_estate/features/properties/presentation/widgets/similar_properties_section.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/login_guard.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/property_image.dart';
import '../../favourites/data/favourites_provider.dart';
import '../../history/data/history_provider.dart';
import '../data/property_api_repository.dart';
import 'widgets/property_boundary_map.dart';

class PropertyDetailsScreen extends ConsumerWidget {
  const PropertyDetailsScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(recordPropertyViewProvider(propertyId));
    final listingAsync = ref.watch(propertyDetailsProvider(propertyId));
    final listing = listingAsync.asData?.value;
    if (listing == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: Center(
            child: listingAsync.isLoading
                ? const CircularProgressIndicator()
                : Text(
                    listingAsync.error?.toString() ?? 'Property not found.')),
      );
    }

    final isFavourite = ref.watch(favouritesProvider).contains(listing.id);
    final textTheme = Theme.of(context).textTheme;
    final perSqFt = listing.areaSqFt > 0
        ? (listing.askingPrice / listing.areaSqFt).round()
        : 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.sizeOf(context).width;

              final galleryHeight = (screenWidth * 0.62).clamp(210.0, 360.0);

              return SizedBox(
                width: double.infinity,
                height: galleryHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PropertyGallery(
                      images: listing.imageUrls,
                      fallbackAsset: listing.imageAsset,
                    ),
                    IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.24),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.22),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back_rounded),
                                onPressed: () => context.pop(),
                              ),
                            ),
                            const Spacer(),
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                icon: const Icon(Icons.share_outlined),
                                onPressed: () async {
                                  try {
                                    final link = await ApiClient().getJson(
                                      '/api/v1/properties/${Uri.encodeComponent(listing.id)}/share-link',
                                    );
                                    final url = link['shareUrl']?.toString();
                                    if (url == null || url.isEmpty) {
                                      throw StateError(
                                          'A public property link is not available.');
                                    }
                                    await Share.share(
                                      '${listing.title} • ${listing.locality} • ${listing.priceTextFull}\n$url',
                                      subject: listing.title,
                                    );
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Unable to share this property: $e')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (listing.verified)
                      Positioned(
                        left: 16,
                        bottom: 14,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.title,
                  style: textTheme.headlineSmall?.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 10),
                Text(listing.isRent ? 'Monthly rent' : 'Seller\'s asking price',
                    style: textTheme.bodySmall),
                Text(
                  listing.priceTextFull,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalBlue,
                  ),
                ),
                Text(
                  '(${formatRupees(perSqFt)}/Sq.Ft${listing.isRent ? '/month' : ''})',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (listing.hasMarketPrice) ...[
                  const SizedBox(height: 14),
                  MarketPriceCard.forListing(listing),
                ],
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 20,
                      color: AppColors.royalBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        listing.locality.trim().isEmpty
                            ? 'Location not provided'
                            : listing.locality.trim(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.square_foot_rounded,
                        label: 'Area',
                        value: '${formatArea(listing.areaSqFt)} Sq.Ft',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InfoTile(
                        icon: listing.category.icon,
                        label: listing.isRent ? 'For Rent' : 'Type',
                        value: listing.category.label.replaceAll('\n', ' '),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InfoTile(
                        icon: Icons.verified_user_outlined,
                        label: 'Verification',
                        value: listing.verified ? 'Verified' : 'Not verified',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                PropertyBoundaryMap(listing: listing),
                if (listing.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'Property Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    listing.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                const Text(
                  'A Verified badge means our team has checked the listing. '
                  'It is not proof of legal ownership.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ActionChip(
                        icon: Icons.event_available_outlined,
                        label: 'Schedule Site Visit',
                        onTap: () => scheduleSiteVisit(
                            context, ref, listing.id, listing.title),
                      ),
                      _ActionChip(
                        icon: Icons.local_offer_outlined,
                        label: 'Make Offer',
                        onTap: () => runMessageFlow(
                          context,
                          ref,
                          action: 'make an offer',
                          title: 'Make an Offer',
                          hint: 'Your offer amount',
                          numeric: true,
                          doneTitle: 'Offer Submitted!',
                          doneMessage:
                              'Your offer on ${listing.title} has been sent to the Indo Estate team. They will review it and get back to you.',
                          propertyId: listing.id,
                          propertyTitle: listing.title,
                        ),
                      ),
                      _ActionChip(
                        icon: Icons.account_balance_outlined,
                        label: 'Loan Support',
                        onTap: () => context.push(AppRoutes.loanSupport),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SimilarPropertiesSection(listing: listing),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  if (!ensureLoggedIn(context, ref,
                      action: 'save favourites')) {
                    return;
                  }
                  ref.read(favouritesProvider.notifier).toggle(listing.id);
                },
                icon: Icon(
                  isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.error,
                ),
                label: Text(
                  isFavourite ? 'Added to Favourites' : 'Add to Favourites',
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Our team handles every enquiry. Seller and buyer details are never shared directly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Send Enquiry',
                onPressed: () => runMessageFlow(
                  context,
                  ref,
                  action: 'send an enquiry',
                  title: 'Send Enquiry',
                  hint: 'Tell us what you would like to know',
                  doneTitle: 'Enquiry Sent!',
                  doneMessage:
                      'Your enquiry about ${listing.title} has been sent to the Indo Estate team. We will contact you shortly.',
                  propertyId: listing.id,
                  propertyTitle: listing.title,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.royalBlue),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 18, color: AppColors.royalBlue),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }
}

class _PropertyGallery extends StatefulWidget {
  const _PropertyGallery({
    required this.images,
    required this.fallbackAsset,
  });

  final List<String> images;
  final String? fallbackAsset;

  @override
  State<_PropertyGallery> createState() => _PropertyGalleryState();
}

class _PropertyGalleryState extends State<_PropertyGallery> {
  int _currentIndex = 0;

  @override
  void didUpdateWidget(covariant _PropertyGallery oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.images != widget.images) {
      _currentIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;

    if (images.isEmpty) {
      return PropertyImage(
        source: widget.fallbackAsset,
        fallbackAsset: 'assets/images/villa.jpg',
        fit: BoxFit.cover,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView(
          scrollDirection: Axis.horizontal,
          physics: const PageScrollPhysics(),
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          children: [
            for (final image in images)
              PropertyImage(
                source: image,
                fallbackAsset: 'assets/images/villa.jpg',
                fit: BoxFit.cover,
              ),
          ],
        ),
        if (images.length > 1)
          Positioned(
            right: 14,
            bottom: 14,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
