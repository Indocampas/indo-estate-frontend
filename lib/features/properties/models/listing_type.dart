import '../../../core/utils/number_format.dart';

enum ListingType {
  sale('SALE', 'For Sale', 'Buy'),
  rent('RENT', 'For Rent', 'Rent');

  const ListingType(this.api, this.label, this.shortLabel);

  final String api;
  final String label;
  final String shortLabel;

  bool get isRent => this == rent;

  static ListingType fromApi(Object? value) =>
      value?.toString().toUpperCase() == 'RENT' ? rent : sale;
}

String formatListingPrice(int price, ListingType type) =>
    type.isRent ? '${formatRupees(price)}/month' : formatRupeesShort(price);

String formatListingPriceShort(int price, ListingType type) =>
    type.isRent ? '${formatRupees(price)}/mo' : formatRupeesShort(price);
