// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/widgets/step_indicator.dart';
// import '../data/property_draft_provider.dart';
// import '../models/property_category.dart';
//
// class AddPropertyScreen extends ConsumerStatefulWidget {
//   const AddPropertyScreen({super.key});
//
//   @override
//   ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
// }
//
// class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
//   static const _totalSteps = 4;
//   static const _currentStep = 1;
//
//   PropertyCategory? _selected;
//
//   @override
//   Widget build(BuildContext context) {
//     final textTheme = Theme.of(context).textTheme;
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//         title: const Text(
//           'Add Property',
//           style: TextStyle(fontWeight: FontWeight.w700),
//         ),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const StepIndicator(total: _totalSteps, current: _currentStep),
//               const SizedBox(height: 24),
//               Text(
//                 'Property Type',
//                 style: textTheme.titleMedium?.copyWith(fontSize: 18),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 'Select the category that best describes your property.',
//                 style: textTheme.bodySmall,
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: GridView.count(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 14,
//                   crossAxisSpacing: 14,
//                   childAspectRatio: 1.15,
//                   children: PropertyCategory.values
//                       .map(
//                         (c) => _CategoryCard(
//                           category: c,
//                           selected: _selected == c,
//                           onTap: () => setState(() => _selected = c),
//                         ),
//                       )
//                       .toList(),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               PrimaryButton(
//                 label: 'Next',
//                 onPressed: _selected == null
//                     ? null
//                     : () {
//                         ref
//                             .read(propertyDraftProvider.notifier)
//                             .setCategory(_selected!);
//                         context.push(AppRoutes.captureMeasure);
//                       },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _CategoryCard extends StatelessWidget {
//   const _CategoryCard({
//     required this.category,
//     required this.selected,
//     required this.onTap,
//   });
//
//   final PropertyCategory category;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 160),
//         decoration: BoxDecoration(
//           color: selected ? AppColors.skyBlue : AppColors.background,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: selected ? AppColors.royalBlue : AppColors.border,
//             width: selected ? 2 : 1,
//           ),
//         ),
//         child: Stack(
//           children: [
//             Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(category.icon, size: 40, color: AppColors.royalBlue),
//                   const SizedBox(height: 8),
//                   Text(
//                     category.label,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 13,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (selected)
//               const Positioned(
//                 top: 8,
//                 right: 8,
//                 child: Icon(
//                   Icons.check_circle_rounded,
//                   color: AppColors.royalBlue,
//                   size: 22,
//                 ),
//               ),
//           ],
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
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_indicator.dart';
import '../data/property_draft_provider.dart';
import '../models/listing_type.dart';
import '../models/property_category.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
  static const _totalSteps = 4;
  static const _currentStep = 1;

  PropertyCategory? _selected;
  ListingType _type = ListingType.sale;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Add Property',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepIndicator(total: _totalSteps, current: _currentStep),
              const SizedBox(height: 24),
              Text(
                'Listing For',
                style: textTheme.titleMedium?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                'Do you want to sell this property or give it on rent?',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ListingType>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ListingType.sale,
                      icon: Icon(Icons.sell_outlined),
                      label: Text('For Sale'),
                    ),
                    ButtonSegment(
                      value: ListingType.rent,
                      icon: Icon(Icons.key_rounded),
                      label: Text('For Rent'),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (v) => setState(() => _type = v.first),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Property Type',
                style: textTheme.titleMedium?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 4),
              Text(
                'Select the category that best describes your property.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.15,
                  children: PropertyCategory.values
                      .map(
                        (c) => _CategoryCard(
                      category: c,
                      selected: _selected == c,
                      onTap: () => setState(() => _selected = c),
                    ),
                  )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Next',
                onPressed: _selected == null
                    ? null
                    : () {
                  ref
                      .read(propertyDraftProvider.notifier)
                      .setListingType(_type);
                  ref
                      .read(propertyDraftProvider.notifier)
                      .setCategory(_selected!);
                  context.push(AppRoutes.captureMeasure);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final PropertyCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? AppColors.skyBlue : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.royalBlue : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(category.icon, size: 40, color: AppColors.royalBlue),
                  const SizedBox(height: 8),
                  Text(
                    category.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.royalBlue,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

