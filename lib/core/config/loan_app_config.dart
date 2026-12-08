class LoanAppConfig {
  LoanAppConfig._();

  static const String appUrl = String.fromEnvironment(
    'LOAN_APP_URL',
    defaultValue: '',
  );
}
