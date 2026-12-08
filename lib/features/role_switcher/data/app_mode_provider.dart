import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppMode { buyer, seller }

class AppModeNotifier extends Notifier<AppMode?> {
  @override
  AppMode? build() => null;

  void setMode(AppMode mode) => state = mode;
}

final appModeProvider = NotifierProvider<AppModeNotifier, AppMode?>(
  AppModeNotifier.new,
);
