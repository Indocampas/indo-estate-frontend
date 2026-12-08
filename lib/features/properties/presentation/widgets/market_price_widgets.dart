import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/number_format.dart';
import '../../models/listing_summary.dart';
import '../../models/price_verdict.dart';

enum MarketViewer { buyer, seller, admin }

class PriceVerdictPill extends StatelessWidget {
  const PriceVerdictPill({super.key, required this.gap});

  final double? gap;

  @override
  Widget build(BuildContext context) {
    final verdict = verdictForGap(gap);
    if (verdict == PriceVerdict.unknown) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: verdict.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        gapLabel(gap),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: verdict.color,
        ),
      ),
    );
  }
}

class MarketPriceLine extends StatelessWidget {
  const MarketPriceLine({super.key, required this.listing});

  final ListingSummary listing;

  @override
  Widget build(BuildContext context) {
    if (!listing.hasMarketPrice) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded,
                size: 14, color: AppColors.royalBlue),
            const SizedBox(width: 4),
            Text(
              'AI price ${formatRupeesShort(listing.marketPrice!)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        PriceVerdictPill(gap: listing.priceVsMarketPercent),
      ],
    );
  }
}

class MarketPriceCard extends StatelessWidget {
  const MarketPriceCard({
    super.key,
    required this.askingPrice,
    required this.areaSqFt,
    required this.marketPrice,
    this.rangeLow,
    this.rangeHigh,
    this.comparables,
    this.confidence,
    this.viewer = MarketViewer.buyer,
  });

  factory MarketPriceCard.forListing(ListingSummary l, {Key? key}) {
    return MarketPriceCard(
      key: key,
      askingPrice: l.askingPrice,
      areaSqFt: l.areaSqFt,
      marketPrice: l.marketPrice ?? 0,
      rangeLow: l.marketRangeLow,
      rangeHigh: l.marketRangeHigh,
      comparables: l.marketComparables,
      confidence: l.marketConfidence,
    );
  }

  final int askingPrice;
  final double areaSqFt;
  final int marketPrice;
  final int? rangeLow;
  final int? rangeHigh;
  final int? comparables;
  final String? confidence;
  final MarketViewer viewer;

  String _advice(PriceVerdict verdict) {
    switch (viewer) {
      case MarketViewer.buyer:
        return switch (verdict) {
          PriceVerdict.belowMarket =>
            'Priced below similar properties. Worth an enquiry.',
          PriceVerdict.aboveMarket =>
            'Priced above similar properties. You may be able to negotiate.',
          PriceVerdict.fairPrice => 'Priced in line with similar properties.',
          PriceVerdict.unknown => '',
        };
      case MarketViewer.seller:
        return switch (verdict) {
          PriceVerdict.belowMarket =>
            'Your price is below the AI market price, so buyers will like it. You could ask a little more.',
          PriceVerdict.aboveMarket =>
            'Buyers compare prices. Yours is above the AI market price, so consider lowering it to get more enquiries.',
          PriceVerdict.fairPrice =>
            'Your asking price is in line with the market.',
          PriceVerdict.unknown =>
            'Set your asking price to see how it compares.',
        };
      case MarketViewer.admin:
        return switch (verdict) {
          PriceVerdict.belowMarket =>
            'Seller price is below market. Check it was not entered by mistake.',
          PriceVerdict.aboveMarket =>
            'Seller price is above market. You may want to discuss it with the seller.',
          PriceVerdict.fairPrice => 'Seller price is in line with the market.',
          PriceVerdict.unknown => '',
        };
    }
  }

  String get _basis {
    final n = comparables ?? 0;
    if (n == 0) {
      return 'No similar listings yet, so this uses a basic sample rate.';
    }
    final level =
        (confidence ?? '').isEmpty ? '' : ' (${confidence!} confidence)';
    return 'Based on $n similar listing${n == 1 ? '' : 's'}$level. '
        'This is an estimate from asking prices, not an official valuation.';
  }

  @override
  Widget build(BuildContext context) {
    final gap = priceGapPercent(askingPrice, marketPrice);
    final verdict = verdictForGap(gap);
    final marketRate = areaSqFt > 0 ? (marketPrice / areaSqFt).round() : 0;
    final askRate =
        areaSqFt > 0 && askingPrice > 0 ? (askingPrice / areaSqFt).round() : 0;
    final advice = _advice(verdict);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 18, color: AppColors.royalBlue),
              const SizedBox(width: 6),
              const Text('AI Market Price',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const Spacer(),
              PriceVerdictPill(gap: gap),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatRupees(marketPrice),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          if (marketRate > 0)
            Text(
              '${formatRupees(marketRate)}/Sq.Ft for ${formatArea(areaSqFt)} Sq.Ft',
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          if (rangeLow != null && rangeHigh != null && rangeHigh! > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Likely range ${formatRupeesShort(rangeLow!)} - ${formatRupeesShort(rangeHigh!)}',
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
          const Divider(height: 22),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: viewer == MarketViewer.seller
                      ? 'Your asking price'
                      : 'Seller\'s asking price',
                  value: askingPrice > 0 ? formatRupees(askingPrice) : '-',
                  sub: askRate > 0 ? '${formatRupees(askRate)}/Sq.Ft' : null,
                ),
              ),
              if (gap != null)
                Expanded(
                  child: _Stat(
                    label: 'Difference',
                    value:
                        '${gap > 0 ? '+' : '-'}${formatRupeesShort((askingPrice - marketPrice).abs())}',
                    sub: gapLabel(gap),
                    valueColor: verdict.color,
                  ),
                ),
            ],
          ),
          if (advice.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(advice,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, height: 1.4)),
          ],
          const SizedBox(height: 8),
          Text(_basis,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary, height: 1.4)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.sub,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? sub;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: valueColor)),
        if (sub != null)
          Text(sub!,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
