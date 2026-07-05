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
import '../utils/auth_form_validators.dart';
import '../widgets/auth_flow_layout.dart';
import '../widgets/auth_form_section.dart';
import '../widgets/otp_code_boxes.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, this.email = ''});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  var _otpCode = '';
  var _isSubmitting = false;
  var _isResending = false;

  String get _email => widget.email.trim();

  Future<void> _resend() async {
    if (_email.isEmpty || _isResending) {
      return;
    }

    if (AppConfig.useMockData) {
      AppToast.showNeutral(context, 'Mock verification email sent again.');
      return;
    }

    setState(() => _isResending = true);
    final result = await context.read<AuthRepository>().sendOtp(
      identifier: _email,
      purpose: 'registration',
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
      AppToast.showSuccess(context, 'Mock email verified.');
      Navigator.of(context).pushNamed(AppRoutes.addVehicle);
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await context.read<AuthRepository>().verifyOtp(
      identifier: _email,
      otp: _otpCode,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    result.fold(
      (failure) => AppToast.showFailure(context, failure),
      (_) {
        AppToast.showSuccess(context, 'Email verified.');
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.addVehicle, (route) => false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _email.isEmpty
        ? 'We sent a 6-digit verification code to your email'
        : 'We sent a 6-digit verification code to $_email';

    return Stack(
      children: [
        AuthFlowLayout(
          title: 'Check your email',
          subtitle: subtitle,
          showBackButton: true,
          child: Form(
            key: _formKey,
            child: AuthFormSection(
              children: [
                const AuthFeaturedIcon(icon: Icons.mark_email_unread_outlined),
                OtpCodeBoxes(
                  validator: AuthFormValidators.otp,
                  onChanged: (code) => _otpCode = code,
                ),
                AppButton(
                  label: 'Continue',
                  onPressed: _isSubmitting ? null : _submit,
                ),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        "Didn't receive email? ",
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
