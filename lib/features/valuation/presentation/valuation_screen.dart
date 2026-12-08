// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/utils/login_guard.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../properties/data/property_draft_provider.dart';
// import '../../properties/data/property_api_repository.dart';
// import '../../properties/data/nearby_listings_provider.dart';
// import '../data/valuation_repository.dart';
// import '../models/valuation_result.dart';
//
// class ValuationScreen extends ConsumerStatefulWidget {
//   const ValuationScreen({super.key});
//
//   @override
//   ConsumerState<ValuationScreen> createState() => _ValuationScreenState();
// }
//
// class _ValuationScreenState extends ConsumerState<ValuationScreen> {
//   final _asking = TextEditingController();
//   final _title = TextEditingController();
//   final _locality = TextEditingController();
//   final _description = TextEditingController();
//   String? _error;
//   bool _publishing = false;
//
//   @override
//   void initState() {
//     super.initState();
//     final existing = ref.read(propertyDraftProvider).askingPrice;
//     if (existing != null) _asking.text = existing.toString();
//   }
//
//   @override
//   void dispose() {
//     _asking.dispose();
//     _title.dispose();
//     _locality.dispose();
//     _description.dispose();
//     super.dispose();
//   }
//
//   int? get _askingValue => int.tryParse(_asking.text);
//
//   Future<void> _publish() async {
//     final price = _askingValue;
//     final draft = ref.read(propertyDraftProvider);
//     final title = _title.text.trim();
//     final locality = _locality.text.trim();
//     final center = draft.locationCenter;
//
//     if (title.isEmpty) {
//       setState(() => _error = 'Enter a property title.');
//       return;
//     }
//     if (locality.isEmpty) {
//       setState(
//           () => _error = 'Enter the village, town or locality and district.');
//       return;
//     }
//     if (price == null || price <= 0) {
//       setState(() => _error = 'Enter your asking price.');
//       return;
//     }
//     if (draft.category == null ||
//         draft.areaSqFt == null ||
//         draft.areaSqFt! <= 0) {
//       setState(() =>
//           _error = 'Complete the property category and land measurement.');
//       return;
//     }
//     if (draft.photos.isEmpty) {
//       setState(
//           () => _error = 'Add at least one property photo before publishing.');
//       return;
//     }
//     if (center == null) {
//       setState(() => _error =
//           'Mark the actual property boundary on the map to save its GPS location.');
//       return;
//     }
//     if (!ensureLoggedIn(context, ref, action: 'publish a property')) return;
//
//     setState(() {
//       _error = null;
//       _publishing = true;
//     });
//     try {
//       final saved =
//           await ref.read(propertyApiRepositoryProvider).publishListing(
//                 title: title,
//                 category: draft.category!.name,
//                 description: _description.text,
//                 locality: locality,
//                 areaSqFt: draft.areaSqFt!,
//                 askingPrice: price,
//                 latitude: center.latitude,
//                 longitude: center.longitude,
//                 photos: draft.photos,
//                 boundaryPoints: ref.read(propertyDraftProvider).boundaryPoints,
//               );
//       final id = saved['id']?.toString();
//       if (id == null || id.isEmpty) {
//         throw StateError('The server did not confirm the saved property ID.');
//       }
//       ref.read(propertyDraftProvider.notifier).setAskingPrice(price);
//       ref.read(propertyDraftProvider.notifier).setSubmittedPropertyId(id);
//       ref.invalidate(myListingsProvider);
//       ref.invalidate(mySellerListingsProvider);
//       ref.invalidate(publicListingsProvider);
//       ref.invalidate(nearbyListingsProvider(25.0));
//       ref.invalidate(nearbyAutoProvider);
//       if (mounted) context.go(AppRoutes.published);
//     } catch (error) {
//       if (mounted) setState(() => _error = error.toString());
//     } finally {
//       if (mounted) setState(() => _publishing = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final draft = ref.watch(propertyDraftProvider);
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//         title: const Text(
//           'Valuation & Details',
//           style: TextStyle(fontWeight: FontWeight.w700),
//         ),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//           children: [
//             const SizedBox(height: 12),
//             _EstimateCard(
//               async: ref.watch(valuationResultProvider),
//               onUse: (price) => setState(() {
//                 _asking.text = price.toString();
//                 _error = null;
//               }),
//               onRetry: () => ref.invalidate(valuationResultProvider),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               'Your Asking Price',
//               style: Theme.of(context)
//                   .textTheme
//                   .titleMedium
//                   ?.copyWith(fontSize: 17),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               'You decide the price. It is shown to buyers separately from the estimate.',
//               style: Theme.of(context).textTheme.bodySmall,
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: _asking,
//               keyboardType: TextInputType.number,
//               inputFormatters: [
//                 FilteringTextInputFormatter.digitsOnly,
//                 LengthLimitingTextInputFormatter(12),
//               ],
//               onChanged: (_) => setState(() => _error = null),
//               decoration: InputDecoration(
//                 hintText: 'Enter asking price',
//                 prefixText: '₹ ',
//                 errorText: _error,
//                 helperText: _askingValue == null
//                     ? null
//                     : _perSqFtText(_askingValue!, draft.areaSqFt),
//               ),
//             ),
//             const SizedBox(height: 24),
//             Text(
//               'Property Details',
//               style: Theme.of(context)
//                   .textTheme
//                   .titleMedium
//                   ?.copyWith(fontSize: 17),
//             ),
//             const SizedBox(height: 8),
//             TextField(
//               controller: _title,
//               textCapitalization: TextCapitalization.words,
//               decoration: const InputDecoration(
//                 labelText: 'Property title *',
//                 hintText: 'Example: 2.5 Acre Agricultural Land',
//               ),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: _locality,
//               textCapitalization: TextCapitalization.words,
//               decoration: const InputDecoration(
//                 labelText: 'Village / Town / District *',
//                 hintText: 'Enter the actual property locality',
//               ),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: _description,
//               textCapitalization: TextCapitalization.sentences,
//               minLines: 2,
//               maxLines: 4,
//               decoration: const InputDecoration(
//                 labelText: 'Property description',
//                 hintText: 'Access road, water, documents and other details',
//                 alignLabelWithHint: true,
//               ),
//             ),
//             const SizedBox(height: 12),
//             _DetailRow(
//               'Property Type',
//               draft.category?.label.replaceAll('\n', ' ') ?? 'Not selected',
//             ),
//             _DetailRow(
//               'Area',
//               draft.areaSqFt == null
//                   ? 'Not measured'
//                   : '${formatArea(draft.areaSqFt!)} Sq.Ft',
//             ),
//             _DetailRow(
//               'Measurement source',
//               draft.measurementSource?.label ?? 'Not recorded',
//             ),
//             _DetailRow(
//               'Property GPS Pin',
//               draft.locationCenter == null
//                   ? 'Boundary location not set'
//                   : '${draft.locationCenter!.latitude.toStringAsFixed(6)}, ${draft.locationCenter!.longitude.toStringAsFixed(6)}',
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'This property is submitted for Admin verification. It will appear in nearby Buyer results only after it is verified and published.',
//               style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
//             ),
//             if (_error != null) ...[
//               const SizedBox(height: 8),
//               Text(_error!, style: const TextStyle(color: AppColors.error)),
//             ],
//             const SizedBox(height: 24),
//             PrimaryButton(
//               label: _publishing
//                   ? 'Uploading photos & submitting...'
//                   : 'Submit Property for Verification',
//               onPressed: _publishing ? null : _publish,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   String _perSqFtText(int price, double? area) {
//     if (area == null || area <= 0) return formatRupees(price);
//     return '${formatRupees(price)}  (${formatRupees((price / area).round())} / sq.ft)';
//   }
// }
//
// class _EstimateCard extends StatelessWidget {
//   const _EstimateCard({
//     required this.async,
//     required this.onUse,
//     required this.onRetry,
//   });
//
//   final AsyncValue<ValuationResult?> async;
//   final ValueChanged<int> onUse;
//   final VoidCallback onRetry;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.royalBlue.withValues(alpha: .06),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.royalBlue.withValues(alpha: .25)),
//       ),
//       child: async.when(
//         loading: () => const Row(
//           children: [
//             SizedBox(
//               width: 18,
//               height: 18,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Expanded(child: Text('Estimating market value...')),
//           ],
//         ),
//         error: (_, __) => Row(
//           children: [
//             const Expanded(
//               child: Text('Could not load the market estimate.'),
//             ),
//             TextButton(onPressed: onRetry, child: const Text('Retry')),
//           ],
//         ),
//         data: (result) {
//           if (result == null) {
//             return const Text(
//               'Market estimate needs a measured land area. Go back and capture the boundary first.',
//               style: TextStyle(color: AppColors.textSecondary),
//             );
//           }
//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.auto_graph_rounded,
//                       size: 18, color: AppColors.royalBlue),
//                   const SizedBox(width: 8),
//                   const Text('Estimated Market Value',
//                       style: TextStyle(fontWeight: FontWeight.w700)),
//                   if (result.isSample) ...[
//                     const SizedBox(width: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: Colors.orange.withValues(alpha: .15),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Text('Sample',
//                           style: TextStyle(
//                               fontSize: 11, fontWeight: FontWeight.w700)),
//                     ),
//                   ],
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 formatRupees(result.estimatedMarketValue),
//                 style: const TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w800,
//                     color: AppColors.royalBlue),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 'Range ${formatRupees(result.rangeLow)} - ${formatRupees(result.rangeHigh)}  •  ${formatRupees(result.ratePerSqFt)} / sq.ft',
//                 style: const TextStyle(
//                     fontSize: 12.5, color: AppColors.textSecondary),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 'Data quality: ${result.dataQuality}',
//                 style: const TextStyle(
//                     fontSize: 12, color: AppColors.textSecondary),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 result.methodology,
//                 style: const TextStyle(
//                     fontSize: 11.5, color: AppColors.textSecondary),
//               ),
//               const SizedBox(height: 12),
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 4,
//                 children: [
//                   OutlinedButton(
//                     onPressed: () => onUse(result.rangeLow),
//                     child:
//                         Text('Use low ${formatRupeesShort(result.rangeLow)}'),
//                   ),
//                   FilledButton(
//                     onPressed: () => onUse(result.estimatedMarketValue),
//                     child: Text(
//                         'Use ${formatRupeesShort(result.estimatedMarketValue)}'),
//                   ),
//                   OutlinedButton(
//                     onPressed: () => onUse(result.rangeHigh),
//                     child:
//                         Text('Use high ${formatRupeesShort(result.rangeHigh)}'),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 'This is only a guide. You can set any asking price.',
//                 style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
//
// class _DetailRow extends StatelessWidget {
//   const _DetailRow(this.label, this.value);
//
//   final String label;
//   final String value;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 140,
//             child: Text(
//               label,
//               style: const TextStyle(color: AppColors.textSecondary),
//             ),
//           ),
//           const Text(': '),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(fontWeight: FontWeight.w600),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/utils/login_guard.dart';
import '../../../core/widgets/primary_button.dart';
import '../../properties/data/property_draft_provider.dart';
import '../../properties/data/property_api_repository.dart';
import '../../properties/data/nearby_listings_provider.dart';
import '../../properties/models/listing_type.dart';
import '../data/valuation_repository.dart';
import '../models/valuation_result.dart';

class ValuationScreen extends ConsumerStatefulWidget {
  const ValuationScreen({super.key});

  @override
  ConsumerState<ValuationScreen> createState() => _ValuationScreenState();
}

class _ValuationScreenState extends ConsumerState<ValuationScreen> {
  final _asking = TextEditingController();
  final _title = TextEditingController();
  final _locality = TextEditingController();
  final _description = TextEditingController();
  String? _error;
  bool _publishing = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(propertyDraftProvider).askingPrice;
    if (existing != null) _asking.text = existing.toString();
  }

  @override
  void dispose() {
    _asking.dispose();
    _title.dispose();
    _locality.dispose();
    _description.dispose();
    super.dispose();
  }

  int? get _askingValue => int.tryParse(_asking.text);

  Future<void> _publish() async {
    final price = _askingValue;
    final draft = ref.read(propertyDraftProvider);
    final title = _title.text.trim();
    final locality = _locality.text.trim();
    final center = draft.locationCenter;

    if (title.isEmpty) {
      setState(() => _error = 'Enter a property title.');
      return;
    }
    if (locality.isEmpty) {
      setState(
          () => _error = 'Enter the village, town or locality and district.');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = draft.listingType.isRent
          ? 'Enter the monthly rent.'
          : 'Enter your asking price.');
      return;
    }
    if (draft.category == null ||
        draft.areaSqFt == null ||
        draft.areaSqFt! <= 0) {
      setState(() =>
          _error = 'Complete the property category and land measurement.');
      return;
    }
    if (draft.photos.isEmpty) {
      setState(
          () => _error = 'Add at least one property photo before publishing.');
      return;
    }
    if (center == null) {
      setState(() => _error =
          'Mark the actual property boundary on the map to save its GPS location.');
      return;
    }
    if (!ensureLoggedIn(context, ref, action: 'publish a property')) return;

    setState(() {
      _error = null;
      _publishing = true;
    });
    try {
      final saved =
          await ref.read(propertyApiRepositoryProvider).publishListing(
                title: title,
                category: draft.category!.name,
                description: _description.text,
                locality: locality,
                areaSqFt: draft.areaSqFt!,
                askingPrice: price,
                latitude: center.latitude,
                longitude: center.longitude,
                photos: draft.photos,
                boundaryPoints: ref.read(propertyDraftProvider).boundaryPoints,
                listingType: draft.listingType,
              );
      final id = saved['id']?.toString();
      if (id == null || id.isEmpty) {
        throw StateError('The server did not confirm the saved property ID.');
      }
      ref.read(propertyDraftProvider.notifier).setAskingPrice(price);
      ref.read(propertyDraftProvider.notifier).setSubmittedPropertyId(id);
      ref.invalidate(myListingsProvider);
      ref.invalidate(mySellerListingsProvider);
      ref.invalidate(publicListingsProvider);
      ref.invalidate(nearbyListingsProvider(25.0));
      ref.invalidate(nearbyAutoProvider);
      if (mounted) context.go(AppRoutes.published);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(propertyDraftProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Valuation & Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const SizedBox(height: 12),
            // The AI estimate is a sale value, so it is only shown for sale listings.
            if (!draft.listingType.isRent) ...[
              _EstimateCard(
                async: ref.watch(valuationResultProvider),
                onUse: (price) => setState(() {
                  _asking.text = price.toString();
                  _error = null;
                }),
                onRetry: () => ref.invalidate(valuationResultProvider),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              draft.listingType.isRent ? 'Monthly Rent' : 'Your Asking Price',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              draft.listingType.isRent
                  ? 'Enter the rent you want per month. Buyers looking for rentals will see it.'
                  : 'You decide the price. It is shown to buyers separately from the estimate.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _asking,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
              ],
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                hintText: draft.listingType.isRent
                    ? 'Enter monthly rent'
                    : 'Enter asking price',
                prefixText: '₹ ',
                errorText: _error,
                helperText: _askingValue == null
                    ? null
                    : _perSqFtText(
                        _askingValue!, draft.areaSqFt, draft.listingType),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Property Details',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Property title *',
                hintText: 'Example: 2.5 Acre Agricultural Land',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locality,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Village / Town / District *',
                hintText: 'Enter the actual property locality',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Property description',
                hintText: 'Access road, water, documents and other details',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            _DetailRow(
              'Listing',
              draft.listingType.label,
            ),
            _DetailRow(
              'Property Type',
              draft.category?.label.replaceAll('\n', ' ') ?? 'Not selected',
            ),
            _DetailRow(
              'Area',
              draft.areaSqFt == null
                  ? 'Not measured'
                  : '${formatArea(draft.areaSqFt!)} Sq.Ft',
            ),
            _DetailRow(
              'Measurement source',
              draft.measurementSource?.label ?? 'Not recorded',
            ),
            _DetailRow(
              'Property GPS Pin',
              draft.locationCenter == null
                  ? 'Boundary location not set'
                  : '${draft.locationCenter!.latitude.toStringAsFixed(6)}, ${draft.locationCenter!.longitude.toStringAsFixed(6)}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Your property goes live as soon as you publish it and will appear in Buyer results straight away.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: _publishing
                  ? 'Uploading photos & publishing...'
                  : (draft.listingType.isRent
                      ? 'Publish Property for Rent'
                      : 'Publish Property'),
              onPressed: _publishing ? null : _publish,
            ),
          ],
        ),
      ),
    );
  }

  String _perSqFtText(int price, double? area, ListingType type) {
    final suffix = type.isRent ? '/month' : '';
    if (area == null || area <= 0) return '${formatRupees(price)}$suffix';
    return '${formatRupees(price)}$suffix  (${formatRupees((price / area).round())} / sq.ft${type.isRent ? ' / month' : ''})';
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({
    required this.async,
    required this.onUse,
    required this.onRetry,
  });

  final AsyncValue<ValuationResult?> async;
  final ValueChanged<int> onUse;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.royalBlue.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.royalBlue.withValues(alpha: .25)),
      ),
      child: async.when(
        loading: () => const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Estimating market value...')),
          ],
        ),
        error: (_, __) => Row(
          children: [
            const Expanded(
              child: Text('Could not load the market estimate.'),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
        data: (result) {
          if (result == null) {
            return const Text(
              'Market estimate needs a measured land area. Go back and capture the boundary first.',
              style: TextStyle(color: AppColors.textSecondary),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_graph_rounded,
                      size: 18, color: AppColors.royalBlue),
                  const SizedBox(width: 8),
                  const Text('Estimated Market Value',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  if (result.isSample) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Sample',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                formatRupees(result.estimatedMarketValue),
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalBlue),
              ),
              const SizedBox(height: 2),
              Text(
                'Range ${formatRupees(result.rangeLow)} - ${formatRupees(result.rangeHigh)}  •  ${formatRupees(result.ratePerSqFt)} / sq.ft',
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                'Data quality: ${result.dataQuality}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Text(
                result.methodology,
                style: const TextStyle(
                    fontSize: 11.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton(
                    onPressed: () => onUse(result.rangeLow),
                    child:
                        Text('Use low ${formatRupeesShort(result.rangeLow)}'),
                  ),
                  FilledButton(
                    onPressed: () => onUse(result.estimatedMarketValue),
                    child: Text(
                        'Use ${formatRupeesShort(result.estimatedMarketValue)}'),
                  ),
                  OutlinedButton(
                    onPressed: () => onUse(result.rangeHigh),
                    child:
                        Text('Use high ${formatRupeesShort(result.rangeHigh)}'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'This is only a guide. You can set any asking price.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
