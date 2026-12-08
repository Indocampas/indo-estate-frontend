// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../data/property_draft_provider.dart';
//
// class PropertyPublishedScreen extends ConsumerWidget {
//   const PropertyPublishedScreen({super.key});
//
//   void _goDashboard(BuildContext context, WidgetRef ref) {
//     ref.read(propertyDraftProvider.notifier).reset();
//     context.go(AppRoutes.sellerHome);
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final draft = ref.watch(propertyDraftProvider);
//     final textTheme = Theme.of(context).textTheme;
//
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) _goDashboard(context, ref);
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.surface,
//         body: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const Spacer(),
//                 const Center(
//                   child: Icon(
//                     Icons.check_circle_rounded,
//                     size: 96,
//                     color: AppColors.green,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Text(
//                   'Your Property\nWas Submitted!',
//                   textAlign: TextAlign.center,
//                   style: textTheme.headlineSmall,
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Your listing is saved. Buyers can discover it after Admin verification and publication.',
//                   textAlign: TextAlign.center,
//                   style: textTheme.bodySmall,
//                 ),
//                 const SizedBox(height: 24),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.background,
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(color: AppColors.border),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.home_work_rounded,
//                         size: 44,
//                         color: AppColors.royalBlue,
//                       ),
//                       const SizedBox(width: 14),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               draft.category?.label.replaceAll('\n', ' ') ??
//                                   'Property',
//                               style: textTheme.titleMedium,
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               [
//                                 if (draft.areaSqFt != null)
//                                   '${formatArea(draft.areaSqFt!)} Sq.Ft',
//                                 if (draft.askingPrice != null)
//                                   'Asking ${formatRupeesShort(draft.askingPrice!)}',
//                                 if (draft.submittedPropertyId != null)
//                                   'ID ${draft.submittedPropertyId}',
//                               ].join('  •  '),
//                               style: textTheme.bodySmall,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Spacer(),
//                 PrimaryButton(
//                   label: 'Back to Dashboard',
//                   onPressed: () => _goDashboard(context, ref),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/property_draft_provider.dart';

class PropertyPublishedScreen extends ConsumerWidget {
  const PropertyPublishedScreen({super.key});

  void _goDashboard(BuildContext context, WidgetRef ref) {
    ref.read(propertyDraftProvider.notifier).reset();
    context.go(AppRoutes.sellerHome);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(propertyDraftProvider);
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goDashboard(context, ref);
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Center(
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 96,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Your Property\nIs Live!',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your listing is published. Buyers can find it now.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.home_work_rounded,
                        size: 44,
                        color: AppColors.royalBlue,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.category?.label.replaceAll('\n', ' ') ??
                                  'Property',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (draft.areaSqFt != null)
                                  '${formatArea(draft.areaSqFt!)} Sq.Ft',
                                if (draft.askingPrice != null)
                                  draft.listingType.isRent
                                      ? 'Rent ${formatRupees(draft.askingPrice!)}/month'
                                      : 'Asking ${formatRupeesShort(draft.askingPrice!)}',
                                if (draft.submittedPropertyId != null)
                                  'ID ${draft.submittedPropertyId}',
                              ].join('  •  '),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Back to Dashboard',
                  onPressed: () => _goDashboard(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
