import '../../app/router/app_router.dart';

String? routeForNotification(String? type, String? relatedId) {
  final kind = (type ?? '').trim().toUpperCase();
  final id = (relatedId ?? '').trim();
  final hasId = id.isNotEmpty;

  switch (kind) {
    case 'CONTACT':
      return hasId ? AppRoutes.contactThreadPath(id) : AppRoutes.messages;
    case 'SUPPORT':
      return hasId ? AppRoutes.supportThreadPath(id) : AppRoutes.messages;
    case 'NEW_PROPERTY':
    case 'PRICE_DROP':
    case 'PROPERTY':
      return hasId ? AppRoutes.propertyDetailsPath(id) : null;
    case 'ENQUIRY':
    case 'SITE_VISIT':
    case 'PURCHASE':
      return AppRoutes.purchases;
    default:
      return null;
  }
}
