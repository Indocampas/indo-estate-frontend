import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/app_router.dart';

Future<bool> requireUserLogin(
    BuildContext context, {
      required String action,
    }) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Login Required'),
      content: Text(
        'You are currently using Guest Mode. '
            'You cannot $action in Guest Mode. '
            'Please sign in to continue.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Sign In'),
        ),
      ],
    ),
  );

  if (result == true && context.mounted) {
    context.go(AppRoutes.login);
  }

  return result == true;
}
