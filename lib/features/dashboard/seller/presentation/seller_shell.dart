// import 'package:flutter/material.dart';
// import 'package:indo_estate/core/l10n/app_translation.dart';
// import 'package:indo_estate/features/ai_assistant/presentation/ai_ask_fab.dart';
//
// import '../../../../core/widgets/app_drawer.dart';
// import '../../../profile/presentation/profile_tab.dart';
// import '../../../properties/presentation/my_listings_tab.dart';
// import 'seller_home_tab.dart';
//
// class SellerShell extends StatefulWidget {
//   const SellerShell({super.key});
//
//   @override
//   State<SellerShell> createState() => _SellerShellState();
// }
//
// class _SellerShellState extends State<SellerShell> {
//   int _index = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final pages = <Widget>[
//       SellerHomeTab(
//           active: _index == 0,
//           onSelectTab: (index) => setState(() => _index = index)),
//       const MyListingsTab(),
//       ProfileTab(onMyProperties: () => setState(() => _index = 1)),
//     ];
//
//     return Scaffold(
//       drawer: const AppDrawer(),
//       floatingActionButton: _index == 0 ? const AiAskFab() : null,
//       body: IndexedStack(index: _index, children: pages),
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _index,
//         onDestinationSelected: (index) => setState(() => _index = index),
//         destinations: [
//           NavigationDestination(
//               icon: const Icon(Icons.home_outlined),
//               selectedIcon: const Icon(Icons.home_rounded),
//               label: context.tr('Home')),
//           NavigationDestination(
//               icon: const Icon(Icons.maps_home_work_outlined),
//               selectedIcon: const Icon(Icons.maps_home_work_rounded),
//               label: context.tr('Properties')),
//           NavigationDestination(
//               icon: const Icon(Icons.person_outline_rounded),
//               selectedIcon: const Icon(Icons.person_rounded),
//               label: context.tr('Profile')),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:indo_estate/core/widgets/back_navigation_guard.dart';
import 'package:indo_estate/core/l10n/app_translation.dart';
import 'package:indo_estate/features/ai_assistant/presentation/ai_ask_fab.dart';

import '../../../../core/widgets/app_drawer.dart';
import '../../../profile/presentation/profile_tab.dart';
import '../../../properties/presentation/my_listings_tab.dart';
import 'seller_home_tab.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _handleBack() {
    final scaffold = _scaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return true;
    }
    if (_index != 0) {
      setState(() => _index = 0);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      SellerHomeTab(
          active: _index == 0,
          onSelectTab: (index) => setState(() => _index = index)),
      const MyListingsTab(),
      ProfileTab(
        onMyProperties: () => setState(() => _index = 1),
      ),
    ];

    return BackNavigationGuard(
      onBack: _handleBack,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const AppDrawer(),
        floatingActionButton: _index == 0 ? const AiAskFab() : null,
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: context.tr('Home')),
            NavigationDestination(
                icon: const Icon(Icons.maps_home_work_outlined),
                selectedIcon: const Icon(Icons.maps_home_work_rounded),
                label: context.tr('Properties')),
            NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: context.tr('Profile')),
          ],
        ),
      ),
    );
  }
}
