class ValuationResult {
  const ValuationResult({
    required this.estimatedMarketValue,
    required this.rangeLow,
    required this.rangeHigh,
    required this.ratePerSqFt,
    required this.dataQuality,
    required this.methodology,
    required this.valuedOn,
    required this.isSample,
    this.guidelineValue,
  });

  final int estimatedMarketValue;
  final int rangeLow;
  final int rangeHigh;
  final int ratePerSqFt;

  final int? guidelineValue;

  final String dataQuality;
  final String methodology;
  final DateTime valuedOn;

  final bool isSample;
}
