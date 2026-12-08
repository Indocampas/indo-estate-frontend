// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../app/theme/app_colors.dart';
// import '../../../../core/utils/number_format.dart';
// import '../data/seller_dashboard_provider.dart';
//
// class SellerActivityScreen extends ConsumerWidget {
//   const SellerActivityScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final async = ref.watch(sellerActivityProvider);
//     return DefaultTabController(
//       length: 3,
//       child: Scaffold(
//         backgroundColor: AppColors.background,
//         appBar: AppBar(
//           title: const Text('Enquiries & Offers'),
//           bottom: const TabBar(tabs: [
//             Tab(text: 'Enquiries'),
//             Tab(text: 'Visits'),
//             Tab(text: 'Offers'),
//           ]),
//         ),
//         body: async.when(
//           loading: () => const Center(child: CircularProgressIndicator()),
//           error: (e, _) => Center(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Column(mainAxisSize: MainAxisSize.min, children: [
//                 Text('Could not load activity: $e',
//                     textAlign: TextAlign.center),
//                 const SizedBox(height: 10),
//                 OutlinedButton(
//                     onPressed: () => ref.invalidate(sellerActivityProvider),
//                     child: const Text('Retry')),
//               ]),
//             ),
//           ),
//           data: (all) => TabBarView(children: [
//             _List(
//                 items: all.where((a) => a.kind == 'ENQUIRY').toList(),
//                 empty: 'No enquiries yet.'),
//             _List(
//                 items: all.where((a) => a.kind == 'SITE_VISIT').toList(),
//                 empty: 'No site visit requests yet.'),
//             _List(
//                 items: all.where((a) => a.kind == 'PURCHASE').toList(),
//                 empty: 'No offers yet.'),
//           ]),
//         ),
//       ),
//     );
//   }
// }
//
// class _List extends ConsumerWidget {
//   const _List({required this.items, required this.empty});
//
//   final List<SellerActivity> items;
//   final String empty;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) => RefreshIndicator(
//         onRefresh: () async {
//           ref.invalidate(sellerActivityProvider);
//           await ref
//               .read(sellerActivityProvider.future)
//               .catchError((_) => <SellerActivity>[]);
//         },
//         child: items.isEmpty
//             ? ListView(children: [
//                 const SizedBox(height: 120),
//                 Center(
//                     child: Text(empty,
//                         style:
//                             const TextStyle(color: AppColors.textSecondary))),
//               ])
//             : ListView.separated(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(16),
//                 itemCount: items.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 10),
//                 itemBuilder: (_, i) => _Tile(a: items[i]),
//               ),
//       );
// }
//
// class _Tile extends StatelessWidget {
//   const _Tile({required this.a});
//
//   final SellerActivity a;
//
//   @override
//   Widget build(BuildContext context) {
//     final detail = switch (a.kind) {
//       'PURCHASE' =>
//         a.amount == null ? 'Offer' : 'Offer: ${formatRupeesShort(a.amount!)}',
//       'SITE_VISIT' =>
//         a.requestedDate == null ? 'Site visit' : 'Visit on ${a.requestedDate}',
//       _ => a.message,
//     };
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         Row(children: [
//           Expanded(
//             child: Text(a.buyerName,
//                 style:
//                     const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
//           ),
//           Text(a.timeAgo,
//               style: const TextStyle(
//                   fontSize: 11, color: AppColors.textSecondary)),
//         ]),
//         const SizedBox(height: 2),
//         Text(a.propertyTitle,
//             style: const TextStyle(
//                 color: AppColors.royalBlue, fontWeight: FontWeight.w700)),
//         if (detail.isNotEmpty) ...[
//           const SizedBox(height: 6),
//           Text(detail),
//         ],
//         const SizedBox(height: 8),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//           decoration: BoxDecoration(
//             color: AppColors.copper.withValues(alpha: .15),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Text(a.status.replaceAll('_', ' '),
//               style:
//                   const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
//         ),
//       ]),
//     );
//   }
// }
