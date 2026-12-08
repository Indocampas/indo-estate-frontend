import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/core/auth/auth_provider.dart';
import 'package:indo_estate/core/utils/contact_sheet.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/contact_config.dart';
import '../../../core/utils/input_sheet.dart';
import '../../../core/utils/login_guard.dart';
import '../../final/presentation/final_screen.dart';
import '../../workflows/data/workflow_api_repository.dart';
import '../models/listing_summary.dart';

Future<void> runMessageFlow(
  BuildContext context,
  WidgetRef ref, {
  required String action,
  required String title,
  required String hint,
  required String doneTitle,
  required String doneMessage,
  required String propertyId,
  required String propertyTitle,
  bool numeric = false,
}) async {
  final isEnquiry = action == 'send an enquiry';

  if (!isEnquiry && !ensureLoggedIn(context, ref, action: action)) return;

  final auth = ref.read(authProvider);
  final repo = ref.read(workflowApiRepositoryProvider);

  String text;
  String name = auth.name;
  String phone = auth.mobile;

  if (isEnquiry) {
    final askName = !auth.isLoggedIn;
    final askPhone = !auth.isLoggedIn || auth.mobile.trim().isEmpty;
    final result = await showContactSheet(
      context,
      title: title,
      messageHint: hint,
      askName: askName,
      askPhone: askPhone,
      initialName: auth.name,
      initialPhone: auth.mobile,
    );
    if (result == null || !context.mounted) return;
    text = result.message;
    name = result.name;
    phone = result.phone;
  } else {
    final value = await showInputSheet(context,
        title: title, hint: hint, numeric: numeric);
    if (value == null || !context.mounted || value.trim().isEmpty) return;
    text = value.trim();
  }

  try {
    if (isEnquiry) {
      if (auth.isLoggedIn) {
        await repo.sendEnquiry(
          propertyId: propertyId,
          propertyTitle: propertyTitle,
          message: text,
          phone: auth.mobile.trim().isEmpty ? phone : null,
        );
        ref.invalidate(myEnquiriesProvider);
      } else {
        await repo.sendGuestEnquiry(
          propertyId: propertyId,
          propertyTitle: propertyTitle,
          name: name,
          phone: phone,
          message: text,
        );
      }
    } else if (action == 'make an offer') {
      final amount = int.tryParse(text);
      if (amount == null || amount <= 0) {
        throw Exception('Enter a valid offer amount.');
      }
      await repo.initiatePurchase(
          propertyId: propertyId,
          propertyTitle: propertyTitle,
          offerAmount: amount);
    }
    if (!context.mounted) return;
    context.push(AppRoutes.finalScreen,
        extra: FinalScreenArgs(title: doneTitle, message: doneMessage));
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Unable to submit your request: $error'),
      backgroundColor: Colors.red,
    ));
  }
}

Future<void> sendEnquiryFor(
    BuildContext context, WidgetRef ref, ListingSummary listing) {
  return runMessageFlow(
    context,
    ref,
    action: 'send an enquiry',
    title: 'Send Enquiry',
    hint: 'Tell us what you would like to know',
    doneTitle: 'Enquiry Sent!',
    doneMessage:
        'Your enquiry about ${listing.title} has been sent to the Indo Estate team. We will contact you shortly.',
    propertyId: listing.id,
    propertyTitle: listing.title,
  );
}

Future<void> scheduleSiteVisit(BuildContext context, WidgetRef ref,
    String propertyId, String propertyTitle) async {
  if (!ensureLoggedIn(context, ref, action: 'schedule a site visit')) return;
  final today = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: today.add(const Duration(days: 1)),
    firstDate: today,
    lastDate: today.add(const Duration(days: 90)),
  );
  if (date == null || !context.mounted) return;
  try {
    await ref.read(workflowApiRepositoryProvider).requestSiteVisit(
        propertyId: propertyId, propertyTitle: propertyTitle, visitDate: date);
    if (!context.mounted) return;
    context.push(AppRoutes.finalScreen,
        extra: FinalScreenArgs(
          title: 'Visit Requested',
          message:
              'Your site visit request for $propertyTitle on ${date.day}/${date.month}/${date.year} has been sent to our team.',
        ));
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not request the visit: $e')));
    }
  }
}

String enquiryPhoneFor(ListingSummary listing) => CompanyContact.phone;

Future<void> callEnquiry(BuildContext context, ListingSummary listing) async {
  final number = enquiryPhoneFor(listing).trim();
  final messenger = ScaffoldMessenger.of(context);
  if (number.isEmpty) {
    messenger.showSnackBar(const SnackBar(
        content: Text('Our contact number is not available right now.')));
    return;
  }
  try {
    final opened = await launchUrl(Uri(scheme: 'tel', path: number));
    if (!opened) {
      messenger.showSnackBar(
          SnackBar(content: Text('Could not open the dialer. Call $number')));
    }
  } catch (_) {
    messenger.showSnackBar(
        SnackBar(content: Text('Could not open the dialer. Call $number')));
  }
}
