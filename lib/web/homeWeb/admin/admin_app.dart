//
// import 'package:flutter/material.dart';
// import 'admin_auth_gate.dart';
// import 'widgets/admin_widgets.dart';
//
// class IndoCampasAdminApp extends StatelessWidget {
//   const IndoCampasAdminApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = ColorScheme.fromSeed(
//       seedColor: adminBlue,
//       brightness: Brightness.light,
//       primary: adminBlue,
//       secondary: adminGold,
//       surface: Colors.white,
//     );
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Indo Campas Admin',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorScheme: scheme,
//         scaffoldBackgroundColor: adminBg,
//         fontFamily: 'Inter',
//         appBarTheme: const AppBarTheme(
//           backgroundColor: adminBg,
//           foregroundColor: adminStone,
//           elevation: 0,
//         ),
//         cardTheme: CardThemeData(
//           color: Colors.white,
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//             side: const BorderSide(color: adminBorder),
//           ),
//         ),
//         inputDecorationTheme: InputDecorationTheme(
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding:
//               const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: const BorderSide(color: adminBorder),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: const BorderSide(color: adminBorder),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: const BorderSide(color: adminBlue, width: 1.6),
//           ),
//         ),
//         dataTableTheme: const DataTableThemeData(
//           headingRowColor: WidgetStatePropertyAll(Color(0xFFDCE6DF)),
//           headingTextStyle: TextStyle(
//               fontWeight: FontWeight.w800, color: adminStone, fontSize: 12),
//           dataTextStyle: TextStyle(color: adminStone, fontSize: 12),
//           dividerThickness: .6,
//         ),
//       ),
//       home: const AdminAuthGate(),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'admin_auth_gate.dart';
import 'widgets/admin_widgets.dart';

class IndoCampasAdminApp extends StatelessWidget {
  const IndoCampasAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldMessengerState> pushMessengerKey =
        GlobalKey<ScaffoldMessengerState>();
    final scheme = ColorScheme.fromSeed(
      seedColor: adminBlue,
      brightness: Brightness.light,
      primary: adminBlue,
      secondary: adminGold,
      surface: Colors.white,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: pushMessengerKey,
      title: 'Indo Campas Admin',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: adminBg,
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: adminBg,
          foregroundColor: adminStone,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: adminBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: adminBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: adminBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: adminBlue, width: 1.6),
          ),
        ),
        dataTableTheme: const DataTableThemeData(
          headingRowColor: WidgetStatePropertyAll(Color(0xFFDCE6DF)),
          headingTextStyle: TextStyle(
              fontWeight: FontWeight.w800, color: adminStone, fontSize: 12),
          dataTextStyle: TextStyle(color: adminStone, fontSize: 12),
          dividerThickness: .6,
        ),
      ),
      home: const AdminAuthGate(),
    );
  }
}
