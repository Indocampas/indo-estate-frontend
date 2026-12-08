// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../data/admin_api_repository.dart';
// import '../widgets/admin_widgets.dart';
//
// String _fmt(dynamic raw) {
//   final d = DateTime.tryParse((raw ?? '').toString())?.toLocal();
//   if (d == null) return '-';
//   const m = [
//     'Jan',
//     'Feb',
//     'Mar',
//     'Apr',
//     'May',
//     'Jun',
//     'Jul',
//     'Aug',
//     'Sep',
//     'Oct',
//     'Nov',
//     'Dec'
//   ];
//   final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
//   return '${d.day} ${m[d.month - 1]} ${d.year}, $h12:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}';
// }
//
// String _price(Map<String, dynamic> r) {
//   final v = (r['askingPrice'] as num?)?.toInt() ?? 0;
//   if (v <= 0) return '-';
//   final text = formatAdminMoney(v);
//   return r['listingType'] == 'RENT' ? '$text / month' : text;
// }
//
// class _EngagementPage extends ConsumerStatefulWidget {
//   const _EngagementPage({
//     required this.title,
//     required this.subtitle,
//     required this.topTitle,
//     required this.timeKey,
//     required this.timeLabel,
//     required this.load,
//     required this.showCount,
//   });
//
//   final String title, subtitle, topTitle, timeKey, timeLabel;
//   final Future<Map<String, dynamic>> Function(AdminApiRepository) load;
//   final bool showCount;
//
//   @override
//   ConsumerState<_EngagementPage> createState() => _EngagementPageState();
// }
//
// class _EngagementPageState extends ConsumerState<_EngagementPage> {
//   final _search = TextEditingController();
//   List<Map<String, dynamic>> _items = [];
//   List<Map<String, dynamic>> _top = [];
//   int _total = 0;
//   bool _loading = true;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(_refresh);
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   List<Map<String, dynamic>> _list(dynamic v) => (v as List? ?? const [])
//       .map((e) => Map<String, dynamic>.from(e as Map))
//       .toList();
//
//   Future<void> _refresh() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final data = await widget.load(ref.read(adminApiRepositoryProvider));
//       if (!mounted) return;
//       setState(() {
//         _items = _list(data['items']);
//         _top = _list(data['topProperties']);
//         _total = (data['total'] as num?)?.toInt() ?? _items.length;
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
//   @override
//   Widget build(BuildContext context) {
//     final q = _search.text.trim().toLowerCase();
//     final rows = q.isEmpty
//         ? _items
//         : _items.where((r) {
//             final hay = '${r['userName']} ${r['userEmail']} ${r['userMobile']} '
//                     '${r['propertyTitle']} ${r['locality']} ${r['category']}'
//                 .toLowerCase();
//             return hay.contains(q);
//           }).toList();
//     final users = _items.map((r) => r['userEmail']).toSet().length;
//
//     return AdminPageFrame(children: [
//       AdminPageHeading(
//         title: widget.title,
//         subtitle: widget.subtitle,
//         action: OutlinedButton.icon(
//           onPressed: _loading ? null : _refresh,
//           icon: const Icon(Icons.refresh_rounded, size: 18),
//           label: const Text('Refresh'),
//         ),
//       ),
//       if (_error != null)
//         Padding(
//           padding: const EdgeInsets.only(bottom: 14),
//           child: Text('Could not load data: $_error',
//               style: TextStyle(color: Colors.red.shade700)),
//         ),
//       if (_loading) const LinearProgressIndicator(minHeight: 2),
//       const SizedBox(height: 12),
//       Wrap(spacing: 12, runSpacing: 12, children: [
//         _stat('${widget.title} records', '$_total'),
//         _stat('Users (in list)', '$users'),
//         _stat('Properties (in list)',
//             '${_items.map((r) => r['propertyId']).toSet().length}'),
//       ]),
//       const SizedBox(height: 18),
//       if (_top.isNotEmpty)
//         AdminPanel(
//           title: widget.topTitle,
//           child: Column(children: [
//             for (var i = 0; i < _top.length; i++)
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 5),
//                 child: Row(children: [
//                   SizedBox(
//                       width: 26,
//                       child: Text('${i + 1}.',
//                           style: const TextStyle(fontWeight: FontWeight.w800))),
//                   Expanded(
//                       child: Text('${_top[i]['propertyTitle']}',
//                           maxLines: 1, overflow: TextOverflow.ellipsis)),
//                   Text('${_top[i]['count']}',
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w900, color: adminGreen)),
//                 ]),
//               ),
//           ]),
//         ),
//       const SizedBox(height: 18),
//       TextField(
//         controller: _search,
//         onChanged: (_) => setState(() {}),
//         decoration: const InputDecoration(
//           prefixIcon: Icon(Icons.search),
//           hintText: 'Search by user, email, phone or property',
//           border: OutlineInputBorder(),
//           isDense: true,
//         ),
//       ),
//       const SizedBox(height: 14),
//       if (!_loading && rows.isEmpty)
//         AdminEmptyState(
//             title: 'No ${widget.title.toLowerCase()} yet',
//             message: 'User activity will appear here as soon as it happens.')
//       else
//         ...rows.map(_row),
//     ]);
//   }
//
//   Widget _stat(String label, String value) => Container(
//         width: 190,
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(color: adminBorder),
//         ),
//         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Text(value,
//               style: const TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.w900,
//                   color: adminGreen)),
//           const SizedBox(height: 2),
//           Text(label,
//               style: const TextStyle(fontSize: 11, color: Color(0xFF74817A))),
//         ]),
//       );
//
//   Widget _row(Map<String, dynamic> r) {
//     final name = '${r['userName'] ?? ''}'.trim();
//     final who = name.isEmpty ? '${r['userEmail']}' : name;
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: adminBorder),
//       ),
//       child: Row(children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: SizedBox(
//             width: 70,
//             height: 56,
//             child: '${r['imageUrl'] ?? ''}'.isEmpty
//                 ? const ColoredBox(
//                     color: Color(0xFFEFF3F0),
//                     child: Icon(Icons.home_work_outlined))
//                 : AdminPropertyImage('${r['imageUrl']}'),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child:
//               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text('${r['propertyTitle']}',
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(fontWeight: FontWeight.w800)),
//             const SizedBox(height: 2),
//             Text(
//               [
//                 if ('${r['category'] ?? ''}'.isNotEmpty) '${r['category']}',
//                 if ('${r['listingType'] ?? ''}'.isNotEmpty)
//                   '${r['listingType']}',
//                 if ('${r['locality'] ?? ''}'.isNotEmpty) '${r['locality']}',
//                 _price(r),
//               ].join(' • '),
//               style: const TextStyle(fontSize: 11, color: Color(0xFF74817A)),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               '$who  •  ${r['userEmail']}'
//               '${'${r['userMobile'] ?? ''}'.isEmpty ? '' : '  •  ${r['userMobile']}'}',
//               style: const TextStyle(fontSize: 11.5),
//             ),
//           ]),
//         ),
//         const SizedBox(width: 10),
//         Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//           Text(_fmt(r[widget.timeKey]),
//               style:
//                   const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
//           Text(widget.timeLabel,
//               style: const TextStyle(fontSize: 10, color: Color(0xFF87928A))),
//           if (widget.showCount)
//             Padding(
//               padding: const EdgeInsets.only(top: 4),
//               child: AdminStatus('${r['viewCount'] ?? 1}x viewed'),
//             ),
//         ]),
//       ]),
//     );
//   }
// }
//
// class FavouritesAdminPage extends StatelessWidget {
//   const FavouritesAdminPage({super.key});
//
//   @override
//   Widget build(BuildContext context) => _EngagementPage(
//         title: 'Favourites',
//         subtitle: 'Properties saved by buyers, newest first.',
//         topTitle: 'Most favourited properties',
//         timeKey: 'createdAt',
//         timeLabel: 'Saved on',
//         load: (repo) => repo.favouritesOverview(),
//         showCount: false,
//       );
// }
//
// class HistoryAdminPage extends StatelessWidget {
//   const HistoryAdminPage({super.key});
//
//   @override
//   Widget build(BuildContext context) => _EngagementPage(
//         title: 'History',
//         subtitle: 'Properties users have viewed, most recent first.',
//         topTitle: 'Most viewed properties',
//         timeKey: 'viewedAt',
//         timeLabel: 'Last viewed',
//         load: (repo) => repo.historyOverview(),
//         showCount: true,
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_api_repository.dart';
import '../widgets/admin_widgets.dart';

String _fmt(dynamic raw) {
  final d = DateTime.tryParse((raw ?? '').toString())?.toLocal();
  if (d == null) return '-';
  const m = [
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
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '${d.day} ${m[d.month - 1]} ${d.year}, $h12:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String _price(Map<String, dynamic> r) {
  final v = (r['askingPrice'] as num?)?.toInt() ?? 0;
  if (v <= 0) return '-';
  final text = formatAdminMoney(v);
  return r['listingType'] == 'RENT' ? '$text / month' : text;
}

class _EngagementPage extends ConsumerStatefulWidget {
  const _EngagementPage({
    required this.title,
    required this.subtitle,
    required this.topTitle,
    required this.timeKey,
    required this.timeLabel,
    required this.load,
    required this.showCount,
    this.allowAdminHide = false,
  });

  final String title, subtitle, topTitle, timeKey, timeLabel;
  final Future<Map<String, dynamic>> Function(AdminApiRepository) load;
  final bool showCount;
  final bool allowAdminHide;

  @override
  ConsumerState<_EngagementPage> createState() => _EngagementPageState();
}

class _EngagementPageState extends ConsumerState<_EngagementPage> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _top = [];
  int _total = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _list(dynamic v) => (v as List? ?? const [])
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.load(ref.read(adminApiRepositoryProvider));
      if (!mounted) return;
      setState(() {
        _items = _list(data['items']);
        _top = _list(data['topProperties']);
        _total = (data['total'] as num?)?.toInt() ?? _items.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final rows = q.isEmpty
        ? _items
        : _items.where((r) {
            final hay = '${r['userName']} ${r['userEmail']} ${r['userMobile']} '
                    '${r['propertyTitle']} ${r['locality']} ${r['category']}'
                .toLowerCase();
            return hay.contains(q);
          }).toList();
    final users = _items.map((r) => r['userEmail']).toSet().length;

    return AdminPageFrame(children: [
      AdminPageHeading(
        title: widget.title,
        subtitle: widget.subtitle,
        action: OutlinedButton.icon(
          onPressed: _loading ? null : _refresh,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Refresh'),
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text('Could not load data: $_error',
              style: TextStyle(color: Colors.red.shade700)),
        ),
      if (_loading) const LinearProgressIndicator(minHeight: 2),
      const SizedBox(height: 12),
      Wrap(spacing: 12, runSpacing: 12, children: [
        _stat('${widget.title} records', '$_total'),
        _stat('Users (in list)', '$users'),
        _stat('Properties (in list)',
            '${_items.map((r) => r['propertyId']).toSet().length}'),
      ]),
      const SizedBox(height: 18),
      if (_top.isNotEmpty)
        AdminPanel(
          title: widget.topTitle,
          child: Column(children: [
            for (var i = 0; i < _top.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  SizedBox(
                      width: 26,
                      child: Text('${i + 1}.',
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  Expanded(
                      child: Text('${_top[i]['propertyTitle']}',
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text('${_top[i]['count']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, color: adminGreen)),
                ]),
              ),
          ]),
        ),
      const SizedBox(height: 18),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Search by user, email, phone or property',
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
      const SizedBox(height: 14),
      if (!_loading && rows.isEmpty)
        AdminEmptyState(
            title: 'No ${widget.title.toLowerCase()} yet',
            message: 'User activity will appear here as soon as it happens.')
      else
        ...rows.map(_row),
    ]);
  }

  Future<void> _hideHistory(Map<String, dynamic> row) async {
    final id = '${row['id'] ?? ''}'.trim();
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Cannot hide this record: missing history ID.')),
      );
      return;
    }

    final title = '${row['propertyTitle'] ?? 'this history record'}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hide from admin history?'),
        content: Text(
          '"$title" will disappear from the admin dashboard only. '
          'The user\'s history in the app and the database record will remain unchanged',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.visibility_off_outlined),
            label: const Text('Hide'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(adminApiRepositoryProvider).hideHistoryFromAdmin(id);
      if (!mounted) return;
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('History hidden from admin dashboard.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not hide history: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Widget _stat(String label, String value) => Container(
        width: 190,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: adminBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: adminGreen)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF74817A))),
        ]),
      );

  Widget _row(Map<String, dynamic> r) {
    final name = '${r['userName'] ?? ''}'.trim();
    final who = name.isEmpty ? '${r['userEmail']}' : name;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: adminBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 70,
              height: 56,
              child: '${r['imageUrl'] ?? ''}'.isEmpty
                  ? const ColoredBox(
                      color: Color(0xFFEFF3F0),
                      child: Icon(Icons.home_work_outlined))
                  : AdminPropertyImage('${r['imageUrl']}'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${r['propertyTitle']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                [
                  if ('${r['category'] ?? ''}'.isNotEmpty) '${r['category']}',
                  if ('${r['listingType'] ?? ''}'.isNotEmpty)
                    '${r['listingType']}',
                  if ('${r['locality'] ?? ''}'.isNotEmpty) '${r['locality']}',
                  _price(r),
                ].join(' • '),
                style: const TextStyle(fontSize: 11, color: Color(0xFF74817A)),
              ),
              const SizedBox(height: 4),
              Text(
                '$who  •  ${r['userEmail']}'
                '${'${r['userMobile'] ?? ''}'.isEmpty ? '' : '  •  ${r['userMobile']}'}',
                style: const TextStyle(fontSize: 11.5),
              ),
            ]),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmt(r[widget.timeKey]),
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              Text(
                widget.timeLabel,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF87928A),
                ),
              ),
              if (widget.showCount)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AdminStatus('${r['viewCount'] ?? 1}x viewed'),
                ),
              if (widget.allowAdminHide)
                IconButton(
                  tooltip: 'Hide from admin history only',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _hideHistory(r),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FavouritesAdminPage extends StatelessWidget {
  const FavouritesAdminPage({super.key});

  @override
  Widget build(BuildContext context) => _EngagementPage(
        title: 'Favourites',
        subtitle: 'Properties saved by buyers, newest first.',
        topTitle: 'Most favourited properties',
        timeKey: 'createdAt',
        timeLabel: 'Saved on',
        load: (repo) => repo.favouritesOverview(),
        showCount: false,
      );
}

class HistoryAdminPage extends StatelessWidget {
  const HistoryAdminPage({super.key});

  @override
  Widget build(BuildContext context) => _EngagementPage(
        title: 'History',
        subtitle: 'Properties users have viewed, most recent first.',
        topTitle: 'Most viewed properties',
        timeKey: 'viewedAt',
        timeLabel: 'Last viewed',
        load: (repo) => repo.historyOverview(),
        showCount: true,
        allowAdminHide: true,
      );
}
