// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/core/utils/number_format.dart';
// import 'package:indo_estate/features/properties/data/property_compare_provider.dart';
//
// class PropertyCompareScreen extends ConsumerWidget {
//   const PropertyCompareScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final items = ref.watch(propertyCompareProvider);
//     return Scaffold(
//       appBar: AppBar(title: const Text('Compare properties'), actions: [
//         if (items.isNotEmpty)
//           IconButton(
//               tooltip: 'Clear comparison',
//               onPressed: () =>
//                   ref.read(propertyCompareProvider.notifier).clear(),
//               icon: const Icon(Icons.delete_outline))
//       ]),
//       body: items.isEmpty
//           ? const Center(
//               child: Padding(
//                   padding: EdgeInsets.all(24),
//                   child: Text(
//                       'Add properties using the Compare action on property cards. You can compare up to four properties of the same listing type.',
//                       textAlign: TextAlign.center)))
//           : ListView(padding: const EdgeInsets.all(16), children: [
//               Text('${items.length} of 4 properties',
//                   style: Theme.of(context).textTheme.titleMedium),
//               const SizedBox(height: 12),
//               _row(context, 'Property', items.map((e) => e.title).toList()),
//               _row(context, 'Listing type',
//                   items.map((e) => e.isRent ? 'Rent' : 'Buy').toList()),
//               _row(context, 'Category',
//                   items.map((e) => e.category.label).toList()),
//               _row(context, 'Locality', items.map((e) => e.locality).toList()),
//               _row(context, 'Asking price',
//                   items.map((e) => e.priceTextFull).toList()),
//               _row(
//                   context,
//                   'Area',
//                   items
//                       .map((e) => '${e.areaSqFt.toStringAsFixed(0)} sq.ft')
//                       .toList()),
//               _row(
//                   context,
//                   'Price / sq.ft.',
//                   items
//                       .map((e) => e.ratePerSqFt > 0
//                           ? '${formatRupees(e.ratePerSqFt)}${e.isRent ? '/mo' : ''}'
//                           : '—')
//                       .toList()),
//               _row(
//                   context,
//                   'Market estimate',
//                   items
//                       .map((e) => e.marketPrice == null
//                           ? '—'
//                           : formatRupees(e.marketPrice!))
//                       .toList()),
//               _row(context, 'Market confidence',
//                   items.map((e) => e.marketConfidence ?? '—').toList()),
//               const SizedBox(height: 16),
//               for (final item in items)
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton.icon(
//                     onPressed: () => ref
//                         .read(propertyCompareProvider.notifier)
//                         .remove(item.id),
//                     icon: const Icon(Icons.remove_circle_outline),
//                     label: Text('Remove ${item.title}',
//                         maxLines: 1, overflow: TextOverflow.ellipsis),
//                   ),
//                 ),
//             ]),
//     );
//   }
//
//   Widget _row(BuildContext context, String label, List<String> values) => Card(
//         margin: const EdgeInsets.only(bottom: 8),
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label, style: Theme.of(context).textTheme.labelLarge),
//               const SizedBox(height: 8),
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     for (var i = 0; i < values.length; i++)
//                       Container(
//                         width: 155,
//                         padding: const EdgeInsets.only(right: 12),
//                         child: Text(
//                           values[i],
//                           style: TextStyle(
//                               fontWeight:
//                                   i == 0 ? FontWeight.w700 : FontWeight.w500),
//                         ),
//                       )
//                   ],
//                 ),
//               )
//             ],
//           ),
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/app/router/app_router.dart';
import 'package:indo_estate/app/theme/app_colors.dart';
import 'package:indo_estate/core/utils/number_format.dart';
import 'package:indo_estate/core/widgets/property_image.dart';
import 'package:indo_estate/features/properties/data/property_compare_provider.dart';
import 'package:indo_estate/features/properties/models/listing_summary.dart';

class PropertyCompareScreen extends ConsumerStatefulWidget {
  const PropertyCompareScreen({super.key, this.initialId});

  final String? initialId;

  @override
  ConsumerState<PropertyCompareScreen> createState() =>
      _PropertyCompareScreenState();
}

class _PropertyCompareScreenState extends ConsumerState<PropertyCompareScreen> {
  int _index = 0;
  bool _initialised = false;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(propertyCompareProvider);

    if (!_initialised && items.isNotEmpty) {
      final i = items.indexWhere((e) => e.id == widget.initialId);
      _index = i < 0 ? 0 : i;
      _initialised = true;
    }
    if (items.isNotEmpty && _index >= items.length) _index = items.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Compare properties'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear comparison',
              onPressed: () =>
                  ref.read(propertyCompareProvider.notifier).clear(),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: items.isEmpty ? const _EmptyCompare() : _buildBody(items),
    );
  }

  Widget _buildBody(List<ListingSummary> items) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final fraction = w >= 1000 ? 0.36 : (w >= 700 ? 0.5 : 0.88);
      final cardHeight =
          (MediaQuery.of(context).size.height * 0.62).clamp(470.0, 640.0);
      final best = _Best(items);

      return ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${items.length} of 4 properties  •  swipe the cards',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ),
          _CompareCarousel(
            key: ValueKey('$fraction-${items.length}'),
            items: items,
            best: best,
            fraction: fraction,
            height: cardHeight,
            initialIndex: _index,
            onPageChanged: (i) => _index = i,
            onRemove: (id) =>
                ref.read(propertyCompareProvider.notifier).remove(id),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _HighlightsCard(items: items, best: best),
          ),
        ],
      );
    });
  }
}

class _EmptyCompare extends StatelessWidget {
  const _EmptyCompare();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.compare_rounded,
                size: 52, color: AppColors.textSecondary),
            SizedBox(height: 12),
            Text('Nothing to compare yet',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text(
              'Tap Compare on up to four property cards. Buy and rent '
              'listings cannot be compared together.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareCarousel extends StatefulWidget {
  const _CompareCarousel({
    super.key,
    required this.items,
    required this.best,
    required this.fraction,
    required this.height,
    required this.initialIndex,
    required this.onPageChanged,
    required this.onRemove,
  });

  final List<ListingSummary> items;
  final _Best best;
  final double fraction;
  final double height;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<String> onRemove;

  @override
  State<_CompareCarousel> createState() => _CompareCarouselState();
}

class _CompareCarouselState extends State<_CompareCarousel> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialIndex.clamp(0, widget.items.length - 1);
    _controller =
        PageController(viewportFraction: widget.fraction, initialPage: _page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int i) => _controller.animateToPage(
        i,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return Column(
      children: [
        // Thumbnail strip: tap one and its card slides into view.
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final selected = i == _page;
              final item = items[i];
              return Semantics(
                button: true,
                selected: selected,
                label: 'Show ${item.title}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _go(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 150,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color:
                          selected ? AppColors.greenLight : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            selected ? AppColors.royalBlue : AppColors.border,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: PropertyImage(
                              source: item.imageAsset,
                              icon: item.category.icon,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.w700),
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
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: items.length,
            onPageChanged: (i) {
              setState(() => _page = i);
              widget.onPageChanged(i);
            },
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: _CompareCard(
                item: items[i],
                badges: widget.best.badgesFor(items[i].id),
                onRemove: () => widget.onRemove(items[i].id),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 7,
                width: i == _page ? 22 : 7,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.royalBlue : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CompareCard extends StatelessWidget {
  const _CompareCard({
    required this.item,
    required this.badges,
    required this.onRemove,
  });

  final ListingSummary item;
  final List<String> badges;
  final VoidCallback onRemove;

  static const _dash = '—';

  @override
  Widget build(BuildContext context) {
    final rate = item.ratePerSqFt > 0
        ? '${formatRupees(item.ratePerSqFt)}${item.isRent ? '/mo' : ''} per sq.ft'
        : _dash;
    final area =
        item.areaSqFt > 0 ? '${item.areaSqFt.toStringAsFixed(0)} sq.ft' : _dash;

    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Stack(
            children: [
              SizedBox(
                height: 165,
                width: double.infinity,
                child: PropertyImage(
                  source: item.imageAsset,
                  icon: item.category.icon,
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Wrap(spacing: 6, children: [
                  _pill(item.isRent ? 'Rent' : 'Buy', AppColors.royalBlue),
                  if (item.verified) _pill('Verified', AppColors.green),
                ]),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton.filledTonal(
                  tooltip: 'Remove from comparison',
                  onPressed: onRemove,
                  style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: .9)),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.place_outlined,
                        size: 15, color: AppColors.textSecondary),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        item.locality.isEmpty ? _dash : item.locality,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    item.priceTextFull,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.royalBlueDark),
                  ),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final b in badges) _badge(b),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  _row('Category', item.category.label.replaceAll('\n', ' ')),
                  _row('Built-up / plot area', area),
                  _row('Price per sq.ft', rate),
                  const Divider(height: 22),
                  _marketBlock(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () =>
                    context.push(AppRoutes.propertyDetailsPath(item.id)),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('View details'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marketBlock() {
    if (!item.hasMarketPrice) {
      return const Text(
        'Market estimate not available for this property.',
        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
      );
    }
    final market = item.marketPrice!;
    final gap = (item.askingPrice - market) / market * 100;
    late final String text;
    late final Color color;
    if (gap.abs() < 3) {
      text = 'In line with the estimate';
      color = AppColors.textSecondary;
    } else if (gap < 0) {
      text = '${gap.abs().round()}% below estimate';
      color = AppColors.green;
    } else {
      text = '${gap.round()}% above estimate';
      color = AppColors.warning;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row('Market estimate', formatRupees(market)),
        _row('Estimate confidence', item.marketConfidence ?? _dash),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(text,
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 12.5, color: color)),
        ),
        const SizedBox(height: 4),
        const Text(
          'AI estimate for this property only, not a locality average.',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.textSecondary)),
            ),
            Expanded(
              flex: 6,
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _pill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800)),
      );

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.copperLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.emoji_events_rounded,
              size: 13, color: AppColors.copper),
          const SizedBox(width: 4),
          Text(text,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
        ]),
      );
}

class _Best {
  _Best(List<ListingSummary> items) {
    price = _pick(items, (e) => e.askingPrice > 0 ? e.askingPrice * 1.0 : null);
    rate = _pick(items, (e) => e.ratePerSqFt > 0 ? e.ratePerSqFt * 1.0 : null);
    area =
        _pick(items, (e) => e.areaSqFt > 0 ? e.areaSqFt : null, lowest: false);
    market = _pick(
        items,
        (e) => e.hasMarketPrice && e.askingPrice > 0
            ? (e.askingPrice - e.marketPrice!) / e.marketPrice! * 100
            : null);
  }

  String? price;
  String? rate;
  String? area;
  String? market;

  static String? _pick(
    List<ListingSummary> items,
    double? Function(ListingSummary) value, {
    bool lowest = true,
  }) {
    final c = <MapEntry<String, double>>[];
    for (final e in items) {
      final v = value(e);
      if (v != null) c.add(MapEntry(e.id, v));
    }
    if (c.length < 2) return null;
    c.sort((a, b) =>
        lowest ? a.value.compareTo(b.value) : b.value.compareTo(a.value));
    return c[0].value == c[1].value ? null : c.first.key;
  }

  List<String> badgesFor(String id) => [
        if (price == id) 'Lowest price',
        if (rate == id) 'Lowest price / sq.ft',
        if (area == id) 'Largest area',
        if (market == id) 'Best vs market',
      ];
}

class _HighlightsCard extends StatelessWidget {
  const _HighlightsCard({required this.items, required this.best});

  final List<ListingSummary> items;
  final _Best best;

  String _title(String id) => items.firstWhere((e) => e.id == id).title;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String?)>[
      (Icons.sell_outlined, 'Lowest price', best.price),
      (Icons.straighten_rounded, 'Lowest price per sq.ft', best.rate),
      (Icons.square_foot_rounded, 'Largest area', best.area),
      (
        Icons.trending_down_rounded,
        'Best against market estimate',
        best.market
      ),
    ].where((r) => r.$3 != null).toList();

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick comparison',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            if (items.length < 2)
              const Text(
                'Add at least one more property to see which is cheapest, '
                'largest and best value.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else if (rows.isEmpty)
              const Text(
                'There is not enough price or area data to pick a winner.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(r.$1, size: 18, color: AppColors.royalBlueDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '${r.$2}: ',
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                          TextSpan(
                              text: _title(r.$3!),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ])),
                      ),
                    ],
                  ),
                ),
            if (items.length < 4) ...[
              const SizedBox(height: 8),
              const Text(
                'You can add up to 4 properties of the same type (Buy or Rent).',
                style:
                    TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
