// import 'dart:typed_data';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../../core/network/api_client.dart';
// import '../../../../features/authentication/data/auth_repository.dart';
//
// class AdminApiRepository {
//   AdminApiRepository(this._api);
//
//   final ApiClient _api;
//
//   Future<Map<String, dynamic>> summary() =>
//       _api.getJson('/api/v1/admin/summary');
//
//   Future<Map<String, dynamic>> favouritesOverview() =>
//       _api.getJson('/api/v1/admin/favourites');
//
//   Future<Map<String, dynamic>> historyOverview() =>
//       _api.getJson('/api/v1/admin/history');
//
//   Future<void> hideHistoryFromAdmin(String historyId) =>
//       _api.delete('/api/v1/admin/history/${Uri.encodeComponent(historyId)}');
//
//   Future<List<Map<String, dynamic>>> users() =>
//       _api.getListJson('/api/v1/admin/users');
//
//   Future<Map<String, dynamic>> createUser(
//     Map<String, dynamic> body,
//   ) =>
//       _api.postJson('/api/v1/admin/users', body);
//
//   Future<Map<String, dynamic>> updateUser(
//     String id,
//     Map<String, dynamic> body,
//   ) =>
//       _api.putJson(
//         '/api/v1/admin/users/${Uri.encodeComponent(id)}',
//         body,
//       );
//
//   Future<void> deleteUser(String id) =>
//       _api.delete('/api/v1/admin/users/${Uri.encodeComponent(id)}');
//
//   Future<List<Map<String, dynamic>>> properties() =>
//       _api.getListJson('/api/v1/admin/properties');
//
//   Future<Map<String, dynamic>> uploadPropertyImage({
//     required Uint8List bytes,
//     required String fileName,
//   }) {
//     return _api.uploadFile(
//       '/api/v1/files',
//       bytes: bytes,
//       fileName: fileName,
//     );
//   }
//
//   Future<Map<String, dynamic>> createProperty(
//     Map<String, dynamic> body,
//   ) =>
//       _api.postJson('/api/v1/properties', body);
//
//   Future<Map<String, dynamic>> updateProperty(
//     String id,
//     Map<String, dynamic> body,
//   ) =>
//       _api.putJson(
//         '/api/v1/properties/${Uri.encodeComponent(id)}',
//         body,
//       );
//
//   Future<void> deleteProperty(String id) =>
//       _api.delete('/api/v1/properties/${Uri.encodeComponent(id)}');
//
//   Future<List<Map<String, dynamic>>> enquiries() =>
//       _api.getListJson('/api/v1/admin/enquiries');
//
//   Future<Map<String, dynamic>> createEnquiry(
//     Map<String, dynamic> body,
//   ) =>
//       _api.postJson('/api/v1/admin/enquiries', body);
//
//   Future<Map<String, dynamic>> updateEnquiry(
//     String id,
//     Map<String, dynamic> body,
//   ) =>
//       _api.putJson(
//         '/api/v1/admin/enquiries/${Uri.encodeComponent(id)}',
//         body,
//       );
//
//   Future<void> deleteEnquiry(String id) => _api.delete(
//         '/api/v1/admin/enquiries/${Uri.encodeComponent(id)}',
//       );
//
//   Future<List<Map<String, dynamic>>> siteVisits() =>
//       _api.getListJson('/api/v1/admin/site-visits');
//
//   Future<void> deleteSiteVisit(String id) => _api.delete(
//         '/api/v1/admin/site-visits/${Uri.encodeComponent(id)}',
//       );
//
//   Future<void> deleteAllSiteVisits() =>
//       _api.delete('/api/v1/admin/site-visits');
//
//   Future<Map<String, dynamic>> updateSiteVisit(
//     String id,
//     Map<String, dynamic> body,
//   ) =>
//       _api.putJson(
//         '/api/v1/admin/site-visits/${Uri.encodeComponent(id)}',
//         body,
//       );
//
//   Future<List<Map<String, dynamic>>> purchases() =>
//       _api.getListJson('/api/v1/admin/purchases');
//
//   Future<Map<String, dynamic>> updatePurchase(
//     String id,
//     Map<String, dynamic> body,
//   ) =>
//       _api.putJson(
//         '/api/v1/admin/purchases/${Uri.encodeComponent(id)}',
//         body,
//       );
//
//   Future<void> deletePurchase(String id) => _api.delete(
//         '/api/v1/admin/purchases/${Uri.encodeComponent(id)}',
//       );
//
//   Future<List<Map<String, dynamic>>> contactMessages() =>
//       _api.getListJson('/api/v1/admin/contact');
//
//   Future<Map<String, dynamic>> updateContactMessage(
//     String id, {
//     String? status,
//     String? adminNote,
//   }) =>
//       _api.patchJson(
//         '/api/v1/admin/contact/${Uri.encodeComponent(id)}',
//         {
//           if (status != null) 'status': status,
//           if (adminNote != null) 'adminNote': adminNote,
//         },
//       );
//
//   Future<void> deleteContactMessage(String id) =>
//       _api.delete('/api/v1/admin/contact/${Uri.encodeComponent(id)}');
//
//   Future<List<Map<String, dynamic>>> adminNotifications() =>
//       _api.getListJson('/api/v1/admin/notifications');
//
//   Future<Map<String, dynamic>> markAdminNotificationRead(
//     String id,
//   ) =>
//       _api.postJson(
//         '/api/v1/admin/notifications/${Uri.encodeComponent(id)}/read',
//         const {},
//       );
//
//   Future<Map<String, dynamic>> markAdminNotificationUnread(
//     String id,
//   ) =>
//       _api.postJson(
//         '/api/v1/admin/notifications/${Uri.encodeComponent(id)}/unread',
//         const {},
//       );
//
//   Future<Map<String, dynamic>> markAllAdminNotificationsRead() => _api.postJson(
//         '/api/v1/admin/notifications/read-all',
//         const {},
//       );
//
//   Future<void> deleteAdminNotification(String id) => _api.delete(
//         '/api/v1/admin/notifications/${Uri.encodeComponent(id)}',
//       );
//
//   Future<void> clearAdminNotifications() =>
//       _api.delete('/api/v1/admin/notifications');
//
//   Future<Map<String, dynamic>> broadcastNotification({
//     required String title,
//     required String body,
//     required String type,
//     required String audience,
//   }) =>
//       _api.postJson(
//         '/api/v1/admin/notifications',
//         {
//           'title': title,
//           'body': body,
//           'type': type,
//           'audience': audience,
//         },
//       );
//
//   Future<Map<String, dynamic>> setPropertyStatus(
//     String id,
//     String status,
//   ) =>
//       _api.patchJson(
//         '/api/v1/admin/properties/$id/status?status=${Uri.encodeQueryComponent(status)}',
//         const {},
//       );
//
//   Future<Map<String, dynamic>> setWorkflowStatus(
//     String id,
//     String status,
//   ) =>
//       _api.patchJson(
//         '/api/v1/admin/workflows/$id/status',
//         {'status': status},
//       );
//
//   Future<Map<String, dynamic>> remindInactiveUsers(int days) =>
//       _api.postJson('/api/v1/admin/users/remind-inactive', {'days': days});
// }
//
// final adminApiRepositoryProvider = Provider<AdminApiRepository>(
//   (ref) => AdminApiRepository(ref.watch(apiClientProvider)),
// );
//
// final adminSummaryProvider = FutureProvider<Map<String, dynamic>>(
//   (ref) => ref.watch(adminApiRepositoryProvider).summary(),
// );

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../features/authentication/data/auth_repository.dart';

class AdminApiRepository {
  AdminApiRepository(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> summary() =>
      _api.getJson('/api/v1/admin/summary');

  Future<Map<String, dynamic>> favouritesOverview() =>
      _api.getJson('/api/v1/admin/favourites');

  Future<Map<String, dynamic>> historyOverview() =>
      _api.getJson('/api/v1/admin/history');

  Future<void> hideHistoryFromAdmin(String historyId) =>
      _api.delete('/api/v1/admin/history/${Uri.encodeComponent(historyId)}');

  Future<List<Map<String, dynamic>>> users() =>
      _api.getListJson('/api/v1/admin/users');

  Future<Map<String, dynamic>> createUser(
    Map<String, dynamic> body,
  ) =>
      _api.postJson('/api/v1/admin/users', body);

  Future<Map<String, dynamic>> updateUser(
    String id,
    Map<String, dynamic> body,
  ) =>
      _api.putJson(
        '/api/v1/admin/users/${Uri.encodeComponent(id)}',
        body,
      );

  Future<void> deleteUser(String id) =>
      _api.delete('/api/v1/admin/users/${Uri.encodeComponent(id)}');

  Future<List<Map<String, dynamic>>> properties() =>
      _api.getListJson('/api/v1/admin/properties');

  Future<Map<String, dynamic>> uploadPropertyImage({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _api.uploadFile(
      '/api/v1/files',
      bytes: bytes,
      fileName: fileName,
    );
  }

  Future<Map<String, dynamic>> createProperty(
    Map<String, dynamic> body,
  ) =>
      _api.postJson('/api/v1/properties', body);

  Future<Map<String, dynamic>> updateProperty(
    String id,
    Map<String, dynamic> body,
  ) =>
      _api.putJson(
        '/api/v1/properties/${Uri.encodeComponent(id)}',
        body,
      );

  Future<void> deleteProperty(String id) =>
      _api.delete('/api/v1/properties/${Uri.encodeComponent(id)}');

  Future<List<Map<String, dynamic>>> enquiries() =>
      _api.getListJson('/api/v1/admin/enquiries');

  Future<Map<String, dynamic>> createEnquiry(
    Map<String, dynamic> body,
  ) =>
      _api.postJson('/api/v1/admin/enquiries', body);

  Future<Map<String, dynamic>> updateEnquiry(
    String id,
    Map<String, dynamic> body,
  ) =>
      _api.putJson(
        '/api/v1/admin/enquiries/${Uri.encodeComponent(id)}',
        body,
      );

  Future<void> deleteEnquiry(String id) => _api.delete(
        '/api/v1/admin/enquiries/${Uri.encodeComponent(id)}',
      );

  Future<List<Map<String, dynamic>>> siteVisits() =>
      _api.getListJson('/api/v1/admin/site-visits');

  Future<void> deleteSiteVisit(String id) => _api.delete(
        '/api/v1/admin/site-visits/${Uri.encodeComponent(id)}',
      );

  Future<void> deleteAllSiteVisits() =>
      _api.delete('/api/v1/admin/site-visits');

  Future<Map<String, dynamic>> updateSiteVisit(
    String id,
    Map<String, dynamic> body,
  ) =>
      _api.putJson(
        '/api/v1/admin/site-visits/${Uri.encodeComponent(id)}',
        body,
      );

  Future<List<Map<String, dynamic>>> purchases() =>
      _api.getListJson('/api/v1/admin/purchases');

  Future<Map<String, dynamic>> updatePurchase(
    String id,
    Map<String, dynamic> body,
  ) =>
      _api.putJson(
        '/api/v1/admin/purchases/${Uri.encodeComponent(id)}',
        body,
      );

  Future<void> deletePurchase(String id) => _api.delete(
        '/api/v1/admin/purchases/${Uri.encodeComponent(id)}',
      );

  Future<List<Map<String, dynamic>>> contactMessages() =>
      _api.getListJson('/api/v1/admin/contact');

  Future<Map<String, dynamic>> updateContactMessage(
    String id, {
    String? status,
    String? adminNote,
  }) =>
      _api.patchJson(
        '/api/v1/admin/contact/${Uri.encodeComponent(id)}',
        {
          if (status != null) 'status': status,
          if (adminNote != null) 'adminNote': adminNote,
        },
      );

  Future<Map<String, dynamic>> replyContactMessage(String id, String message) =>
      _api.postJson(
        '/api/v1/admin/contact/${Uri.encodeComponent(id)}/replies',
        {'message': message},
      );

  Future<Map<String, dynamic>> markAdminNotificationsReadByRelated(
          String relatedId) =>
      _api.postJson(
        '/api/v1/admin/notifications/read-related/'
        '${Uri.encodeComponent(relatedId)}',
        const {},
      );

  Future<void> deleteContactMessage(String id) =>
      _api.delete('/api/v1/admin/contact/${Uri.encodeComponent(id)}');

  Future<List<Map<String, dynamic>>> adminNotifications() =>
      _api.getListJson('/api/v1/admin/notifications');

  Future<Map<String, dynamic>> markAdminNotificationRead(
    String id,
  ) =>
      _api.postJson(
        '/api/v1/admin/notifications/${Uri.encodeComponent(id)}/read',
        const {},
      );

  Future<Map<String, dynamic>> markAdminNotificationUnread(
    String id,
  ) =>
      _api.postJson(
        '/api/v1/admin/notifications/${Uri.encodeComponent(id)}/unread',
        const {},
      );

  Future<Map<String, dynamic>> markAllAdminNotificationsRead() => _api.postJson(
        '/api/v1/admin/notifications/read-all',
        const {},
      );

  Future<void> deleteAdminNotification(String id) => _api.delete(
        '/api/v1/admin/notifications/${Uri.encodeComponent(id)}',
      );

  Future<void> clearAdminNotifications() =>
      _api.delete('/api/v1/admin/notifications');

  Future<Map<String, dynamic>> broadcastNotification({
    required String title,
    required String body,
    required String type,
    required String audience,
  }) =>
      _api.postJson(
        '/api/v1/admin/notifications',
        {
          'title': title,
          'body': body,
          'type': type,
          'audience': audience,
        },
      );

  Future<Map<String, dynamic>> setPropertyStatus(
    String id,
    String status,
  ) =>
      _api.patchJson(
        '/api/v1/admin/properties/$id/status?status=${Uri.encodeQueryComponent(status)}',
        const {},
      );

  Future<Map<String, dynamic>> setWorkflowStatus(
    String id,
    String status,
  ) =>
      _api.patchJson(
        '/api/v1/admin/workflows/$id/status',
        {'status': status},
      );

  Future<Map<String, dynamic>> remindInactiveUsers(int days) =>
      _api.postJson('/api/v1/admin/users/remind-inactive', {'days': days});
}

final adminApiRepositoryProvider = Provider<AdminApiRepository>(
  (ref) => AdminApiRepository(ref.watch(apiClientProvider)),
);

final adminSummaryProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(adminApiRepositoryProvider).summary(),
);
