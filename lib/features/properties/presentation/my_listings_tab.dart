// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/properties/presentation/seller_listing_details_screen.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/login_guard.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/property_image.dart';
// import '../data/property_api_repository.dart';
// import '../models/seller_listing.dart';
//
// enum Filter { all, published, pending, draft }
//
// class MyListingsTab extends ConsumerStatefulWidget {
//   const MyListingsTab({super.key});
//
//   @override
//   ConsumerState<MyListingsTab> createState() => _MyListingsTabState();
// }
//
// class _MyListingsTabState extends ConsumerState<MyListingsTab> {
//   Filter _filter = Filter.all;
//
//   bool _matches(SellerListing l, Filter f) {
//     switch (f) {
//       case Filter.all:
//         return true;
//       case Filter.published:
//         return l.status == ListingStatus.published;
//       case Filter.pending:
//         return l.status.isPending;
//       case Filter.draft:
//         return l.status == ListingStatus.draft;
//     }
//   }
//
//   String _label(Filter f) {
//     switch (f) {
//       case Filter.all:
//         return 'All';
//       case Filter.published:
//         return 'Published';
//       case Filter.pending:
//         return 'Pending';
//       case Filter.draft:
//         return 'Draft';
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final listingsAsync = ref.watch(mySellerListingsProvider);
//     final all = listingsAsync.asData?.value ?? const <SellerListing>[];
//     final visible = all.where((l) => _matches(l, _filter)).toList();
//
//     return SafeArea(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (listingsAsync.isLoading)
//             const LinearProgressIndicator(minHeight: 2),
//           if (listingsAsync.hasError)
//             Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Text(
//                     'Could not load your properties: ${listingsAsync.error}')),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
//             child: Row(
//               children: [
//                 Text(
//                   'My Listings',
//                   style: Theme.of(context)
//                       .textTheme
//                       .headlineSmall
//                       ?.copyWith(fontSize: 22),
//                 ),
//                 const Spacer(),
//                 IconButton.filled(
//                   onPressed: () => context.push(AppRoutes.addProperty),
//                   icon: const Icon(Icons.add_rounded),
//                   tooltip: 'Add Property',
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 40,
//             child: ListView.separated(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               scrollDirection: Axis.horizontal,
//               itemCount: Filter.values.length,
//               separatorBuilder: (_, __) => const SizedBox(width: 8),
//               itemBuilder: (context, i) {
//                 final f = Filter.values[i];
//                 final count = all.where((l) => _matches(l, f)).length;
//                 final selected = f == _filter;
//                 return ChoiceChip(
//                   label: Text('${_label(f)} ($count)'),
//                   selected: selected,
//                   showCheckmark: false,
//                   selectedColor: AppColors.royalBlue,
//                   labelStyle: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: selected ? Colors.white : AppColors.textPrimary,
//                   ),
//                   onSelected: (_) => setState(() => _filter = f),
//                 );
//               },
//             ),
//           ),
//           const SizedBox(height: 8),
//           Expanded(
//             child: RefreshIndicator(
//               onRefresh: () async {
//                 ref.invalidate(mySellerListingsProvider);
//                 await ref
//                     .read(mySellerListingsProvider.future)
//                     .catchError((_) => <SellerListing>[]);
//               },
//               child: visible.isEmpty
//                   ? ListView(children: const [
//                       SizedBox(height: 120),
//                       Center(
//                         child: Text(
//                           'No listings in this category.',
//                           style: TextStyle(color: AppColors.textSecondary),
//                         ),
//                       ),
//                     ])
//                   : ListView.separated(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
//                       itemCount: visible.length,
//                       separatorBuilder: (_, __) => const SizedBox(height: 12),
//                       itemBuilder: (context, i) => _SellerListingCard(
//                         listing: visible[i],
//                         onProtectedAction: (action) =>
//                             ensureLoggedIn(context, ref, action: action),
//                         onView: () => Navigator.of(context).push(
//                             MaterialPageRoute(
//                                 builder: (_) => SellerListingDetailScreen(
//                                     listingId: visible[i].id))),
//                         onEdit: () =>
//                             showEditListingSheet(context, ref, visible[i]),
//                         onDelete: () =>
//                             confirmDeleteListing(context, ref, visible[i]),
//                       ),
//                     ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SellerListingCard extends StatelessWidget {
//   const _SellerListingCard({
//     required this.listing,
//     required this.onProtectedAction,
//     required this.onView,
//     required this.onEdit,
//     required this.onDelete,
//   });
//
//   final SellerListing listing;
//   final bool Function(String action) onProtectedAction;
//   final VoidCallback onView;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//
//   @override
//   Widget build(BuildContext context) {
//     final status = listing.status;
//
//     return InkWell(
//       onTap: onView,
//       borderRadius: BorderRadius.circular(18),
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.surface,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: AppColors.border.withValues(alpha: .8)),
//           boxShadow: const [
//             BoxShadow(
//                 color: Color(0x080B2D61), blurRadius: 14, offset: Offset(0, 5))
//           ],
//         ),
//         child: Row(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(13),
//               child: PropertyImage(
//                 source: listing.imageAsset,
//                 fallbackAsset: 'assets/images/villa.jpg',
//                 width: 88,
//                 height: 82,
//                 fit: BoxFit.cover,
//               ),
//               // child: const Icon(
//               //   Icons.villa_rounded,
//               //   size: 30,
//               // ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     listing.title,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 15,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     listing.askingPrice == null
//                         ? 'Price not set'
//                         : formatRupeesShort(listing.askingPrice!),
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.royalBlue,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: status.color.withValues(alpha: 0.12),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Text(
//                       status.label,
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: status.color,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             PopupMenuButton<String>(
//               onSelected: (v) {
//                 if (v == 'View') {
//                   onView();
//                   return;
//                 }
//                 if (!onProtectedAction(v == 'Edit'
//                     ? 'edit a property listing'
//                     : 'delete a property listing')) {
//                   return;
//                 }
//                 if (v == 'Edit') {
//                   onEdit();
//                 } else {
//                   onDelete();
//                 }
//               },
//               itemBuilder: (_) => const [
//                 PopupMenuItem(value: 'View', child: Text('View')),
//                 PopupMenuItem(value: 'Edit', child: Text('Edit')),
//                 PopupMenuItem(value: 'Delete', child: Text('Delete')),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/properties/presentation/seller_listing_details_screen.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/login_guard.dart';
import '../../../core/widgets/property_image.dart';
import '../data/property_api_repository.dart';
import '../models/listing_type.dart';
import '../models/seller_listing.dart';

enum Filter { all, published, pending, draft }

class MyListingsTab extends ConsumerStatefulWidget {
  const MyListingsTab({super.key});

  @override
  ConsumerState<MyListingsTab> createState() => _MyListingsTabState();
}

class _MyListingsTabState extends ConsumerState<MyListingsTab> {
  Filter _filter = Filter.all;

  bool _matches(SellerListing l, Filter f) {
    switch (f) {
      case Filter.all:
        return true;
      case Filter.published:
        return l.status.isLive;
      case Filter.pending:
        return l.status.isPending;
      case Filter.draft:
        return l.status == ListingStatus.draft;
    }
  }

  String _label(Filter f) {
    switch (f) {
      case Filter.all:
        return 'All';
      case Filter.published:
        return 'Published';
      case Filter.pending:
        return 'Pending';
      case Filter.draft:
        return 'Draft';
    }
  }

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(mySellerListingsProvider);
    final all = listingsAsync.asData?.value ?? const <SellerListing>[];
    final visible = all.where((l) => _matches(l, _filter)).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (listingsAsync.isLoading)
            const LinearProgressIndicator(minHeight: 2),
          if (listingsAsync.hasError)
            Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                    'Could not load your properties: ${listingsAsync.error}')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Text(
                  'My Listings',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontSize: 22),
                ),
                const Spacer(),
                IconButton.filled(
                  onPressed: () => context.push(AppRoutes.addProperty),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Add Property',
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: Filter.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = Filter.values[i];
                final count = all.where((l) => _matches(l, f)).length;
                final selected = f == _filter;
                return ChoiceChip(
                  label: Text('${_label(f)} ($count)'),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.royalBlue,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(mySellerListingsProvider);
                await ref
                    .read(mySellerListingsProvider.future)
                    .catchError((_) => <SellerListing>[]);
              },
              child: visible.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'No listings in this category.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ])
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _SellerListingCard(
                        listing: visible[i],
                        onProtectedAction: (action) =>
                            ensureLoggedIn(context, ref, action: action),
                        onView: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => SellerListingDetailScreen(
                                    listingId: visible[i].id))),
                        onEdit: () =>
                            showEditListingSheet(context, ref, visible[i]),
                        onDelete: () =>
                            confirmDeleteListing(context, ref, visible[i]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerListingCard extends StatelessWidget {
  const _SellerListingCard({
    required this.listing,
    required this.onProtectedAction,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final SellerListing listing;
  final bool Function(String action) onProtectedAction;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = listing.status;

    return InkWell(
      onTap: onView,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border.withValues(alpha: .8)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x080B2D61), blurRadius: 14, offset: Offset(0, 5))
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: PropertyImage(
                source: listing.imageAsset,
                fallbackAsset: 'assets/images/villa.jpg',
                width: 88,
                height: 82,
                fit: BoxFit.cover,
              ),
              // child: const Icon(
              //   Icons.villa_rounded,
              //   size: 30,
              // ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.askingPrice == null
                        ? 'Price not set'
                        : formatListingPriceShort(
                            listing.askingPrice!, listing.listingType),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.royalBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: status.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: status.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'View') {
                  onView();
                  return;
                }
                if (!onProtectedAction(v == 'Edit'
                    ? 'edit a property listing'
                    : 'delete a property listing')) {
                  return;
                }
                if (v == 'Edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'View', child: Text('View')),
                PopupMenuItem(value: 'Edit', child: Text('Edit')),
                PopupMenuItem(value: 'Delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
