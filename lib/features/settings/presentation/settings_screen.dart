// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../data/language_provider.dart';
//
// class SettingsScreen extends ConsumerWidget {
//   const SettingsScreen({super.key});
//
//   Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
//     final current = ref.read(languageProvider);
//     final picked = await showDialog<AppLanguage>(
//       context: context,
//       builder: (ctx) => SimpleDialog(
//         title: const Text('Choose language'),
//         children: [
//           for (final l in AppLanguage.values)
//             ListTile(
//               title: Text(l.label),
//               trailing: l == current
//                   ? const Icon(Icons.check_rounded, color: AppColors.green)
//                   : null,
//               onTap: () => Navigator.pop(ctx, l),
//             ),
//           const Padding(
//             padding: EdgeInsets.fromLTRB(24, 8, 24, 12),
//             child: Text(
//               'Screen text is in English for now. Tamil translations are coming.',
//               style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
//             ),
//           ),
//         ],
//       ),
//     );
//     if (picked != null) {
//       await ref.read(languageProvider.notifier).select(picked);
//       await ref.read(aiLanguagePreferenceProvider.notifier).select(picked.locale.languageCode);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final language = ref.watch(languageProvider);
//
//     final rows = <_Row>[
//       _Row(
//         Icons.language_rounded,
//         'Language',
//         'English / தமிழ்/ Hindi/ Telugu/ Kannada/ Malayalam •  ${language.label}',
//         () => _pickLanguage(context, ref),
//       ),
//       _Row(
//         Icons.notifications_none_rounded,
//         'Notification Preferences',
//         null,
//         () => context.push(AppRoutes.notificationPrefs),
//       ),
//       _Row(
//         Icons.shield_outlined,
//         'Privacy & Security',
//         null,
//         () => context.push(AppRoutes.privacy),
//       ),
//       _Row(Icons.info_outline_rounded, 'About App', null, () {
//         showAboutDialog(
//           context: context,
//           applicationName: 'Indo Campas Real Estate',
//           applicationVersion: '1.0.0',
//           applicationLegalese: 'Capture • Measure • Value • Buy • Sell • Grow',
//         );
//       }),
//       _Row(
//         Icons.support_agent_rounded,
//         'Contact Us',
//         null,
//         () => context.push(AppRoutes.contact),
//       ),
//     ];
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: const Text(
//           'Settings',
//           style: TextStyle(fontWeight: FontWeight.w700),
//         ),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//       ),
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.all(20),
//           children: [
//             Material(
//               color: AppColors.surface,
//               clipBehavior: Clip.antiAlias,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//                 side: const BorderSide(color: AppColors.border),
//               ),
//               child: Column(
//                 children: [
//                   for (var i = 0; i < rows.length; i++) ...[
//                     ListTile(
//                       leading: Icon(rows[i].icon, color: AppColors.royalBlue),
//                       title: Text(rows[i].title),
//                       subtitle: rows[i].subtitle == null
//                           ? null
//                           : Text(rows[i].subtitle!),
//                       trailing: const Icon(Icons.chevron_right_rounded),
//                       onTap: rows[i].onTap,
//                     ),
//                     if (i != rows.length - 1) const Divider(height: 1),
//                   ],
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Center(
//               child: Text(
//                 'Version 1.0.0',
//                 style: TextStyle(color: AppColors.textSecondary),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _Row {
//   const _Row(this.icon, this.title, this.subtitle, this.onTap);
//
//   final IconData icon;
//   final String title;
//   final String? subtitle;
//   final VoidCallback onTap;
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/core/l10n/app_translation.dart';
import 'package:indo_estate/features/ai_assistant/providers/ai_chat_provider.dart';
import 'package:indo_estate/features/settings/presentation/account_deletion_screen.dart';
import 'package:indo_estate/features/settings/presentation/privacy_policy_screen.dart';
import 'package:indo_estate/features/settings/presentation/terms_conditions_screen.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../data/language_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = ref.read(languageProvider);
    final picked = await showDialog<AppLanguage>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(ctx.tr('Choose language')),
        children: [
          for (final l in AppLanguage.values)
            ListTile(
              title: Text(l.label),
              trailing: l == current
                  ? const Icon(Icons.check_rounded, color: AppColors.green)
                  : null,
              onTap: () => Navigator.pop(ctx, l),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (picked != null) {
      await ref.read(languageProvider.notifier).select(picked);
      await ref
          .read(aiLanguagePreferenceProvider.notifier)
          .select(picked.locale.languageCode);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    final rows = <_Row>[
      _Row(
        Icons.language_rounded,
        context.tr('Language'),
        language.label,
        () => _pickLanguage(context, ref),
      ),
      _Row(
        Icons.notifications_none_rounded,
        context.tr('Notification Preferences'),
        null,
        () => context.push(AppRoutes.notificationPrefs),
      ),
      _Row(
        Icons.shield_outlined,
        context.tr('Privacy & Security'),
        null,
        () => context.push(AppRoutes.privacy),
      ),
      _Row(
        Icons.privacy_tip_outlined,
        'Privacy Policy',
        'Read how we collect and protect your information',
        () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const PrivacyPolicyScreen(),
            ),
          );
        },
      ),
      _Row(
        Icons.description_outlined,
        'Terms & Conditions',
        'Read the rules for using Indo Estate',
        () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const TermsConditionsScreen(),
            ),
          );
        },
      ),
      _Row(
        Icons.delete_outline,
        'Account Deletion',
        'Request removal of your account and data',
        () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AccountDeletionScreen(),
            ),
          );
        },
      ),
      _Row(Icons.info_outline_rounded, context.tr('About App'), null, () {
        showAboutDialog(
          context: context,
          applicationName: 'Indo Campas Real Estate',
          applicationVersion: '1.0.0',
          applicationLegalese: 'Capture • Measure • Value • Buy • Sell • Grow',
        );
      }),
      _Row(
        Icons.support_agent_rounded,
        context.tr('Contact Us'),
        null,
        () => context.push(AppRoutes.contact),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.tr('Settings'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    ListTile(
                      leading: Icon(rows[i].icon, color: AppColors.royalBlue),
                      title: Text(rows[i].title),
                      subtitle: rows[i].subtitle == null
                          ? null
                          : Text(rows[i].subtitle!),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: rows[i].onTap,
                    ),
                    if (i != rows.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                '${context.tr('Version')} 1.0.0',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row(this.icon, this.title, this.subtitle, this.onTap);

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}
