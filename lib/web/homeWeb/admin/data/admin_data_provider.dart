// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../models/admin_models.dart';
// import 'admin_api_repository.dart';
//
//
// final adminPropertiesProvider =
//     StateProvider<List<AdminProperty>>((ref) => const []);
// final adminUsersProvider = StateProvider<List<AdminUser>>((ref) => const []);
// final adminEnquiriesProvider =
//     StateProvider<List<AdminEnquiry>>((ref) => const []);
//
// Future<void> refreshAdminProperties(WidgetRef ref) async {
//   final rows = await ref.read(adminApiRepositoryProvider).properties();
//   ref.read(adminPropertiesProvider.notifier).state =
//       rows.map(AdminProperty.fromJson).toList(growable: false);
// }
//
// Future<void> addAdminProperty(WidgetRef ref, AdminProperty property) async {
//   await ref
//       .read(adminApiRepositoryProvider)
//       .createProperty(property.toRequestJson());
//   await refreshAdminProperties(ref);
// }
//
// Future<void> updateAdminProperty(WidgetRef ref, AdminProperty property) async {
//   await ref.read(adminApiRepositoryProvider).updateProperty(
//         property.id,
//         property.toRequestJson(),
//       );
//   await refreshAdminProperties(ref);
// }
//
// Future<void> deleteAdminProperty(WidgetRef ref, String id) async {
//   await ref.read(adminApiRepositoryProvider).deleteProperty(id);
//   await refreshAdminProperties(ref);
// }
//
// Future<void> updateAdminPropertyStatus(
//     WidgetRef ref, String id, String displayStatus) async {
//   final apiStatus = switch (displayStatus) {
//     'Verified' => 'PUBLISHED',
//     'Rejected' => 'REJECTED',
//     'Needs Information' => 'NEEDS_INFORMATION',
//     _ => 'PENDING_VERIFICATION',
//   };
//   await ref.read(adminApiRepositoryProvider).setPropertyStatus(id, apiStatus);
//   await refreshAdminProperties(ref);
// }
//
//
// Future<void> refreshAdminEnquiries(WidgetRef ref) async {
//   final rows = await ref.read(adminApiRepositoryProvider).enquiries();
//
//   // Replace the list; do not append records to an old list.
//   final uniqueRows = <String, AdminEnquiry>{};
//
//   for (final json in rows) {
//     final enquiry = AdminEnquiry.fromJson(json);
//     if (enquiry.id.isNotEmpty) {
//       uniqueRows[enquiry.id] = enquiry;
//     }
//   }
//
//   ref.read(adminEnquiriesProvider.notifier).state =
//       uniqueRows.values.toList(growable: false);
// }
//
// Future<void> createAdminEnquiry(
//     WidgetRef ref, {
//       required String buyerEmail,
//       required String propertyId,
//       required String propertyTitle,
//       required String message,
//       required String status,
//       String? adminRemarks,
//     }) async {
//   final apiStatus = switch (status) {
//     'New' => 'OPEN',
//     'Contacted' => 'CONTACTED',
//     'Converted' => 'CONVERTED',
//     'Closed' => 'CLOSED',
//     _ => 'OPEN',
//   };
//
//   await ref.read(adminApiRepositoryProvider).createEnquiry({
//     'userEmail': buyerEmail.trim().toLowerCase(),
//     'propertyId': propertyId.trim(),
//     'propertyTitle': propertyTitle.trim(),
//     'message': message.trim(),
//     'status': apiStatus,
//     'adminRemarks': adminRemarks,
//   });
//
//   await refreshAdminEnquiries(ref);
// }
//
// Future<void> updateAdminEnquiry(
//     WidgetRef ref,
//     AdminEnquiry enquiry,
//     ) async {
//   await ref.read(adminApiRepositoryProvider).updateEnquiry(
//     enquiry.id,
//     enquiry.toRequestJson(),
//   );
//
//   await refreshAdminEnquiries(ref);
// }
//
// Future<void> deleteAdminEnquiry(
//     WidgetRef ref,
//     String id,
//     ) async {
//   await ref.read(adminApiRepositoryProvider).deleteEnquiry(id);
//   await refreshAdminEnquiries(ref);
// }
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_models.dart';
import 'admin_api_repository.dart';

final adminPropertiesProvider =
    StateProvider<List<AdminProperty>>((ref) => const []);
final adminUsersProvider = StateProvider<List<AdminUser>>((ref) => const []);
final adminEnquiriesProvider =
    StateProvider<List<AdminEnquiry>>((ref) => const []);

Future<void> refreshAdminProperties(WidgetRef ref) async {
  final rows = await ref.read(adminApiRepositoryProvider).properties();
  ref.read(adminPropertiesProvider.notifier).state =
      rows.map(AdminProperty.fromJson).toList(growable: false);
}

Future<void> addAdminProperty(WidgetRef ref, AdminProperty property) async {
  await ref
      .read(adminApiRepositoryProvider)
      .createProperty(property.toRequestJson());
  await refreshAdminProperties(ref);
}

Future<void> updateAdminProperty(WidgetRef ref, AdminProperty property) async {
  await ref.read(adminApiRepositoryProvider).updateProperty(
        property.id,
        property.toRequestJson(),
      );
  await refreshAdminProperties(ref);
}

Future<void> deleteAdminProperty(WidgetRef ref, String id) async {
  await ref.read(adminApiRepositoryProvider).deleteProperty(id);
  await refreshAdminProperties(ref);
}

Future<void> updateAdminPropertyStatus(
    WidgetRef ref, String id, String displayStatus) async {
  final apiStatus = switch (displayStatus) {
    'Verified' => 'VERIFIED',
    'Published' => 'PUBLISHED',
    'Rejected' => 'REJECTED',
    'Needs Information' => 'NEEDS_INFORMATION',
    _ => 'PENDING_VERIFICATION',
  };
  await ref.read(adminApiRepositoryProvider).setPropertyStatus(id, apiStatus);
  await refreshAdminProperties(ref);
}

Future<void> refreshAdminEnquiries(WidgetRef ref) async {
  final rows = await ref.read(adminApiRepositoryProvider).enquiries();

  final uniqueRows = <String, AdminEnquiry>{};

  for (final json in rows) {
    final enquiry = AdminEnquiry.fromJson(json);
    if (enquiry.id.isNotEmpty) {
      uniqueRows[enquiry.id] = enquiry;
    }
  }

  ref.read(adminEnquiriesProvider.notifier).state =
      uniqueRows.values.toList(growable: false);
}

Future<void> createAdminEnquiry(
  WidgetRef ref, {
  required String buyerEmail,
  required String propertyId,
  required String propertyTitle,
  required String message,
  required String status,
  String? adminRemarks,
}) async {
  final apiStatus = switch (status) {
    'New' => 'OPEN',
    'Contacted' => 'CONTACTED',
    'Converted' => 'CONVERTED',
    'Closed' => 'CLOSED',
    _ => 'OPEN',
  };

  await ref.read(adminApiRepositoryProvider).createEnquiry({
    'userEmail': buyerEmail.trim().toLowerCase(),
    'propertyId': propertyId.trim(),
    'propertyTitle': propertyTitle.trim(),
    'message': message.trim(),
    'status': apiStatus,
    'adminRemarks': adminRemarks,
  });

  await refreshAdminEnquiries(ref);
}

Future<void> updateAdminEnquiry(
  WidgetRef ref,
  AdminEnquiry enquiry,
) async {
  await ref.read(adminApiRepositoryProvider).updateEnquiry(
        enquiry.id,
        enquiry.toRequestJson(),
      );

  await refreshAdminEnquiries(ref);
}

Future<void> deleteAdminEnquiry(
  WidgetRef ref,
  String id,
) async {
  await ref.read(adminApiRepositoryProvider).deleteEnquiry(id);
  await refreshAdminEnquiries(ref);
}
