// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/authentication/data/auth_repository.dart';
//
// class SellerSummary {
//   const SellerSummary({
//     this.listings = 0,
//     this.published = 0,
//     this.inReview = 0,
//     this.views = 0,
//     this.enquiries = 0,
//     this.visits = 0,
//     this.offers = 0,
//   });
//
//   final int listings, published, inReview, views, enquiries, visits, offers;
//
//   factory SellerSummary.fromJson(Map<String, dynamic> j) {
//     int n(String k) => (j[k] as num?)?.toInt() ?? 0;
//     return SellerSummary(
//       listings: n('listings'),
//       published: n('published'),
//       inReview: n('inReview'),
//       views: n('views'),
//       enquiries: n('enquiries'),
//       visits: n('visits'),
//       offers: n('offers'),
//     );
//   }
// }
//
// class SellerActivity {
//   const SellerActivity({
//     required this.id,
//     required this.kind,
//     required this.propertyTitle,
//     required this.buyerName,
//     required this.message,
//     required this.status,
//     required this.createdAt,
//     this.amount,
//     this.requestedDate,
//   });
//
//   final String id, kind, propertyTitle, buyerName, message, status;
//   final DateTime? createdAt;
//   final int? amount;
//   final String? requestedDate;
//
//   factory SellerActivity.fromJson(Map<String, dynamic> j) => SellerActivity(
//         id: (j['id'] ?? '').toString(),
//         kind: (j['kind'] ?? '').toString(),
//         propertyTitle: (j['propertyTitle'] ?? '').toString(),
//         buyerName: (j['buyerName'] ?? 'A buyer').toString(),
//         message: (j['message'] ?? '').toString(),
//         status: (j['status'] ?? '').toString(),
//         createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()),
//         amount: (j['amount'] as num?)?.toInt(),
//         requestedDate: j['requestedDate']?.toString(),
//       );
//
//   String get timeAgo {
//     final c = createdAt;
//     if (c == null) return 'Recently';
//     final d = DateTime.now().difference(c.toLocal());
//     if (d.inMinutes < 1) return 'Just now';
//     if (d.inHours < 1) return '${d.inMinutes}m ago';
//     if (d.inDays < 1) return '${d.inHours}h ago';
//     return '${d.inDays}d ago';
//   }
// }
//
// final sellerSummaryProvider = FutureProvider<SellerSummary>((ref) async {
//   final json =
//       await ref.watch(apiClientProvider).getJson('/api/v1/seller/summary');
//   return SellerSummary.fromJson(json);
// });
//
// final sellerActivityProvider =
//     FutureProvider<List<SellerActivity>>((ref) async {
//   final rows =
//       await ref.watch(apiClientProvider).getListJson('/api/v1/seller/activity');
//   return rows.map(SellerActivity.fromJson).toList(growable: false);
// });
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/authentication/data/auth_repository.dart';

class SellerSummary {
  const SellerSummary({
    this.listings = 0,
    this.published = 0,
    this.inReview = 0,
    this.views = 0,
  });

  final int listings, published, inReview, views;

  factory SellerSummary.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return SellerSummary(
      listings: n('listings'),
      published: n('published'),
      inReview: n('inReview'),
      views: n('views'),
    );
  }
}

final sellerSummaryProvider = FutureProvider<SellerSummary>((ref) async {
  final json =
      await ref.watch(apiClientProvider).getJson('/api/v1/seller/summary');
  return SellerSummary.fromJson(json);
});
