import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../role_switcher/data/app_mode_provider.dart';

class FinalScreenArgs {
  const FinalScreenArgs({
    this.title = 'Thank You!',
    this.message = 'Your journey with Indo Campas Real Estate continues...',
    this.buttonLabel = 'Explore More',
  });

  final String title;
  final String message;
  final String buttonLabel;
}

class FinalScreen extends ConsumerWidget {
  const FinalScreen({super.key, this.args = const FinalScreenArgs()});

  final FinalScreenArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isSeller = ref.watch(appModeProvider) == AppMode.seller;

    void goHome() {
      context.go(
        isSeller ? AppRoutes.sellerHome : AppRoutes.buyerHome,
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        const Center(
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 100,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          args.title,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          args.message,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 28),
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.skyBlue,
                                Color(0xFFBFE3B8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.home_work_rounded,
                              size: 72,
                              color: AppColors.royalBlue,
                            ),
                          ),
                        ),
                        const Spacer(),
                        PrimaryButton(
                          label: args.buttonLabel,
                          onPressed: goHome,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
