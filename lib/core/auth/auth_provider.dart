import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  const AuthState({
    this.isLoggedIn = false,
    this.isGuest = false,
    this.name = '',
    this.mobile = '',
    this.email = '',
    this.role = 'BUYER',
  });

  final bool isLoggedIn;
  final bool isGuest;
  final String name;
  final String mobile;
  final String email;
  final String role;

  // AuthState copyWith({String? name, String? email, String? role}) => AuthState(
  //       isLoggedIn: isLoggedIn,
  //       isGuest: isGuest,
  //       name: name ?? this.name,
  //       mobile: mobile,
  //       email: email ?? this.email,
  //       role: role ?? this.role,
  //     );
  AuthState copyWith({String? name, String? mobile, String? email, String? role}) =>
      AuthState(
        isLoggedIn: isLoggedIn,
        isGuest: isGuest,
        name: name ?? this.name,
        mobile: mobile ?? this.mobile,
        email: email ?? this.email,
        role: role ?? this.role,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState(isGuest: true, name: 'Guest');

  void signIn(
      {required String mobile,
      String? name,
      String? email,
      String role = 'BUYER'}) {
    state = AuthState(
      isLoggedIn: true,
      name: (name == null || name.trim().isEmpty) ? 'Indo Campas' : name.trim(),
      mobile: mobile,
      email: email?.trim() ?? '',
      role: role,
    );
  }

  void continueAsGuest() {
    state = const AuthState(isGuest: true, name: 'Guest');
  }

  // void updateProfile({required String name, required String email}) {
  //   state = state.copyWith(name: name.trim(), email: email.trim());
  // }
  void updateProfile({required String name, String? mobile, String? email}) {
    state = state.copyWith(
      name: name.trim(),
      mobile: mobile?.trim(),
      email: email?.trim(),
    );
  }

  void signOut() => state = const AuthState(isGuest: true, name: 'Guest');
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
