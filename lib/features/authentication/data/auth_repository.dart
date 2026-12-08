// import 'dart:convert';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../../core/network/api_client.dart';
//
// class AuthUser {
//   const AuthUser({
//     required this.id,
//     required this.fullName,
//     required this.email,
//     required this.mobile,
//     required this.role,
//     this.accessToken = '',
//     this.expiresIn = 0,
//   });
//
//   final String id;
//   final String fullName;
//   final String email;
//   final String mobile;
//   final String role;
//   final String accessToken;
//   final int expiresIn;
//
//   factory AuthUser.fromJson(Map<String, dynamic> json) {
//     return AuthUser(
//       id: (json['id'] ?? '').toString(),
//       fullName: (json['fullName'] ?? '').toString(),
//       email: (json['email'] ?? '').toString(),
//       mobile: (json['mobile'] ?? '').toString(),
//       role: (json['role'] ?? 'BUYER').toString().toUpperCase(),
//       accessToken: (json['accessToken'] ?? '').toString(),
//       expiresIn: int.tryParse((json['expiresIn'] ?? 0).toString()) ?? 0,
//     );
//   }
// }
//
// class AuthSessionStore {
//   AuthSessionStore._();
//
//   static const tokenKey = 'indo_estate_access_token';
//
//   static Future<void> saveToken(String token) async {
//     final value = token.trim();
//
//     if (value.isEmpty) {
//       throw ApiException(
//         'The server did not return an access token. Please contact support.',
//       );
//     }
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(tokenKey, value);
//   }
//
//   static Future<void> saveUserProfile(AuthUser user) async {
//     if (user.role != 'ADMIN') return;
//
//     final prefs = await SharedPreferences.getInstance();
//
//     await prefs.setString('admin_profile_id', user.id);
//     await prefs.setString('admin_profile_name', user.fullName);
//     await prefs.setString('admin_profile_email', user.email);
//     await prefs.setString('admin_profile_mobile', user.mobile);
//     await prefs.setString('admin_profile_role', user.role);
//   }
//
//   static Future<void> clearUserProfile() async {
//     final prefs = await SharedPreferences.getInstance();
//
//     await prefs.remove('admin_profile_id');
//     await prefs.remove('admin_profile_name');
//     await prefs.remove('admin_profile_email');
//     await prefs.remove('admin_profile_mobile');
//     await prefs.remove('admin_profile_role');
//   }
//
//   static Future<void> clear() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(tokenKey);
//   }
//
//   static Future<bool> hasValidToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString(tokenKey);
//
//     if (token == null || token.isEmpty) return false;
//
//     final parts = token.split('.');
//     if (parts.length != 3) return false;
//
//     try {
//       final payload = jsonDecode(
//         utf8.decode(
//           base64Url.decode(base64Url.normalize(parts[1])),
//         ),
//       ) as Map<String, dynamic>;
//
//       final expiry = payload['exp'];
//
//       if (expiry is! num) return false;
//
//       final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
//       return expiry > now;
//     } catch (_) {
//       return false;
//     }
//   }
// }
//
// class AuthRepository {
//   AuthRepository(this._api);
//
//   final ApiClient _api;
//
//   Future<AuthUser> register({
//     required String fullName,
//     required String email,
//     required String mobile,
//     required String password,
//     String role = 'BUYER',
//   }) async {
//     final data = await _api.postJson(
//       '/api/v1/auth/register',
//       {
//         'fullName': fullName.trim(),
//         'email': email.trim().toLowerCase(),
//         if (mobile.trim().isNotEmpty) 'mobile': mobile.trim(),
//         'password': password,
//         'role': role.toUpperCase(),
//       },
//       authenticated: false,
//     );
//
//     final user = AuthUser.fromJson(data);
//     await AuthSessionStore.saveToken(user.accessToken);
//     await AuthSessionStore.saveUserProfile(user);
//
//     return user;
//   }
//
//   Future<AuthUser> login({
//     required String email,
//     required String password,
//   }) async {
//     final data = await _api.postJson(
//       '/api/v1/auth/login',
//       {
//         'email': email.trim().toLowerCase(),
//         'password': password,
//       },
//       authenticated: false,
//     );
//
//     final user = AuthUser.fromJson(data);
//     await AuthSessionStore.saveToken(user.accessToken);
//     await AuthSessionStore.saveUserProfile(user);
//
//     return user;
//   }
//
//   Future<AuthUser> updateRole(String role) async {
//     final data = await _api.patchJson(
//       '/api/v1/auth/role',
//       {'role': role.toUpperCase()},
//     );
//
//     final user = AuthUser.fromJson(data);
//     await AuthSessionStore.saveToken(user.accessToken);
//     await AuthSessionStore.saveUserProfile(user);
//
//     return user;
//   }
// }
//
// final apiClientProvider = Provider<ApiClient>(
//   (ref) => ApiClient(),
// );
//
// final authRepositoryProvider = Provider<AuthRepository>(
//   (ref) => AuthRepository(ref.watch(apiClientProvider)),
// );
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/core/auth/auth_provider.dart';
import 'package:indo_estate/core/utils/app_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    this.accessToken = '',
    this.expiresIn = 0,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobile;
  final String role;
  final String accessToken;
  final int expiresIn;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      role: (json['role'] ?? 'BUYER').toString().toUpperCase(),
      accessToken: (json['accessToken'] ?? '').toString(),
      expiresIn: int.tryParse((json['expiresIn'] ?? 0).toString()) ?? 0,
    );
  }
}

class AuthSessionStore {
  AuthSessionStore._();

  static const tokenKey = 'indo_estate_access_token';

  static Future<void> saveToken(String token) async {
    final value = token.trim();

    if (value.isEmpty) {
      throw ApiException(
        'The server did not return an access token. Please contact support.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, value);
  }

  static Future<void> saveUserProfile(AuthUser user) async {
    if (user.role != 'ADMIN') return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('admin_profile_id', user.id);
    await prefs.setString('admin_profile_name', user.fullName);
    await prefs.setString('admin_profile_email', user.email);
    await prefs.setString('admin_profile_mobile', user.mobile);
    await prefs.setString('admin_profile_role', user.role);
  }

  static Future<void> clearUserProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('admin_profile_id');
    await prefs.remove('admin_profile_name');
    await prefs.remove('admin_profile_email');
    await prefs.remove('admin_profile_mobile');
    await prefs.remove('admin_profile_role');
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  static Future<bool> hasValidToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);

    if (token == null || token.isEmpty) return false;

    final parts = token.split('.');
    if (parts.length != 3) return false;

    try {
      final payload = jsonDecode(
        utf8.decode(
          base64Url.decode(base64Url.normalize(parts[1])),
        ),
      ) as Map<String, dynamic>;

      final expiry = payload['exp'];

      if (expiry is! num) return false;

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return expiry > now;
    } catch (_) {
      return false;
    }
  }
}

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    String role = 'BUYER',
    String emailOtp = '',
  }) async {
    final data = await _api.postJson(
      '/api/v1/auth/register',
      {
        'fullName': fullName.trim(),
        'email': email.trim().toLowerCase(),
        if (mobile.trim().isNotEmpty) 'mobile': mobile.trim(),
        'password': password,
        'role': role.toUpperCase(),
        if (emailOtp.trim().isNotEmpty) 'emailOtp': emailOtp.trim(),
      },
      authenticated: false,
    );

    final user = AuthUser.fromJson(data);
    await AuthSessionStore.saveToken(user.accessToken);
    await AuthSessionStore.saveUserProfile(user);

    return user;
  }

  Future<int> sendRegisterOtp(String email) async {
    final data = await _api.postJson(
      '/api/v1/auth/email-otp/send',
      {'email': email.trim().toLowerCase()},
      authenticated: false,
    );
    return int.tryParse((data['resendSeconds'] ?? 60).toString()) ?? 60;
  }

  Future<int> forgotPassword(String email) async {
    final data = await _api.postJson(
      '/api/v1/auth/forgot-password',
      {'email': email.trim().toLowerCase()},
      authenticated: false,
    );
    return int.tryParse((data['resendSeconds'] ?? 60).toString()) ?? 60;
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _api.postJson(
      '/api/v1/auth/reset-password',
      {
        'email': email.trim().toLowerCase(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
      authenticated: false,
    );
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.postJson(
      '/api/v1/auth/login',
      {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
      authenticated: false,
    );

    final user = AuthUser.fromJson(data);
    await AuthSessionStore.saveToken(user.accessToken);
    await AuthSessionStore.saveUserProfile(user);

    return user;
  }

  Future<AuthUser> fetchProfile() async {
    final data = await _api.getJson('/api/v1/auth/me');
    return AuthUser.fromJson(data);
  }

  Future<AuthUser> updateProfile({
    required String fullName,
    required String mobile,
  }) async {
    final data = await _api.putJson(
      '/api/v1/auth/me',
      {'fullName': fullName.trim(), 'mobile': mobile.trim()},
    );

    final user = AuthUser.fromJson(data);
    if (user.accessToken.isNotEmpty) {
      await AuthSessionStore.saveToken(user.accessToken);
    }
    await AuthSessionStore.saveUserProfile(user);
    return user;
  }

  Future<AuthUser> updateRole(String role) async {
    final data = await _api.patchJson(
      '/api/v1/auth/role',
      {'role': role.toUpperCase()},
    );

    final user = AuthUser.fromJson(data);
    await AuthSessionStore.saveToken(user.accessToken);
    await AuthSessionStore.saveUserProfile(user);

    return user;
  }
}

final profileSyncProvider = FutureProvider.autoDispose<void>((ref) async {
  if (!ref.read(authProvider).isLoggedIn) return;
  try {
    final u = await ref.read(authRepositoryProvider).fetchProfile();
    ref
        .read(authProvider.notifier)
        .updateProfile(name: u.fullName, mobile: u.mobile, email: u.email);
    await AppSessionStore.updateProfile(
        name: u.fullName, email: u.email, mobile: u.mobile);
  } catch (_) {}
});

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
