class AreaMeasurement {
  const AreaMeasurement(this.squareFeet);

  final double squareFeet;

  static const double _sqFtPerSqMetre = 10.763910416709722;

  double get squareMetres => squareFeet / _sqFtPerSqMetre;

  double get acres => squareFeet / 43560;

  double get cents => squareFeet / 435.6;

  double get hectares => squareMetres / 10000;
}
