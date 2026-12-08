// import '../../../../core/config/api_config.dart';
//
// String _resolveMediaUrl(String value) =>
//     value.startsWith('/uploads/') ? '${ApiConfig.baseUrl}$value' : value;
//
// class AdminProperty {
//   const AdminProperty({
//     required this.id,
//     required this.title,
//     required this.category,
//     required this.location,
//     required this.seller,
//     required this.price,
//     required this.areaSqFt,
//     required this.imageUrl,
//     this.imageUrls = const [],
//     this.status = 'Pending',
//     this.createdAt,
//     this.description = '',
//     this.latitude,
//     this.longitude,
//     this.marketPrice,
//     this.marketRatePerSqFt,
//     this.marketComparables,
//     this.marketConfidence,
//   });
//
//   final String id;
//   final String title;
//   final String category;
//   final String location;
//   final String seller;
//   final int price;
//   final double areaSqFt;
//   final String imageUrl;
//   final List<String> imageUrls;
//   final String status;
//   final DateTime? createdAt;
//   final String description;
//   final double? latitude;
//   final double? longitude;
//
//   final int? marketPrice;
//   final int? marketRatePerSqFt;
//   final int? marketComparables;
//   final String? marketConfidence;
//
//   double? get priceGapPercent {
//     final m = marketPrice;
//     if (m == null || m <= 0 || price <= 0) return null;
//     return (price - m) / m * 100;
//   }
//
//   bool get verified => status == 'Verified';
//
//   factory AdminProperty.fromJson(Map<String, dynamic> json) {
//     final rawStatus =
//         (json['status'] ?? 'PENDING_VERIFICATION').toString().toUpperCase();
//
//     final status = switch (rawStatus) {
//       'VERIFIED' || 'PUBLISHED' => 'Verified',
//       'REJECTED' => 'Rejected',
//       'NEEDS_INFORMATION' => 'Needs Information',
//       _ => 'Pending',
//     };
//
//     final rawCategory = (json['category'] ?? '').toString();
//
//     final category = switch (rawCategory) {
//       'agriculturalLand' => 'Agricultural Land',
//       'housesVillas' => 'House & Villa',
//       'apartmentsFlats' => 'Apartment & Flats',
//       'residentialPlots' => 'Residential Plot',
//       'commercial' => 'Commercial',
//       'industrial' => 'Industrial',
//       _ => rawCategory,
//     };
//
//     final rawImages = json['imageUrls'];
//     final images = rawImages is List
//         ? rawImages
//             .map((e) => _resolveMediaUrl(e.toString()))
//             .where((e) => e.isNotEmpty)
//             .toList()
//         : <String>[];
//
//     final created = json['createdAt']?.toString();
//
//     return AdminProperty(
//       id: (json['id'] ?? '').toString(),
//       title: (json['title'] ?? 'Property').toString(),
//       category: category,
//       location: (json['locality'] ?? '').toString(),
//       seller: (json['sellerName'] ?? '').toString(),
//       price: (json['askingPrice'] as num?)?.toInt() ?? 0,
//       areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
//       imageUrl: images.isNotEmpty ? images.first : '',
//       imageUrls: images,
//       status: status,
//       createdAt: created == null ? null : DateTime.tryParse(created),
//       description: (json['description'] ?? '').toString(),
//       latitude: (json['latitude'] as num?)?.toDouble(),
//       longitude: (json['longitude'] as num?)?.toDouble(),
//       marketPrice: (json['marketPrice'] as num?)?.toInt(),
//       marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
//       marketComparables: (json['marketComparables'] as num?)?.toInt(),
//       marketConfidence: json['marketConfidence']?.toString(),
//     );
//   }
//
//   Map<String, dynamic> toRequestJson() {
//     final apiCategory = switch (category.toLowerCase()) {
//       'agricultural land' => 'agriculturalLand',
//       'house & villa' || 'villa' || 'independent house' => 'housesVillas',
//       'apartment & flats' || 'apartment' => 'apartmentsFlats',
//       'residential plot' ||
//       'plot / land' ||
//       'residential' =>
//         'residentialPlots',
//       'commercial' => 'commercial',
//       'industrial' => 'industrial',
//       _ => 'residentialPlots',
//     };
//
//     final images = imageUrls.isNotEmpty
//         ? imageUrls
//         : imageUrl.isNotEmpty
//             ? [imageUrl]
//             : <String>[];
//
//     return {
//       'title': title,
//       'category': apiCategory,
//       'description': description,
//       'locality': location,
//       'areaSqFt': areaSqFt,
//       'askingPrice': price,
//       'latitude': latitude,
//       'longitude': longitude,
//       'imageUrls': images.map(_storageMediaUrl).toList(),
//     };
//   }
//
//   static String _storageMediaUrl(String value) {
//     final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/$'), '');
//
//     if (value.startsWith('$base/')) {
//       return Uri.parse(value).path;
//     }
//
//     return value;
//   }
//
//   AdminProperty copyWith({
//     String? title,
//     String? category,
//     String? location,
//     String? seller,
//     int? price,
//     double? areaSqFt,
//     String? imageUrl,
//     List<String>? imageUrls,
//     String? status,
//     DateTime? createdAt,
//     String? description,
//     double? latitude,
//     double? longitude,
//   }) {
//     return AdminProperty(
//       id: id,
//       title: title ?? this.title,
//       category: category ?? this.category,
//       location: location ?? this.location,
//       seller: seller ?? this.seller,
//       price: price ?? this.price,
//       areaSqFt: areaSqFt ?? this.areaSqFt,
//       imageUrl: imageUrl ?? this.imageUrl,
//       imageUrls: imageUrls ?? this.imageUrls,
//       status: status ?? this.status,
//       createdAt: createdAt ?? this.createdAt,
//       description: description ?? this.description,
//       latitude: latitude ?? this.latitude,
//       longitude: longitude ?? this.longitude,
//       marketPrice: marketPrice,
//       marketRatePerSqFt: marketRatePerSqFt,
//       marketComparables: marketComparables,
//       marketConfidence: marketConfidence,
//     );
//   }
// }
//
// class AdminUser {
//   const AdminUser(
//       {required this.id,
//       required this.name,
//       required this.email,
//       required this.phone,
//       required this.role,
//       this.active = true});
//
//   final String id, name, email, phone, role;
//   final bool active;
//
//   AdminUser copyWith(
//           {String? name,
//           String? email,
//           String? phone,
//           String? role,
//           bool? active}) =>
//       AdminUser(
//           id: id,
//           name: name ?? this.name,
//           email: email ?? this.email,
//           phone: phone ?? this.phone,
//           role: role ?? this.role,
//           active: active ?? this.active);
// }
//
// class AdminEnquiry {
//   const AdminEnquiry({
//     required this.id,
//     required this.buyer,
//     required this.property,
//     required this.message,
//     required this.date,
//     this.status = 'New',
//     this.phone,
//     this.address,
//     this.propertyId,
//     this.adminRemarks,
//   });
//
//   final String id;
//   final String buyer;
//   final String property;
//   final String message;
//   final String date;
//   final String status;
//
//   final String? phone;
//   final String? address;
//   final String? propertyId;
//   final String? adminRemarks;
//
//   factory AdminEnquiry.fromJson(Map<String, dynamic> json) {
//     final rawStatus = (json['status'] ?? 'OPEN').toString().toUpperCase();
//
//     final displayStatus = switch (rawStatus) {
//       'OPEN' => 'New',
//       'CONTACTED' => 'Contacted',
//       'CONVERTED' => 'Converted',
//       'CLOSED' => 'Closed',
//       _ => 'New',
//     };
//
//     final createdAt = DateTime.tryParse(
//       (json['createdAt'] ?? '').toString(),
//     );
//
//     return AdminEnquiry(
//       id: (json['id'] ?? '').toString(),
//       buyer: (json['userEmail'] ?? 'Unknown buyer').toString(),
//       property: (json['propertyTitle'] ?? 'Property').toString(),
//       propertyId: json['propertyId']?.toString(),
//       message: (json['message'] ?? '').toString(),
//       date: createdAt == null
//           ? 'Date unavailable'
//           : '${createdAt.day.toString().padLeft(2, '0')}/'
//               '${createdAt.month.toString().padLeft(2, '0')}/'
//               '${createdAt.year}',
//       status: displayStatus,
//       adminRemarks: json['adminRemarks']?.toString(),
//     );
//   }
//
//   Map<String, dynamic> toRequestJson() {
//     final apiStatus = switch (status) {
//       'New' => 'OPEN',
//       'Contacted' => 'CONTACTED',
//       'Converted' => 'CONVERTED',
//       'Closed' => 'CLOSED',
//       _ => 'OPEN',
//     };
//
//     return {
//       'propertyId': propertyId ?? '',
//       'propertyTitle': property,
//       'message': message,
//       'status': apiStatus,
//       'adminRemarks': adminRemarks,
//     };
//   }
//
//   AdminEnquiry copyWith({
//     String? status,
//     String? adminRemarks,
//     String? property,
//     String? message,
//     String? propertyId,
//   }) {
//     return AdminEnquiry(
//       id: id,
//       buyer: buyer,
//       property: property ?? this.property,
//       message: message ?? this.message,
//       date: date,
//       status: status ?? this.status,
//       phone: phone,
//       address: address,
//       propertyId: propertyId ?? this.propertyId,
//       adminRemarks: adminRemarks ?? this.adminRemarks,
//     );
//   }
// }

import '../../../../core/config/api_config.dart';

String _resolveMediaUrl(String value) =>
    value.startsWith('/uploads/') ? '${ApiConfig.baseUrl}$value' : value;

class AdminProperty {
  const AdminProperty({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.seller,
    required this.price,
    required this.areaSqFt,
    required this.imageUrl,
    this.imageUrls = const [],
    this.status = 'Published',
    this.createdAt,
    this.description = '',
    this.latitude,
    this.longitude,
    this.marketPrice,
    this.marketRatePerSqFt,
    this.marketComparables,
    this.marketConfidence,
    this.listingType = 'SALE',
  });

  final String listingType;

  bool get isRent => listingType == 'RENT';

  final String id;
  final String title;
  final String category;
  final String location;
  final String seller;
  final int price;
  final double areaSqFt;
  final String imageUrl;
  final List<String> imageUrls;
  final String status;
  final DateTime? createdAt;
  final String description;
  final double? latitude;
  final double? longitude;

  final int? marketPrice;
  final int? marketRatePerSqFt;
  final int? marketComparables;
  final String? marketConfidence;

  double? get priceGapPercent {
    final m = marketPrice;
    if (m == null || m <= 0 || price <= 0) return null;
    return (price - m) / m * 100;
  }

  bool get verified => status == 'Verified';

  factory AdminProperty.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        (json['status'] ?? 'PENDING_VERIFICATION').toString().toUpperCase();

    final status = switch (rawStatus) {
      'VERIFIED' => 'Verified',
      'PUBLISHED' => 'Published',
      'REJECTED' => 'Rejected',
      'NEEDS_INFORMATION' => 'Needs Information',
      _ => 'Pending',
    };

    final rawCategory = (json['category'] ?? '').toString();

    final category = switch (rawCategory) {
      'agriculturalLand' => 'Agricultural Land',
      'housesVillas' => 'House & Villa',
      'apartmentsFlats' => 'Apartment & Flats',
      'residentialPlots' => 'Residential Plot',
      'commercial' => 'Commercial',
      'industrial' => 'Industrial',
      _ => rawCategory,
    };

    final rawImages = json['imageUrls'];
    final images = rawImages is List
        ? rawImages
            .map((e) => _resolveMediaUrl(e.toString()))
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    final created = json['createdAt']?.toString();

    return AdminProperty(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Property').toString(),
      category: category,
      location: (json['locality'] ?? '').toString(),
      seller: (json['sellerName'] ?? '').toString(),
      price: (json['askingPrice'] as num?)?.toInt() ?? 0,
      areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
      imageUrl: images.isNotEmpty ? images.first : '',
      imageUrls: images,
      status: status,
      createdAt: created == null ? null : DateTime.tryParse(created),
      description: (json['description'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      marketPrice: (json['marketPrice'] as num?)?.toInt(),
      marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
      marketComparables: (json['marketComparables'] as num?)?.toInt(),
      marketConfidence: json['marketConfidence']?.toString(),
      listingType:
          (json['listingType'] ?? 'SALE').toString().toUpperCase() == 'RENT'
              ? 'RENT'
              : 'SALE',
    );
  }

  Map<String, dynamic> toRequestJson() {
    final apiCategory = switch (category.toLowerCase()) {
      'agricultural land' => 'agriculturalLand',
      'house & villa' || 'villa' || 'independent house' => 'housesVillas',
      'apartment & flats' || 'apartment' => 'apartmentsFlats',
      'residential plot' ||
      'plot / land' ||
      'residential' =>
        'residentialPlots',
      'commercial' => 'commercial',
      'industrial' => 'industrial',
      _ => 'residentialPlots',
    };

    final images = imageUrls.isNotEmpty
        ? imageUrls
        : imageUrl.isNotEmpty
            ? [imageUrl]
            : <String>[];

    return {
      'title': title,
      'category': apiCategory,
      'listingType': listingType,
      'description': description,
      'locality': location,
      'areaSqFt': areaSqFt,
      'askingPrice': price,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrls': images.map(_storageMediaUrl).toList(),
    };
  }

  static String _storageMediaUrl(String value) {
    final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/$'), '');

    if (value.startsWith('$base/')) {
      return Uri.parse(value).path;
    }

    return value;
  }

  AdminProperty copyWith({
    String? title,
    String? category,
    String? location,
    String? seller,
    int? price,
    double? areaSqFt,
    String? imageUrl,
    List<String>? imageUrls,
    String? status,
    DateTime? createdAt,
    String? description,
    double? latitude,
    double? longitude,
    String? listingType,
  }) {
    return AdminProperty(
      listingType: listingType ?? this.listingType,
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      location: location ?? this.location,
      seller: seller ?? this.seller,
      price: price ?? this.price,
      areaSqFt: areaSqFt ?? this.areaSqFt,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      marketPrice: marketPrice,
      marketRatePerSqFt: marketRatePerSqFt,
      marketComparables: marketComparables,
      marketConfidence: marketConfidence,
    );
  }
}

class AdminUser {
  const AdminUser(
      {required this.id,
      required this.name,
      required this.email,
      required this.phone,
      required this.role,
      this.active = true});

  final String id, name, email, phone, role;
  final bool active;


  AdminUser copyWith(
          {String? name,
          String? email,
          String? phone,
          String? role,
          bool? active}) =>
      AdminUser(
          id: id,
          name: name ?? this.name,
          email: email ?? this.email,
          phone: phone ?? this.phone,
          role: role ?? this.role,
          active: active ?? this.active);
}

class AdminEnquiry {
  const AdminEnquiry({
    required this.id,
    required this.buyer,
    required this.property,
    required this.message,
    required this.date,
    this.status = 'New',
    this.phone,
    this.address,
    this.propertyId,
    this.adminRemarks,
  });

  final String id;
  final String buyer;
  final String property;
  final String message;
  final String date;
  final String status;

  final String? phone;
  final String? address;
  final String? propertyId;
  final String? adminRemarks;

  factory AdminEnquiry.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'OPEN').toString().toUpperCase();

    final displayStatus = switch (rawStatus) {
      'OPEN' => 'New',
      'CONTACTED' => 'Contacted',
      'CONVERTED' => 'Converted',
      'CLOSED' => 'Closed',
      _ => 'New',
    };

    final createdAt = DateTime.tryParse(
      (json['createdAt'] ?? '').toString(),
    );

    return AdminEnquiry(
      id: (json['id'] ?? '').toString(),
      buyer: (json['userEmail'] ?? 'Unknown buyer').toString(),

      property: (json['propertyTitle'] ?? 'Property').toString(),
      propertyId: json['propertyId']?.toString(),
      message: (json['message'] ?? '').toString(),
      date: createdAt == null
          ? 'Date unavailable'
          : '${createdAt.day.toString().padLeft(2, '0')}/'
              '${createdAt.month.toString().padLeft(2, '0')}/'
              '${createdAt.year}',
      status: displayStatus,
      adminRemarks: json['adminRemarks']?.toString(),
    );
  }

  Map<String, dynamic> toRequestJson() {
    final apiStatus = switch (status) {
      'New' => 'OPEN',
      'Contacted' => 'CONTACTED',
      'Converted' => 'CONVERTED',
      'Closed' => 'CLOSED',
      _ => 'OPEN',
    };

    return {
      'propertyId': propertyId ?? '',
      'propertyTitle': property,
      'message': message,
      'status': apiStatus,
      'adminRemarks': adminRemarks,
    };
  }

  AdminEnquiry copyWith({
    String? status,
    String? adminRemarks,
    String? property,
    String? message,
    String? propertyId,
  }) {
    return AdminEnquiry(
      id: id,
      buyer: buyer,
      property: property ?? this.property,
      message: message ?? this.message,
      date: date,
      status: status ?? this.status,
      phone: phone,
      address: address,
      propertyId: propertyId ?? this.propertyId,
      adminRemarks: adminRemarks ?? this.adminRemarks,
    );
  }
}
