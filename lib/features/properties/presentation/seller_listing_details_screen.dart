// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/maps/data/location_preview_map.dart';
// import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/property_image.dart';
// import '../../dashboard/seller/data/seller_dashboard_provider.dart';
// import '../data/property_api_repository.dart';
// import '../models/seller_listing.dart';
//
// class SellerListingDetailScreen extends ConsumerWidget {
//   const SellerListingDetailScreen({super.key, required this.listingId});
//
//   final String listingId;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final all = ref.watch(mySellerListingsProvider).valueOrNull ??
//         const <SellerListing>[];
//     final matches = all.where((l) => l.id == listingId);
//     if (matches.isEmpty) {
//       return Scaffold(
//           appBar: AppBar(),
//           body: const Center(child: CircularProgressIndicator()));
//     }
//     final l = matches.first;
//     final needsAction = l.status == ListingStatus.rejected ||
//         l.status == ListingStatus.additionalInfoRequired;
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: Text(l.title, overflow: TextOverflow.ellipsis),
//         actions: [
//           IconButton(
//             tooltip: 'Edit',
//             icon: const Icon(Icons.edit_outlined),
//             onPressed: () => showEditListingSheet(context, ref, l),
//           ),
//           IconButton(
//             tooltip: 'Delete',
//             icon: const Icon(Icons.delete_outline_rounded),
//             onPressed: () async {
//               final ok = await confirmDeleteListing(context, ref, l);
//               if (ok && context.mounted) Navigator.of(context).pop();
//             },
//           ),
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.only(bottom: 24),
//         children: [
//           SizedBox(
//             height: 220,
//             child: l.imageUrls.isEmpty
//                 ? const PropertyImage(
//                     fallbackAsset: 'assets/images/villa.jpg', fit: BoxFit.cover)
//                 : PageView(children: [
//                     for (final u in l.imageUrls)
//                       PropertyImage(source: u, fit: BoxFit.cover),
//                   ]),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child:
//                 Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Row(children: [
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: l.status.color.withValues(alpha: .12),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Text(l.status.label,
//                       style: TextStyle(
//                           color: l.status.color, fontWeight: FontWeight.w800)),
//                 ),
//                 const Spacer(),
//                 const Icon(Icons.visibility_outlined,
//                     size: 16, color: AppColors.textSecondary),
//                 const SizedBox(width: 4),
//                 Text('${l.views} views',
//                     style: const TextStyle(color: AppColors.textSecondary)),
//               ]),
//               if (l.adminRemarks != null &&
//                   (needsAction || l.status.isPending)) ...[
//                 const SizedBox(height: 12),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.copperLight,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text('Note from Admin',
//                             style: TextStyle(fontWeight: FontWeight.w800)),
//                         const SizedBox(height: 4),
//                         Text(l.adminRemarks!),
//                       ]),
//                 ),
//               ],
//               if (needsAction) ...[
//                 const SizedBox(height: 10),
//                 FilledButton.icon(
//                   onPressed: () => showEditListingSheet(context, ref, l),
//                   icon: const Icon(Icons.edit_outlined),
//                   label: const Text('Update and resubmit'),
//                 ),
//               ],
//               const SizedBox(height: 16),
//               Text(l.title,
//                   style: const TextStyle(
//                       fontSize: 20, fontWeight: FontWeight.w900)),
//               const SizedBox(height: 4),
//               Text(
//                   l.askingPrice == null
//                       ? 'Price not set'
//                       : formatRupees(l.askingPrice!),
//                   style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w900,
//                       color: AppColors.royalBlue)),
//               if (l.marketPrice != null && l.marketPrice! > 0) ...[
//                 const SizedBox(height: 12),
//                 MarketPriceCard(
//                   viewer: MarketViewer.seller,
//                   askingPrice: l.askingPrice ?? 0,
//                   areaSqFt: l.areaSqFt,
//                   marketPrice: l.marketPrice!,
//                   rangeLow: l.marketRangeLow,
//                   rangeHigh: l.marketRangeHigh,
//                   comparables: l.marketComparables,
//                   confidence: l.marketConfidence,
//                 ),
//               ],
//               const SizedBox(height: 12),
//               _Row('Type', l.category.label.replaceAll('\n', ' ')),
//               _Row('Location', l.locality.isEmpty ? '-' : l.locality),
//               _Row('Area',
//                   l.areaSqFt <= 0 ? '-' : '${formatArea(l.areaSqFt)} Sq.Ft'),
//               if (l.latitude != null && l.longitude != null) ...[
//                 _Row('GPS',
//                     '${l.latitude!.toStringAsFixed(5)}, ${l.longitude!.toStringAsFixed(5)}'),
//                 const SizedBox(height: 10),
//                 LocationPreviewMap(
//                   latitude: l.latitude!,
//                   longitude: l.longitude!,
//                   title: l.title,
//                 ),
//               ],
//               if (l.description.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 const Text('Description',
//                     style: TextStyle(fontWeight: FontWeight.w800)),
//                 const SizedBox(height: 4),
//                 Text(l.description),
//               ],
//               if (l.status == ListingStatus.published) ...[
//                 const SizedBox(height: 14),
//                 const Text(
//                   'Editing a published property sends it back to Admin for verification.',
//                   style:
//                       TextStyle(fontSize: 12, color: AppColors.textSecondary),
//                 ),
//               ],
//             ]),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _Row extends StatelessWidget {
//   const _Row(this.label, this.value);
//
//   final String label, value;
//
//   @override
//   Widget build(BuildContext context) => Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           SizedBox(
//               width: 80,
//               child: Text(label,
//                   style: const TextStyle(color: AppColors.textSecondary))),
//           Expanded(
//               child: Text(value,
//                   style: const TextStyle(fontWeight: FontWeight.w700))),
//         ]),
//       );
// }
//
// void _refresh(WidgetRef ref) {
//   ref.invalidate(mySellerListingsProvider);
//   ref.invalidate(myListingsProvider);
//   ref.invalidate(publicListingsProvider);
//   ref.invalidate(sellerSummaryProvider);
// }
//
// Future<bool> confirmDeleteListing(
//     BuildContext context, WidgetRef ref, SellerListing l) async {
//   final yes = await showDialog<bool>(
//     context: context,
//     builder: (ctx) => AlertDialog(
//       title: const Text('Delete property?'),
//       content: Text('"${l.title}" will be removed permanently.'),
//       actions: [
//         TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text('Cancel')),
//         TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child:
//                 const Text('Delete', style: TextStyle(color: AppColors.error))),
//       ],
//     ),
//   );
//   if (yes != true) return false;
//   try {
//     await ref.read(propertyApiRepositoryProvider).deleteProperty(l.id);
//     _refresh(ref);
//     if (context.mounted) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text('Property deleted.')));
//     }
//     return true;
//   } catch (e) {
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//           content: Text('Could not delete: $e'), backgroundColor: Colors.red));
//     }
//     return false;
//   }
// }
//
// Future<void> showEditListingSheet(
//     BuildContext context, WidgetRef ref, SellerListing l) async {
//   final title = TextEditingController(text: l.title);
//   final locality = TextEditingController(text: l.locality);
//   final price = TextEditingController(text: l.askingPrice?.toString() ?? '');
//   final desc = TextEditingController(text: l.description);
//   String? error;
//   bool saving = false;
//
//   await showModalBottomSheet<void>(
//     context: context,
//     isScrollControlled: true,
//     showDragHandle: true,
//     builder: (ctx) => StatefulBuilder(
//       builder: (ctx, setState) => Padding(
//         padding: EdgeInsets.fromLTRB(
//             20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
//         child: SingleChildScrollView(
//           child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Edit property',
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
//                 const SizedBox(height: 12),
//                 TextField(
//                     controller: title,
//                     decoration: const InputDecoration(labelText: 'Title')),
//                 const SizedBox(height: 10),
//                 TextField(
//                     controller: locality,
//                     decoration: const InputDecoration(
//                         labelText: 'Village / town and district')),
//                 const SizedBox(height: 10),
//                 TextField(
//                     controller: price,
//                     keyboardType: TextInputType.number,
//                     decoration:
//                         const InputDecoration(labelText: 'Asking price (₹)')),
//                 if (l.marketPrice != null && l.marketPrice! > 0)
//                   Padding(
//                     padding: const EdgeInsets.only(top: 6),
//                     child: Text(
//                       'AI market price: ${formatRupees(l.marketPrice!)}'
//                       '${l.marketRatePerSqFt != null ? ' (${formatRupees(l.marketRatePerSqFt!)}/Sq.Ft)' : ''}',
//                       style: const TextStyle(
//                           fontSize: 12, color: AppColors.textSecondary),
//                     ),
//                   ),
//                 const SizedBox(height: 10),
//                 TextField(
//                     controller: desc,
//                     maxLines: 4,
//                     decoration:
//                         const InputDecoration(labelText: 'Description')),
//                 if (error != null) ...[
//                   const SizedBox(height: 8),
//                   Text(error!, style: const TextStyle(color: AppColors.error)),
//                 ],
//                 const SizedBox(height: 14),
//                 SizedBox(
//                   width: double.infinity,
//                   child: FilledButton(
//                     onPressed: saving
//                         ? null
//                         : () async {
//                             final p = int.tryParse(price.text.trim());
//                             if (title.text.trim().isEmpty ||
//                                 locality.text.trim().isEmpty) {
//                               setState(() =>
//                                   error = 'Title and location are required.');
//                               return;
//                             }
//                             if (p == null || p <= 0) {
//                               setState(
//                                   () => error = 'Enter a valid asking price.');
//                               return;
//                             }
//                             setState(() {
//                               saving = true;
//                               error = null;
//                             });
//                             try {
//                               await ref
//                                   .read(propertyApiRepositoryProvider)
//                                   .updateProperty(l.id, {
//                                 'title': title.text.trim(),
//                                 'category': l.category.name,
//                                 'description': desc.text.trim(),
//                                 'locality': locality.text.trim(),
//                                 'areaSqFt': l.areaSqFt > 0 ? l.areaSqFt : 1,
//                                 'askingPrice': p,
//                                 'latitude': l.latitude,
//                                 'longitude': l.longitude,
//                                 'imageUrls': l.imageUrls,
//                               });
//                               _refresh(ref);
//                               if (ctx.mounted) Navigator.pop(ctx);
//                               if (context.mounted) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                         content: Text(
//                                             'Saved. Admin will verify the changes.')));
//                               }
//                             } catch (e) {
//                               setState(() {
//                                 saving = false;
//                                 error = 'Could not save: $e';
//                               });
//                             }
//                           },
//                     child: Text(saving ? 'Saving...' : 'Save changes'),
//                   ),
//                 ),
//               ]),
//         ),
//       ),
//     ),
//   );
//   title.dispose();
//   locality.dispose();
//   price.dispose();
//   desc.dispose();
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/maps/data/location_preview_map.dart';
import 'package:indo_estate/features/properties/presentation/widgets/market_price_widgets.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/property_image.dart';
import '../../dashboard/seller/data/seller_dashboard_provider.dart';
import '../data/property_api_repository.dart';
import '../models/seller_listing.dart';

class SellerListingDetailScreen extends ConsumerWidget {
  const SellerListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(mySellerListingsProvider).valueOrNull ??
        const <SellerListing>[];
    final matches = all.where((l) => l.id == listingId);
    if (matches.isEmpty) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }
    final l = matches.first;
    final needsAction = l.status == ListingStatus.rejected ||
        l.status == ListingStatus.additionalInfoRequired;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showEditListingSheet(context, ref, l),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final ok = await confirmDeleteListing(context, ref, l);
              if (ok && context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: 220,
            child: l.imageUrls.isEmpty
                ? const PropertyImage(
                    fallbackAsset: 'assets/images/villa.jpg', fit: BoxFit.cover)
                : PageView(children: [
                    for (final u in l.imageUrls)
                      PropertyImage(source: u, fit: BoxFit.cover),
                  ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: l.status.color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(l.status.label,
                      style: TextStyle(
                          color: l.status.color, fontWeight: FontWeight.w800)),
                ),
                const Spacer(),
                const Icon(Icons.visibility_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${l.views} views',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ]),
              if (l.adminRemarks != null &&
                  (needsAction || l.status.isPending)) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.copperLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Note from Admin',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(l.adminRemarks!),
                      ]),
                ),
              ],
              if (needsAction) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => showEditListingSheet(context, ref, l),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Update and republish'),
                ),
              ],
              const SizedBox(height: 16),
              Text(l.title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                  l.askingPrice == null
                      ? 'Price not set'
                      : (l.listingType.isRent
                          ? '${formatRupees(l.askingPrice!)}/month'
                          : formatRupees(l.askingPrice!)),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.royalBlue)),
              if (l.marketPrice != null && l.marketPrice! > 0) ...[
                const SizedBox(height: 12),
                MarketPriceCard(
                  viewer: MarketViewer.seller,
                  askingPrice: l.askingPrice ?? 0,
                  areaSqFt: l.areaSqFt,
                  marketPrice: l.marketPrice!,
                  rangeLow: l.marketRangeLow,
                  rangeHigh: l.marketRangeHigh,
                  comparables: l.marketComparables,
                  confidence: l.marketConfidence,
                ),
              ],
              const SizedBox(height: 12),
              _Row('Type', l.category.label.replaceAll('\n', ' ')),
              _Row('Location', l.locality.isEmpty ? '-' : l.locality),
              _Row('Area',
                  l.areaSqFt <= 0 ? '-' : '${formatArea(l.areaSqFt)} Sq.Ft'),
              if (l.latitude != null && l.longitude != null) ...[
                _Row('GPS',
                    '${l.latitude!.toStringAsFixed(5)}, ${l.longitude!.toStringAsFixed(5)}'),
                const SizedBox(height: 10),
                LocationPreviewMap(
                  latitude: l.latitude!,
                  longitude: l.longitude!,
                  title: l.title,
                ),
              ],
              if (l.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Description',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(l.description),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 80,
              child: Text(label,
                  style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}

void _refresh(WidgetRef ref) {
  ref.invalidate(mySellerListingsProvider);
  ref.invalidate(myListingsProvider);
  ref.invalidate(publicListingsProvider);
  ref.invalidate(sellerSummaryProvider);
}

Future<bool> confirmDeleteListing(
    BuildContext context, WidgetRef ref, SellerListing l) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete property?'),
      content: Text('"${l.title}" will be removed permanently.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Delete', style: TextStyle(color: AppColors.error))),
      ],
    ),
  );
  if (yes != true) return false;
  try {
    await ref.read(propertyApiRepositoryProvider).deleteProperty(l.id);
    _refresh(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Property deleted.')));
    }
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not delete: $e'), backgroundColor: Colors.red));
    }
    return false;
  }
}

Future<void> showEditListingSheet(
  BuildContext context,
  WidgetRef ref,
  SellerListing l,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EditListingSheet(listing: l),
  );
}

class _EditListingSheet extends ConsumerStatefulWidget {
  const _EditListingSheet({required this.listing});

  final SellerListing listing;

  @override
  ConsumerState<_EditListingSheet> createState() => _EditListingSheetState();
}

class _EditListingSheetState extends ConsumerState<_EditListingSheet> {
  late final TextEditingController title;
  late final TextEditingController locality;
  late final TextEditingController price;
  late final TextEditingController desc;

  String? error;
  bool saving = false;

  @override
  void initState() {
    super.initState();

    final l = widget.listing;

    title = TextEditingController(text: l.title);
    locality = TextEditingController(text: l.locality);
    price = TextEditingController(
      text: l.askingPrice?.toString() ?? '',
    );
    desc = TextEditingController(text: l.description);
  }

  @override
  void dispose() {
    title.dispose();
    locality.dispose();
    price.dispose();
    desc.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final l = widget.listing;

    final titleValue = title.text.trim();
    final localityValue = locality.text.trim();
    final priceValue = int.tryParse(price.text.trim());
    final descValue = desc.text.trim();

    if (titleValue.isEmpty || localityValue.isEmpty) {
      setState(() {
        error = 'Title and location are required.';
      });
      return;
    }

    if (priceValue == null || priceValue <= 0) {
      setState(() {
        error = l.listingType.isRent
            ? 'Enter a valid monthly rent.'
            : 'Enter a valid asking price.';
      });
      return;
    }

    setState(() {
      saving = true;
      error = null;
    });

    try {
      await ref.read(propertyApiRepositoryProvider).updateProperty(l.id, {
        'title': titleValue,
        'category': l.category.name,
        'listingType': l.listingType.api,
        'description': descValue,
        'locality': localityValue,
        'areaSqFt': l.areaSqFt > 0 ? l.areaSqFt : 1,
        'askingPrice': priceValue,
        'latitude': l.latitude,
        'longitude': l.longitude,
        'imageUrls': l.imageUrls,
      });

      _refresh(ref);

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved. Your changes are live.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        saving = false;
        error = 'Could not save: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit property',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: title,
              enabled: !saving,
              decoration: const InputDecoration(
                labelText: 'Title',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locality,
              enabled: !saving,
              decoration: const InputDecoration(
                labelText: 'Village / town and district',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: price,
              enabled: !saving,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l.listingType.isRent
                    ? 'Monthly rent (₹)'
                    : 'Asking price (₹)',
              ),
            ),
            if (l.marketPrice != null && l.marketPrice! > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'AI market price: ${formatRupees(l.marketPrice!)}'
                  '${l.marketRatePerSqFt != null ? ' (${formatRupees(l.marketRatePerSqFt!)}/Sq.Ft)' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: desc,
              enabled: !saving,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error!,
                style: const TextStyle(
                  color: AppColors.error,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: saving ? null : save,
                child: Text(
                  saving ? 'Saving...' : 'Save changes',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
