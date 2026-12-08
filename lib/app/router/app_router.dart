// import 'package:flutter/material.dart';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/features/ai_assistant/presentation/ai_support_ticket_screen.dart';
// import 'package:indo_estate/features/properties/presentation/property_compare_screen.dart';
// import 'package:indo_estate/features/properties/presentation/save_search_screen.dart';
// import 'package:indo_estate/features/settings/presentation/privacy_policy_screen.dart';
// import 'package:indo_estate/features/settings/presentation/terms_conditions_screen.dart';
// import '../../features/ai_assistant/presentation/ai_chat_screen.dart';
// import '../../features/authentication/presentation/forgot_password_screen.dart';
// import '../../features/authentication/presentation/login_screen.dart';
// import '../../features/authentication/presentation/otp_screen.dart';
// import '../../features/authentication/presentation/sign_up_screen.dart';
// import '../../features/dashboard/buyer/presentation/buyer_shell.dart';
// import '../../features/favourites/presentation/favourites_tab.dart';
// import '../../features/history/presentation/history_screen.dart';
// import '../../features/dashboard/seller/presentation/seller_shell.dart';
// import '../../features/final/presentation/final_screen.dart';
// import '../../features/loan/presentation/loan_support_screen.dart';
// import '../../features/notifications/presentation/notifications_screen.dart';
// import '../../features/properties/presentation/add_property_screen.dart';
// import '../../features/properties/presentation/capture_measure_screen.dart';
// import '../../features/properties/presentation/property_details_screen.dart';
// import '../../features/properties/presentation/property_published_screen.dart';
// import '../../features/purchases/presentation/purchase_tracking_screen.dart';
// import '../../features/role_switcher/presentation/role_selection_screen.dart';
// import '../../features/settings/presentation/contact_us_screen.dart';
// import '../../features/settings/presentation/help_support_screen.dart';
// import '../../features/settings/presentation/notification_preferences_screen.dart';
// import '../../features/settings/presentation/privacy_security_screen.dart';
// import '../../features/settings/presentation/settings_screen.dart';
// import '../../features/splash/presentation/splash_screen.dart';
// import '../../features/search/presentation/search_tab.dart';
// import '../../features/valuation/presentation/valuation_screen.dart';
// class AppRoutes {
//   AppRoutes._();
//
//   static const splash = '/';
//   static const login = '/login';
//   static const signUp = '/sign-up';
//   static const verifyEmail = '/verify-email';
//   static const forgotPassword = '/forgot-password';
//   static const roleSelection = '/role-selection';
//
//   static const sellerHome = '/seller';
//   static const addProperty = '/seller/add-property';
//   static const captureMeasure = '/seller/add-property/measure';
//   static const valuation = '/seller/add-property/valuation';
//   static const published = '/seller/published';
//
//   static const buyerHome = '/buyer';
//   static const buyerSearch = '/buyer/search';
//   static const propertyDetails = '/property/:id';
//   static const loanSupport = '/loan-support';
//   static const purchases = '/purchases';
//
//   static const saved = '/saved';
//   static const history = '/history';
//   static const notifications = '/notifications';
//   static const settings = '/settings';
//   static const notificationPrefs = '/settings/notifications';
//   static const privacy = '/settings/privacy';
//   static const privacyPolicy = '/settings/privacyPolicy';
//   static const termsCondition = '/settings/termsConditions';
//   static const help = '/help';
//   static const contact = '/contact';
//   static const finalScreen = '/done';
//   static const aiAssistant = '/ai-assistant';
//   static const aiSupport = '/ai-assistant/support';
//   static const saveSearch = '/smart-tools';
//   static const compareProperties = '/compare-properties';
//
//   static String propertyDetailsPath(String id) => '/property/$id';
// }
//
// final appRouterProvider = Provider<GoRouter>((ref) {
//   return GoRouter(
//     initialLocation: AppRoutes.splash,
//     routes: [
//       GoRoute(
//         path: AppRoutes.splash,
//         builder: (c, s) => const SplashScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.login,
//         builder: (c, s) => const LoginScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.signUp,
//         builder: (c, s) => const SignUpScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.verifyEmail,
//         builder: (c, s) => s.extra is SignUpOtpArgs
//             ? OtpScreen(args: s.extra as SignUpOtpArgs)
//             : const SignUpScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.forgotPassword,
//         builder: (c, s) => const ForgotPasswordScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.saved,
//         builder: (c, s) => Scaffold(
//           appBar: AppBar(title: const Text('Saved Properties')),
//           body: const FavouritesTab(),
//         ),
//       ),
//       GoRoute(
//         path: AppRoutes.history,
//         builder: (c, s) => const HistoryScreen(),
//       ),
//       GoRoute(
//           path: AppRoutes.saveSearch,
//           builder: (c, s) => const SaveSearchScreen()),
//       GoRoute(
//           path: AppRoutes.compareProperties,
//           builder: (c, s) => const PropertyCompareScreen()),
//       GoRoute(
//         path: AppRoutes.roleSelection,
//         builder: (c, s) => const RoleSelectionScreen(),
//       ),
//       GoRoute(
//           path: AppRoutes.aiAssistant, builder: (c, s) => const AiChatScreen()),
//       GoRoute(
//           path: AppRoutes.aiSupport,
//           builder: (c, s) => const AiSupportTicketsScreen()),
//       GoRoute(
//         path: AppRoutes.sellerHome,
//         builder: (c, s) => const SellerShell(),
//       ),
//       GoRoute(
//         path: AppRoutes.addProperty,
//         builder: (c, s) => const AddPropertyScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.captureMeasure,
//         builder: (c, s) => const CaptureMeasureScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.valuation,
//         builder: (c, s) => const ValuationScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.published,
//         builder: (c, s) => const PropertyPublishedScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.buyerHome,
//         builder: (c, s) => const BuyerShell(),
//       ),
//       GoRoute(
//         path: AppRoutes.buyerSearch,
//         builder: (c, s) => const Scaffold(
//           body: SafeArea(
//             child: SearchTab(),
//           ),
//         ),
//       ),
//       GoRoute(
//         path: AppRoutes.propertyDetails,
//         builder: (c, s) =>
//             PropertyDetailsScreen(propertyId: s.pathParameters['id']!),
//       ),
//       GoRoute(
//           path: AppRoutes.loanSupport,
//           builder: (c, s) => const LoanSupportScreen()),
//       GoRoute(
//           path: AppRoutes.purchases,
//           builder: (c, s) => const PurchaseTrackingScreen()),
//       GoRoute(
//           path: AppRoutes.notifications,
//           builder: (c, s) => const NotificationsScreen()),
//       GoRoute(
//           path: AppRoutes.settings, builder: (c, s) => const SettingsScreen()),
//       GoRoute(
//         path: AppRoutes.notificationPrefs,
//         builder: (c, s) => const NotificationPreferencesScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.privacy,
//         builder: (c, s) => const PrivacySecurityScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.privacyPolicy,
//         builder: (c, s) => const PrivacyPolicyScreen(),
//       ),
//       GoRoute(
//         path: AppRoutes.termsCondition,
//         builder: (c, s) => const TermsConditionsScreen(),
//       ),
//       GoRoute(
//           path: AppRoutes.help, builder: (c, s) => const HelpSupportScreen()),
//       GoRoute(
//           path: AppRoutes.contact, builder: (c, s) => const ContactUsScreen()),
//       GoRoute(
//         path: AppRoutes.finalScreen,
//         builder: (c, s) => FinalScreen(
//           args: s.extra is FinalScreenArgs
//               ? s.extra as FinalScreenArgs
//               : const FinalScreenArgs(),
//         ),
//       ),
//     ],
//   );
// });

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/ai_assistant/presentation/ai_support_ticket_screen.dart';
import 'package:indo_estate/features/messages/data/conversation_provider.dart';
import 'package:indo_estate/features/messages/presentation/conversation_screen.dart';
import 'package:indo_estate/features/messages/presentation/my_messages_screen.dart';
import 'package:indo_estate/features/properties/presentation/property_compare_screen.dart';
import 'package:indo_estate/features/properties/presentation/save_search_screen.dart';
import 'package:indo_estate/features/settings/presentation/privacy_policy_screen.dart';
import 'package:indo_estate/features/settings/presentation/terms_conditions_screen.dart';
import '../../features/ai_assistant/presentation/ai_chat_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/otp_screen.dart';
import '../../features/authentication/presentation/sign_up_screen.dart';
import '../../features/dashboard/buyer/presentation/buyer_shell.dart';
import '../../features/favourites/presentation/favourites_tab.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/dashboard/seller/presentation/seller_shell.dart';
import '../../features/final/presentation/final_screen.dart';
import '../../features/loan/presentation/loan_support_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/properties/presentation/add_property_screen.dart';
import '../../features/properties/presentation/capture_measure_screen.dart';
import '../../features/properties/presentation/property_details_screen.dart';
import '../../features/properties/presentation/property_published_screen.dart';
import '../../features/purchases/presentation/purchase_tracking_screen.dart';
import '../../features/role_switcher/presentation/role_selection_screen.dart';
import '../../features/settings/presentation/contact_us_screen.dart';
import '../../features/settings/presentation/help_support_screen.dart';
import '../../features/settings/presentation/notification_preferences_screen.dart';
import '../../features/settings/presentation/privacy_security_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/search/presentation/search_tab.dart';
import '../../features/valuation/presentation/valuation_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const roleSelection = '/role-selection';

  static const sellerHome = '/seller';
  static const addProperty = '/seller/add-property';
  static const captureMeasure = '/seller/add-property/measure';
  static const valuation = '/seller/add-property/valuation';
  static const published = '/seller/published';

  static const buyerHome = '/buyer';
  static const buyerSearch = '/buyer/search';
  static const propertyDetails = '/property/:id';
  static const loanSupport = '/loan-support';
  static const purchases = '/purchases';

  static const saved = '/saved';
  static const history = '/history';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const notificationPrefs = '/settings/notifications';
  static const privacy = '/settings/privacy';
  static const privacyPolicy = '/settings/privacyPolicy';
  static const termsCondition = '/settings/termsConditions';
  static const help = '/help';
  static const contact = '/contact';
  static const finalScreen = '/done';
  static const aiAssistant = '/ai-assistant';
  static const aiSupport = '/ai-assistant/support';
  static const saveSearch = '/smart-tools';
  static const compareProperties = '/compare-properties';

  static const messages = '/messages';
  static const contactThread = '/messages/contact/:id';
  static const supportThread = '/messages/support/:id';

  static String contactThreadPath(String id) =>
      '/messages/contact/${Uri.encodeComponent(id)}';

  static String supportThreadPath(String id) =>
      '/messages/support/${Uri.encodeComponent(id)}';

  static String propertyDetailsPath(String id) => '/property/$id';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (c, s) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (c, s) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (c, s) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (c, s) => s.extra is SignUpOtpArgs
            ? OtpScreen(args: s.extra as SignUpOtpArgs)
            : const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (c, s) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.saved,
        builder: (c, s) => Scaffold(
          appBar: AppBar(title: const Text('Saved Properties')),
          body: const FavouritesTab(),
        ),
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (c, s) => const HistoryScreen(),
      ),
      GoRoute(
          path: AppRoutes.saveSearch,
          builder: (c, s) => const SaveSearchScreen()),
      GoRoute(
          path: AppRoutes.compareProperties,
          builder: (c, s) => const PropertyCompareScreen()),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (c, s) => const RoleSelectionScreen(),
      ),
      GoRoute(
          path: AppRoutes.aiAssistant, builder: (c, s) => const AiChatScreen()),
      GoRoute(
          path: AppRoutes.messages,
          builder: (c, s) => const MyMessagesScreen()),
      GoRoute(
        path: AppRoutes.contactThread,
        builder: (c, s) => ConversationScreen(
          kind: ConversationKind.contact,
          id: s.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.supportThread,
        builder: (c, s) => ConversationScreen(
          kind: ConversationKind.support,
          id: s.pathParameters['id']!,
        ),
      ),
      GoRoute(
          path: AppRoutes.aiSupport,
          builder: (c, s) => const AiSupportTicketsScreen()),
      GoRoute(
        path: AppRoutes.sellerHome,
        builder: (c, s) => const SellerShell(),
      ),
      GoRoute(
        path: AppRoutes.addProperty,
        builder: (c, s) => const AddPropertyScreen(),
      ),
      GoRoute(
        path: AppRoutes.captureMeasure,
        builder: (c, s) => const CaptureMeasureScreen(),
      ),
      GoRoute(
        path: AppRoutes.valuation,
        builder: (c, s) => const ValuationScreen(),
      ),
      GoRoute(
        path: AppRoutes.published,
        builder: (c, s) => const PropertyPublishedScreen(),
      ),
      GoRoute(
        path: AppRoutes.buyerHome,
        builder: (c, s) => const BuyerShell(),
      ),
      GoRoute(
        path: AppRoutes.buyerSearch,
        builder: (c, s) => const Scaffold(
          body: SafeArea(
            child: SearchTab(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.propertyDetails,
        builder: (c, s) =>
            PropertyDetailsScreen(propertyId: s.pathParameters['id']!),
      ),
      GoRoute(
          path: AppRoutes.loanSupport,
          builder: (c, s) => const LoanSupportScreen()),
      GoRoute(
          path: AppRoutes.purchases,
          builder: (c, s) => const PurchaseTrackingScreen()),
      GoRoute(
          path: AppRoutes.notifications,
          builder: (c, s) => const NotificationsScreen()),
      GoRoute(
          path: AppRoutes.settings, builder: (c, s) => const SettingsScreen()),
      GoRoute(
        path: AppRoutes.notificationPrefs,
        builder: (c, s) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (c, s) => const PrivacySecurityScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        builder: (c, s) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.termsCondition,
        builder: (c, s) => const TermsConditionsScreen(),
      ),
      GoRoute(
          path: AppRoutes.help, builder: (c, s) => const HelpSupportScreen()),
      GoRoute(
          path: AppRoutes.contact, builder: (c, s) => const ContactUsScreen()),
      GoRoute(
        path: AppRoutes.finalScreen,
        builder: (c, s) => FinalScreen(
          args: s.extra is FinalScreenArgs
              ? s.extra as FinalScreenArgs
              : const FinalScreenArgs(),
        ),
      ),
    ],
  );
});
