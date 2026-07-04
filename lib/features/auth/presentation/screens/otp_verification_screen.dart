import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_config.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading_overlay.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/reset_password_route_args.dart';
import '../utils/auth_form_validators.dart';
import '../widgets/auth_flow_layout.dart';
import '../widgets/auth_form_section.dart';
import '../widgets/otp_code_boxes.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.identifier = '',
    this.purpose = 'forgot_password',
    this.title,
    this.subtitle,
  });

  final String identifier;
  final String purpose;
  final String? title;
  final String? subtitle;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  var _otpCode = '';
  var _isSubmitting = false;
  var _isResending = false;

  Future<void> _resend() async {
    if (widget.identifier.isEmpty || _isResending) {
      return;
    }

    if (AppConfig.useMockData) {
      AppToast.showNeutral(context, 'Mock OTP code sent again.');
      return;
    }

    setState(() => _isResending = true);
    final result = await context.read<AuthRepository>().sendOtp(
      identifier: widget.identifier,
      purpose: widget.purpose,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isResending = false);

    result.fold(
      (failure) => AppToast.showFailure(context, failure),
      (_) => AppToast.showSuccess(context, 'Verification code sent.'),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) {
      return;
    }

    if (AppConfig.useMockData) {
      AppToast.showSuccess(context, 'Mock OTP verified.');
      Navigator.of(context).pushNamed(
        AppRoutes.resetPassword,
        arguments: ResetPasswordRouteArgs(
          identifier: widget.identifier,
          otp: _otpCode,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await context.read<AuthRepository>().verifyOtp(
      identifier: widget.identifier,
      otp: _otpCode,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    result.fold(
      (failure) => AppToast.showFailure(context, failure),
      (_) {
        AppToast.showSuccess(context, 'Code verified.');
        Navigator.of(context).pushNamed(
          AppRoutes.resetPassword,
          arguments: ResetPasswordRouteArgs(
            identifier: widget.identifier,
            otp: _otpCode,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AuthFlowLayout(
          title: widget.title ?? 'Check your email',
          subtitle:
              widget.subtitle ??
              'We sent a verification code to ${widget.identifier}',
          showBackButton: true,
          child: Form(
            key: _formKey,
            child: AuthFormSection(
              children: [
                OtpCodeBoxes(
                  validator: AuthFormValidators.otp,
                  onChanged: (code) => _otpCode = code,
                ),
                AppButton(
                  label: 'Verify',
                  onPressed: _isSubmitting ? null : _submit,
                ),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        "Didn't receive code? ",
                        style: AppTextStyles.textSmRegular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      TextButton(
                        onPressed: _isResending ? null : _resend,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          _isResending ? 'Sending…' : 'Resend',
                          style: AppTextStyles.textSmMedium.copyWith(
                            color: AppColors.indigo600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
        if (_isSubmitting) const AppLoadingOverlay(),
      ],
    );
  }
}
