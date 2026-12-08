class Enquiry {
  const Enquiry({
    required this.id,
    required this.buyerName,
    required this.message,
    required this.timeAgo,
    required this.responded,
    this.propertyTitle = '',
    this.status = 'OPEN',
  });

  final String id;
  final String buyerName;
  final String message;
  final String timeAgo;
  final bool responded;
  final String propertyTitle;
  final String status;

  factory Enquiry.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? 'OPEN').toString().toUpperCase();
    final createdAt = DateTime.tryParse(
      (json['createdAt'] ?? '').toString(),
    );

    String timeAgo = 'Recently';

    if (createdAt != null) {
      final difference = DateTime.now().difference(createdAt);

      if (difference.inMinutes < 1) {
        timeAgo = 'Just now';
      } else if (difference.inHours < 1) {
        timeAgo = '${difference.inMinutes}m ago';
      } else if (difference.inDays < 1) {
        timeAgo = '${difference.inHours}h ago';
      } else {
        timeAgo = '${difference.inDays}d ago';
      }
    }

    return Enquiry(
      id: (json['id'] ?? '').toString(),
      buyerName: 'Your enquiry',
      message: (json['message'] ?? '').toString(),
      timeAgo: timeAgo,
      responded: status != 'OPEN',
      propertyTitle: (json['propertyTitle'] ?? '').toString(),
      status: status,
    );
  }
  Enquiry copyWith({
    String? id,
    String? buyerName,
    String? message,
    String? timeAgo,
    bool? responded,
    String? propertyTitle,
    String? status,
  }) {
    return Enquiry(
      id: id ?? this.id,
      buyerName: buyerName ?? this.buyerName,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      responded: responded ?? this.responded,
      propertyTitle: propertyTitle ?? this.propertyTitle,
      status: status ?? this.status,
    );
  }
}
