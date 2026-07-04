class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({
    required this.identifier,
    this.purpose = 'forgot_password',
    this.title,
    this.subtitle,
  });

  final String identifier;
  final String purpose;
  final String? title;
  final String? subtitle;
}
