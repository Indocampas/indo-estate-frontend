import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_models.dart';
import 'admin_data_provider.dart';

void registerUserForAdmin({
  required WidgetRef ref,
  required String name,
  required String email,
  required String phone,
  required String role,
}) {
  final users = ref.read(adminUsersProvider);

  final normalizedEmail = email.trim().toLowerCase();
  final normalizedPhone = phone.trim();

  final alreadyExists = users.any((user) =>
      user.email.trim().toLowerCase() == normalizedEmail ||
      user.phone.trim() == normalizedPhone);

  if (alreadyExists) return;

  final user = AdminUser(
    id: 'IC-U-${DateTime.now().millisecondsSinceEpoch}',
    name: name.trim(),
    email: normalizedEmail,
    phone: normalizedPhone,
    role: role,
    active: true,
  );

  ref.read(adminUsersProvider.notifier).state = [
    user,
    ...users,
  ];
}
