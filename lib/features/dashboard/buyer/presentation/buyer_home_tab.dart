// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/search/data/explore_filters.dart';
// import 'package:indo_estate/features/search/data/search_history_provider.dart';
//
// import '../../../../app/router/app_router.dart';
// import '../../../../app/theme/app_colors.dart';
// import '../../../../core/utils/login_guard.dart';
// import '../../../../core/utils/number_format.dart';
// import '../../../../core/widgets/home_header.dart';
// import '../../../../core/widgets/property_image.dart';
// import '../../../communication/presentation/home_communication.dart';
// import '../../../favourites/data/favourites_provider.dart';
// import '../../../properties/data/nearby_listings_provider.dart';
// import '../../../properties/data/property_api_repository.dart';
// import '../../../properties/models/listing_summary.dart';
// import '../../../properties/models/property_category.dart';
// import '../../../properties/presentation/listing_card.dart';
//
// class BuyerHomeTab extends ConsumerStatefulWidget {
//   const BuyerHomeTab(
//       {super.key, required this.onSelectTab, this.active = true});
//
//   final ValueChanged<int> onSelectTab;
//
//   final bool active;
//
//   @override
//   ConsumerState<BuyerHomeTab> createState() => _BuyerHomeTabState();
// }
//
// class _BuyerHomeTabState extends ConsumerState<BuyerHomeTab> {
//   static const _categories = <_Category>[
//     _Category('Agri Land', Icons.eco_rounded, Color(0xFF1E9C2F),
//         PropertyCategory.agriculturalLand),
//     _Category('Plots', Icons.grid_view_rounded, Color(0xFFF2A20C),
//         PropertyCategory.residentialPlots),
//     _Category('Apartments', Icons.apartment_rounded, Color(0xFF5B5BD6),
//         PropertyCategory.apartmentsFlats),
//     _Category('Houses', Icons.house_rounded, Color(0xFFE8590C),
//         PropertyCategory.housesVillas),
//     _Category('Commercial', Icons.storefront_rounded, Color(0xFF9C36B5),
//         PropertyCategory.commercial),
//     _Category('Industrial', Icons.factory_rounded, Color(0xFF3B5BDB),
//         PropertyCategory.industrial),
//   ];
//
//   Future<void> _refresh() async {
//     ref.invalidate(buyerPositionProvider);
//     ref.invalidate(nearbyAutoProvider);
//     ref.invalidate(publicListingsProvider);
//     try {
//       await ref.read(publicListingsProvider.future);
//     } catch (_) {}
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final nearbyAsync = ref.watch(nearbyAutoProvider);
//     final allAsync = ref.watch(publicListingsProvider);
//     final favIds = ref.watch(favouritesProvider);
//     final history = ref.watch(searchHistoryProvider);
//     final text = Theme.of(context).textTheme;
//
//     final all = allAsync.valueOrNull ?? const <ListingSummary>[];
//     final saved = all.where((l) => favIds.contains(l.id)).toList();
//     final newest = all.take(5).toList();
//
//     final nearby = nearbyAsync.valueOrNull;
//     final subtitle = nearby == null
//         ? 'Find your dream property'
//         : nearby.listings.isEmpty
//             ? 'No properties found yet'
//             : '${nearby.listings.length} properties within '
//                 '${nearby.radiusKm.toStringAsFixed(0)} km of you';
//
//     return Column(
//       children: [
//         HomeHeader(
//           subtitle: subtitle,
//           bottom: _SearchField(onTap: () => widget.onSelectTab(1)),
//         ),
//         Expanded(
//           child: RefreshIndicator(
//             onRefresh: _refresh,
//             child: ListView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
//               children: [
//                 HomeCommunications(role: 'Buyer', active: widget.active),
//                 const SizedBox(height: 6),
//                 SizedBox(
//                   height: 92,
//                   child: ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: _categories.length,
//                     separatorBuilder: (_, __) => const SizedBox(width: 12),
//                     itemBuilder: (context, i) => _CategoryTile(
//                       category: _categories[i],
//                       onTap: () {
//                         ref.read(exploreCategoryProvider.notifier).state =
//                             _categories[i].filter;
//                         widget.onSelectTab(1);
//                       },
//                     ),
//                   ),
//                 ),
//                 if (history.isNotEmpty) ...[
//                   const SizedBox(height: 10),
//                   _SectionTitle(
//                     icon: Icons.history_rounded,
//                     title: 'Continue your search',
//                     action: 'Explore',
//                     onAction: () => widget.onSelectTab(1),
//                   ),
//                   const SizedBox(height: 8),
//                   Wrap(spacing: 8, runSpacing: 4, children: [
//                     for (final term in history.take(5))
//                       ActionChip(
//                         avatar: const Icon(Icons.search_rounded, size: 16),
//                         label: Text(term, style: const TextStyle(fontSize: 12)),
//                         onPressed: () => widget.onSelectTab(1),
//                       ),
//                   ]),
//                 ],
//                 const SizedBox(height: 18),
//                 _SectionTitle(
//                   icon: Icons.near_me_rounded,
//                   title: 'Properties near you',
//                   action: 'See on map',
//                   onAction: () => widget.onSelectTab(2),
//                 ),
//                 const SizedBox(height: 10),
//                 SizedBox(
//                   height: 250,
//                   child: nearbyAsync.when(
//                     data: (result) => result.listings.isEmpty
//                         ? const _NearbyEmptyState()
//                         : ListView.separated(
//                             scrollDirection: Axis.horizontal,
//                             itemCount: result.listings.length,
//                             separatorBuilder: (_, __) =>
//                                 const SizedBox(width: 12),
//                             itemBuilder: (context, i) => _FeaturedCard(
//                               listing: result.listings[i],
//                               onTap: () => context.push(
//                                 AppRoutes.propertyDetailsPath(
//                                     result.listings[i].id),
//                               ),
//                             ),
//                           ),
//                     loading: () => const _NearbyLoading(),
//                     error: (error, _) => _LocationPrompt(
//                       message: error.toString(),
//                       onRetry: () {
//                         ref.invalidate(buyerPositionProvider);
//                         ref.invalidate(nearbyAutoProvider);
//                       },
//                       onBrowseAll: () => widget.onSelectTab(1),
//                     ),
//                   ),
//                 ),
//                 if (saved.isNotEmpty) ...[
//                   const SizedBox(height: 18),
//                   _SectionTitle(
//                     icon: Icons.favorite_rounded,
//                     title: 'Your saved properties',
//                     action: 'View all',
//                     onAction: () => widget.onSelectTab(3),
//                   ),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     height: 250,
//                     child: ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       itemCount: saved.length,
//                       separatorBuilder: (_, __) => const SizedBox(width: 12),
//                       itemBuilder: (context, i) => _FeaturedCard(
//                         listing: saved[i],
//                         onTap: () => context
//                             .push(AppRoutes.propertyDetailsPath(saved[i].id)),
//                       ),
//                     ),
//                   ),
//                 ],
//                 if (newest.isNotEmpty) ...[
//                   const SizedBox(height: 18),
//                   _SectionTitle(
//                     icon: Icons.fiber_new_rounded,
//                     title: 'Newly added',
//                     action: 'See all',
//                     onAction: () => widget.onSelectTab(1),
//                   ),
//                   const SizedBox(height: 10),
//                   for (final l in newest) ...[
//                     ListingCard(
//                       listing: l,
//                       onTap: () =>
//                           context.push(AppRoutes.propertyDetailsPath(l.id)),
//                     ),
//                     const SizedBox(height: 10),
//                   ],
//                 ],
//                 const SizedBox(height: 8),
//                 Text('Quick actions',
//                     style: text.titleMedium
//                         ?.copyWith(fontWeight: FontWeight.w900)),
//                 const SizedBox(height: 10),
//                 Row(children: [
//                   Expanded(
//                       child: _Shortcut(
//                           icon: Icons.map_rounded,
//                           title: 'Explore on map',
//                           onTap: () => widget.onSelectTab(2))),
//                   const SizedBox(width: 10),
//                   Expanded(
//                       child: _Shortcut(
//                           icon: Icons.account_balance_outlined,
//                           title: 'Loan support',
//                           onTap: () => context.push(AppRoutes.loanSupport))),
//                   const SizedBox(width: 10),
//                   Expanded(
//                       child: _Shortcut(
//                           icon: Icons.timeline_rounded,
//                           title: 'My bookings',
//                           onTap: () => context.push(AppRoutes.purchases))),
//                 ]),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _SectionTitle extends StatelessWidget {
//   const _SectionTitle({
//     required this.icon,
//     required this.title,
//     required this.action,
//     required this.onAction,
//   });
//
//   final IconData icon;
//   final String title;
//   final String action;
//   final VoidCallback onAction;
//
//   @override
//   Widget build(BuildContext context) => Row(children: [
//         Container(
//           padding: const EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             color: AppColors.greenLight,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, size: 18, color: AppColors.royalBlue),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(title,
//               style:
//                   const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
//         ),
//         TextButton(onPressed: onAction, child: Text(action)),
//       ]);
// }
//
// class _NearbyLoading extends StatelessWidget {
//   const _NearbyLoading();
//
//   @override
//   Widget build(BuildContext context) => Container(
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: AppColors.greenLight,
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: const Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             CircularProgressIndicator(strokeWidth: 3),
//             SizedBox(height: 12),
//             Text('Finding properties near you…',
//                 style: TextStyle(color: AppColors.textSecondary)),
//           ],
//         ),
//       );
// }
//
// class _NearbyEmptyState extends StatelessWidget {
//   const _NearbyEmptyState();
//
//   @override
//   Widget build(BuildContext context) => Container(
//         alignment: Alignment.center,
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: AppColors.greenLight,
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: const Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.travel_explore_rounded,
//                 size: 40, color: AppColors.royalBlue),
//             SizedBox(height: 8),
//             Text(
//               'No verified properties around you yet.\nNew listings appear here as soon as the Admin publishes them.',
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
//             ),
//           ],
//         ),
//       );
// }
//
// class _LocationPrompt extends StatelessWidget {
//   const _LocationPrompt({
//     required this.message,
//     required this.onRetry,
//     required this.onBrowseAll,
//   });
//
//   final String message;
//   final VoidCallback onRetry;
//   final VoidCallback onBrowseAll;
//
//   @override
//   Widget build(BuildContext context) {
//     final lower = message.toLowerCase();
//     final blocked = lower.contains('blocked');
//     final gpsOff = lower.contains('gps') || lower.contains('device location');
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFFEAF7E8), Color(0xFFF7FAF5)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const CircleAvatar(
//               radius: 26,
//               backgroundColor: Colors.white,
//               child: Icon(Icons.location_off_rounded,
//                   color: AppColors.royalBlue, size: 28),
//             ),
//             const SizedBox(height: 10),
//             const Text('Allow location to see properties near you',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
//             const SizedBox(height: 4),
//             Text(message,
//                 textAlign: TextAlign.center,
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                     fontSize: 11.5, color: AppColors.textSecondary)),
//             const SizedBox(height: 10),
//             Wrap(
//               alignment: WrapAlignment.center,
//               spacing: 8,
//               children: [
//                 FilledButton.icon(
//                   onPressed: blocked
//                       ? Geolocator.openAppSettings
//                       : gpsOff
//                           ? Geolocator.openLocationSettings
//                           : onRetry,
//                   icon: Icon(
//                       blocked || gpsOff
//                           ? Icons.settings_rounded
//                           : Icons.my_location_rounded,
//                       size: 16),
//                   label: Text(blocked
//                       ? 'Open app settings'
//                       : gpsOff
//                           ? 'Turn on GPS'
//                           : 'Allow location'),
//                 ),
//                 OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
//                 TextButton(
//                     onPressed: onBrowseAll,
//                     child: const Text('Browse all properties')),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _Category {
//   const _Category(this.label, this.icon, this.color, this.filter);
//
//   final String label;
//   final IconData icon;
//   final Color color;
//   final PropertyCategory? filter;
// }
//
// class _CategoryTile extends StatelessWidget {
//   const _CategoryTile({required this.category, required this.onTap});
//
//   final _Category category;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(16),
//       child: SizedBox(
//         width: 72,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 56,
//               height: 56,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     category.color.withValues(alpha: .22),
//                     category.color.withValues(alpha: .08),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(18),
//                 border:
//                     Border.all(color: category.color.withValues(alpha: .25)),
//               ),
//               child: Icon(category.icon, color: category.color, size: 28),
//             ),
//             const SizedBox(height: 6),
//             Text(category.label,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                     fontSize: 11.5, fontWeight: FontWeight.w700)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _FeaturedCard extends ConsumerWidget {
//   const _FeaturedCard({required this.listing, required this.onTap});
//
//   final ListingSummary listing;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final saved = ref.watch(favouritesProvider).contains(listing.id);
//
//     return SizedBox(
//       width: 230,
//       child: Material(
//         color: Colors.white,
//         elevation: 2,
//         shadowColor: Colors.black26,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           onTap: onTap,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 140,
//                 width: double.infinity,
//                 child: Stack(fit: StackFit.expand, children: [
//                   PropertyImage(
//                       source: listing.imageAsset,
//                       fallbackAsset: 'assets/images/villa.jpg',
//                       fit: BoxFit.cover),
//                   const DecoratedBox(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.center,
//                         end: Alignment.bottomCenter,
//                         colors: [Colors.transparent, Color(0xAA000000)],
//                       ),
//                     ),
//                   ),
//                   if (listing.verified)
//                     Positioned(
//                       left: 10,
//                       top: 10,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 4),
//                         decoration: BoxDecoration(
//                           color: AppColors.royalBlue,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(Icons.verified_rounded,
//                                   size: 12, color: Colors.white),
//                               SizedBox(width: 3),
//                               Text('Verified',
//                                   style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.w800)),
//                             ]),
//                       ),
//                     ),
//                   Positioned(
//                     right: 10,
//                     top: 10,
//                     child: GestureDetector(
//                       onTap: () {
//                         if (!ensureLoggedIn(context, ref,
//                             action: 'save favourites')) {
//                           return;
//                         }
//                         ref
//                             .read(favouritesProvider.notifier)
//                             .toggle(listing.id);
//                       },
//                       child: CircleAvatar(
//                         radius: 16,
//                         backgroundColor: Colors.white,
//                         child: Icon(
//                           saved
//                               ? Icons.favorite_rounded
//                               : Icons.favorite_border_rounded,
//                           size: 18,
//                           color: AppColors.error,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     left: 12,
//                     bottom: 8,
//                     child: Text(formatRupeesShort(listing.askingPrice),
//                         style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w900,
//                             fontSize: 18)),
//                   ),
//                   if (listing.distanceKm != null)
//                     Positioned(
//                       right: 12,
//                       bottom: 10,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 7, vertical: 3),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: .92),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Text(
//                             '${listing.distanceKm!.toStringAsFixed(1)} km',
//                             style: const TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w800,
//                                 color: AppColors.royalBlueDark)),
//                       ),
//                     ),
//                 ]),
//               ),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(listing.title,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w800, fontSize: 14.5)),
//                     const SizedBox(height: 3),
//                     Row(children: [
//                       const Icon(Icons.location_on_outlined,
//                           size: 13, color: AppColors.textSecondary),
//                       const SizedBox(width: 2),
//                       Expanded(
//                         child: Text(listing.locality,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(
//                                 fontSize: 11.5,
//                                 color: AppColors.textSecondary)),
//                       ),
//                     ]),
//                     const SizedBox(height: 6),
//                     Row(children: [
//                       Icon(listing.category.icon,
//                           size: 14, color: AppColors.royalBlue),
//                       const SizedBox(width: 4),
//                       Text('${formatArea(listing.areaSqFt)} sq.ft',
//                           style: const TextStyle(
//                               fontSize: 11.5, fontWeight: FontWeight.w700)),
//                     ]),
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
// class _Shortcut extends StatelessWidget {
//   const _Shortcut(
//       {required this.icon, required this.title, required this.onTap});
//
//   final IconData icon;
//   final String title;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//         color: Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(14),
//           side: const BorderSide(color: AppColors.border),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           onTap: onTap,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
//             child: Column(
//               children: [
//                 Icon(icon, color: AppColors.royalBlue),
//                 const SizedBox(height: 5),
//                 Text(title,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                         fontWeight: FontWeight.w700, fontSize: 11)),
//               ],
//             ),
//           ),
//         ),
//       );
// }
//
// class _SearchField extends StatelessWidget {
//   const _SearchField({required this.onTap});
//
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//         color: Colors.white,
//         elevation: 3,
//         shadowColor: Colors.black26,
//         borderRadius: BorderRadius.circular(16),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           onTap: onTap,
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
//             child: Row(children: [
//               const Icon(Icons.search_rounded, color: AppColors.royalBlue),
//               const SizedBox(width: 10),
//               const Expanded(
//                 child: Text('Search land, plot, house, village...',
//                     style: TextStyle(
//                         color: AppColors.textSecondary, fontSize: 13.5)),
//               ),
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   color: AppColors.greenLight,
//                   borderRadius: BorderRadius.circular(11),
//                 ),
//                 child: const Icon(Icons.tune_rounded,
//                     size: 20, color: AppColors.royalBlue),
//               ),
//             ]),
//           ),
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/search/data/explore_filters.dart';
import 'package:indo_estate/features/search/data/search_history_provider.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/login_guard.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/widgets/home_header.dart';
import '../../../../core/widgets/property_image.dart';
import '../../../communication/presentation/home_communication.dart';
import '../../../favourites/data/favourites_provider.dart';
import '../../../properties/data/nearby_listings_provider.dart';
import '../../../properties/data/property_api_repository.dart';
import '../../../properties/models/listing_summary.dart';
import '../../../properties/models/property_category.dart';
import '../../../properties/presentation/listing_card.dart';

class BuyerHomeTab extends ConsumerStatefulWidget {
  const BuyerHomeTab(
      {super.key, required this.onSelectTab, this.active = true});

  final ValueChanged<int> onSelectTab;

  final bool active;

  @override
  ConsumerState<BuyerHomeTab> createState() => _BuyerHomeTabState();
}

class _BuyerHomeTabState extends ConsumerState<BuyerHomeTab> {
  static const _categories = <_Category>[
    _Category('Agri Land', Icons.eco_rounded, Color(0xFF1E9C2F),
        PropertyCategory.agriculturalLand),
    _Category('Plots', Icons.grid_view_rounded, Color(0xFFF2A20C),
        PropertyCategory.residentialPlots),
    _Category('Apartments', Icons.apartment_rounded, Color(0xFF5B5BD6),
        PropertyCategory.apartmentsFlats),
    _Category('Houses', Icons.house_rounded, Color(0xFFE8590C),
        PropertyCategory.housesVillas),
    _Category('Commercial', Icons.storefront_rounded, Color(0xFF9C36B5),
        PropertyCategory.commercial),
    _Category('Industrial', Icons.factory_rounded, Color(0xFF3B5BDB),
        PropertyCategory.industrial),
  ];

  Future<void> _refresh() async {
    ref.invalidate(buyerPositionProvider);
    ref.invalidate(nearbyAutoProvider);
    ref.invalidate(publicListingsProvider);
    try {
      await ref.read(publicListingsProvider.future);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final nearbyAsync = ref.watch(nearbyAutoProvider);
    final allAsync = ref.watch(publicListingsProvider);
    final favIds = ref.watch(favouritesProvider);
    final history = ref.watch(searchHistoryProvider);
    final text = Theme.of(context).textTheme;

    final all = allAsync.valueOrNull ?? const <ListingSummary>[];
    final saved = all.where((l) => favIds.contains(l.id)).toList();
    final newest = all.take(5).toList();

    final nearby = nearbyAsync.valueOrNull;
    final subtitle = nearby == null
        ? 'Find your dream property'
        : nearby.listings.isEmpty
            ? 'No properties found yet'
            : '${nearby.listings.length} properties within '
                '${nearby.radiusKm.toStringAsFixed(0)} km of you';

    return Column(
      children: [
        HomeHeader(
          subtitle: subtitle,
          bottom: _SearchField(onTap: () => widget.onSelectTab(1)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                HomeCommunications(role: 'Buyer', active: widget.active),
                const SizedBox(height: 6),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _CategoryTile(
                      category: _categories[i],
                      onTap: () {
                        ref.read(exploreCategoryProvider.notifier).state =
                            _categories[i].filter;
                        widget.onSelectTab(1);
                      },
                    ),
                  ),
                ),
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _SectionTitle(
                    icon: Icons.history_rounded,
                    title: 'Continue your search',
                    action: 'Explore',
                    onAction: () => widget.onSelectTab(1),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final term in history.take(5))
                      ActionChip(
                        avatar: const Icon(Icons.search_rounded, size: 16),
                        label: Text(term, style: const TextStyle(fontSize: 12)),
                        onPressed: () => widget.onSelectTab(1),
                      ),
                  ]),
                ],
                const SizedBox(height: 18),
                _SectionTitle(
                  icon: Icons.near_me_rounded,
                  title: 'Properties near you',
                  action: 'See on map',
                  onAction: () => widget.onSelectTab(2),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 250,
                  child: nearbyAsync.when(
                    data: (result) => result.listings.isEmpty
                        ? const _NearbyEmptyState()
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: result.listings.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, i) => _FeaturedCard(
                              listing: result.listings[i],
                              onTap: () => context.push(
                                AppRoutes.propertyDetailsPath(
                                    result.listings[i].id),
                              ),
                            ),
                          ),
                    loading: () => const _NearbyLoading(),
                    error: (error, _) => _LocationPrompt(
                      message: error.toString(),
                      onRetry: () {
                        ref.invalidate(buyerPositionProvider);
                        ref.invalidate(nearbyAutoProvider);
                      },
                      onBrowseAll: () => widget.onSelectTab(1),
                    ),
                  ),
                ),
                if (saved.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _SectionTitle(
                    icon: Icons.favorite_rounded,
                    title: 'Your saved properties',
                    action: 'View all',
                    onAction: () => widget.onSelectTab(3),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 250,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: saved.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _FeaturedCard(
                        listing: saved[i],
                        onTap: () => context
                            .push(AppRoutes.propertyDetailsPath(saved[i].id)),
                      ),
                    ),
                  ),
                ],
                if (newest.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _SectionTitle(
                    icon: Icons.fiber_new_rounded,
                    title: 'Newly added',
                    action: 'See all',
                    onAction: () => widget.onSelectTab(1),
                  ),
                  const SizedBox(height: 10),
                  for (final l in newest) ...[
                    ListingCard(
                      listing: l,
                      onTap: () =>
                          context.push(AppRoutes.propertyDetailsPath(l.id)),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
                const SizedBox(height: 8),
                Text('Quick actions',
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: _Shortcut(
                          icon: Icons.map_rounded,
                          title: 'Explore on map',
                          onTap: () => widget.onSelectTab(2))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Shortcut(
                          icon: Icons.account_balance_outlined,
                          title: 'Loan support',
                          onTap: () => context.push(AppRoutes.loanSupport))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Shortcut(
                          icon: Icons.timeline_rounded,
                          title: 'My bookings',
                          onTap: () => context.push(AppRoutes.purchases))),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.greenLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.royalBlue),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        ),
        TextButton(onPressed: onAction, child: Text(action)),
      ]);
}

class _NearbyLoading extends StatelessWidget {
  const _NearbyLoading();

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.greenLight,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(strokeWidth: 3),
            SizedBox(height: 12),
            Text('Finding properties near you…',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
}

class _NearbyEmptyState extends StatelessWidget {
  const _NearbyEmptyState();

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.greenLight,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.travel_explore_rounded,
                size: 40, color: AppColors.royalBlue),
            SizedBox(height: 8),
            Text(
              'No verified properties around you yet.\nNew listings appear here as soon as the Admin publishes them.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}

class _LocationPrompt extends StatelessWidget {
  const _LocationPrompt({
    required this.message,
    required this.onRetry,
    required this.onBrowseAll,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBrowseAll;

  @override
  Widget build(BuildContext context) {
    final lower = message.toLowerCase();
    final blocked = lower.contains('blocked');
    final gpsOff = lower.contains('gps') || lower.contains('device location');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF7E8), Color(0xFFF7FAF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white,
              child: Icon(Icons.location_off_rounded,
                  color: AppColors.royalBlue, size: 28),
            ),
            const SizedBox(height: 10),
            const Text('Allow location to see properties near you',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            const SizedBox(height: 4),
            Text(message,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 11.5, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: blocked
                      ? Geolocator.openAppSettings
                      : gpsOff
                          ? Geolocator.openLocationSettings
                          : onRetry,
                  icon: Icon(
                      blocked || gpsOff
                          ? Icons.settings_rounded
                          : Icons.my_location_rounded,
                      size: 16),
                  label: Text(blocked
                      ? 'Open app settings'
                      : gpsOff
                          ? 'Turn on GPS'
                          : 'Allow location'),
                ),
                OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
                TextButton(
                    onPressed: onBrowseAll,
                    child: const Text('Browse all properties')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Category {
  const _Category(this.label, this.icon, this.color, this.filter);

  final String label;
  final IconData icon;
  final Color color;
  final PropertyCategory? filter;
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final _Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    category.color.withValues(alpha: .22),
                    category.color.withValues(alpha: .08),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: category.color.withValues(alpha: .25)),
              ),
              child: Icon(category.icon, color: category.color, size: 28),
            ),
            const SizedBox(height: 6),
            Text(category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard({required this.listing, required this.onTap});

  final ListingSummary listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favouritesProvider).contains(listing.id);

    return SizedBox(
      width: 230,
      child: Material(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 140,
                width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  PropertyImage(
                      source: listing.imageAsset,
                      fallbackAsset: 'assets/images/villa.jpg',
                      fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xAA000000)],
                      ),
                    ),
                  ),
                  if (listing.verified)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.royalBlue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded,
                                  size: 12, color: Colors.white),
                              SizedBox(width: 3),
                              Text('Verified',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800)),
                            ]),
                      ),
                    ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: GestureDetector(
                      onTap: () {
                        if (!ensureLoggedIn(context, ref,
                            action: 'save favourites')) {
                          return;
                        }
                        ref
                            .read(favouritesProvider.notifier)
                            .toggle(listing.id);
                      },
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: Icon(
                          saved
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 8,
                    child: Text(listing.priceText,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18)),
                  ),
                  if (listing.distanceKm != null)
                    Positioned(
                      right: 12,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                            '${listing.distanceKm!.toStringAsFixed(1)} km',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.royalBlueDark)),
                      ),
                    ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14.5)),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(listing.locality,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(listing.category.icon,
                          size: 14, color: AppColors.royalBlue),
                      const SizedBox(width: 4),
                      Text('${formatArea(listing.areaSqFt)} sq.ft',
                          style: const TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ]),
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

class _Shortcut extends StatelessWidget {
  const _Shortcut(
      {required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              children: [
                Icon(icon, color: AppColors.royalBlue),
                const SizedBox(height: 5),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 11)),
              ],
            ),
          ),
        ),
      );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 3,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            child: Row(children: [
              const Icon(Icons.search_rounded, color: AppColors.royalBlue),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Search land, plot, house, village...',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13.5)),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.tune_rounded,
                    size: 20, color: AppColors.royalBlue),
              ),
            ]),
          ),
        ),
      );
}
