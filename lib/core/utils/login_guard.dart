import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import '../auth/guest_access.dart';

bool ensureLoggedIn(BuildContext context, WidgetRef ref, {String action = 'continue'}) {
  if (ref.read(authProvider).isLoggedIn) return true;
  requireUserLogin(context, action: action);
  return false;
}
