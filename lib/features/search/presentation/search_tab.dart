// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../properties/data/property_api_repository.dart';
// import '../../properties/models/listing_summary.dart';
// import '../../properties/models/property_category.dart';
// import '../../properties/presentation/listing_card.dart';
// import '../../favourites/data/favourites_provider.dart';
// import '../data/explore_filters.dart';
// import '../data/search_history_provider.dart';
//
// enum _Sort {
//   relevance('Newest'),
//   priceLow('Price: low to high'),
//   priceHigh('Price: high to low'),
//   areaLarge('Area: large to small'),
//   bestDeal('Best deal (vs AI price)');
//
//   const _Sort(this.label);
//
//   final String label;
// }
//
// class SearchTab extends ConsumerStatefulWidget {
//   const SearchTab({super.key});
//
//   @override
//   ConsumerState<SearchTab> createState() => _SearchTabState();
// }
//
// class _SearchTabState extends ConsumerState<SearchTab> {
//   static const _priceSteps = [
//     500000,
//     1000000,
//     2500000,
//     5000000,
//     10000000,
//     20000000,
//     50000000,
//     100000000
//   ];
//
//   final _query = TextEditingController();
//   final _focus = FocusNode();
//   int? _minPrice;
//   int? _maxPrice;
//   _Sort _sort = _Sort.relevance;
//
//   @override
//   void dispose() {
//     _query.dispose();
//     _focus.dispose();
//     super.dispose();
//   }
//
//   List<ListingSummary> _results(List<ListingSummary> all,
//       PropertyCategory? cat) {
//     final q = _query.text.trim().toLowerCase();
//     final list = all.where((l) {
//       if (cat != null && l.category != cat) return false;
//       if (_minPrice != null && l.askingPrice < _minPrice!) return false;
//       if (_maxPrice != null && l.askingPrice > _maxPrice!) return false;
//       if (q.isEmpty) return true;
//       return l.title.toLowerCase().contains(q) ||
//           l.locality.toLowerCase().contains(q) ||
//           l.category.label.replaceAll('\n', ' ').toLowerCase().contains(q);
//     }).toList();
//
//     switch (_sort) {
//       case _Sort.relevance:
//         break;
//       case _Sort.priceLow:
//         list.sort((a, b) => a.askingPrice.compareTo(b.askingPrice));
//       case _Sort.priceHigh:
//         list.sort((a, b) => b.askingPrice.compareTo(a.askingPrice));
//       case _Sort.areaLarge:
//         list.sort((a, b) => b.areaSqFt.compareTo(a.areaSqFt));
//       case _Sort.bestDeal:
//         list.sort((a, b) {
//           final ga = a.priceVsMarketPercent;
//           final gb = b.priceVsMarketPercent;
//           if (ga == null && gb == null) return 0;
//           if (ga == null) return 1;
//           if (gb == null) return -1;
//           return ga.compareTo(gb);
//         });
//     }
//     return list;
//   }
//
//   Future<void> _openPriceFilter() async {
//     int? min = _minPrice,
//         max = _maxPrice;
//     final result = await showModalBottomSheet<(int?, int?)>(
//       context: context,
//       showDragHandle: true,
//       builder: (ctx) =>
//           StatefulBuilder(
//             builder: (ctx, setSheet) {
//               List<DropdownMenuItem<int?>> items(String none) =>
//                   [
//                     DropdownMenuItem<int?>(value: null, child: Text(none)),
//                     for (final s in _priceSteps)
//                       DropdownMenuItem<int?>(
//                           value: s, child: Text(formatRupeesShort(s))),
//                   ];
//               return Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Price range',
//                         style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
//                     const SizedBox(height: 14),
//                     Row(children: [
//                       Expanded(
//                         child: DropdownButtonFormField<int?>(
//                           initialValue: min,
//                           isExpanded: true,
//                           decoration: const InputDecoration(
//                               labelText: 'Min price'),
//                           items: items('No minimum'),
//                           onChanged: (v) => min = v,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: DropdownButtonFormField<int?>(
//                           initialValue: max,
//                           isExpanded: true,
//                           decoration: const InputDecoration(
//                               labelText: 'Max price'),
//                           items: items('No maximum'),
//                           onChanged: (v) => max = v,
//                         ),
//                       ),
//                     ]),
//                     const SizedBox(height: 18),
//                     Row(children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: () => Navigator.pop(ctx, (null, null)),
//                           child: const Text('Clear'),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: FilledButton(
//                           onPressed: () {
//                             if (min != null && max != null && min! > max!) {
//                               final t = min;
//                               min = max;
//                               max = t;
//                             }
//                             Navigator.pop(ctx, (min, max));
//                           },
//                           child: const Text('Apply'),
//                         ),
//                       ),
//                     ]),
//                   ],
//                 ),
//               );
//             },
//           ),
//     );
//     if (result != null) {
//       setState(() {
//         _minPrice = result.$1;
//         _maxPrice = result.$2;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final listingsAsync = ref.watch(publicListingsProvider);
//     final category = ref.watch(exploreCategoryProvider);
//     final results = _results(
//         listingsAsync.valueOrNull ?? const <ListingSummary>[], category);
//     final priceActive = _minPrice != null || _maxPrice != null;
//     final history = ref.watch(searchHistoryProvider);
//
//     return SafeArea(
//       child: Column(
//         children: [
//           if (listingsAsync.isLoading)
//             const LinearProgressIndicator(minHeight: 2),
//           if (listingsAsync.hasError)
//             Padding(
//               padding: const EdgeInsets.all(8),
//               child: Text('Could not load properties: ${listingsAsync.error}',
//                   style: const TextStyle(color: Colors.red)),
//             ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
//             child: Row(children: [
//               Expanded(
//                 child: TextField(
//                   controller: _query,
//                   focusNode: _focus,
//                   textInputAction: TextInputAction.search,
//                   onChanged: (_) => setState(() {}),
//                   onSubmitted: (v) {
//                     ref.read(searchHistoryProvider.notifier).add(v);
//                     setState(() {});
//                   },
//                   decoration: InputDecoration(
//                     hintText: 'Search by location, type or name',
//                     prefixIcon: const Icon(Icons.search_rounded),
//                     suffixIcon: _query.text.isEmpty
//                         ? null
//                         : IconButton(
//                       icon: const Icon(Icons.close_rounded),
//                       onPressed: () => setState(_query.clear),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               IconButton.filledTonal(
//                 tooltip: 'Saved properties',
//                 onPressed: () => context.push(AppRoutes.saved),
//                 icon: Badge(
//                   isLabelVisible: ref
//                       .watch(favouritesProvider)
//                       .isNotEmpty,
//                   label: Text('${ref
//                       .watch(favouritesProvider)
//                       .length}'),
//                   child: const Icon(Icons.favorite_rounded,
//                       color: AppColors.error),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               IconButton.filledTonal(
//                 tooltip: 'Price filter',
//                 onPressed: _openPriceFilter,
//                 icon: Badge(
//                   isLabelVisible: priceActive,
//                   smallSize: 8,
//                   child: const Icon(Icons.tune_rounded),
//                 ),
//               ),
//             ]),
//           ),
//           SizedBox(
//             height: 40,
//             child: ListView(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               scrollDirection: Axis.horizontal,
//               children: [
//                 _chip(
//                     'All',
//                     category == null,
//                         () =>
//                     ref
//                         .read(exploreCategoryProvider.notifier)
//                         .state =
//                     null),
//                 for (final c in PropertyCategory.values)
//                   _chip(
//                       c.label.replaceAll('\n', ' '),
//                       category == c,
//                           () =>
//                       ref
//                           .read(exploreCategoryProvider.notifier)
//                           .state = c),
//               ],
//             ),
//           ),
//           if (_query.text
//               .trim()
//               .isEmpty && history.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(children: [
//                     const Icon(Icons.history_rounded,
//                         size: 18, color: AppColors.textSecondary),
//                     const SizedBox(width: 6),
//                     const Text('Recent searches',
//                         style: TextStyle(
//                             fontWeight: FontWeight.w800, fontSize: 13)),
//                     const Spacer(),
//                     TextButton(
//                       onPressed: () =>
//                           ref.read(searchHistoryProvider.notifier).clear(),
//                       child: const Text('Clear all'),
//                     ),
//                   ]),
//                   Wrap(spacing: 8, runSpacing: 0, children: [
//                     for (final term in history)
//                       InputChip(
//                         avatar: const Icon(Icons.north_west_rounded, size: 14),
//                         label: Text(term, style: const TextStyle(fontSize: 12)),
//                         onPressed: () =>
//                             setState(() {
//                               _query.text = term;
//                               _query.selection =
//                                   TextSelection.collapsed(offset: term.length);
//                             }),
//                         onDeleted: () =>
//                             ref
//                                 .read(searchHistoryProvider.notifier)
//                                 .remove(term),
//                       ),
//                   ]),
//                 ],
//               ),
//             ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
//             child: Row(children: [
//               Text('${results.length} properties',
//                   style: Theme
//                       .of(context)
//                       .textTheme
//                       .bodySmall),
//               if (priceActive) ...[
//                 const SizedBox(width: 8),
//                 InputChip(
//                   label: Text(
//                     '${_minPrice == null ? 'Any' : formatRupeesShort(
//                         _minPrice!)} – '
//                         '${_maxPrice == null ? 'Any' : formatRupeesShort(
//                         _maxPrice!)}',
//                     style: const TextStyle(fontSize: 11),
//                   ),
//                   onDeleted: () =>
//                       setState(() {
//                         _minPrice = null;
//                         _maxPrice = null;
//                       }),
//                 ),
//               ],
//               const Spacer(),
//               PopupMenuButton<_Sort>(
//                 initialValue: _sort,
//                 onSelected: (s) => setState(() => _sort = s),
//                 itemBuilder: (_) =>
//                 [
//                   for (final s in _Sort.values)
//                     PopupMenuItem(value: s, child: Text(s.label)),
//                 ],
//                 child: Padding(
//                   padding: const EdgeInsets.all(8),
//                   child: Row(children: [
//                     const Icon(Icons.sort_rounded, size: 18),
//                     const SizedBox(width: 4),
//                     Text(_sort.label,
//                         style: const TextStyle(fontWeight: FontWeight.w600)),
//                   ]),
//                 ),
//               ),
//             ]),
//           ),
//           Expanded(
//             child: RefreshIndicator(
//               onRefresh: () async => ref.refresh(publicListingsProvider.future),
//               child: results.isEmpty
//                   ? ListView(children: const [
//                 SizedBox(height: 120),
//                 Center(
//                   child: Text('No properties match your search.',
//                       style: TextStyle(color: AppColors.textSecondary)),
//                 ),
//               ])
//                   : ListView.separated(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
//                 itemCount: results.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (context, i) =>
//                     ListingCard(
//                       listing: results[i],
//                       showActions: true,
//                       onTap: () {
//                         ref
//                             .read(searchHistoryProvider.notifier)
//                             .add(_query.text);
//                         context.push(
//                             AppRoutes.propertyDetailsPath(results[i].id));
//                       },
//                     ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _chip(String label, bool selected, VoidCallback onTap) =>
//       Padding(
//         padding: const EdgeInsets.only(right: 8),
//         child: ChoiceChip(
//           label: Text(label),
//           selected: selected,
//           showCheckmark: false,
//           selectedColor: AppColors.royalBlue,
//           labelStyle: TextStyle(
//             fontWeight: FontWeight.w600,
//             color: selected ? Colors.white : AppColors.textPrimary,
//           ),
//           onSelected: (_) => onTap(),
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../properties/data/property_api_repository.dart';
import '../../properties/models/listing_summary.dart';
import '../../properties/models/listing_type.dart';
import '../../properties/models/property_category.dart';
import '../../properties/presentation/listing_card.dart';
import '../../favourites/data/favourites_provider.dart';
import '../data/explore_filters.dart';
import '../data/search_history_provider.dart';

enum _Sort {
  relevance('Newest'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  areaLarge('Area: large to small'),
  bestDeal('Best deal (vs AI price)');

  const _Sort(this.label);

  final String label;
}

class SearchTab extends ConsumerStatefulWidget {
  const SearchTab({super.key});

  @override
  ConsumerState<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<SearchTab> {
  static const _priceSteps = [
    500000,
    1000000,
    2500000,
    5000000,
    10000000,
    20000000,
    50000000,
    100000000
  ];

  static const _rentSteps = [
    5000,
    10000,
    15000,
    25000,
    50000,
    100000,
    200000,
    500000
  ];

  final _query = TextEditingController();
  final _focus = FocusNode();
  int? _minPrice;
  int? _maxPrice;
  _Sort _sort = _Sort.relevance;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<ListingSummary> _results(
      List<ListingSummary> all, PropertyCategory? cat, ListingType type) {
    final q = _query.text.trim().toLowerCase();
    final list = all.where((l) {
      if (l.listingType != type) return false;
      if (cat != null && l.category != cat) return false;
      if (_minPrice != null && l.askingPrice < _minPrice!) return false;
      if (_maxPrice != null && l.askingPrice > _maxPrice!) return false;
      if (q.isEmpty) return true;
      return l.title.toLowerCase().contains(q) ||
          l.locality.toLowerCase().contains(q) ||
          l.category.label.replaceAll('\n', ' ').toLowerCase().contains(q);
    }).toList();

    switch (_sort) {
      case _Sort.relevance:
        break;
      case _Sort.priceLow:
        list.sort((a, b) => a.askingPrice.compareTo(b.askingPrice));
      case _Sort.priceHigh:
        list.sort((a, b) => b.askingPrice.compareTo(a.askingPrice));
      case _Sort.areaLarge:
        list.sort((a, b) => b.areaSqFt.compareTo(a.areaSqFt));
      case _Sort.bestDeal:
        list.sort((a, b) {
          final ga = a.priceVsMarketPercent;
          final gb = b.priceVsMarketPercent;
          if (ga == null && gb == null) return 0;
          if (ga == null) return 1;
          if (gb == null) return -1;
          return ga.compareTo(gb);
        });
    }
    return list;
  }

  Future<void> _openPriceFilter(ListingType type) async {
    final steps = type.isRent ? _rentSteps : _priceSteps;
    int? min = _minPrice, max = _maxPrice;
    final result = await showModalBottomSheet<(int?, int?)>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          List<DropdownMenuItem<int?>> items(String none) => [
                DropdownMenuItem<int?>(value: null, child: Text(none)),
                for (final s in steps)
                  DropdownMenuItem<int?>(
                      value: s,
                      child: Text(type.isRent
                          ? '${formatRupees(s)}/mo'
                          : formatRupeesShort(s))),
              ];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type.isRent ? 'Monthly rent range' : 'Price range',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: min,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Min price'),
                      items: items('No minimum'),
                      onChanged: (v) => min = v,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: max,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Max price'),
                      items: items('No maximum'),
                      onChanged: (v) => max = v,
                    ),
                  ),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, (null, null)),
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (min != null && max != null && min! > max!) {
                          final t = min;
                          min = max;
                          max = t;
                        }
                        Navigator.pop(ctx, (min, max));
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ]),
              ],
            ),
          );
        },
      ),
    );
    if (result != null) {
      setState(() {
        _minPrice = result.$1;
        _maxPrice = result.$2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(publicListingsProvider);
    final category = ref.watch(exploreCategoryProvider);
    final listingType = ref.watch(exploreListingTypeProvider);
    final results = _results(
        listingsAsync.valueOrNull ?? const <ListingSummary>[],
        category,
        listingType);
    final priceActive = _minPrice != null || _maxPrice != null;
    final history = ref.watch(searchHistoryProvider);

    return SafeArea(
      child: Column(
        children: [
          if (listingsAsync.isLoading)
            const LinearProgressIndicator(minHeight: 2),
          if (listingsAsync.hasError)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Could not load properties: ${listingsAsync.error}',
                  style: const TextStyle(color: Colors.red)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  focusNode: _focus,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (v) {
                    ref.read(searchHistoryProvider.notifier).add(v);
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by location, type or name',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_query.clear),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Saved properties',
                onPressed: () => context.push(AppRoutes.saved),
                icon: Badge(
                  isLabelVisible: ref.watch(favouritesProvider).isNotEmpty,
                  label: Text('${ref.watch(favouritesProvider).length}'),
                  child: const Icon(Icons.favorite_rounded,
                      color: AppColors.error),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Price filter',
                onPressed: () => _openPriceFilter(listingType),
                icon: Badge(
                  isLabelVisible: priceActive,
                  smallSize: 8,
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ListingType>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ListingType.sale,
                    icon: Icon(Icons.sell_outlined),
                    label: Text('Buy'),
                  ),
                  ButtonSegment(
                    value: ListingType.rent,
                    icon: Icon(Icons.key_rounded),
                    label: Text('Rent'),
                  ),
                ],
                selected: {listingType},
                onSelectionChanged: (v) {
                  ref.read(exploreListingTypeProvider.notifier).state = v.first;
                  setState(() {
                    _minPrice = null;
                    _maxPrice = null;
                  });
                },
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                _chip(
                    'All',
                    category == null,
                    () => ref.read(exploreCategoryProvider.notifier).state =
                        null),
                for (final c in PropertyCategory.values)
                  _chip(
                      c.label.replaceAll('\n', ' '),
                      category == c,
                      () =>
                          ref.read(exploreCategoryProvider.notifier).state = c),
              ],
            ),
          ),
          if (_query.text.trim().isEmpty && history.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.history_rounded,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    const Text('Recent searches',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          ref.read(searchHistoryProvider.notifier).clear(),
                      child: const Text('Clear all'),
                    ),
                  ]),
                  Wrap(spacing: 8, runSpacing: 0, children: [
                    for (final term in history)
                      InputChip(
                        avatar: const Icon(Icons.north_west_rounded, size: 14),
                        label: Text(term, style: const TextStyle(fontSize: 12)),
                        onPressed: () => setState(() {
                          _query.text = term;
                          _query.selection =
                              TextSelection.collapsed(offset: term.length);
                        }),
                        onDeleted: () => ref
                            .read(searchHistoryProvider.notifier)
                            .remove(term),
                      ),
                  ]),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${results.length} ${listingType.isRent ? 'properties for rent' : 'properties for sale'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (priceActive) ...[
                  const SizedBox(width: 4),
                  Flexible(
                    child: InputChip(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      label: Text(
                        '${_minPrice == null ? 'Any' : formatRupeesShort(_minPrice!)} – '
                        '${_maxPrice == null ? 'Any' : formatRupeesShort(_maxPrice!)}',
                        style: const TextStyle(fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                      onDeleted: () => setState(() {
                        _minPrice = null;
                        _maxPrice = null;
                      }),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                PopupMenuButton<_Sort>(
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (_) => [
                    for (final s in _Sort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort_rounded, size: 18),
                      const SizedBox(width: 3),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 105),
                        child: Text(
                          _sort.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.refresh(publicListingsProvider.future),
              child: results.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text('No properties match your search.',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ])
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => ListingCard(
                        listing: results[i],
                        showActions: true,
                        onTap: () {
                          ref
                              .read(searchHistoryProvider.notifier)
                              .add(_query.text);
                          context.push(
                              AppRoutes.propertyDetailsPath(results[i].id));
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          selectedColor: AppColors.royalBlue,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
          onSelected: (_) => onTap(),
        ),
      );
}
