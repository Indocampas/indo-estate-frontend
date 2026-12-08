import 'package:flutter/material.dart';
import 'package:indo_estate/features/ai_assistant/ai_action.dart';

String aiActionLabel(AiAction a) {
  final title = a.propertyTitle;
  switch (a.type) {
    case 'OPEN_PROPERTY':
      return title == null || title.isEmpty
          ? 'View property'
          : 'View ${title.length > 28 ? '${title.substring(0, 28)}…' : title}';
    case 'REQUEST_SITE_VISIT':
      return 'Schedule site visit';
    case 'SEND_ENQUIRY':
      return 'Send enquiry';
    case 'OPEN_EXPLORE':
      return 'Explore properties';
    case 'OPEN_MAP':
      return 'Open map';
    case 'OPEN_MY_BOOKINGS':
      return 'My bookings';
    case 'OPEN_LOAN_SUPPORT':
      return 'Loan support';
    case 'OPEN_NOTIFICATIONS':
      return 'Notifications';
    case 'OPEN_ADD_PROPERTY':
      return 'Add property';
    case 'OPEN_MY_LISTINGS':
      return 'My listings';
    case 'OPEN_MARK_BOUNDARY':
      return 'Mark land boundary';
    default:
      return 'Open';
  }
}

IconData aiActionIcon(String type) {
  switch (type) {
    case 'OPEN_PROPERTY':
      return Icons.home_work_outlined;
    case 'REQUEST_SITE_VISIT':
      return Icons.event_available_outlined;
    case 'SEND_ENQUIRY':
      return Icons.mark_email_unread_outlined;
    case 'OPEN_EXPLORE':
      return Icons.search_rounded;
    case 'OPEN_MAP':
      return Icons.map_outlined;
    case 'OPEN_MY_BOOKINGS':
      return Icons.receipt_long_outlined;
    case 'OPEN_LOAN_SUPPORT':
      return Icons.account_balance_outlined;
    case 'OPEN_NOTIFICATIONS':
      return Icons.notifications_none_rounded;
    case 'OPEN_ADD_PROPERTY':
      return Icons.add_home_work_outlined;
    case 'OPEN_MY_LISTINGS':
      return Icons.maps_home_work_outlined;
    case 'OPEN_MARK_BOUNDARY':
      return Icons.polyline_outlined;
    default:
      return Icons.open_in_new_rounded;
  }
}
