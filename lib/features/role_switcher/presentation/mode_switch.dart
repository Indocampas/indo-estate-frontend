import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/app_session_store.dart';
import '../data/app_mode_provider.dart';

Future<void> switchAppMode(
    BuildContext context, WidgetRef ref, AppMode mode) async {
  ref.read(appModeProvider.notifier).setMode(mode);
  await AppSessionStore.saveRole(mode == AppMode.seller ? 'seller' : 'buyer');
  if (context.mounted) {
    context.go(
        mode == AppMode.seller ? AppRoutes.sellerHome : AppRoutes.buyerHome);
  }
}

Future<void> showSwitchModeDialog(BuildContext hostContext, WidgetRef ref) {
  final current = ref.read(appModeProvider) ?? AppMode.buyer;
  var selected = current;

  return showDialog<void>(
    context: hostContext,
    builder: (dialogContext) => StatefulBuilder(
      builder: (_, setState) {
        Widget option(AppMode mode, String title, String subtitle,
            IconData icon, Color color) {
          final isSelected = selected == mode;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: isSelected ? AppColors.greenLight : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                    color: isSelected ? AppColors.royalBlue : AppColors.border,
                    width: isSelected ? 2 : 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => selected = mode),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(13)),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(subtitle,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.royalBlue),
                  ]),
                ),
              ),
            ),
          );
        }

        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(children: [
            const Expanded(
              child: Text('Switch Working Mode',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(AppMode.buyer, 'Buyer Mode', 'Explore & buy properties',
                  Icons.shopping_cart_outlined, AppColors.royalBlue),
              option(AppMode.seller, 'Seller Mode', 'List & manage properties',
                  Icons.storefront_rounded, AppColors.copper),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (selected != current) {
                    switchAppMode(hostContext, ref, selected);
                  }
                },
                child: const Text('Switch Mode'),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class ModeSwitch extends ConsumerWidget {
  const ModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider) ?? AppMode.buyer;
    final label = mode == AppMode.seller ? 'Seller Mode' : 'Buyer Mode';

    return Center(
      child: Material(
        color: AppColors.royalBlue,
        borderRadius: BorderRadius.circular(30),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showSwitchModeDialog(context, ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
