import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../data/auth_repository.dart';

/// Phone number entry. The same screen is used for login AND signup.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.from});

  /// The screen to open after login, when a protected screen sent the
  /// user here (e.g. /profile).
  final String? from;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      setState(() => _error = AppStrings.invalidPhone);
      return;
    }

    setState(() {
      _error = null;
      _sending = true;
    });
    try {
      final sent = await ref.read(authRepositoryProvider).sendOtp(phone);
      _openOtp(phone, sent);
    } on ApiException catch (e) {
      if (e.code == 'cooldown') {
        // A code was sent to this number moments ago and is still valid.
        _openOtp(
          phone,
          OtpSent(resendAfter: e.retryAfter ?? AppConfig.otpResendSeconds),
        );
      } else if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _openOtp(String phone, OtpSent sent) {
    if (!mounted) return;
    final uri = Uri(
      path: AppRoutes.otp,
      queryParameters: {'phone': phone, 'from': ?widget.from},
    );
    // go (not push): the router must see /otp?...&from=... as the current
    // address to send the user on after a successful login.
    context.go(uri.toString(), extra: sent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.paddingAllXxl,
          children: [
            const SizedBox(height: AppSpacing.huge),
            Icon(
              Icons.delivery_dining_rounded,
              size: AppSpacing.iconGiant,
              color: context.accentColor,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(AppStrings.loginTitle, style: AppTextStyles.headlineLarge()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.loginSubtitle,
              style: AppTextStyles.bodyLarge(color: context.textSecondaryColor),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            AppTextField.phone(
              controller: _phoneCtrl,
              errorText: _error,
              autofocus: true,
              onSubmitted: (_) => _sendOtp(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              text: AppStrings.sendOtp,
              onPressed: _sendOtp,
              isLoading: _sending,
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              text: AppStrings.skipAsGuest,
              onPressed: () => context.go(AppRoutes.home),
              isEnabled: !_sending,
            ),
            const SizedBox(height: AppSpacing.xxl),
            _TermsText(),
          ],
        ),
      ),
    );
  }
}

class _TermsText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.bodySmall(color: context.textSecondaryColor);
    final link = base.copyWith(
      color: context.accentTextColor,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          const TextSpan(text: AppStrings.termsPrefix),
          TextSpan(text: AppStrings.termsOfService, style: link),
          const TextSpan(text: AppStrings.andText),
          TextSpan(text: AppStrings.privacyPolicy, style: link),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
