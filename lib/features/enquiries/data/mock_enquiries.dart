import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enquiry.dart';

const _sampleEnquiries = [
    Enquiry(
      id: 'e1',
      buyerName: 'Priya Sharma',
      message: 'Interested in your land',
      timeAgo: '2h ago',
      responded: false,
    ),
    Enquiry(
      id: 'e2',
      buyerName: 'Arun Kumar',
      message: 'Can you share more details?',
      timeAgo: '3h ago',
      responded: false,
    ),
    Enquiry(
      id: 'e3',
      buyerName: 'Lakshmi Devi',
      message: 'Is the price negotiable?',
      timeAgo: '4h ago',
      responded: false,
    ),
    Enquiry(
      id: 'e4',
      buyerName: 'Karthik R',
      message: 'Thanks, I will visit on Sunday.',
      timeAgo: '1d ago',
      responded: true,
    ),
  ];

class EnquiriesNotifier extends Notifier<List<Enquiry>> {
  @override
  List<Enquiry> build() => _sampleEnquiries;

  void markResponded(String id) {
    state = [
      for (final e in state) e.id == id ? e.copyWith(responded: true) : e,
    ];
  }
}

final mockEnquiriesProvider =
    NotifierProvider<EnquiriesNotifier, List<Enquiry>>(EnquiriesNotifier.new);
