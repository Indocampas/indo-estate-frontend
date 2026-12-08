// import 'package:flutter/material.dart';
// import 'package:indo_estate/core/l10n/app_translation.dart';
// import 'package:indo_estate/features/ai_assistant/presentation/ai_ask_fab.dart';
//
// import '../../../../core/widgets/app_drawer.dart';
// import '../../../favourites/presentation/favourites_tab.dart';
// import '../../../maps/presentation/map_view_tab.dart';
// import '../../../profile/presentation/profile_tab.dart';
// import '../../../search/presentation/search_tab.dart';
// import 'buyer_home_tab.dart';
//
// class BuyerShell extends StatefulWidget {
//   const BuyerShell({super.key});
//
//   @override
//   State<BuyerShell> createState() => _BuyerShellState();
// }
//
// class _BuyerShellState extends State<BuyerShell> {
//   int _index = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final pages = <Widget>[
//       BuyerHomeTab(
//         active: _index == 0,
//         onSelectTab: (index) => setState(() => _index = index),
//       ),
//       const SearchTab(),
//       const MapViewTab(),
//       const FavouritesTab(),
//       const ProfileTab(),
//     ];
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
//               icon: const Icon(Icons.search_rounded),
//               selectedIcon: const Icon(Icons.search_rounded),
//               label: context.tr('Explore')),
//           NavigationDestination(
//               icon: const Icon(Icons.map_outlined),
//               selectedIcon: const Icon(Icons.map_rounded),
//               label: context.tr('Map')),
//           NavigationDestination(
//               icon: const Icon(Icons.favorite_border_rounded),
//               selectedIcon: const Icon(Icons.favorite_rounded),
//               label: context.tr('Saved')),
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
import '../../../favourites/presentation/favourites_tab.dart';
import '../../../maps/presentation/map_view_tab.dart';
import '../../../profile/presentation/profile_tab.dart';
import '../../../search/presentation/search_tab.dart';
import 'buyer_home_tab.dart';

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});

  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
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
      BuyerHomeTab(
        active: _index == 0,
        onSelectTab: (index) => setState(() => _index = index),
      ),
      const SearchTab(),
      const MapViewTab(),
      const FavouritesTab(),
      const ProfileTab(),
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
              label: context.tr('Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.search_rounded),
              selectedIcon: const Icon(Icons.search_rounded),
              label: context.tr('Explore'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.map_outlined),
              selectedIcon: const Icon(Icons.map_rounded),
              label: context.tr('Map'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: context.tr('Saved'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: context.tr('Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
