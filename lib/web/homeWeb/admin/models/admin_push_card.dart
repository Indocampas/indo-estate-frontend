import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:indo_estate/core/push/push_manager.dart';

class AdminPushCard extends ConsumerStatefulWidget {
  const AdminPushCard({super.key});

  @override
  ConsumerState<AdminPushCard> createState() => _AdminPushCardState();
}

class _AdminPushCardState extends ConsumerState<AdminPushCard> {
  AuthorizationStatus? _status;
  bool _busy = false;
  String? _info;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final s = await ref.read(pushManagerProvider).permissionStatus();
      if (mounted) setState(() => _status = s);
    } catch (_) {}
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _enable() async {
    setState(() {
      _busy = true;
      _info = null;
    });

    final result = await ref.read(pushManagerProvider).start(
      onForeground: (message) {
        final n = message.notification;
        _toast([n?.title, n?.body].whereType<String>().join(' - '));
      },
    );

    if (!mounted) return;
    setState(() {
      _busy = false;
      _info = switch (result.status) {
        PushStatus.enabled => 'Notifications are enabled for this browser.',
        PushStatus.denied =>
          'Blocked. Click the lock icon in the address bar, set '
              'Notifications to Allow, then reload this page.',
        PushStatus.dismissed =>
          'The prompt was closed. Press the button again and choose Allow.',
        PushStatus.failed =>
          'Could not enable notifications: ${result.message}',
      };
    });
    await _refresh();
  }

  Future<void> _test() async {
    setState(() => _busy = true);
    try {
      final res = await ref.read(pushManagerProvider).sendTest();
      final fcm = res['fcmEnabled'] == true;
      final devices = res['registeredDevices'] ?? 0;
      if (!fcm) {
        _toast('Server push is OFF: set app.fcm.credentials-file and restart '
            'the backend.');
      } else if (devices == 0) {
        _toast('This browser is not registered yet. Press "Enable".');
      } else {
        _toast(
            'Test sent to $devices device(s). It should appear in a moment.');
      }
    } catch (e) {
      _toast('Test failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final granted = _status == AuthorizationStatus.authorized ||
        _status == AuthorizationStatus.provisional;
    final denied = _status == AuthorizationStatus.denied;

    final label = granted
        ? 'Browser notifications: ON'
        : denied
            ? 'Browser notifications: BLOCKED'
            : 'Browser notifications: not enabled';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(
              granted
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              color: granted ? Colors.green : Colors.orange,
            ),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            FilledButton.icon(
              onPressed: _busy ? null : _enable,
              icon: const Icon(Icons.notifications_none),
              label: Text(granted ? 'Re-register' : 'Enable notifications'),
            ),
            OutlinedButton.icon(
              onPressed: _busy || !granted ? null : _test,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Send test'),
            ),
            if (_info != null)
              SizedBox(
                width: double.infinity,
                child: Text(_info!, style: const TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}
