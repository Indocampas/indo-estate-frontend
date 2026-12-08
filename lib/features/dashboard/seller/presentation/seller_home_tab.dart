// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../../app/router/app_router.dart';
// import '../../../../app/theme/app_colors.dart';
// import '../../../../core/widgets/home_header.dart';
// import '../../../../core/widgets/property_image.dart';
// import '../../../communication/presentation/home_communication.dart';
// import '../../../properties/data/property_api_repository.dart';
// import '../../../properties/models/seller_listing.dart';
// import '../data/seller_dashboard_provider.dart';
//
// class SellerHomeTab extends ConsumerWidget {
//   const SellerHomeTab(
//       {super.key, required this.onSelectTab, this.active = true});
//
//   final ValueChanged<int> onSelectTab;
//   final bool active;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final listingsAsync = ref.watch(mySellerListingsProvider);
//     final listings = listingsAsync.asData?.value ?? const <SellerListing>[];
//     final summary =
//         ref.watch(sellerSummaryProvider).valueOrNull ?? const SellerSummary();
//     final inReview = listings.where((l) => l.status.isPending).length;
//     Future<void> refresh() async {
//       ref.invalidate(mySellerListingsProvider);
//       ref.invalidate(sellerSummaryProvider);
//       await ref
//           .read(mySellerListingsProvider.future)
//           .catchError((_) => <SellerListing>[]);
//     }
//
//     final text = Theme.of(context).textTheme;
//
//     return Column(
//       children: [
//         const HomeHeader(subtitle: 'Manage your properties'),
//         Expanded(
//           child: RefreshIndicator(
//             onRefresh: refresh,
//             child: ListView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//               children: [
//                 Row(children: [
//                   _StatCard(
//                       icon: Icons.home_work_rounded,
//                       value: '${listings.length}',
//                       label: 'My Properties',
//                       color: AppColors.royalBlue),
//                   const SizedBox(width: 10),
//                   _StatCard(
//                       icon: Icons.hourglass_top_rounded,
//                       value: '$inReview',
//                       label: 'In Review',
//                       color: AppColors.copper),
//                   const SizedBox(width: 10),
//                   _StatCard(
//                       icon: Icons.visibility_rounded,
//                       value: _compact(summary.views),
//                       label: 'Views',
//                       color: const Color(0xFF3B5BDB)),
//                   const SizedBox(width: 10),
//                 ]),
//                 const SizedBox(height: 16),
//                 SizedBox(
//                   height: 54,
//                   child: ElevatedButton.icon(
//                     onPressed: () => context.push(AppRoutes.addProperty),
//                     icon: const Icon(Icons.add_rounded),
//                     label: const Text('Add New Property'),
//                   ),
//                 ),
//                 HomeCommunications(role: 'Seller', active: active),
//                 const SizedBox(height: 18),
//                 Text('Quick actions',
//                     style: text.titleMedium
//                         ?.copyWith(fontWeight: FontWeight.w900)),
//                 const SizedBox(height: 10),
//                 GridView.count(
//                   crossAxisCount: 2,
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   mainAxisSpacing: 12,
//                   crossAxisSpacing: 12,
//                   childAspectRatio: 1.55,
//                   children: [
//                     _ActionTile(
//                         icon: Icons.home_work_outlined,
//                         title: 'My Listings',
//                         color: AppColors.royalBlue,
//                         onTap: () => onSelectTab(1)),
//                     _ActionTile(
//                         icon: Icons.verified_outlined,
//                         title: 'Verification',
//                         color: const Color(0xFF3B5BDB),
//                         onTap: () => onSelectTab(1)),
//                     _ActionTile(
//                         icon: Icons.crop_free_rounded,
//                         title: 'Mark Boundary',
//                         color: const Color(0xFF9C36B5),
//                         onTap: () => context.push(AppRoutes.captureMeasure)),
//                     _ActionTile(
//                         icon: Icons.auto_graph_rounded,
//                         title: 'AI Valuation',
//                         color: AppColors.copper,
//                         onTap: () => context.push(AppRoutes.valuation)),
//                     _ActionTile(
//                         icon: Icons.notifications_none_rounded,
//                         title: 'Notifications',
//                         color: AppColors.error,
//                         onTap: () => context.push(AppRoutes.notifications)),
//                   ],
//                 ),
//                 const SizedBox(height: 22),
//                 Row(children: [
//                   Text('Recent listings',
//                       style: text.titleMedium
//                           ?.copyWith(fontWeight: FontWeight.w900)),
//                   const Spacer(),
//                   TextButton(
//                       onPressed: () => onSelectTab(1),
//                       child: const Text('See all')),
//                 ]),
//                 ...listings.take(3).map((l) => Padding(
//                       padding: const EdgeInsets.only(bottom: 10),
//                       child: _RecentListingCard(
//                         image: l.imageAsset ?? 'assets/images/villa.jpg',
//                         title: l.title,
//                         price: l.askingPrice == null
//                             ? 'Price not set'
//                             : '₹${_format(l.askingPrice!)}',
//                         status: l.status.label,
//                         statusColor: l.status.color,
//                       ),
//                     )),
//                 if (listings.isEmpty && !listingsAsync.isLoading)
//                   const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 16),
//                     child: Text('You have not added a property yet.',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(color: AppColors.textSecondary)),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   static String _compact(int v) =>
//       v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}K' : '$v';
//
//   static String _format(int value) => value >= 10000000
//       ? '${(value / 10000000).toStringAsFixed(2)} Cr'
//       : value >= 100000
//           ? '${(value / 100000).toStringAsFixed(2)} L'
//           : value.toString();
// }
//
// class _StatCard extends StatelessWidget {
//   const _StatCard({
//     required this.icon,
//     required this.value,
//     required this.label,
//     required this.color,
//   });
//
//   final IconData icon;
//   final String value, label;
//   final Color color;
//
//   @override
//   Widget build(BuildContext context) => Expanded(
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 14),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(18),
//             border: Border.all(color: AppColors.border),
//             boxShadow: [
//               BoxShadow(
//                 color: color.withValues(alpha: .08),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(children: [
//             Container(
//               width: 34,
//               height: 34,
//               decoration: BoxDecoration(
//                 color: color.withValues(alpha: .12),
//                 borderRadius: BorderRadius.circular(11),
//               ),
//               child: Icon(icon, size: 19, color: color),
//             ),
//             const SizedBox(height: 8),
//             Text(value,
//                 style: TextStyle(
//                     fontWeight: FontWeight.w900, fontSize: 22, color: color)),
//             const SizedBox(height: 2),
//             Text(label,
//                 style: const TextStyle(
//                     fontSize: 11, color: AppColors.textSecondary)),
//           ]),
//         ),
//       );
// }
//
// class _ActionTile extends StatelessWidget {
//   const _ActionTile({
//     required this.icon,
//     required this.title,
//     required this.color,
//     required this.onTap,
//   });
//
//   final IconData icon;
//   final String title;
//   final Color color;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//         color: Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(18),
//           side: const BorderSide(color: AppColors.border),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           onTap: onTap,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 44,
//                 height: 44,
//                 decoration: BoxDecoration(
//                   color: color.withValues(alpha: .12),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Icon(icon, size: 24, color: color),
//               ),
//               const SizedBox(height: 8),
//               Text(title,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.w800, fontSize: 13)),
//             ],
//           ),
//         ),
//       );
// }
//
// class _RecentListingCard extends StatelessWidget {
//   const _RecentListingCard({
//     required this.image,
//     required this.title,
//     required this.price,
//     required this.status,
//     required this.statusColor,
//   });
//
//   final String image, title, price, status;
//   final Color statusColor;
//
//   @override
//   Widget build(BuildContext context) => Container(
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Row(children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child: PropertyImage(
//                 source: image,
//                 fallbackAsset: 'assets/images/villa.jpg',
//                 width: 80,
//                 height: 70,
//                 fit: BoxFit.cover),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title,
//                     style: const TextStyle(fontWeight: FontWeight.w800)),
//                 const SizedBox(height: 4),
//                 Text(price,
//                     style: const TextStyle(
//                         color: AppColors.royalBlue,
//                         fontWeight: FontWeight.w800)),
//                 const SizedBox(height: 5),
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                   decoration: BoxDecoration(
//                     color: statusColor.withValues(alpha: .12),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(status,
//                       style: TextStyle(
//                           color: statusColor,
//                           fontSize: 10,
//                           fontWeight: FontWeight.w700)),
//                 ),
//               ],
//             ),
//           ),
//         ]),
//       );
// }
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/home_header.dart';
import '../../../../core/widgets/property_image.dart';
import '../../../communication/presentation/home_communication.dart';
import '../../../properties/data/property_api_repository.dart';
import '../../../properties/models/seller_listing.dart';
import '../data/seller_dashboard_provider.dart';

class SellerHomeTab extends ConsumerWidget {
  const SellerHomeTab(
      {super.key, required this.onSelectTab, this.active = true});

  final ValueChanged<int> onSelectTab;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(mySellerListingsProvider);
    final listings = listingsAsync.asData?.value ?? const <SellerListing>[];
    final summary =
        ref.watch(sellerSummaryProvider).valueOrNull ?? const SellerSummary();
    final inReview = listings.where((l) => l.status.isPending).length;
    Future<void> refresh() async {
      ref.invalidate(mySellerListingsProvider);
      ref.invalidate(sellerSummaryProvider);
      await ref
          .read(mySellerListingsProvider.future)
          .catchError((_) => <SellerListing>[]);
    }

    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        const HomeHeader(subtitle: 'Manage your properties'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Row(children: [
                  _StatCard(
                      icon: Icons.home_work_rounded,
                      value: '${listings.length}',
                      label: 'My Properties',
                      color: AppColors.royalBlue),
                  const SizedBox(width: 10),
                  _StatCard(
                      icon: Icons.hourglass_top_rounded,
                      value: '$inReview',
                      label: 'In Review',
                      color: AppColors.copper),
                  const SizedBox(width: 10),
                  _StatCard(
                      icon: Icons.visibility_rounded,
                      value: _compact(summary.views),
                      label: 'Views',
                      color: const Color(0xFF3B5BDB)),
                ]),
                const SizedBox(height: 16),
                _AddHero(
                  live: summary.published,
                  total: listings.length,
                  onAdd: () => context.push(AppRoutes.addProperty),
                ),
                const SizedBox(height: 4),
                HomeCommunications(role: 'Seller', active: active),
                const SizedBox(height: 18),
                Text('Quick actions',
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.0,
                  children: [
                    _ActionTile(
                        icon: Icons.home_work_outlined,
                        title: 'My Listings',
                        color: AppColors.royalBlue,
                        onTap: () => onSelectTab(1)),
                    _ActionTile(
                        icon: Icons.verified_outlined,
                        title: 'Verification',
                        color: const Color(0xFF3B5BDB),
                        onTap: () => onSelectTab(1)),
                    _ActionTile(
                        icon: Icons.crop_free_rounded,
                        title: 'Mark Boundary',
                        color: const Color(0xFF9C36B5),
                        onTap: () => context.push(AppRoutes.captureMeasure)),
                    _ActionTile(
                        icon: Icons.auto_graph_rounded,
                        title: 'AI Valuation',
                        color: AppColors.copper,
                        onTap: () => context.push(AppRoutes.valuation)),
                    _ActionTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notifications',
                        color: AppColors.error,
                        onTap: () => context.push(AppRoutes.notifications)),
                    _ActionTile(
                        icon: Icons.account_balance_outlined,
                        title: 'Loan Support',
                        color: const Color(0xFF00897B),
                        onTap: () => context.push(AppRoutes.loanSupport)),
                  ],
                ),
                const SizedBox(height: 22),
                Row(children: [
                  Text('Recent listings',
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const Spacer(),
                  TextButton(
                      onPressed: () => onSelectTab(1),
                      child: const Text('See all')),
                ]),
                ...listings.take(3).map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _RecentListingCard(
                        image: l.imageAsset ?? 'assets/images/villa.jpg',
                        title: l.title,
                        price: l.askingPrice == null
                            ? 'Price not set'
                            : '₹${_format(l.askingPrice!)}',
                        status: l.status.label,
                        statusColor: l.status.color,
                      ),
                    )),
                if (listings.isEmpty && !listingsAsync.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('You have not added a property yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _compact(int v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}K' : '$v';

  static String _format(int value) => value >= 10000000
      ? '${(value / 10000000).toStringAsFixed(2)} Cr'
      : value >= 100000
          ? '${(value / 100000).toStringAsFixed(2)} L'
          : value.toString();
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: color),
            ),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 22, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ]),
        ),
      );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 24, color: color),
              ),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

class _RecentListingCard extends StatelessWidget {
  const _RecentListingCard({
    required this.image,
    required this.title,
    required this.price,
    required this.status,
    required this.statusColor,
  });

  final String image, title, price, status;
  final Color statusColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PropertyImage(
                source: image,
                fallbackAsset: 'assets/images/villa.jpg',
                width: 80,
                height: 70,
                fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(price,
                    style: const TextStyle(
                        color: AppColors.royalBlue,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(status,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ]),
      );
}

class _AddHero extends StatelessWidget {
  const _AddHero(
      {required this.live, required this.total, required this.onAdd});

  final int live, total;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (live / total).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.royalBlueDark.withValues(alpha: .25),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Sell faster with verified listings',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16)),
        const SizedBox(height: 4),
        Text(
            total == 0
                ? 'Add your first property with photos and a GPS pin.'
                : '$live of $total properties are live for buyers',
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.royalBlueDark),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add New Property',
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ),
      ]),
    );
  }
}
