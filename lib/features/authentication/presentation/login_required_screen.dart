import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';

class LoginRequiredScreen extends StatelessWidget {
  const LoginRequiredScreen({super.key, this.feature});

  final String? feature;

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
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                    color: AppColors.skyBlue, shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline_rounded,
                    size: 48, color: AppColors.royalBlue),
              ),
              const SizedBox(height: 24),
              Text('Login Required',
                  textAlign: TextAlign.center, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                feature == null || feature!.isEmpty
                    ? 'Please log in to continue.'
                    : 'Please log in to use "$feature". You will return to where you were.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Login',
                onPressed: () => context.go(AppRoutes.login),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.signUp),
                child: const Text('Create Account'),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Keep Browsing'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
