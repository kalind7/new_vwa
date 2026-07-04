class ResetPasswordRouteArgs {
  const ResetPasswordRouteArgs({
    required this.identifier,
    required this.otp,
  });

  final String identifier;
  final String otp;
}
