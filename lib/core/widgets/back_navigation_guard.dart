import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

Future<bool> confirmExitApp(BuildContext context) async {
  final exit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.exit_to_app_rounded, size: 30),
      title: const Text('Exit app?'),
      content: const Text('Do you want to close the Indo Estate app?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('No'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Yes, exit'),
        ),
      ],
    ),
  );
  return exit == true;
}

class BackNavigationGuard extends StatelessWidget {
  const BackNavigationGuard({
    super.key,
    required this.child,
    this.onBack,
    this.fallbackRoute,
  });

  final Widget child;
  final bool Function()? onBack;
  final String? fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (onBack != null && onBack!()) return;

        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop();
          return;
        }
        if (fallbackRoute != null) {
          router.go(fallbackRoute!);
          return;
        }
        if (await confirmExitApp(context)) {
          await SystemNavigator.pop();
        }
      },
      child: child,
    );
  }
}
