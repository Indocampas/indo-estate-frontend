import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfile {
  const UserProfile({required this.name, required this.mobile, this.email});

  final String name;
  final String mobile;
  final String? email;
}

class SessionState {
  const SessionState({this.user, this.isGuest = false});

  final UserProfile? user;
  final bool isGuest;

  bool get isLoggedIn => user != null;
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  void signIn(UserProfile user) => state = SessionState(user: user);

  void continueAsGuest() => state = const SessionState(isGuest: true);

  void signOut() => state = const SessionState();
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

class ReturnToNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? path) => state = path;
}

final returnToProvider = NotifierProvider<ReturnToNotifier, String?>(
  ReturnToNotifier.new,
);
