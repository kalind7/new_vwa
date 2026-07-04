import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading_overlay.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/otp_verification_route_args.dart';
import '../utils/auth_form_validators.dart';
import '../widgets/auth_flow_layout.dart';
import '../widgets/auth_form_section.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  var _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) {
      return;
    }

    final email = _emailController.text.trim();

    setState(() => _isSubmitting = true);
    final result = await context.read<AuthRepository>().forgotPassword(
      identifier: email,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    result.fold(
      (failure) => AppToast.showFailure(context, failure),
      (_) {
        AppToast.showSuccess(context, 'Reset code sent to your email.');
        Navigator.of(context).pushNamed(
          AppRoutes.verifyOtp,
          arguments: OtpVerificationRouteArgs(
            identifier: email,
            purpose: 'forgot_password',
            title: 'Check your email',
            subtitle: 'We sent a reset code to $email',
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
          title: 'Forget password',
          subtitle: "No worries, we'll send you reset instructions.",
          showBackButton: true,
          bottom: AuthLinkRow(
            text: 'Remember Password?',
            actionText: 'Login',
            onPressed: () => Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false),
          ),
          child: Form(
            key: _formKey,
            child: AuthFormSection(
              children: [
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  hintText: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: AuthFormValidators.email,
                  onFieldSubmitted: (_) => _submit(),
                ),
                AppButton(
                  label: 'Next',
                  onPressed: _isSubmitting ? null : _submit,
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
