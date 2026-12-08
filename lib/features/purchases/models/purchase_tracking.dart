enum PurchaseStage {
  enquirySent('ENQUIRY_SENT', 'Enquiry Sent'),
  sellerContacted('SELLER_CONTACTED', 'Seller Contacted'),
  siteVisitScheduled('SITE_VISIT_SCHEDULED', 'Site Visit Scheduled'),
  siteVisitCompleted('SITE_VISIT_COMPLETED', 'Site Visit Completed'),
  offerSubmitted('OFFER_SUBMITTED', 'Offer Submitted'),
  offerAccepted('OFFER_ACCEPTED', 'Offer Accepted'),
  dueDiligence('DUE_DILIGENCE', 'Due Diligence'),
  agreementProcess('AGREEMENT_PROCESS', 'Agreement Process'),
  paymentProcess('PAYMENT_PROCESS', 'Payment Process'),
  registrationProcess('REGISTRATION_PROCESS', 'Registration Process'),
  purchaseCompleted('PURCHASE_COMPLETED', 'Purchase Completed');

  const PurchaseStage(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PurchaseStage fromApi(String? value) {
    final normalized = (value ?? '')
        .trim()
        .toUpperCase()
        .replaceAll(' ', '_')
        .replaceAll('-', '_');

    if (normalized == 'INITIATED') {
      return PurchaseStage.offerSubmitted;
    }

    return PurchaseStage.values.firstWhere(
      (stage) => stage.apiValue == normalized,
      orElse: () => PurchaseStage.enquirySent,
    );
  }

  static PurchaseStage? fromApiKey(String value) {
    final normalized =
        value.trim().toUpperCase().replaceAll(' ', '_').replaceAll('-', '_');

    if (normalized == 'INITIATED') {
      return PurchaseStage.offerSubmitted;
    }

    for (final stage in PurchaseStage.values) {
      if (stage.apiValue == normalized) return stage;
    }

    return null;
  }
}

class PurchaseTracking {
  const PurchaseTracking({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.amount,
    required this.currentStage,
    required this.dates,
    this.message,
  });

  final String id;
  final String propertyId;
  final String propertyTitle;
  final int? amount;
  final PurchaseStage currentStage;
  final Map<PurchaseStage, String> dates;
  final String? message;

  factory PurchaseTracking.fromJson(Map<String, dynamic> json) {
    final rawDates = json['stageDates'];
    final dates = <PurchaseStage, String>{};

    if (rawDates is Map) {
      for (final entry in rawDates.entries) {
        final stage = PurchaseStage.fromApiKey(entry.key.toString());
        final date = _formatDate(entry.value);

        if (stage != null && date != null) {
          dates[stage] = date;
        }
      }
    }

    final rawAmount = json['amount'];
    final amount =
        rawAmount == null ? null : int.tryParse(rawAmount.toString());

    return PurchaseTracking(
      id: (json['id'] ?? '').toString(),
      propertyId: (json['propertyId'] ?? '').toString(),
      propertyTitle:
          _clean(json['propertyTitle']) ?? 'Property details unavailable',
      amount: amount,
      currentStage: PurchaseStage.fromApi(
        json['status']?.toString(),
      ),
      dates: dates,
      message: _clean(json['message']),
    );
  }

  static String? _clean(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static String? _formatDate(dynamic value) {
    if (value == null) return null;

    final raw = value.toString().trim();
    if (raw.isEmpty) return null;

    final parsed = DateTime.tryParse(raw);

    if (parsed == null) return raw;

    final date = parsed.toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }
}
