import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

enum PriceVerdict {
  belowMarket('Below market', AppColors.green),
  fairPrice('Fair price', AppColors.royalBlue),
  aboveMarket('Above market', Color(0xFFEF6C00)),
  unknown('', AppColors.textSecondary);

  const PriceVerdict(this.label, this.color);

  final String label;
  final Color color;
}

double? priceGapPercent(int asking, int? market) {
  if (market == null || market <= 0 || asking <= 0) return null;
  return (asking - market) / market * 100;
}

PriceVerdict verdictForGap(double? gap) {
  if (gap == null) return PriceVerdict.unknown;
  if (gap <= -5) return PriceVerdict.belowMarket;
  if (gap >= 5) return PriceVerdict.aboveMarket;
  return PriceVerdict.fairPrice;
}

String gapLabel(double? gap) {
  final verdict = verdictForGap(gap);
  if (gap == null) return '';
  if (verdict == PriceVerdict.fairPrice) return 'Fair price';
  final pct = gap.abs().round();
  return '$pct% ${gap < 0 ? 'below' : 'above'} market';
}
