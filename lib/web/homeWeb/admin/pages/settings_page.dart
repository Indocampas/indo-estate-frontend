// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../widgets/admin_widgets.dart';
//
// class SettingsPage extends StatefulWidget {
//   const SettingsPage({super.key});
//
//   @override
//   State<SettingsPage> createState() => _SettingsPageState();
// }
//
// class _SettingsPageState extends State<SettingsPage> {
//   String _language = 'English';
//   String _currency = 'INR (₹)';
//   bool _compactTables = false;
//   String _adminName = '';
//   String _adminEmail = '';
//   String _adminMobile = '';
//   String _adminRole = 'ADMIN';
//
//   bool _loading = true;
//   bool _saving = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }
//
//   Future<void> _load() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       if (!mounted) return;
//
//       setState(() {
//         _language = prefs.getString('admin_language') ?? 'English';
//         _currency = prefs.getString('admin_currency') ?? 'INR (₹)';
//         _compactTables = prefs.getBool('admin_compact_tables') ?? false;
//
//         _adminName = prefs.getString('admin_profile_name') ?? '';
//         _adminEmail = prefs.getString('admin_profile_email') ?? '';
//         _adminMobile = prefs.getString('admin_profile_mobile') ?? '';
//         _adminRole = prefs.getString('admin_profile_role') ?? 'ADMIN';
//
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() => _loading = false);
//       _showMessage('Unable to load settings: $e', error: true);
//     }
//   }
//
//   Future<void> _save() async {
//     if (_saving) return;
//
//     setState(() => _saving = true);
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       await prefs.setString('admin_language', _language);
//       await prefs.setString('admin_currency', _currency);
//       await prefs.setBool(
//         'admin_compact_tables',
//         _compactTables,
//       );
//
//       if (!mounted) return;
//
//       _showMessage('Dashboard preferences saved successfully.');
//     } catch (e) {
//       if (!mounted) return;
//       _showMessage('Unable to save preferences: $e', error: true);
//     } finally {
//       if (mounted) {
//         setState(() => _saving = false);
//       }
//     }
//   }
//
//   Future<void> _editProfile() async {
//     final nameController = TextEditingController(text: _adminName);
//     final mobileController = TextEditingController(text: _adminMobile);
//
//     final formKey = GlobalKey<FormState>();
//
//     final result = await showDialog<Map<String, String>>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text('Edit Admin Profile'),
//           content: SizedBox(
//             width: 420,
//             child: Form(
//               key: formKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextFormField(
//                     controller: nameController,
//                     decoration: const InputDecoration(
//                       labelText: 'Full name',
//                       prefixIcon: Icon(Icons.person_outline),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Enter your full name';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 14),
//                   TextFormField(
//                     controller: mobileController,
//                     keyboardType: TextInputType.phone,
//                     decoration: const InputDecoration(
//                       labelText: 'Mobile number',
//                       prefixIcon: Icon(Icons.phone_outlined),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Enter your mobile number';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 12),
//                   const Text(
//                     'These changes are saved locally on this device. '
//                     'Server-side profile updates require a backend API.',
//                     style: TextStyle(
//                       fontSize: 11,
//                       color: Colors.deepOrange,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext),
//               child: const Text('Cancel'),
//             ),
//             FilledButton(
//               onPressed: () {
//                 if (formKey.currentState!.validate()) {
//                   Navigator.pop(dialogContext, {
//                     'name': nameController.text.trim(),
//                     'mobile': mobileController.text.trim(),
//                   });
//                 }
//               },
//               child: const Text('Save Changes'),
//             ),
//           ],
//         );
//       },
//     );
//
//     nameController.dispose();
//     mobileController.dispose();
//
//     if (result == null) return;
//
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       await prefs.setString(
//         'admin_profile_name',
//         result['name']!,
//       );
//       await prefs.setString(
//         'admin_profile_mobile',
//         result['mobile']!,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _adminName = result['name']!;
//         _adminMobile = result['mobile']!;
//       });
//
//       _showMessage('Local profile information updated.');
//     } catch (e) {
//       if (!mounted) return;
//       _showMessage('Unable to update profile: $e', error: true);
//     }
//   }
//
//   Future<void> _changePasswordInfo() async {
//     await showDialog<void>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Change Password'),
//         content: const Text(
//           'Password changes must be verified by the backend. '
//           'The current backend integration does not yet provide '
//           'a confirmed admin password-change endpoint.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _reset() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Reset dashboard preferences?'),
//         content: const Text(
//           'Language, currency and table display will return to '
//           'their default values.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Reset'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     setState(() {
//       _language = 'English';
//       _currency = 'INR (₹)';
//       _compactTables = false;
//     });
//
//     await _save();
//   }
//
//   void _showMessage(String message, {bool error = false}) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: error ? Colors.red.shade700 : adminBlue,
//       ),
//     );
//   }
//
//   String get _initial {
//     final name = _adminName.trim();
//     return name.isEmpty ? 'A' : name[0].toUpperCase();
//   }
//
//   Widget _profileDetail({
//     required IconData icon,
//     required String title,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 19, color: adminBlue),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 11,
//                     color: Colors.grey,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 SelectableText(
//                   value.isEmpty ? 'Not available' : value,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _profileCard() {
//     return AdminPanel(
//       title: 'Admin Profile',
//       subtitle: 'View and manage your administrator account.',
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               CircleAvatar(
//                 radius: 31,
//                 backgroundColor: adminBlue.withValues(alpha: 0.12),
//                 child: Text(
//                   _initial,
//                   style: const TextStyle(
//                     fontSize: 25,
//                     fontWeight: FontWeight.w900,
//                     color: adminBlue,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 15),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       _adminName.isEmpty ? 'Administrator' : _adminName,
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w900,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       _adminEmail.isEmpty
//                           ? 'Admin email not available'
//                           : _adminEmail,
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 7),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.green.withValues(alpha: 0.10),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         _adminRole,
//                         style: const TextStyle(
//                           color: Colors.green,
//                           fontSize: 10,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               OutlinedButton.icon(
//                 onPressed: _editProfile,
//                 icon: const Icon(Icons.edit_outlined, size: 17),
//                 label: const Text('Edit Profile'),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           const Divider(height: 1),
//           LayoutBuilder(
//             builder: (context, constraints) {
//               final columns = constraints.maxWidth > 650 ? 2 : 1;
//
//               return GridView.count(
//                 crossAxisCount: columns,
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 childAspectRatio: columns == 2 ? 5.5 : 5,
//                 children: [
//                   _profileDetail(
//                     icon: Icons.person_outline,
//                     title: 'Full Name',
//                     value: _adminName,
//                   ),
//                   _profileDetail(
//                     icon: Icons.email_outlined,
//                     title: 'Email Address',
//                     value: _adminEmail,
//                   ),
//                   _profileDetail(
//                     icon: Icons.phone_outlined,
//                     title: 'Mobile Number',
//                     value: _adminMobile,
//                   ),
//                   _profileDetail(
//                     icon: Icons.admin_panel_settings_outlined,
//                     title: 'Account Role',
//                     value: _adminRole,
//                   ),
//                 ],
//               );
//             },
//           ),
//           const Divider(height: 1),
//           const SizedBox(height: 14),
//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: [
//               OutlinedButton.icon(
//                 onPressed: _changePasswordInfo,
//                 icon: const Icon(Icons.lock_outline),
//                 label: const Text('Change Password'),
//               ),
//               OutlinedButton.icon(
//                 onPressed: _editProfile,
//                 icon: const Icon(Icons.manage_accounts_outlined),
//                 label: const Text('Manage Profile'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _workspaceCard() {
//     return const AdminPanel(
//       title: 'Workspace',
//       subtitle: 'Application information',
//       child: Column(
//         children: [
//           ListTile(
//             contentPadding: EdgeInsets.zero,
//             leading: Icon(
//               Icons.business_outlined,
//               color: adminBlue,
//             ),
//             title: Text(
//               'Organization',
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//                 fontSize: 13,
//               ),
//             ),
//             subtitle: Text('Indo Campas Real Estate'),
//           ),
//           Divider(height: 1),
//           ListTile(
//             contentPadding: EdgeInsets.zero,
//             leading: Icon(
//               Icons.dashboard_outlined,
//               color: adminBlue,
//             ),
//             title: Text(
//               'Application',
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//                 fontSize: 13,
//               ),
//             ),
//             subtitle: Text('Indo Estate Admin Dashboard'),
//           ),
//           Divider(height: 1),
//           ListTile(
//             contentPadding: EdgeInsets.zero,
//             leading: Icon(
//               Icons.info_outline,
//               color: adminBlue,
//             ),
//             title: Text(
//               'Version',
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//                 fontSize: 13,
//               ),
//             ),
//             subtitle: Text('1.0.0'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _regionalCard() {
//     return AdminPanel(
//       title: 'Regional Preferences',
//       subtitle: 'Choose how information is displayed in the dashboard.',
//       child: Column(
//         children: [
//           DropdownButtonFormField<String>(
//             initialValue: _language,
//             isExpanded: true,
//             decoration: const InputDecoration(
//               labelText: 'Dashboard language',
//               prefixIcon: Icon(Icons.language),
//               border: OutlineInputBorder(),
//             ),
//             items: const [
//               DropdownMenuItem(
//                 value: 'English',
//                 child: Text('English'),
//               ),
//               DropdownMenuItem(
//                 value: 'Tamil',
//                 child: Text('Tamil'),
//               ),
//             ],
//             onChanged: (value) {
//               if (value != null) {
//                 setState(() => _language = value);
//               }
//             },
//           ),
//           const SizedBox(height: 16),
//           DropdownButtonFormField<String>(
//             initialValue: _currency,
//             isExpanded: true,
//             decoration: const InputDecoration(
//               labelText: 'Currency display',
//               prefixIcon: Icon(Icons.currency_rupee),
//               border: OutlineInputBorder(),
//             ),
//             items: const [
//               DropdownMenuItem(
//                 value: 'INR (₹)',
//                 child: Text('Indian Rupee (₹)'),
//               ),
//               DropdownMenuItem(
//                 value: 'USD (\$)',
//                 child: Text('US Dollar (\$)'),
//               ),
//             ],
//             onChanged: (value) {
//               if (value != null) {
//                 setState(() => _currency = value);
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _displayCard() {
//     return AdminPanel(
//       title: 'Display Preferences',
//       subtitle: 'Adjust the dashboard table appearance.',
//       child: SwitchListTile.adaptive(
//         contentPadding: EdgeInsets.zero,
//         secondary: const Icon(
//           Icons.table_rows_outlined,
//           color: adminBlue,
//         ),
//         title: const Text(
//           'Compact table display',
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//         subtitle: const Text(
//           'Save your preference for a compact table layout.',
//           style: TextStyle(fontSize: 11),
//         ),
//         value: _compactTables,
//         onChanged: (value) {
//           setState(() => _compactTables = value);
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }
//
//     return AdminPageFrame(
//       children: [
//         const AdminPageHeading(
//           title: 'Settings',
//           subtitle: 'Manage your Indo Estate administration workspace.',
//         ),
//         _profileCard(),
//         const SizedBox(height: 18),
//         _workspaceCard(),
//         const SizedBox(height: 18),
//         _regionalCard(),
//         const SizedBox(height: 18),
//         _displayCard(),
//         const SizedBox(height: 22),
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: [
//             FilledButton.icon(
//               onPressed: _saving ? null : _save,
//               icon: _saving
//                   ? const SizedBox(
//                       width: 16,
//                       height: 16,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : const Icon(Icons.save_outlined),
//               label: Text(
//                 _saving ? 'Saving...' : 'Save Settings',
//               ),
//             ),
//             OutlinedButton.icon(
//               onPressed: _saving ? null : _reset,
//               icon: const Icon(Icons.restart_alt),
//               label: const Text('Reset Defaults'),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../features/authentication/data/auth_repository.dart';
import '../widgets/admin_widgets.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  Map<String, dynamic> _workspace = const {};
  String _language = 'English';
  String _currency = 'INR (₹)';
  bool _compactTables = false;
  String _adminName = '';
  String _adminEmail = '';
  String _adminMobile = '';
  String _adminRole = 'ADMIN';

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _language = prefs.getString('admin_language') ?? 'English';
        _currency = prefs.getString('admin_currency') ?? 'INR (₹)';
        _compactTables = prefs.getBool('admin_compact_tables') ?? false;

        _adminName = prefs.getString('admin_profile_name') ?? '';
        _adminEmail = prefs.getString('admin_profile_email') ?? '';
        _adminMobile = prefs.getString('admin_profile_mobile') ?? '';
        _adminRole = prefs.getString('admin_profile_role') ?? 'ADMIN';

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);
      _showMessage('Unable to load settings: $e', error: true);
    }
    await _loadFromServer();
  }

  Future<void> _loadFromServer() async {
    final api = ref.read(apiClientProvider);
    try {
      final profile = await api.getJson('/api/v1/admin/profile');
      final workspace = await api.getJson('/api/v1/admin/settings');
      if (!mounted) return;
      setState(() {
        _adminName = (profile['fullName'] ?? '').toString();
        _adminEmail = (profile['email'] ?? '').toString();
        _adminMobile = (profile['mobile'] ?? '').toString();
        _adminRole = (profile['role'] ?? 'ADMIN').toString();
        _workspace = workspace;
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not load the server profile: $e', error: true);
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('admin_language', _language);
      await prefs.setString('admin_currency', _currency);
      await prefs.setBool(
        'admin_compact_tables',
        _compactTables,
      );

      if (!mounted) return;

      _showMessage('Dashboard preferences saved successfully.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to save preferences: $e', error: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _adminName);
    final mobileController = TextEditingController(text: _adminMobile);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Admin Profile'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      final v = (value ?? '').trim();
                      if (v.isNotEmpty &&
                          !RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
                        return 'Enter a valid 10-digit mobile number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, {
                    'name': nameController.text.trim(),
                    'mobile': mobileController.text.trim(),
                  });
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    mobileController.dispose();

    if (result == null) return;

    try {
      final saved = await ref.read(apiClientProvider).putJson(
        '/api/v1/admin/profile',
        {'fullName': result['name'], 'mobile': result['mobile']},
      );
      if (!mounted) return;
      setState(() {
        _adminName = (saved['fullName'] ?? result['name']).toString();
        _adminMobile = (saved['mobile'] ?? result['mobile']).toString();
      });
      _showMessage('Profile updated.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to update profile: $e', error: true);
    }
  }

  Future<void> _changePasswordInfo() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Password'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                controller: current,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current password'),
                validator: (v) =>
                    (v ?? '').isEmpty ? 'Enter your current password' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: next,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'New password (min 12 characters)'),
                validator: (v) =>
                    (v ?? '').length < 12 ? 'Use at least 12 characters' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: confirm,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Confirm new password'),
                validator: (v) =>
                    v != next.text ? 'Passwords do not match' : null,
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Change password'),
          ),
        ],
      ),
    );

    final currentText = current.text;
    final nextText = next.text;
    current.dispose();
    next.dispose();
    confirm.dispose();
    if (ok != true) return;

    try {
      await ref.read(apiClientProvider).postJson(
        '/api/v1/admin/profile/password',
        {'currentPassword': currentText, 'newPassword': nextText},
      );
      _showMessage(
          'Password changed. Use the new password next time you sign in.');
    } catch (e) {
      _showMessage('Could not change password: $e', error: true);
    }
  }

  Future<void> _editWorkspace() async {
    final fields = <String, TextEditingController>{
      'organization':
          TextEditingController(text: '${_workspace['organization'] ?? ''}'),
      'supportEmail':
          TextEditingController(text: '${_workspace['supportEmail'] ?? ''}'),
      'supportPhone':
          TextEditingController(text: '${_workspace['supportPhone'] ?? ''}'),
      'address': TextEditingController(text: '${_workspace['address'] ?? ''}'),
      'workingHours':
          TextEditingController(text: '${_workspace['workingHours'] ?? ''}'),
    };
    const labels = {
      'organization': 'Organization name',
      'supportEmail': 'Support email',
      'supportPhone': 'Support phone',
      'address': 'Office address',
      'workingHours': 'Working hours',
    };

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit workspace details'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final e in fields.entries) ...[
                TextField(
                  controller: e.value,
                  decoration: InputDecoration(labelText: labels[e.key]),
                ),
                const SizedBox(height: 10),
              ],
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save')),
        ],
      ),
    );

    final body = {for (final e in fields.entries) e.key: e.value.text.trim()};
    for (final c in fields.values) {
      c.dispose();
    }
    if (ok != true) return;

    try {
      final saved = await ref
          .read(apiClientProvider)
          .putJson('/api/v1/admin/settings', body);
      if (!mounted) return;
      setState(() => _workspace = saved);
      _showMessage('Workspace details saved.');
    } catch (e) {
      _showMessage('Could not save workspace details: $e', error: true);
    }
  }

  Future<void> _reset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset dashboard preferences?'),
        content: const Text(
          'Language, currency and table display will return to '
          'their default values.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _language = 'English';
      _currency = 'INR (₹)';
      _compactTables = false;
    });

    await _save();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : adminBlue,
      ),
    );
  }

  String get _initial {
    final name = _adminName.trim();
    return name.isEmpty ? 'A' : name[0].toUpperCase();
  }

  Widget _profileDetail({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: adminBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value.isEmpty ? 'Not available' : value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard() {
    return AdminPanel(
      title: 'Admin Profile',
      subtitle: 'View and manage your administrator account.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 31,
                backgroundColor: adminBlue.withValues(alpha: 0.12),
                child: Text(
                  _initial,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: adminBlue,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _adminName.isEmpty ? 'Administrator' : _adminName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _adminEmail.isEmpty
                          ? 'Admin email not available'
                          : _adminEmail,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _adminRole,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _editProfile,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit Profile'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 650 ? 2 : 1;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: columns == 2 ? 5.5 : 5,
                children: [
                  _profileDetail(
                    icon: Icons.person_outline,
                    title: 'Full Name',
                    value: _adminName,
                  ),
                  _profileDetail(
                    icon: Icons.email_outlined,
                    title: 'Email Address',
                    value: _adminEmail,
                  ),
                  _profileDetail(
                    icon: Icons.phone_outlined,
                    title: 'Mobile Number',
                    value: _adminMobile,
                  ),
                  _profileDetail(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Account Role',
                    value: _adminRole,
                  ),
                ],
              );
            },
          ),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: _changePasswordInfo,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Change Password'),
              ),
              OutlinedButton.icon(
                onPressed: _editProfile,
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('Manage Profile'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _workspaceCard() {
    ListTile row(IconData icon, String title, Object? value) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: adminBlue),
          title: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          subtitle: Text((value == null || value.toString().trim().isEmpty)
              ? 'Not set'
              : value.toString()),
        );

    return AdminPanel(
      title: 'Workspace',
      subtitle: 'Business details shown to users (stored on the server)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(Icons.business_outlined, 'Organization',
              _workspace['organization']),
          const Divider(height: 1),
          row(Icons.email_outlined, 'Support email',
              _workspace['supportEmail']),
          const Divider(height: 1),
          row(Icons.phone_outlined, 'Support phone',
              _workspace['supportPhone']),
          const Divider(height: 1),
          row(Icons.place_outlined, 'Office address', _workspace['address']),
          const Divider(height: 1),
          row(Icons.schedule_outlined, 'Working hours',
              _workspace['workingHours']),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _editWorkspace,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit workspace details'),
          ),
        ],
      ),
    );
  }

  Widget _regionalCard() {
    return AdminPanel(
      title: 'Regional Preferences',
      subtitle: 'Choose how information is displayed in the dashboard.',
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _language,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Dashboard language',
              prefixIcon: Icon(Icons.language),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'English',
                child: Text('English'),
              ),
              DropdownMenuItem(
                value: 'Tamil',
                child: Text('Tamil'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _language = value);
              }
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Currency display',
              prefixIcon: Icon(Icons.currency_rupee),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'INR (₹)',
                child: Text('Indian Rupee (₹)'),
              ),
              DropdownMenuItem(
                value: 'USD (\$)',
                child: Text('US Dollar (\$)'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _currency = value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _displayCard() {
    return AdminPanel(
      title: 'Display Preferences',
      subtitle: 'Adjust the dashboard table appearance.',
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(
          Icons.table_rows_outlined,
          color: adminBlue,
        ),
        title: const Text(
          'Compact table display',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: const Text(
          'Save your preference for a compact table layout.',
          style: TextStyle(fontSize: 11),
        ),
        value: _compactTables,
        onChanged: (value) {
          setState(() => _compactTables = value);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return AdminPageFrame(
      children: [
        const AdminPageHeading(
          title: 'Settings',
          subtitle: 'Manage your Indo Estate administration workspace.',
        ),
        _profileCard(),
        const SizedBox(height: 18),
        _workspaceCard(),
        const SizedBox(height: 18),
        _regionalCard(),
        const SizedBox(height: 18),
        _displayCard(),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving ? 'Saving...' : 'Save Settings',
              ),
            ),
            OutlinedButton.icon(
              onPressed: _saving ? null : _reset,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Defaults'),
            ),
          ],
        ),
      ],
    );
  }
}
