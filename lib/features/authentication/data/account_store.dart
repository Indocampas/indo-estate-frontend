import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalAccount {
  const LocalAccount({
    required this.name,
    required this.mobile,
    required this.email,
    required this.password,
  });

  final String name;
  final String mobile;
  final String email;
  final String password;

  Map<String, String> toJson() => {
        'name': name,
        'mobile': mobile,
        'email': email,
        'password': password,
      };

  factory LocalAccount.fromJson(Map<String, dynamic> json) => LocalAccount(
        name: (json['name'] ?? '') as String,
        mobile: (json['mobile'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        password: (json['password'] ?? '') as String,
      );
}

class AccountStore {
  AccountStore._();

  static const _key = 'landlink_accounts_v1';

  static Future<List<LocalAccount>> _all() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => LocalAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> register(LocalAccount account) async {
    final accounts = await _all();
    final email = account.email.trim().toLowerCase();
    if (accounts.any((a) => a.email.toLowerCase() == email)) {
      return 'An account with this email already exists. Please log in.';
    }
    if (accounts.any((a) => a.mobile == account.mobile)) {
      return 'An account with this mobile number already exists. Please log in.';
    }
    accounts.add(LocalAccount(
      name: account.name.trim(),
      mobile: account.mobile.trim(),
      email: email,
      password: account.password,
    ));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(accounts.map((a) => a.toJson()).toList()));
    return null;
  }

  static Future<LocalAccount?> byEmail(String email) async {
    final e = email.trim().toLowerCase();
    for (final a in await _all()) {
      if (a.email.toLowerCase() == e) return a;
    }
    return null;
  }

  static Future<LocalAccount?> byMobile(String mobile) async {
    for (final a in await _all()) {
      if (a.mobile == mobile.trim()) return a;
    }
    return null;
  }
}
