// import 'package:flutter/material.dart';
//
// import '../../../app/theme/app_colors.dart';
// import 'property_category.dart';
//
// enum ListingStatus {
//   draft('Draft', Color(0xFF6B7690)),
//   submitted('Submitted', Color(0xFFEF6C00)),
//   underReview('Under Review', Color(0xFFEF6C00)),
//   additionalInfoRequired('Info Required', Color(0xFFEF6C00)),
//   rejected('Rejected', AppColors.error),
//   verified('Verified', AppColors.royalBlue),
//   published('Published', AppColors.green);
//
//   const ListingStatus(this.label, this.color);
//
//   final String label;
//   final Color color;
//
//   bool get isPending =>
//       this == submitted ||
//       this == underReview ||
//       this == additionalInfoRequired ||
//       this == verified;
// }
//
// class SellerListing {
//   const SellerListing({
//     required this.id,
//     required this.title,
//     required this.category,
//     required this.status,
//     this.askingPrice,
//     this.imageAsset,
//     this.description = '',
//     this.locality = '',
//     this.areaSqFt = 0,
//     this.latitude,
//     this.longitude,
//     this.imageUrls = const [],
//     this.adminRemarks,
//     this.views = 0,
//     this.marketPrice,
//     this.marketRatePerSqFt,
//     this.marketRangeLow,
//     this.marketRangeHigh,
//     this.marketComparables,
//     this.marketConfidence,
//   });
//
//   final String id;
//   final String title;
//   final PropertyCategory category;
//   final ListingStatus status;
//
//   final int? askingPrice;
//
//   final String? imageAsset;
//   final String description;
//   final String locality;
//   final double areaSqFt;
//   final double? latitude;
//   final double? longitude;
//   final List<String> imageUrls;
//
//   final String? adminRemarks;
//   final int views;
//
//   final int? marketPrice;
//   final int? marketRatePerSqFt;
//   final int? marketRangeLow;
//   final int? marketRangeHigh;
//   final int? marketComparables;
//   final String? marketConfidence;
// }

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import 'listing_type.dart';
import 'property_category.dart';

enum ListingStatus {
  draft('Draft', Color(0xFF6B7690)),
  submitted('Submitted', Color(0xFFEF6C00)),
  underReview('Under Review', Color(0xFFEF6C00)),
  additionalInfoRequired('Info Required', Color(0xFFEF6C00)),
  rejected('Rejected', AppColors.error),
  verified('Verified', AppColors.royalBlue),
  published('Published', AppColors.green);

  const ListingStatus(this.label, this.color);

  final String label;
  final Color color;

  bool get isPending =>
      this == submitted ||
      this == underReview ||
      this == additionalInfoRequired;

  bool get isLive => this == published || this == verified;
}

class SellerListing {
  const SellerListing({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    this.askingPrice,
    this.imageAsset,
    this.description = '',
    this.locality = '',
    this.areaSqFt = 0,
    this.latitude,
    this.longitude,
    this.imageUrls = const [],
    this.adminRemarks,
    this.views = 0,
    this.marketPrice,
    this.marketRatePerSqFt,
    this.marketRangeLow,
    this.marketRangeHigh,
    this.marketComparables,
    this.marketConfidence,
    this.listingType = ListingType.sale,
  });

  final ListingType listingType;
  final String id;
  final String title;
  final PropertyCategory category;
  final ListingStatus status;

  final int? askingPrice;

  final String? imageAsset;
  final String description;
  final String locality;
  final double areaSqFt;
  final double? latitude;
  final double? longitude;
  final List<String> imageUrls;

  final String? adminRemarks;
  final int views;

  final int? marketPrice;
  final int? marketRatePerSqFt;
  final int? marketRangeLow;
  final int? marketRangeHigh;
  final int? marketComparables;
  final String? marketConfidence;
}
