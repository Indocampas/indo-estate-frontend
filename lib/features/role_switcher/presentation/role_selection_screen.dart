// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/app_session_store.dart';
// import '../../../core/auth/auth_provider.dart';
// import '../../authentication/data/auth_repository.dart';
// import '../../../core/network/api_client.dart';
// import '../../../core/widgets/app_logo.dart';
// import '../data/app_mode_provider.dart';
//
// class RoleSelectionScreen extends ConsumerStatefulWidget {
//   const RoleSelectionScreen({super.key});
//
//   @override
//   ConsumerState<RoleSelectionScreen> createState() =>
//       _RoleSelectionScreenState();
// }
//
// class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
//   AppMode _selected = AppMode.buyer;
//   bool _saving = false;
//
//   @override
//   void initState() {
//     super.initState();
//     final role = ref.read(authProvider).role.toUpperCase();
//     _selected = role == 'SELLER' ? AppMode.seller : AppMode.buyer;
//   }
//
//   Future<void> _continue() async {
//     final mode = _selected;
//     setState(() => _saving = true);
//     try {
//       final auth = ref.read(authProvider);
//       if (auth.isLoggedIn) {
//         final user = await ref.read(authRepositoryProvider).updateRole(
//               mode == AppMode.seller ? 'SELLER' : 'BUYER',
//             );
//         ref.read(authProvider.notifier).signIn(
//           mobile: user.mobile, name: user.fullName, email: user.email, role: user.role,
//         );
//       }
//       ref.read(appModeProvider.notifier).setMode(mode);
//       await AppSessionStore.saveRole(mode == AppMode.seller ? 'seller' : 'buyer');
//       if (!mounted) return;
//       context.go(mode == AppMode.seller ? AppRoutes.sellerHome : AppRoutes.buyerHome);
//     } on ApiException catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 460),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const Center(child: AppLogo(size: 40)),
//                   const SizedBox(height: 18),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(24),
//                     child: SizedBox(
//                       height: 170,
//                       child: Image.asset('assets/images/villa.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.skyBlue, alignment: Alignment.center, child: const Icon(Icons.home_work_rounded, size: 52, color: AppColors.royalBlue))),
//                     ),
//                   ),
//                   const SizedBox(height: 22),
//                   const Text(
//                     'Choose how you want to\nuse Indo Estate',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                         fontSize: 22,
//                         height: 1.2,
//                         fontWeight: FontWeight.w900,
//                         color: AppColors.textPrimary),
//                   ),
//                   const SizedBox(height: 6),
//                   const Text(
//                     'You can switch between Buyer and Seller any time from your profile.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                         color: AppColors.textSecondary,
//                         fontSize: 12.5,
//                         height: 1.4),
//                   ),
//                   const SizedBox(height: 20),
//                   _RoleCard(
//                     title: 'Buyer',
//                     subtitle: 'Explore, find & book properties',
//                     icon: Icons.shopping_cart_outlined,
//                     accent: AppColors.royalBlue,
//                     selected: _selected == AppMode.buyer,
//                     onTap: () => setState(() => _selected = AppMode.buyer),
//                   ),
//                   const SizedBox(height: 12),
//                   _RoleCard(
//                     title: 'Seller',
//                     subtitle: 'List & sell your properties',
//                     icon: Icons.storefront_rounded,
//                     accent: AppColors.copper,
//                     selected: _selected == AppMode.seller,
//                     onTap: () => setState(() => _selected = AppMode.seller),
//                   ),
//                   const SizedBox(height: 22),
//                   ElevatedButton(
//                     onPressed: _saving ? null : _continue,
//                     child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Continue'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _RoleCard extends StatelessWidget {
//   const _RoleCard({
//     required this.title,
//     required this.subtitle,
//     required this.icon,
//     required this.accent,
//     required this.selected,
//     required this.onTap,
//   });
//
//   final String title, subtitle;
//   final IconData icon;
//   final Color accent;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: selected ? AppColors.greenLight : Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(18),
//         side: BorderSide(
//             color: selected ? AppColors.royalBlue : AppColors.border,
//             width: selected ? 2 : 1),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Row(children: [
//             Container(
//               width: 54,
//               height: 54,
//               decoration: BoxDecoration(
//                 color: accent.withValues(alpha: .12),
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Icon(icon, color: accent, size: 30),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title,
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w900, fontSize: 17)),
//                   const SizedBox(height: 3),
//                   Text(subtitle,
//                       style: const TextStyle(
//                           color: AppColors.textSecondary, fontSize: 12)),
//                 ],
//               ),
//             ),
//             Icon(
//               selected ? Icons.check_circle_rounded : Icons.circle_outlined,
//               color: selected ? AppColors.royalBlue : AppColors.border,
//               size: 26,
//             ),
//           ]),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:indo_estate/core/widgets/back_navigation_guard.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/app_session_store.dart';
import '../../../core/auth/auth_provider.dart';
import '../../authentication/data/auth_repository.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_logo.dart';
import '../data/app_mode_provider.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  AppMode _selected = AppMode.buyer;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final role = ref.read(authProvider).role.toUpperCase();
    _selected = role == 'SELLER' ? AppMode.seller : AppMode.buyer;
  }

  Future<void> _continue() async {
    final mode = _selected;
    setState(() => _saving = true);
    try {
      final auth = ref.read(authProvider);
      if (auth.isLoggedIn) {
        final user = await ref.read(authRepositoryProvider).updateRole(
              mode == AppMode.seller ? 'SELLER' : 'BUYER',
            );
        ref.read(authProvider.notifier).signIn(
              mobile: user.mobile,
              name: user.fullName,
              email: user.email,
              role: user.role,
            );
      }
      ref.read(appModeProvider.notifier).setMode(mode);
      await AppSessionStore.saveRole(
          mode == AppMode.seller ? 'seller' : 'buyer');
      if (!mounted) return;
      context.go(
          mode == AppMode.seller ? AppRoutes.sellerHome : AppRoutes.buyerHome);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackNavigationGuard(
        child: Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 40)),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 170,
                      child: Image.asset('assets/images/villa.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              color: AppColors.skyBlue,
                              alignment: Alignment.center,
                              child: const Icon(Icons.home_work_rounded,
                                  size: 52, color: AppColors.royalBlue))),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Choose how you want to\nuse Indo Estate',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'You can switch between Buyer and Seller any time from your profile.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  _RoleCard(
                    title: 'Buyer',
                    subtitle: 'Explore, find & book properties',
                    icon: Icons.shopping_cart_outlined,
                    accent: AppColors.royalBlue,
                    selected: _selected == AppMode.buyer,
                    onTap: () => setState(() => _selected = AppMode.buyer),
                  ),
                  const SizedBox(height: 12),
                  _RoleCard(
                    title: 'Seller',
                    subtitle: 'List & sell your properties',
                    icon: Icons.storefront_rounded,
                    accent: AppColors.copper,
                    selected: _selected == AppMode.seller,
                    onTap: () => setState(() => _selected = AppMode.seller),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: _saving ? null : _continue,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String title, subtitle;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.greenLight : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
            color: selected ? AppColors.royalBlue : AppColors.border,
            width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: accent, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 17)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? AppColors.royalBlue : AppColors.border,
              size: 26,
            ),
          ]),
        ),
      ),
    );
  }
}
