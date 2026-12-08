// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../data/admin_api_repository.dart';
// import '../widgets/admin_widgets.dart';
//
// class UsersPage extends ConsumerStatefulWidget {
//   const UsersPage({super.key});
//
//   @override
//   ConsumerState<UsersPage> createState() => _UsersPageState();
// }
//
// class _UsersPageState extends ConsumerState<UsersPage> {
//   final TextEditingController searchController = TextEditingController();
//
//   List<_RegisteredUser> users = [];
//   bool loading = true;
//   bool saving = false;
//   String? error;
//
//   String selectedRole = 'All';
//   String selectedStatus = 'All';
//   String selectedActivity = 'All';
//
//   static const _activityDays = {
//     'Inactive 7+ days': 7,
//     'Inactive 30+ days': 30,
//     'Inactive 60+ days': 60,
//     'Inactive 90+ days': 90,
//   };
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUsers();
//   }
//
//   @override
//   void dispose() {
//     searchController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadUsers() async {
//     if (mounted) {
//       setState(() {
//         loading = true;
//         error = null;
//       });
//     }
//
//     try {
//       final response = await ref.read(adminApiRepositoryProvider).users();
//       final loadedUsers = response
//           .map(_RegisteredUser.fromJson)
//           .where((user) => user.role != 'Admin')
//           .toList()
//         ..sort((a, b) {
//           final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
//           final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
//           return bDate.compareTo(aDate);
//         });
//
//       if (!mounted) return;
//       setState(() {
//         users = loadedUsers;
//         loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         loading = false;
//         error = e.toString();
//       });
//     }
//   }
//
//   Future<void> _createUser() async {
//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const _UserEditorDialog(),
//     );
//     if (result == null || !mounted) return;
//
//     setState(() => saving = true);
//     try {
//       await ref.read(adminApiRepositoryProvider).createUser(result);
//       if (!mounted) return;
//       _showMessage('User account created successfully.');
//       await _loadUsers();
//     } catch (e) {
//       if (mounted) _showMessage(_friendlyError(e), isError: true);
//     } finally {
//       if (mounted) setState(() => saving = false);
//     }
//   }
//
//   Future<void> _editUser(_RegisteredUser user) async {
//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => _UserEditorDialog(user: user),
//     );
//     if (result == null || !mounted) return;
//
//     setState(() => saving = true);
//     try {
//       await ref.read(adminApiRepositoryProvider).updateUser(user.id, result);
//       if (!mounted) return;
//       _showMessage('User details updated successfully.');
//       await _loadUsers();
//     } catch (e) {
//       if (mounted) _showMessage(_friendlyError(e), isError: true);
//     } finally {
//       if (mounted) setState(() => saving = false);
//     }
//   }
//
//   Future<void> _deleteUser(_RegisteredUser user) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete user account?'),
//         content: Text(
//           'Are you sure you want to permanently delete ${user.name} '
//           '(${user.email})? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed != true || !mounted) return;
//
//     setState(() => saving = true);
//     try {
//       await ref.read(adminApiRepositoryProvider).deleteUser(user.id);
//       if (!mounted) return;
//       _showMessage('User account deleted.');
//       await _loadUsers();
//     } catch (e) {
//       if (mounted) _showMessage(_friendlyError(e), isError: true);
//     } finally {
//       if (mounted) setState(() => saving = false);
//     }
//   }
//
//   String _friendlyError(Object error) {
//     final message = error.toString().replaceFirst('Exception: ', '').trim();
//     return message.isEmpty ? 'The request could not be completed.' : message;
//   }
//
//   void _showMessage(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red.shade700 : null,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final filteredUsers = users.where((user) {
//       final query = searchController.text.trim().toLowerCase();
//       final matchesSearch = user.name.toLowerCase().contains(query) ||
//           user.email.toLowerCase().contains(query) ||
//           user.phone.toLowerCase().contains(query) ||
//           user.id.toLowerCase().contains(query);
//       final matchesRole = selectedRole == 'All' || user.role == selectedRole;
//       final matchesStatus = selectedStatus == 'All' ||
//           (selectedStatus == 'Active' && user.active) ||
//           (selectedStatus == 'Inactive' && !user.active);
//       final minDays = _activityDays[selectedActivity];
//       final matchesActivity = minDays == null || user.daysInactive >= minDays;
//       return matchesSearch && matchesRole && matchesStatus && matchesActivity;
//     }).toList();
//
//     final buyers = users.where((u) => u.role == 'Buyer').length;
//     final sellers = users.where((u) => u.role == 'Seller').length;
//     final active = users.where((u) => u.active).length;
//     final inactive30 =
//         users.where((u) => u.active && u.daysInactive >= 30).length;
//
//     return AdminPageFrame(
//       children: [
//         AdminPageHeading(
//           title: 'User Management',
//           subtitle:
//               'Manage registered Buyer and Seller accounts stored in the database.',
//           action: Wrap(
//             spacing: 8,
//             children: [
//               IconButton(
//                 tooltip: 'Refresh users',
//                 onPressed: loading || saving ? null : _loadUsers,
//                 icon: const Icon(Icons.refresh),
//               ),
//               FilledButton.icon(
//                 onPressed: loading || saving ? null : _createUser,
//                 icon: const Icon(Icons.person_add_alt_1),
//                 label: const Text('Add User'),
//               ),
//             ],
//           ),
//         ),
//         if (saving) const LinearProgressIndicator(minHeight: 3),
//         if (loading) const LinearProgressIndicator(minHeight: 3),
//         if (error != null) _errorPanel(),
//         if (!loading && error == null) ...[
//           AdminResponsiveGrid(
//             maxColumns: 4,
//             children: [
//               AdminMetricCard(
//                 title: 'Total Users',
//                 value: '${users.length}',
//                 icon: Icons.people_alt_rounded,
//               ),
//               AdminMetricCard(
//                 title: 'Buyers',
//                 value: '$buyers',
//                 icon: Icons.person_search_rounded,
//                 color: adminGreen,
//               ),
//               AdminMetricCard(
//                 title: 'Sellers',
//                 value: '$sellers',
//                 icon: Icons.storefront_rounded,
//                 color: const Color(0xFFE18A24),
//               ),
//               AdminMetricCard(
//                 title: 'Active Users',
//                 value: '$active',
//                 icon: Icons.verified_user_rounded,
//                 color: const Color(0xFF159A91),
//               ),
//               AdminMetricCard(
//                 title: 'Inactive 30+ days',
//                 value: '$inactive30',
//                 icon: Icons.person_off_rounded,
//                 color: const Color(0xFFE03131),
//               ),
//             ],
//           ),
//           const SizedBox(height: 22),
//           AdminPanel(
//             title: 'Registered Accounts',
//             subtitle:
//                 'Create, edit and delete Buyer and Seller accounts. Admin accounts are protected.',
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Wrap(
//                   spacing: 10,
//                   runSpacing: 10,
//                   children: [
//                     SizedBox(
//                       width: 280,
//                       child: TextField(
//                         controller: searchController,
//                         onChanged: (_) => setState(() {}),
//                         decoration: InputDecoration(
//                           hintText: 'Search name, email or phone...',
//                           prefixIcon: const Icon(Icons.search),
//                           suffixIcon: IconButton(
//                             icon: const Icon(Icons.close),
//                             onPressed: () {
//                               searchController.clear();
//                               setState(() {});
//                             },
//                           ),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                       ),
//                     ),
//                     _filterDropdown(
//                       value: selectedRole,
//                       values: const ['All', 'Buyer', 'Seller'],
//                       onChanged: (value) =>
//                           setState(() => selectedRole = value),
//                     ),
//                     _filterDropdown(
//                       value: selectedStatus,
//                       values: const ['All', 'Active', 'Inactive'],
//                       onChanged: (value) =>
//                           setState(() => selectedStatus = value),
//                     ),
//                     // _filterDropdown(
//                     //   value: selectedActivity,
//                     //   values: const [
//                     //     'All',
//                     //     'Inactive 7+ days',
//                     //     'Inactive 30+ days',
//                     //     'Inactive 60+ days',
//                     //     'Inactive 90+ days',
//                     //   ],
//                     //   onChanged: (value) =>
//                     //       setState(() => selectedActivity = value),
//                     // ),
//                   ],
//                 ),
//                 const SizedBox(height: 18),
//                 if (filteredUsers.isEmpty)
//                   const Padding(
//                     padding: EdgeInsets.all(35),
//                     child: Center(
//                       child: Column(
//                         children: [
//                           Icon(Icons.person_search_outlined,
//                               size: 46, color: Colors.grey),
//                           SizedBox(height: 10),
//                           Text(
//                             'No registered users found',
//                             style: TextStyle(fontWeight: FontWeight.w700),
//                           ),
//                           Text('Try changing your search or filters.'),
//                         ],
//                       ),
//                     ),
//                   )
//                 else
//                   ...filteredUsers.map((user) {
//                     return Column(
//                       children: [
//                         ListTile(
//                           contentPadding: const EdgeInsets.symmetric(
//                             vertical: 7,
//                             horizontal: 4,
//                           ),
//                           leading: CircleAvatar(
//                             backgroundColor: const Color(0xFFEAF0FF),
//                             child: Text(
//                               user.name.isEmpty
//                                   ? '?'
//                                   : user.name[0].toUpperCase(),
//                               style: const TextStyle(
//                                 color: adminBlue,
//                                 fontWeight: FontWeight.w900,
//                               ),
//                             ),
//                           ),
//                           title: Text(
//                             user.name,
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w800,
//                               fontSize: 13,
//                             ),
//                           ),
//                           subtitle: Padding(
//                             padding: const EdgeInsets.only(top: 5),
//                             child: Text(
//                               'Email: ${user.email}\n'
//                               'Ph.No: ${user.phone.isEmpty ? 'Mobile not provided' : user.phone}\n'
//                               'Role: ${user.role}\n'
//                               'Registered: ${user.registeredDate}\n'
//                               'Last active: ${user.lastActiveLabel}',
//                               style: const TextStyle(fontSize: 11),
//                             ),
//                           ),
//                           isThreeLine: true,
//                           trailing: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               AdminStatus(user.active ? 'Active' : 'Inactive'),
//                               PopupMenuButton<String>(
//                                 tooltip: 'User actions',
//                                 onSelected: (value) {
//                                   if (value == 'edit') _editUser(user);
//                                   if (value == 'delete') _deleteUser(user);
//                                 },
//                                 itemBuilder: (_) => const [
//                                   PopupMenuItem(
//                                     value: 'edit',
//                                     child: ListTile(
//                                       dense: true,
//                                       leading: Icon(Icons.edit_outlined),
//                                       title: Text('Edit'),
//                                     ),
//                                   ),
//                                   PopupMenuItem(
//                                     value: 'delete',
//                                     child: ListTile(
//                                       dense: true,
//                                       leading: Icon(Icons.delete_outline,
//                                           color: Colors.red),
//                                       title: Text('Delete',
//                                           style: TextStyle(color: Colors.red)),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         const Divider(height: 1),
//                       ],
//                     );
//                   }),
//                 const SizedBox(height: 12),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: Text(
//                     'Showing ${filteredUsers.length} of ${users.length} users',
//                     style: const TextStyle(color: Colors.grey, fontSize: 12),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _errorPanel() {
//     return AdminPanel(
//       title: 'Unable to load registered users',
//       subtitle: 'The backend did not return the user list.',
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             error ?? 'Unknown error',
//             style: const TextStyle(color: Colors.red, fontSize: 12),
//           ),
//           const SizedBox(height: 12),
//           FilledButton.icon(
//             onPressed: _loadUsers,
//             icon: const Icon(Icons.refresh),
//             label: const Text('Try again'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _filterDropdown({
//     required String value,
//     required List<String> values,
//     required ValueChanged<String> onChanged,
//   }) {
//     return SizedBox(
//       width: 125,
//       child: DropdownButtonFormField<String>(
//         initialValue: value,
//         isExpanded: true,
//         decoration: InputDecoration(
//           contentPadding:
//               const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//         items: values
//             .map((item) => DropdownMenuItem(value: item, child: Text(item)))
//             .toList(),
//         onChanged: (value) {
//           if (value != null) onChanged(value);
//         },
//       ),
//     );
//   }
// }
//
// class _UserEditorDialog extends StatefulWidget {
//   const _UserEditorDialog({this.user});
//
//   final _RegisteredUser? user;
//
//   @override
//   State<_UserEditorDialog> createState() => _UserEditorDialogState();
// }
//
// class _UserEditorDialogState extends State<_UserEditorDialog> {
//   final _formKey = GlobalKey<FormState>();
//   late final TextEditingController _name;
//   late final TextEditingController _email;
//   late final TextEditingController _mobile;
//   late final TextEditingController _password;
//
//   late String _role;
//   late bool _active;
//
//   bool get _editing => widget.user != null;
//
//   @override
//   void initState() {
//     super.initState();
//     final user = widget.user;
//     _name = TextEditingController(text: user?.name ?? '');
//     _email = TextEditingController(text: user?.email ?? '');
//     _mobile = TextEditingController(text: user?.phone ?? '');
//     _password = TextEditingController();
//     _role = user?.role ?? 'Buyer';
//     _active = user?.active ?? true;
//   }
//
//   @override
//   void dispose() {
//     _name.dispose();
//     _email.dispose();
//     _mobile.dispose();
//     _password.dispose();
//     super.dispose();
//   }
//
//   String? _required(String? value, String label) {
//     if (value == null || value.trim().isEmpty) return '$label is required.';
//     return null;
//   }
//
//   String? _validatePassword(String? value) {
//     if (!_editing && (value == null || value.isEmpty)) {
//       return 'Password is required.';
//     }
//     if (value != null && value.isNotEmpty && value.length < 8) {
//       return 'Password must contain at least 8 characters.';
//     }
//     if (value != null && value.length > 72) {
//       return 'Password cannot exceed 72 characters.';
//     }
//     return null;
//   }
//
//   void _submit() {
//     if (!_formKey.currentState!.validate()) return;
//
//     final payload = <String, dynamic>{
//       'fullName': _name.text.trim(),
//       'email': _email.text.trim(),
//       'mobile': _mobile.text.trim(),
//       'role': _role.toUpperCase(),
//       'active': _active,
//       'password': _password.text.isEmpty ? null : _password.text,
//     };
//     Navigator.of(context).pop(payload);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text(_editing ? 'Edit User' : 'Add New User'),
//       content: SizedBox(
//         width: 440,
//         child: SingleChildScrollView(
//           child: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextFormField(
//                   controller: _name,
//                   textCapitalization: TextCapitalization.words,
//                   decoration: const InputDecoration(
//                     labelText: 'Full name',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     final required = _required(value, 'Full name');
//                     if (required != null) return required;
//                     if (value!.trim().length < 2 || value.trim().length > 100) {
//                       return 'Name must contain 2 to 100 characters.';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 TextFormField(
//                   controller: _email,
//                   keyboardType: TextInputType.emailAddress,
//                   decoration: const InputDecoration(
//                     labelText: 'Email address',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     final required = _required(value, 'Email');
//                     if (required != null) return required;
//                     if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
//                         .hasMatch(value!.trim())) {
//                       return 'Enter a valid email address.';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 TextFormField(
//                   controller: _mobile,
//                   keyboardType: TextInputType.phone,
//                   decoration: const InputDecoration(
//                     labelText: 'Mobile number (optional)',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 DropdownButtonFormField<String>(
//                   initialValue: _role,
//                   decoration: const InputDecoration(
//                     labelText: 'Account role',
//                     border: OutlineInputBorder(),
//                   ),
//                   items: const [
//                     DropdownMenuItem(value: 'Buyer', child: Text('Buyer')),
//                     DropdownMenuItem(value: 'Seller', child: Text('Seller')),
//                   ],
//                   onChanged: (value) {
//                     if (value != null) setState(() => _role = value);
//                   },
//                 ),
//                 const SizedBox(height: 8),
//                 SwitchListTile(
//                   contentPadding: EdgeInsets.zero,
//                   title: const Text('Account active'),
//                   value: _active,
//                   onChanged: (value) => setState(() => _active = value),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _password,
//                   obscureText: true,
//                   decoration: InputDecoration(
//                     labelText: _editing
//                         ? 'New password (leave blank to keep current)'
//                         : 'Password',
//                     helperText: _editing
//                         ? 'Enter a new password only if you want to change it.'
//                         : 'Minimum 8 characters.',
//                     border: const OutlineInputBorder(),
//                   ),
//                   validator: _validatePassword,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: const Text('Cancel'),
//         ),
//         FilledButton(
//           onPressed: _submit,
//           child: Text(_editing ? 'Save Changes' : 'Create User'),
//         ),
//       ],
//     );
//   }
// }
//
// class _RegisteredUser {
//   const _RegisteredUser({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.role,
//     required this.active,
//     this.createdAt,
//     this.lastActiveAt,
//   });
//
//   final String id;
//   final String name;
//   final String email;
//   final String phone;
//   final String role;
//   final bool active;
//   final DateTime? createdAt;
//   final DateTime? lastActiveAt;
//
//   DateTime? get lastSeen => lastActiveAt ?? createdAt;
//
//   int get daysInactive {
//     final seen = lastSeen;
//     if (seen == null) return 0;
//     return DateTime.now().difference(seen.toLocal()).inDays;
//   }
//
//   String get lastActiveLabel {
//     final seen = lastSeen;
//     if (seen == null) return 'Unavailable';
//     final d = daysInactive;
//     final when = d == 0
//         ? 'Today'
//         : d == 1
//             ? 'Yesterday'
//             : '$d days ago';
//     return when;
//   }
//
//   String get registeredDate {
//     if (createdAt == null) return 'Unavailable';
//     final d = createdAt!;
//     return '${d.day.toString().padLeft(2, '0')}/'
//         '${d.month.toString().padLeft(2, '0')}/'
//         '${d.year}';
//   }
//
//   factory _RegisteredUser.fromJson(Map<String, dynamic> json) {
//     final rawRole = (json['role'] ?? 'BUYER').toString().toUpperCase();
//     final displayRole = switch (rawRole) {
//       'BUYER' => 'Buyer',
//       'SELLER' => 'Seller',
//       'ADMIN' => 'Admin',
//       _ => rawRole,
//     };
//
//     return _RegisteredUser(
//       id: (json['id'] ?? '').toString(),
//       name: (json['fullName'] ?? 'Unknown User').toString(),
//       email: (json['email'] ?? '').toString(),
//       phone: (json['mobile'] ?? '').toString(),
//       role: displayRole,
//       active: json['active'] == true,
//       createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
//       lastActiveAt: DateTime.tryParse((json['lastActiveAt'] ?? '').toString()),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_api_repository.dart';
import '../widgets/admin_widgets.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key, this.initialSearch = ''});

  final String initialSearch;

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final TextEditingController searchController = TextEditingController();

  List<_RegisteredUser> users = [];
  bool loading = true;
  bool saving = false;
  String? error;

  String selectedRole = 'All';
  String selectedStatus = 'All';
  String selectedInactiveDays = '7+ days';

  static const _activeWithinDays = 7;
  static const _inactiveDays = {
    '7+ days': 7,
    '30+ days': 30,
    '60+ days': 60,
    '90+ days': 90,
  };

  @override
  void initState() {
    super.initState();
    searchController.text = widget.initialSearch;
    _loadUsers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final response = await ref.read(adminApiRepositoryProvider).users();
      final loadedUsers = response
          .map(_RegisteredUser.fromJson)
          .where((user) => user.role != 'Admin')
          .toList()
        ..sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });

      if (!mounted) return;
      setState(() {
        users = loadedUsers;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  Future<void> _createUser() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _UserEditorDialog(),
    );
    if (result == null || !mounted) return;

    setState(() => saving = true);
    try {
      await ref.read(adminApiRepositoryProvider).createUser(result);
      if (!mounted) return;
      _showMessage('User account created successfully.');
      await _loadUsers();
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _editUser(_RegisteredUser user) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UserEditorDialog(user: user),
    );
    if (result == null || !mounted) return;

    setState(() => saving = true);
    try {
      await ref.read(adminApiRepositoryProvider).updateUser(user.id, result);
      if (!mounted) return;
      _showMessage('User details updated successfully.');
      await _loadUsers();
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _deleteUser(_RegisteredUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete user account?'),
        content: Text(
          'Are you sure you want to permanently delete ${user.name} '
          '(${user.email})? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => saving = true);
    try {
      await ref.read(adminApiRepositoryProvider).deleteUser(user.id);
      if (!mounted) return;
      _showMessage('User account deleted.');
      await _loadUsers();
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _remindInactive() async {
    final days = _inactiveDays[selectedInactiveDays] ?? 7;

    final count = users.where((u) => u.active && u.daysInactive >= days).length;
    if (count == 0) {
      _showMessage('No active users are inactive for $days+ days.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send reminder?'),
        content: Text(
          'Send a notification to $count user(s) inactive for $days+ days?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => saving = true);
    try {
      final res =
          await ref.read(adminApiRepositoryProvider).remindInactiveUsers(days);
      if (mounted) {
        _showMessage('Reminder sent to ${res['sent'] ?? count} user(s).');
      }
    } catch (e) {
      if (mounted) _showMessage(_friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    return message.isEmpty ? 'The request could not be completed.' : message;
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inactiveLimit = _inactiveDays[selectedInactiveDays] ?? 7;

    final filteredUsers = users.where((user) {
      final query = searchController.text.trim().toLowerCase();
      final matchesSearch = user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.phone.toLowerCase().contains(query) ||
          user.id.toLowerCase().contains(query);
      final matchesRole = selectedRole == 'All' || user.role == selectedRole;
      final matchesStatus = selectedStatus == 'All' ||
          (selectedStatus == 'Active' &&
              user.active &&
              user.daysInactive < _activeWithinDays) ||
          (selectedStatus == 'Inactive' &&
              user.active &&
              user.daysInactive >= inactiveLimit);
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();

    final buyers = users.where((u) => u.role == 'Buyer').length;
    final sellers = users.where((u) => u.role == 'Seller').length;
    final active = users
        .where((u) => u.active && u.daysInactive < _activeWithinDays)
        .length;
    final inactive30 =
        users.where((u) => u.active && u.daysInactive >= 30).length;

    return AdminPageFrame(
      children: [
        AdminPageHeading(
          title: 'User Management',
          subtitle:
              'Manage registered Buyer and Seller accounts stored in the database.',
          action: Wrap(
            spacing: 8,
            children: [
              IconButton(
                tooltip: 'Refresh users',
                onPressed: loading || saving ? null : _loadUsers,
                icon: const Icon(Icons.refresh),
              ),
              FilledButton.icon(
                onPressed: loading || saving ? null : _createUser,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add User'),
              ),
            ],
          ),
        ),
        if (saving) const LinearProgressIndicator(minHeight: 3),
        if (loading) const LinearProgressIndicator(minHeight: 3),
        if (error != null) _errorPanel(),
        if (!loading && error == null) ...[
          AdminResponsiveGrid(
            maxColumns: 4,
            children: [
              AdminMetricCard(
                title: 'Total Users',
                value: '${users.length}',
                icon: Icons.people_alt_rounded,
              ),
              AdminMetricCard(
                title: 'Buyers',
                value: '$buyers',
                icon: Icons.person_search_rounded,
                color: adminGreen,
              ),
              AdminMetricCard(
                title: 'Sellers',
                value: '$sellers',
                icon: Icons.storefront_rounded,
                color: const Color(0xFFE18A24),
              ),
              AdminMetricCard(
                title: 'Active Users',
                value: '$active',
                icon: Icons.verified_user_rounded,
                color: const Color(0xFF159A91),
              ),
              AdminMetricCard(
                title: 'Inactive 30+ days',
                value: '$inactive30',
                icon: Icons.person_off_rounded,
                color: const Color(0xFFE03131),
              ),
            ],
          ),
          const SizedBox(height: 22),
          AdminPanel(
            title: 'Registered Accounts',
            subtitle:
                'Create, edit and delete Buyer and Seller accounts. Admin accounts are protected.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search name, email or phone...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    _filterDropdown(
                      value: selectedRole,
                      values: const ['All', 'Buyer', 'Seller'],
                      onChanged: (value) =>
                          setState(() => selectedRole = value),
                    ),
                    _filterDropdown(
                      value: selectedStatus,
                      values: const ['All', 'Active', 'Inactive'],
                      onChanged: (value) =>
                          setState(() => selectedStatus = value),
                    ),
                    if (selectedStatus == 'Inactive') ...[
                      _filterDropdown(
                        width: 140,
                        value: selectedInactiveDays,
                        values: _inactiveDays.keys.toList(),
                        onChanged: (value) =>
                            setState(() => selectedInactiveDays = value),
                      ),
                      FilledButton.icon(
                        onPressed: loading || saving ? null : _remindInactive,
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: const Text('Remind these users'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                if (filteredUsers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(35),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.person_search_outlined,
                              size: 46, color: Colors.grey),
                          SizedBox(height: 10),
                          Text(
                            'No registered users found',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text('Try changing your search or filters.'),
                        ],
                      ),
                    ),
                  )
                else
                  ...filteredUsers.map((user) {
                    return Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFEAF0FF),
                            child: Text(
                              user.name.isEmpty
                                  ? '?'
                                  : user.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: adminBlue,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          title: Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              'Email: ${user.email}\n'
                              'Ph.No: ${user.phone.isEmpty ? 'Mobile not provided' : user.phone}\n'
                              'Role: ${user.role}\n'
                              'Registered: ${user.registeredDate}\n'
                              'Last active: ${user.lastActiveLabel}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AdminStatus(!user.active
                                  ? 'Disabled'
                                  : user.daysInactive >= _activeWithinDays
                                      ? 'Inactive'
                                      : 'Active'),
                              PopupMenuButton<String>(
                                tooltip: 'User actions',
                                onSelected: (value) {
                                  if (value == 'edit') _editUser(user);
                                  if (value == 'delete') _deleteUser(user);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      dense: true,
                                      leading: Icon(Icons.edit_outlined),
                                      title: Text('Edit'),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      dense: true,
                                      leading: Icon(Icons.delete_outline,
                                          color: Colors.red),
                                      title: Text('Delete',
                                          style: TextStyle(color: Colors.red)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    );
                  }),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Showing ${filteredUsers.length} of ${users.length} users',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _errorPanel() {
    return AdminPanel(
      title: 'Unable to load registered users',
      subtitle: 'The backend did not return the user list.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error ?? 'Unknown error',
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loadUsers,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
    double width = 125,
  }) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        key: ValueKey('$width-$value'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: values
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }
}

class _UserEditorDialog extends StatefulWidget {
  const _UserEditorDialog({this.user});

  final _RegisteredUser? user;

  @override
  State<_UserEditorDialog> createState() => _UserEditorDialogState();
}

class _UserEditorDialogState extends State<_UserEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _mobile;
  late final TextEditingController _password;

  late String _role;
  late bool _active;

  bool get _editing => widget.user != null;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _name = TextEditingController(text: user?.name ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _mobile = TextEditingController(text: user?.phone ?? '');
    _password = TextEditingController();
    _role = user?.role ?? 'Buyer';
    _active = user?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required.';
    return null;
  }

  String? _validatePassword(String? value) {
    if (!_editing && (value == null || value.isEmpty)) {
      return 'Password is required.';
    }
    if (value != null && value.isNotEmpty && value.length < 8) {
      return 'Password must contain at least 8 characters.';
    }
    if (value != null && value.length > 72) {
      return 'Password cannot exceed 72 characters.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final payload = <String, dynamic>{
      'fullName': _name.text.trim(),
      'email': _email.text.trim(),
      'mobile': _mobile.text.trim(),
      'role': _role.toUpperCase(),
      'active': _active,
      'password': _password.text.isEmpty ? null : _password.text,
    };
    Navigator.of(context).pop(payload);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_editing ? 'Edit User' : 'Add New User'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final required = _required(value, 'Full name');
                    if (required != null) return required;
                    if (value!.trim().length < 2 || value.trim().length > 100) {
                      return 'Name must contain 2 to 100 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final required = _required(value, 'Email');
                    if (required != null) return required;
                    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value!.trim())) {
                      return 'Enter a valid email address.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(
                    labelText: 'Account role',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Buyer', child: Text('Buyer')),
                    DropdownMenuItem(value: 'Seller', child: Text('Seller')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _role = value);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Account active'),
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: _editing
                        ? 'New password (leave blank to keep current)'
                        : 'Password',
                    helperText: _editing
                        ? 'Enter a new password only if you want to change it.'
                        : 'Minimum 8 characters.',
                    border: const OutlineInputBorder(),
                  ),
                  validator: _validatePassword,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_editing ? 'Save Changes' : 'Create User'),
        ),
      ],
    );
  }
}

class _RegisteredUser {
  const _RegisteredUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.active,
    this.createdAt,
    this.lastActiveAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool active;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;

  DateTime? get lastSeen => lastActiveAt ?? createdAt;

  int get daysInactive {
    final seen = lastSeen;
    if (seen == null) return 0;
    return DateTime.now().difference(seen.toLocal()).inDays;
  }

  String get lastActiveLabel {
    final seen = lastSeen;
    if (seen == null) return 'Unavailable';
    final d = daysInactive;
    if (d == 0) return 'Today';
    if (d == 1) return 'Yesterday';
    return '$d days ago';
  }

  String get registeredDate {
    if (createdAt == null) return 'Unavailable';
    final d = createdAt!;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  factory _RegisteredUser.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] ?? 'BUYER').toString().toUpperCase();
    final displayRole = switch (rawRole) {
      'BUYER' => 'Buyer',
      'SELLER' => 'Seller',
      'ADMIN' => 'Admin',
      _ => rawRole,
    };

    return _RegisteredUser(
      id: (json['id'] ?? '').toString(),
      name: (json['fullName'] ?? 'Unknown User').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['mobile'] ?? '').toString(),
      role: displayRole,
      active: json['active'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      lastActiveAt: DateTime.tryParse((json['lastActiveAt'] ?? '').toString()),
    );
  }
}
