import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/notifications/data/notification_provider.dart';
import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../features/role_switcher/data/app_mode_provider.dart';
import '../../features/role_switcher/presentation/mode_switch.dart';
import '../auth/auth_provider.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.subtitle, this.bottom});

  final String subtitle;

  final Widget? bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final isSeller =
        (ref.watch(appModeProvider) ?? AppMode.buyer) == AppMode.seller;
    final count = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    final name = auth.isLoggedIn ? auth.name.trim() : '';
    final first = name.isEmpty ? 'there' : name.split(' ').first;
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalBlueDark.withValues(alpha: .28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(right: -40, top: -50, child: _Bubble(170, .09)),
          const Positioned(left: -30, bottom: -60, child: _Bubble(140, .07)),
          Padding(
            padding: EdgeInsets.fromLTRB(16, topInset + 10, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  _GlassButton(
                    icon: Icons.menu_rounded,
                    tooltip: 'Menu',
                    onTap: () => Scaffold.maybeOf(context)?.openDrawer(),
                  ),
                  const Expanded(child: Center(child: _BrandMark())),
                  Stack(clipBehavior: Clip.none, children: [
                    _GlassButton(
                      icon: Icons.notifications_none_rounded,
                      tooltip: 'Notifications',
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    if (count > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          constraints:
                          const BoxConstraints(minWidth: 18, minHeight: 18),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text('$count',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ]),
                ]),
                const SizedBox(height: 20),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, $first 👋',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        Text(subtitle,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ModePill(
                    seller: isSeller,
                    onTap: () => showSwitchModeDialog(context, ref),
                  ),
                ]),
                if (bottom != null) ...[
                  const SizedBox(height: 16),
                  bottom!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.size, this.alpha);

  final double size, alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton(
      {required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: .18),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: .28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.home_rounded,
                size: 21, color: AppColors.royalBlueDark),
            Positioned(
              right: 3,
              top: 3,
              child:
              Icon(Icons.eco_rounded, size: 10, color: AppColors.green),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      const Text.rich(
        TextSpan(children: [
          TextSpan(
            text: 'Indo ',
            style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900),
          ),
          TextSpan(
            text: 'Estate',
            style: TextStyle(
                color: Color(0xFF9BE58F),
                fontSize: 19,
                fontWeight: FontWeight.w900),
          ),
        ]),
      ),
    ],
  );
}

class _ModePill extends StatelessWidget {
  const _ModePill({required this.seller, required this.onTap});

  final bool seller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .18),
    shape: StadiumBorder(
      side: BorderSide(color: Colors.white.withValues(alpha: .3)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            seller ? Icons.storefront_rounded : Icons.shopping_bag_outlined,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(seller ? 'Seller' : 'Buyer',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5)),
          const Icon(Icons.keyboard_arrow_down_rounded,
              size: 18, color: Colors.white),
        ]),
      ),
    ),
  );
}
