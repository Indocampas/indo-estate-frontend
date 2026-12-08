// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../data/admin_data_provider.dart';
// import '../widgets/admin_widgets.dart';
//
// class VerificationPage extends ConsumerStatefulWidget {
//   const VerificationPage({super.key});
//
//   @override
//   ConsumerState<VerificationPage> createState() => _VerificationPageState();
// }
//
// class _VerificationPageState extends ConsumerState<VerificationPage> {
//   bool _loading = true;
//   String? _error;
//   final Set<String> _updating = {};
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(_load);
//   }
//
//   Future<void> _load() async {
//     try {
//       await refreshAdminProperties(ref);
//       if (mounted) {
//         setState(() {
//           _loading = false;
//           _error = null;
//         });
//       }
//     } catch (error) {
//       if (mounted) {
//         setState(() {
//           _loading = false;
//           _error = error.toString();
//         });
//       }
//     }
//   }
//
//   Future<void> _setStatus(String id, String status) async {
//     setState(() => _updating.add(id));
//     try {
//       await updateAdminPropertyStatus(ref, id, status);
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(status == 'Verified'
//                   ? 'Property verified and published for Buyer discovery.'
//                   : 'Property status updated to $status.')),
//         );
//       }
//     } catch (error) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Could not update property: $error')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _updating.remove(id));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final properties = ref.watch(adminPropertiesProvider);
//     final pending = properties.where((p) => p.status == 'Pending').toList();
//     final verified = properties.where((p) => p.status == 'Verified').toList();
//     final rejected = properties.where((p) => p.status == 'Rejected').toList();
//
//     if (_loading) {
//       return const AdminPageFrame(children: [
//         AdminPageHeading(
//             title: 'Property verification',
//             subtitle: 'Loading real submissions from the backend...'),
//         Center(
//             child: Padding(
//                 padding: EdgeInsets.all(40),
//                 child: CircularProgressIndicator())),
//       ]);
//     }
//     if (_error != null) {
//       return AdminPageFrame(children: [
//         const AdminPageHeading(
//             title: 'Property verification',
//             subtitle: 'Review seller property submissions.'),
//         AdminEmptyState(title: 'Backend data unavailable', message: _error!),
//         Align(
//             alignment: Alignment.centerLeft,
//             child: OutlinedButton.icon(
//                 onPressed: () {
//                   setState(() => _loading = true);
//                   _load();
//                 },
//                 icon: const Icon(Icons.refresh),
//                 label: const Text('Retry'))),
//       ]);
//     }
//
//     return AdminPageFrame(children: [
//       const AdminPageHeading(
//           title: 'Property verification',
//           subtitle:
//               'Review actual Seller submissions stored in MongoDB before making them visible to nearby Buyers.'),
//       AdminResponsiveGrid(maxColumns: 3, children: [
//         AdminMetricCard(
//             title: 'Pending review',
//             value: '${pending.length}',
//             icon: Icons.pending_actions,
//             color: const Color(0xFFE18A24)),
//         AdminMetricCard(
//             title: 'Verified',
//             value: '${verified.length}',
//             icon: Icons.verified,
//             color: adminGreen),
//         AdminMetricCard(
//             title: 'Rejected',
//             value: '${rejected.length}',
//             icon: Icons.cancel,
//             color: const Color(0xFFD44D55)),
//       ]),
//       const SizedBox(height: 18),
//       if (pending.isEmpty)
//         const AdminEmptyState(
//             title: 'No pending properties',
//             message:
//                 'New Seller submissions will appear here when they are saved to the backend.')
//       else
//         AdminPanel(
//           title: 'Awaiting verification',
//           child: Column(
//               children: pending
//                   .map((p) => ListTile(
//                         contentPadding: const EdgeInsets.symmetric(vertical: 8),
//                         leading: AdminPropertyImage(p.imageUrl),
//                         title: Text(p.title,
//                             style: const TextStyle(
//                                 fontWeight: FontWeight.w900, fontSize: 12)),
//                         subtitle: Text(
//                             '${p.seller} • ${p.location}\n${p.latitude?.toStringAsFixed(5) ?? 'No GPS'}, ${p.longitude?.toStringAsFixed(5) ?? 'No GPS'}',
//                             style: const TextStyle(fontSize: 10)),
//                         isThreeLine: true,
//                         trailing: _updating.contains(p.id)
//                             ? const SizedBox(
//                                 width: 28,
//                                 height: 28,
//                                 child:
//                                     CircularProgressIndicator(strokeWidth: 2))
//                             : Wrap(children: [
//                                 IconButton(
//                                     tooltip: 'Reject',
//                                     onPressed: () =>
//                                         _setStatus(p.id, 'Rejected'),
//                                     icon: const Icon(Icons.close,
//                                         color: Colors.redAccent)),
//                                 IconButton(
//                                     tooltip: 'Approve and publish',
//                                     onPressed: () =>
//                                         _setStatus(p.id, 'Verified'),
//                                     icon: const Icon(Icons.check_circle,
//                                         color: adminGreen)),
//                               ]),
//                       ))
//                   .toList()),
//         ),
//       const SizedBox(height: 16),
//       AdminPanel(
//         title: 'Reviewed properties',
//         child: Column(
//             children: [...verified, ...rejected]
//                 .map((p) => ListTile(
//                       contentPadding: EdgeInsets.zero,
//                       leading: AdminPropertyImage(p.imageUrl),
//                       title: Text(p.title,
//                           style: const TextStyle(
//                               fontSize: 12, fontWeight: FontWeight.w800)),
//                       subtitle: Text(p.location,
//                           style: const TextStyle(fontSize: 10)),
//                       trailing: AdminStatus(p.status),
//                     ))
//                 .toList()),
//       ),
//     ]);
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_data_provider.dart';
import '../widgets/admin_widgets.dart';

class VerificationPage extends ConsumerStatefulWidget {
  const VerificationPage({super.key});

  @override
  ConsumerState<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends ConsumerState<VerificationPage> {
  bool _loading = true;
  String? _error;
  final Set<String> _updating = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    try {
      await refreshAdminProperties(ref);
      if (mounted) {
        setState(() {
          _loading = false;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _setStatus(String id, String status) async {
    setState(() => _updating.add(id));
    try {
      await updateAdminPropertyStatus(ref, id, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(switch (status) {
            'Verified' => 'Property marked as verified.',
            'Rejected' => 'Property taken down. The seller was notified.',
            'Published' => 'Property is live for buyers again.',
            _ => 'Property status updated to $status.',
          })),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update property: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final properties = ref.watch(adminPropertiesProvider);
    final live = properties.where((p) => p.status == 'Published').toList();
    final verified = properties.where((p) => p.status == 'Verified').toList();
    final rejected = properties
        .where((p) => p.status == 'Rejected' || p.status == 'Needs Information')
        .toList();
    final pending = properties.where((p) => p.status == 'Pending').toList();

    if (_loading) {
      return const AdminPageFrame(children: [
        AdminPageHeading(
            title: 'Property moderation',
            subtitle: 'Loading listings from the backend...'),
        Center(
            child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator())),
      ]);
    }
    if (_error != null) {
      return AdminPageFrame(children: [
        const AdminPageHeading(
            title: 'Property moderation',
            subtitle: 'Review live seller listings.'),
        AdminEmptyState(title: 'Backend data unavailable', message: _error!),
        Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _loading = true);
                  _load();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'))),
      ]);
    }

    return AdminPageFrame(children: [
      const AdminPageHeading(
          title: 'Property moderation',
          subtitle:
              'Listings go live as soon as a Seller publishes them. Use this page to take a listing down, mark it verified, or restore it.'),
      AdminResponsiveGrid(maxColumns: 3, children: [
        AdminMetricCard(
            title: 'Live (not verified)',
            value: '${live.length + pending.length}',
            icon: Icons.pending_actions,
            color: const Color(0xFFE18A24)),
        AdminMetricCard(
            title: 'Verified',
            value: '${verified.length}',
            icon: Icons.verified,
            color: adminGreen),
        AdminMetricCard(
            title: 'Rejected',
            value: '${rejected.length}',
            icon: Icons.cancel,
            color: const Color(0xFFD44D55)),
      ]),
      const SizedBox(height: 18),
      if (live.isEmpty && pending.isEmpty)
        const AdminEmptyState(
            title: 'No unverified live listings',
            message:
                'New Seller listings appear here as soon as they are published.')
      else
        AdminPanel(
          title: 'Live listings',
          child: Column(
              children: [...live, ...pending]
                  .map((p) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        leading: AdminPropertyImage(p.imageUrl),
                        title: Text(p.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 12)),
                        subtitle: Text(
                            '${p.seller} • ${p.location}\n${p.latitude?.toStringAsFixed(5) ?? 'No GPS'}, ${p.longitude?.toStringAsFixed(5) ?? 'No GPS'}',
                            style: const TextStyle(fontSize: 10)),
                        isThreeLine: true,
                        trailing: _updating.contains(p.id)
                            ? const SizedBox(
                                width: 28,
                                height: 28,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : Wrap(children: [
                                IconButton(
                                    tooltip: 'Take down (reject)',
                                    onPressed: () =>
                                        _setStatus(p.id, 'Rejected'),
                                    icon: const Icon(Icons.close,
                                        color: Colors.redAccent)),
                                IconButton(
                                    tooltip: 'Mark as verified',
                                    onPressed: () =>
                                        _setStatus(p.id, 'Verified'),
                                    icon: const Icon(Icons.check_circle,
                                        color: adminGreen)),
                              ]),
                      ))
                  .toList()),
        ),
      const SizedBox(height: 16),
      AdminPanel(
        title: 'Verified & taken-down listings',
        child: Column(
            children: [...verified, ...rejected]
                .map((p) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: AdminPropertyImage(p.imageUrl),
                      title: Text(p.title,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w800)),
                      subtitle: Text(p.location,
                          style: const TextStyle(fontSize: 10)),
                      trailing: p.status == 'Verified'
                          ? AdminStatus(p.status)
                          : Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                  AdminStatus(p.status),
                                  TextButton(
                                      onPressed: _updating.contains(p.id)
                                          ? null
                                          : () => _setStatus(p.id, 'Published'),
                                      child: const Text('Restore')),
                                ]),
                    ))
                .toList()),
      ),
    ]);
  }
}
