// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../data/admin_api_repository.dart';
// import '../widgets/admin_widgets.dart';
//
// class MessagesPage extends ConsumerStatefulWidget {
//   const MessagesPage({super.key});
//
//   @override
//   ConsumerState<MessagesPage> createState() => _MessagesPageState();
// }
//
// class _MessagesPageState extends ConsumerState<MessagesPage> {
//   static const _statuses = ['NEW', 'READ', 'REPLIED', 'CLOSED'];
//
//   final _search = TextEditingController();
//   List<Map<String, dynamic>> _messages = [];
//   bool _loading = true;
//   String? _error;
//   String _status = 'ALL';
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(_load);
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   Future<void> _load() async {
//     if (mounted) {
//       setState(() {
//         _loading = true;
//         _error = null;
//       });
//     }
//     try {
//       final rows = await ref.read(adminApiRepositoryProvider).contactMessages();
//       if (!mounted) return;
//       setState(() {
//         _messages = rows;
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _loading = false;
//         _error = e.toString();
//       });
//     }
//   }
//
//   String _s(dynamic v) => (v ?? '').toString();
//
//   String _statusOf(Map<String, dynamic> m) {
//     final v = _s(m['status']).toUpperCase();
//     return _statuses.contains(v) ? v : 'NEW';
//   }
//
//   String _label(String status) =>
//       '${status[0]}${status.substring(1).toLowerCase()}';
//
//   String _date(dynamic raw) {
//     final d = DateTime.tryParse(_s(raw))?.toLocal();
//     if (d == null) return 'Date unavailable';
//     const mo = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec'
//     ];
//     final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
//     return '${d.day.toString().padLeft(2, '0')} ${mo[d.month - 1]} ${d.year}, '
//         '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12
//         ? 'PM'
//         : 'AM'}';
//   }
//
//   String _sender(Map<String, dynamic> m) {
//     final name = _s(m['userName']).trim();
//     return name.isEmpty ? _s(m['userEmail']) : name;
//   }
//
//   List<Map<String, dynamic>> get _filtered {
//     final q = _search.text.trim().toLowerCase();
//     return _messages.where((m) {
//       if (_status != 'ALL' && _statusOf(m) != _status) return false;
//       if (q.isEmpty) return true;
//       return [
//         m['userName'],
//         m['userEmail'],
//         m['userMobile'],
//         m['subject'],
//         m['message']
//       ].any((v) => _s(v).toLowerCase().contains(q));
//     }).toList();
//   }
//
//   Future<void> _update(Map<String, dynamic> m,
//       {String? status, String? note}) async {
//     try {
//       await ref
//           .read(adminApiRepositoryProvider)
//           .updateContactMessage(_s(m['id']), status: status, adminNote: note);
//       await _load();
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text('Could not update: $e')));
//       }
//     }
//   }
//
//   Future<void> _delete(Map<String, dynamic> m) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) =>
//           AlertDialog(
//             title: const Text('Delete message?'),
//             content: Text(
//                 'Delete "${_s(m['subject'])}" from ${_sender(
//                     m)}? This cannot be undone.'),
//             actions: [
//               TextButton(
//                   onPressed: () => Navigator.pop(ctx, false),
//                   child: const Text('Cancel')),
//               FilledButton(
//                 style: FilledButton.styleFrom(
//                     backgroundColor: Colors.redAccent),
//                 onPressed: () => Navigator.pop(ctx, true),
//                 child: const Text('Delete'),
//               ),
//             ],
//           ),
//     );
//     if (ok != true) return;
//     try {
//       await ref
//           .read(adminApiRepositoryProvider)
//           .deleteContactMessage(_s(m['id']));
//       await _load();
//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text('Message deleted.')));
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
//       }
//     }
//   }
//
//   Future<void> _open(Map<String, dynamic> m) async {
//     if (_statusOf(m) == 'NEW') {
//       _update(m, status: 'READ');
//     }
//     final note = TextEditingController(text: _s(m['adminNote']));
//     var status = _statusOf(m) == 'NEW' ? 'READ' : _statusOf(m);
//
//     final save = await showDialog<bool>(
//       context: context,
//       builder: (ctx) =>
//           StatefulBuilder(
//             builder: (ctx, setDialog) =>
//                 AlertDialog(
//                   title: Text(
//                       _s(m['subject']).isEmpty ? 'Message' : _s(m['subject'])),
//                   content: SizedBox(
//                     width: 520,
//                     child: SingleChildScrollView(
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _info(Icons.person_outline, _sender(m)),
//                           _info(Icons.mail_outline, _s(m['userEmail'])),
//                           if (_s(m['userMobile']).isNotEmpty)
//                             _info(Icons.phone_outlined,
//                                 '+91 ${_s(m['userMobile'])}'),
//                           _info(Icons.badge_outlined,
//                               _s(m['userRole']).isEmpty ? 'User' : _s(
//                                   m['userRole'])),
//                           _info(Icons.schedule, _date(m['createdAt'])),
//                           const Divider(height: 24),
//                           SelectableText(_s(m['message']),
//                               style: const TextStyle(
//                                   fontSize: 13, height: 1.5)),
//                           const SizedBox(height: 18),
//                           DropdownButtonFormField<String>(
//                             initialValue: status,
//                             decoration: const InputDecoration(
//                                 labelText: 'Status'),
//                             items: [
//                               for (final s in _statuses)
//                                 DropdownMenuItem(value: s,
//                                     child: Text(_label(s))),
//                             ],
//                             onChanged: (v) =>
//                                 setDialog(() => status = v ?? status),
//                           ),
//                           const SizedBox(height: 12),
//                           TextField(
//                             controller: note,
//                             maxLines: 3,
//                             decoration: const InputDecoration(
//                               labelText: 'Internal note (only admins see this)',
//                               alignLabelWithHint: true,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   actions: [
//                     TextButton(
//                         onPressed: () => Navigator.pop(ctx, false),
//                         child: const Text('Close')),
//                     FilledButton.icon(
//                       onPressed: () => Navigator.pop(ctx, true),
//                       icon: const Icon(Icons.save_outlined),
//                       label: const Text('Save'),
//                     ),
//                   ],
//                 ),
//           ),
//     );
//     final text = note.text.trim();
//     note.dispose();
//     if (save == true) await _update(m, status: status, note: text);
//   }
//
//   Widget _info(IconData icon, String text) =>
//       Padding(
//         padding: const EdgeInsets.only(bottom: 5),
//         child: Row(children: [
//           Icon(icon, size: 16, color: Colors.grey),
//           const SizedBox(width: 8),
//           Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
//         ]),
//       );
//
//   @override
//   Widget build(BuildContext context) {
//     final list = _filtered;
//     int count(String s) =>
//         _messages
//             .where((m) => _statusOf(m) == s)
//             .length;
//
//     return AdminPageFrame(children: [
//       AdminPageHeading(
//         title: 'Messages',
//         subtitle: 'Messages sent by app users from the Contact Us screen.',
//         action: IconButton(
//           tooltip: 'Refresh',
//           onPressed: _loading ? null : _load,
//           icon: const Icon(Icons.refresh),
//         ),
//       ),
//       const SizedBox(height: 16),
//       AdminResponsiveGrid(maxColumns: 4, children: [
//         AdminMetricCard(
//             title: 'All messages',
//             value: '${_messages.length}',
//             icon: Icons.mail_rounded),
//         AdminMetricCard(
//             title: 'New',
//             value: '${count('NEW')}',
//             icon: Icons.mark_email_unread,
//             color: const Color(0xFFE18A24)),
//         AdminMetricCard(
//             title: 'Replied',
//             value: '${count('REPLIED')}',
//             icon: Icons.reply,
//             color: adminGreen),
//         AdminMetricCard(
//             title: 'Closed',
//             value: '${count('CLOSED')}',
//             icon: Icons.check_circle,
//             color: adminBlue),
//       ]),
//       const SizedBox(height: 18),
//       AdminPanel(
//         title: 'Search & filters',
//         subtitle: 'Search sender, subject or message text.',
//         child: Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             crossAxisAlignment: WrapCrossAlignment.center,
//             children: [
//               SizedBox(
//                 width: 290,
//                 child: TextField(
//                   controller: _search,
//                   onChanged: (_) => setState(() {}),
//                   decoration: const InputDecoration(
//                     prefixIcon: Icon(Icons.search),
//                     hintText: 'Search messages',
//                     isDense: true,
//                   ),
//                 ),
//               ),
//               SizedBox(
//                 width: 170,
//                 child: DropdownButtonFormField<String>(
//                   initialValue: _status,
//                   isExpanded: true,
//                   decoration:
//                   const InputDecoration(labelText: 'Status', isDense: true),
//                   items: [
//                     const DropdownMenuItem(
//                         value: 'ALL', child: Text('All statuses')),
//                     for (final s in _statuses)
//                       DropdownMenuItem(value: s, child: Text(_label(s))),
//                   ],
//                   onChanged: (v) => setState(() => _status = v ?? 'ALL'),
//                 ),
//               ),
//               OutlinedButton.icon(
//                 onPressed: () =>
//                     setState(() {
//                       _search.clear();
//                       _status = 'ALL';
//                     }),
//                 icon: const Icon(Icons.filter_alt_off),
//                 label: const Text('Clear'),
//               ),
//             ]),
//       ),
//       const SizedBox(height: 16),
//       AdminPanel(
//         title: 'Inbox',
//         subtitle: '${list.length} of ${_messages.length} messages',
//         child: _body(list),
//       ),
//     ]);
//   }
//
//   Widget _body(List<Map<String, dynamic>> list) {
//     if (_loading) {
//       return const Padding(
//         padding: EdgeInsets.all(35),
//         child: Center(child: CircularProgressIndicator()),
//       );
//     }
//     if (_error != null) {
//       return Column(children: [
//         AdminEmptyState(title: 'Unable to load messages', message: _error!),
//         const SizedBox(height: 10),
//         OutlinedButton.icon(
//           onPressed: _load,
//           icon: const Icon(Icons.refresh),
//           label: const Text('Try again'),),
//       ],);
//     }
//     if (list.isEmpty) {
//       return const AdminEmptyState(
//         title: 'No messages',
//         message:
//         'Messages typed on the app\'s Contact Us screen will appear here.',
//       );
//     }
//     return Column(children: list.map(_card).toList());
//   }
//
//   Widget _card(Map<String, dynamic> m) {
//     final status = _statusOf(m);
//     final isNew = status == 'NEW';
//     return InkWell(
//       borderRadius: BorderRadius.circular(13),
//       onTap: () => _open(m),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 10),
//         padding: const EdgeInsets.all(13),
//         decoration: BoxDecoration(
//           color: isNew ? const Color(0xFFFFFBEF) : Colors.white,
//           border: Border.all(color: adminBorder),
//           borderRadius: BorderRadius.circular(13),
//         ),
//         child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           CircleAvatar(
//             backgroundColor: const Color(0xFFEAF0FF),
//             child: Icon(isNew ? Icons.mark_email_unread : Icons.mail_outline,
//                 color: adminBlue),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child:
//             Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               Text(_s(m['subject']),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: isNew ? FontWeight.w900 : FontWeight.w700)),
//               const SizedBox(height: 3),
//               Text(
//                 '${_sender(m)}  •  ${_s(m['userEmail'])}'
//                     '${_s(m['userMobile']).isEmpty ? '' : '  •  +91 ${_s(
//                     m['userMobile'])}'}',
//                 style: const TextStyle(fontSize: 11, color: Colors.grey),
//               ),
//               const SizedBox(height: 5),
//               Text(_s(m['message']),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(fontSize: 12)),
//               const SizedBox(height: 5),
//               Text(_date(m['createdAt']),
//                   style: const TextStyle(fontSize: 10, color: Colors.grey)),
//             ]),
//           ),
//           const SizedBox(width: 8),
//           Column(children: [
//             AdminStatus(_label(status)),
//             IconButton(
//               tooltip: 'Delete',
//               onPressed: () => _delete(m),
//               icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
//             ),
//           ]),
//         ]),
//       ),
//     );
//   }
// }

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_api_repository.dart';
import '../widgets/admin_widgets.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key, this.initialOpenId});

  final String? initialOpenId;

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  static const _statuses = ['NEW', 'READ', 'REPLIED', 'CLOSED'];

  final _search = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;
  String? _error;
  String _status = 'ALL';

  Timer? _poll;

  StateSetter? _dialogRefresh;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _load();
      final id = widget.initialOpenId;
      if (id == null || !mounted) return;
      final m = _byId(id);
      if (m != null) {
        _open(m);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('That message no longer exists.')));
      }
    });
    _poll =
        Timer.periodic(const Duration(seconds: 20), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _poll?.cancel();
    _search.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _byId(String id) {
    for (final m in _messages) {
      if (_s(m['id']) == id) return m;
    }
    return null;
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final rows = await ref.read(adminApiRepositoryProvider).contactMessages();
      if (!mounted) return;
      setState(() {
        _messages = rows;
        _loading = false;
      });
      _dialogRefresh?.call(() {});
    } catch (e) {
      if (!mounted || silent) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  String _s(dynamic v) => (v ?? '').toString();

  String _statusOf(Map<String, dynamic> m) {
    final v = _s(m['status']).toUpperCase();
    return _statuses.contains(v) ? v : 'NEW';
  }

  String _label(String status) =>
      '${status[0]}${status.substring(1).toLowerCase()}';

  String _date(dynamic raw) {
    final d = DateTime.tryParse(_s(raw))?.toLocal();
    if (d == null) return 'Date unavailable';
    const mo = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${d.day.toString().padLeft(2, '0')} ${mo[d.month - 1]} ${d.year}, '
        '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}';
  }

  String _sender(Map<String, dynamic> m) {
    final name = _s(m['userName']).trim();
    return name.isEmpty ? _s(m['userEmail']) : name;
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return _messages.where((m) {
      if (_status != 'ALL' && _statusOf(m) != _status) return false;
      if (q.isEmpty) return true;
      return [
        m['userName'],
        m['userEmail'],
        m['userMobile'],
        m['subject'],
        m['message']
      ].any((v) => _s(v).toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _update(Map<String, dynamic> m,
      {String? status, String? note}) async {
    try {
      await ref
          .read(adminApiRepositoryProvider)
          .updateContactMessage(_s(m['id']), status: status, adminNote: note);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not update: $e')));
      }
    }
  }

  Future<void> _delete(Map<String, dynamic> m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete message?'),
        content: Text(
            'Delete "${_s(m['subject'])}" from ${_sender(m)}? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(adminApiRepositoryProvider)
          .deleteContactMessage(_s(m['id']));
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Message deleted.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
      }
    }
  }

  List<Map<String, dynamic>> _repliesOf(Map<String, dynamic> m) {
    final raw = m['replies'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((r) => Map<String, dynamic>.from(r))
        .toList();
  }

  Widget _bubble({
    required bool fromUser,
    required String who,
    required String text,
    required dynamic at,
  }) {
    return Align(
      alignment: fromUser ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: fromUser ? const Color(0xFFF3F4F8) : const Color(0xFFE6F4E4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(who,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            SelectableText(text,
                style: const TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 4),
            Text(_date(at),
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Future<void> _open(Map<String, dynamic> first) async {
    final id = _s(first['id']);
    if (_statusOf(first) == 'NEW') {
      _update(first, status: 'READ');
    }
    // The admin is looking at it, so its notifications are no longer new.
    ref
        .read(adminApiRepositoryProvider)
        .markAdminNotificationsReadByRelated(id)
        .catchError((_) => <String, dynamic>{});

    final note = TextEditingController(text: _s(first['adminNote']));
    final reply = TextEditingController();
    final threadScroll = ScrollController();
    var status = _statusOf(first) == 'NEW' ? 'READ' : _statusOf(first);
    var sending = false;
    var dialogOpen = true;

    Map<String, dynamic> current() => _byId(id) ?? first;

    void scrollThreadToEnd() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (threadScroll.hasClients) {
          threadScroll.jumpTo(threadScroll.position.maxScrollExtent);
        }
      });
    }

    scrollThreadToEnd();

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) {
          _dialogRefresh = setDialog;
          final m = current();
          final replies = _repliesOf(m);

          Future<void> send() async {
            final text = reply.text.trim();
            if (text.isEmpty || sending) return;
            setDialog(() => sending = true);
            try {
              await ref
                  .read(adminApiRepositoryProvider)
                  .replyContactMessage(id, text);
              if (dialogOpen) {
                reply.clear();
                status = 'REPLIED';
              }
              await _load(silent: true);
              if (dialogOpen) scrollThreadToEnd();
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not send the reply: $e')));
              }
            } finally {
              if (dialogOpen) setDialog(() => sending = false);
            }
          }

          return AlertDialog(
            title:
                Text(_s(m['subject']).isEmpty ? 'Message' : _s(m['subject'])),
            content: SizedBox(
              width: 560,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _info(Icons.person_outline, _sender(m)),
                    _info(Icons.mail_outline, _s(m['userEmail'])),
                    if (_s(m['userMobile']).isNotEmpty)
                      _info(Icons.phone_outlined, '+91 ${_s(m['userMobile'])}'),
                    _info(Icons.badge_outlined,
                        _s(m['userRole']).isEmpty ? 'User' : _s(m['userRole'])),
                    const Divider(height: 24),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView(
                        controller: threadScroll,
                        shrinkWrap: true,
                        children: [
                          _bubble(
                            fromUser: true,
                            who: _sender(m),
                            text: _s(m['message']),
                            at: m['createdAt'],
                          ),
                          for (final r in replies)
                            _bubble(
                              fromUser: _s(r['sender']).toUpperCase() == 'USER',
                              who: _s(r['sender']).toUpperCase() == 'USER'
                                  ? _sender(m)
                                  : 'You (Indo Campas team)',
                              text: _s(r['text']),
                              at: r['createdAt'],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: reply,
                      minLines: 2,
                      maxLines: 5,
                      maxLength: 2000,
                      onChanged: (_) => setDialog(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Reply to the user',
                        helperText:
                            'The user gets a notification and can answer you.',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: (sending || reply.text.trim().isEmpty)
                            ? null
                            : send,
                        icon: sending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Send reply'),
                      ),
                    ),
                    const Divider(height: 28),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        for (final s in _statuses)
                          DropdownMenuItem(value: s, child: Text(_label(s))),
                      ],
                      onChanged: (v) => setDialog(() => status = v ?? status),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: note,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Internal note (only admins see this)',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Close')),
              FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, true),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save status & note'),
              ),
            ],
          );
        },
      ),
    );
    dialogOpen = false;
    _dialogRefresh = null;

    final noteText = note.text.trim();
    final latest = current();
    note.dispose();
    reply.dispose();
    threadScroll.dispose();

    if (save == true) {
      final newStatus = status != _statusOf(latest) ? status : null;
      final newNote = noteText != _s(latest['adminNote']) ? noteText : null;
      if (newStatus != null || newNote != null) {
        await _update(latest, status: newStatus, note: newNote);
      }
    }
  }

  Widget _info(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    int count(String s) => _messages.where((m) => _statusOf(m) == s).length;

    return AdminPageFrame(children: [
      AdminPageHeading(
        title: 'Messages',
        subtitle:
            'Messages from app users (Contact Us). Open one to reply — users can answer back.',
        action: IconButton(
          tooltip: 'Refresh',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ),
      const SizedBox(height: 16),
      AdminResponsiveGrid(maxColumns: 4, children: [
        AdminMetricCard(
            title: 'All messages',
            value: '${_messages.length}',
            icon: Icons.mail_rounded),
        AdminMetricCard(
            title: 'New',
            value: '${count('NEW')}',
            icon: Icons.mark_email_unread,
            color: const Color(0xFFE18A24)),
        AdminMetricCard(
            title: 'Replied',
            value: '${count('REPLIED')}',
            icon: Icons.reply,
            color: adminGreen),
        AdminMetricCard(
            title: 'Closed',
            value: '${count('CLOSED')}',
            icon: Icons.check_circle,
            color: adminBlue),
      ]),
      const SizedBox(height: 18),
      AdminPanel(
        title: 'Search & filters',
        subtitle: 'Search sender, subject or message text.',
        child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 290,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search messages',
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 170,
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Status', isDense: true),
                  items: [
                    const DropdownMenuItem(
                        value: 'ALL', child: Text('All statuses')),
                    for (final s in _statuses)
                      DropdownMenuItem(value: s, child: Text(_label(s))),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'ALL'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _search.clear();
                  _status = 'ALL';
                }),
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear'),
              ),
            ]),
      ),
      const SizedBox(height: 16),
      AdminPanel(
        title: 'Inbox',
        subtitle: '${list.length} of ${_messages.length} messages',
        child: _body(list),
      ),
    ]);
  }

  Widget _body(List<Map<String, dynamic>> list) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Column(
        children: [
          AdminEmptyState(title: 'Unable to load messages', message: _error!),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    }
    if (list.isEmpty) {
      return const AdminEmptyState(
        title: 'No messages',
        message:
            'Messages typed on the app\'s Contact Us screen will appear here.',
      );
    }
    return Column(children: list.map(_card).toList());
  }

  Widget _card(Map<String, dynamic> m) {
    final status = _statusOf(m);
    final isNew = status == 'NEW';
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: () => _open(m),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isNew ? const Color(0xFFFFFBEF) : Colors.white,
          border: Border.all(color: adminBorder),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFEAF0FF),
            child: Icon(isNew ? Icons.mark_email_unread : Icons.mail_outline,
                color: adminBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_s(m['subject']),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: isNew ? FontWeight.w900 : FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                '${_sender(m)}  •  ${_s(m['userEmail'])}'
                '${_s(m['userMobile']).isEmpty ? '' : '  •  +91 ${_s(m['userMobile'])}'}',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 5),
              Text(_s(m['message']),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 5),
              Text(
                  _repliesOf(m).isEmpty
                      ? _date(m['createdAt'])
                      : '${_date(m['updatedAt'] ?? m['createdAt'])}  •  '
                          '${_repliesOf(m).length} '
                          '${_repliesOf(m).length == 1 ? 'reply' : 'replies'}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(children: [
            AdminStatus(_label(status)),
            IconButton(
              tooltip: 'Delete',
              onPressed: () => _delete(m),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            ),
          ]),
        ]),
      ),
    );
  }
}
