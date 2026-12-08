import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../authentication/data/auth_repository.dart';

class WorkflowApiRepository {
  WorkflowApiRepository(this._api);

  final ApiClient _api;

  // Future<Map<String, dynamic>> sendEnquiry({
  //   required String propertyId,
  //   required String propertyTitle,
  //   required String message,
  // }) {
  //   return _api.postJson('/api/v1/enquiries', {
  //     'propertyId': propertyId,
  //     'propertyTitle': propertyTitle,
  //     'message': message.trim(),
  //   });
  // }

  Future<Map<String, dynamic>> sendEnquiry({
    required String propertyId,
    required String propertyTitle,
    required String message,
    String? phone,
  }) {
    return _api.postJson('/api/v1/enquiries', {
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'message': message.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    });
  }

  Future<Map<String, dynamic>> sendGuestEnquiry({
    required String propertyId,
    required String propertyTitle,
    required String name,
    required String phone,
    required String message,
  }) {
    return _api.postJson('/api/v1/public/enquiries', {
      'propertyId': propertyId,
      'name': name.trim(),
      'phone': phone.trim(),
      'message': message.trim(),
    });
  }

  Future<List<Map<String, dynamic>>> myEnquiries() {
    return _api.getListJson('/api/v1/enquiries/mine');
  }

  Future<Map<String, dynamic>> requestSiteVisit({
    required String propertyId,
    required String propertyTitle,
    required DateTime visitDate,
    String message = '',
  }) {
    return _api.postJson('/api/v1/site-visits', {
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'visitDate': visitDate.toIso8601String().split('T').first,
      'message': message,
    });
  }

  Future<List<Map<String, dynamic>>> mySiteVisits() {
    return _api.getListJson('/api/v1/site-visits/mine');
  }

  Future<Map<String, dynamic>> initiatePurchase({
    required String propertyId,
    required String propertyTitle,
    required int offerAmount,
    String message = '',
  }) {
    return _api.postJson('/api/v1/purchases', {
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'offerAmount': offerAmount,
      'message': message,
    });
  }

  Future<List<Map<String, dynamic>>> myPurchases() {
    return _api.getListJson('/api/v1/purchases/mine');
  }
}

final workflowApiRepositoryProvider = Provider<WorkflowApiRepository>(
  (ref) => WorkflowApiRepository(ref.watch(apiClientProvider)),
);

final myEnquiriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(workflowApiRepositoryProvider).myEnquiries();
});
