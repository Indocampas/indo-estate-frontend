import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/ai_assistant/ai_action.dart';

import '../../../app/router/app_router.dart';
import '../../maps/presentation/map_view_tab.dart';
import '../../properties/presentation/my_listings_tab.dart';
import '../../properties/presentation/property_action.dart';

Future<void> handleAiAction(
  BuildContext context,
  WidgetRef ref,
  AiAction action,
) async {
  final id = action.propertyId;
  final title = action.propertyTitle ?? 'this property';

  switch (action.type) {
    case 'OPEN_PROPERTY':
      if (id != null) context.push(AppRoutes.propertyDetailsPath(id));
      break;
    case 'REQUEST_SITE_VISIT':
      if (id != null) await scheduleSiteVisit(context, ref, id, title);
      break;
    case 'SEND_ENQUIRY':
      if (id != null) {
        await runMessageFlow(
          context,
          ref,
          action: 'send an enquiry',
          title: 'Send Enquiry',
          hint: 'Tell us what you would like to know',
          doneTitle: 'Enquiry Sent!',
          doneMessage:
              'Your enquiry about $title has been sent to the Indo Estate team. We will contact you shortly.',
          propertyId: id,
          propertyTitle: title,
        );
      }
      break;
    case 'OPEN_EXPLORE':
      context.push(AppRoutes.buyerSearch);
      break;
    case 'OPEN_MAP':
      _pushPage(context, 'Map', const MapViewTab());
      break;
    case 'OPEN_MY_BOOKINGS':
      context.push(AppRoutes.purchases);
      break;
    case 'OPEN_LOAN_SUPPORT':
      context.push(AppRoutes.loanSupport);
      break;
    case 'OPEN_NOTIFICATIONS':
      context.push(AppRoutes.notifications);
      break;
    case 'OPEN_ADD_PROPERTY':
    case 'OPEN_MARK_BOUNDARY':
      context.push(AppRoutes.addProperty);
      break;
    case 'OPEN_MY_LISTINGS':
      _pushPage(context, 'My Properties', const MyListingsTab());
      break;
    default:
      break;
  }
}

void _pushPage(BuildContext context, String title, Widget body) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: body,
      ),
    ),
  );
}
