import 'package:flutter/material.dart';

enum PropertyCategory {
  agriculturalLand('Agricultural\nLand', Icons.landscape_rounded),
  housesVillas('House &\nVilla', Icons.house_rounded),
  apartmentsFlats('Apartment &\nFlats', Icons.apartment_rounded),
  residentialPlots('Residential\nPlots', Icons.grid_view_rounded),
  commercial('Commercial', Icons.storefront_rounded),
  industrial('Industrial', Icons.factory_rounded);

  const PropertyCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}
