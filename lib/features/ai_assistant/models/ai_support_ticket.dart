import '../ai_json.dart';

class AiSupportTicket {
  const AiSupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.adminResponse,
  });

  final String id;
  final String subject;
  final String description;
  final String status;
  final String? adminResponse;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasAdminResponse =>
      adminResponse != null && adminResponse!.trim().isNotEmpty;

  String get statusLabel {
    switch (status) {
      case 'IN_PROGRESS':
        return 'In progress';
      case 'RESOLVED':
        return 'Resolved';
      case 'CLOSED':
        return 'Closed';
      default:
        return 'Open';
    }
  }

  factory AiSupportTicket.fromJson(Map<String, dynamic> json) =>
      AiSupportTicket(
        id: aiStr(json['id']),
        subject: aiStr(json['subject']),
        description: aiStr(json['description']),
        status: aiStr(json['status'], 'OPEN').toUpperCase(),
        adminResponse:
            json['adminResponse'] == null ? null : aiStr(json['adminResponse']),
        createdAt: aiDate(json['createdAt']),
        updatedAt: aiDate(json['updatedAt']),
      );
}
