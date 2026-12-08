class CompanyContact {
  CompanyContact._();

  static const String phone = String.fromEnvironment(
    'COMPANY_PHONE',
    defaultValue: '8525877780',
  );
}
