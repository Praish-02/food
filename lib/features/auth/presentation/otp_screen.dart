import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/auth_controller.dart';
import '../data/auth_repository.dart';

/// 6-digit code entry. On success the router moves on by itself:
/// to the profile screen for a new user, otherwise home.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phone, this.from, this.sent});

  /// 10 digits, without +91.
  final String phone;

  /// Passed back to the login screen when the user edits the number.
  final String? from;

  /// The send-otp result from the login screen (resend timer, dev code).
  final OtpSent? sent;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpCtrl = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  String? _error;
  String? _devOtp;
  bool _verifying = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _applySent(
      widget.sent ?? const OtpSent(resendAfter: AppConfig.otpResendSeconds),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  /// Shows the dev code (debug builds only) and starts the resend timer.
  void _applySent(OtpSent sent) {
    _devOtp = sent.devOtp;
    if (sent.devOtp != null) _otpCtrl.text = sent.devOtp!;
    _startTimer(sent.resendAfter);
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    _secondsLeft = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _verify() async {
    final otp = _otpCtrl.text;
    if (otp.length != AppConfig.otpLength) {
      setState(() => _error = AppStrings.otpIncomplete);
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verifyOtp(widget.phone, otp);
      // Logged in: the router now opens the next screen.
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      final sent = await ref.read(authRepositoryProvider).sendOtp(widget.phone);
      if (!mounted) return;
      setState(() {
        _otpCtrl.clear();
        _applySent(sent);
      });
      context.showSuccessSnackBar(AppStrings.otpResent);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        if (e.retryAfter != null) _startTimer(e.retryAfter!);
      });
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _editNumber() {
    final uri = Uri(
      path: AppRoutes.login,
      queryParameters: {'from': ?widget.from},
    );
    context.go(uri.toString());
  }

  String _format(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final pinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: AppTextStyles.headlineSmall(color: context.textPrimaryColor),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border.all(color: context.dividerColor),
        borderRadius: AppSpacing.borderRadiusMd,
      ),
    );

    // Reached with go (no screen underneath), so back means "edit number".
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _editNumber();
      },
      child: Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: _editNumber)),
        body: SafeArea(
          child: ListView(
            padding: AppSpacing.paddingAllXxl,
            children: [
              Text(AppStrings.otpTitle, style: AppTextStyles.headlineLarge()),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${AppStrings.otpSubtitle} +91 ${widget.phone}',
                style: AppTextStyles.bodyLarge(
                  color: context.textSecondaryColor,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _editNumber,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text(AppStrings.editNumber),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_devOtp != null) ...[
                _DevOtpBanner(code: _devOtp!),
                const SizedBox(height: AppSpacing.lg),
              ],
              Center(
                child: Pinput(
                  length: AppConfig.otpLength,
                  controller: _otpCtrl,
                  autofocus: _devOtp == null,
                  defaultPinTheme: pinTheme,
                  focusedPinTheme: pinTheme.copyBorderWith(
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  errorPinTheme: pinTheme.copyBorderWith(
                    border: Border.all(color: AppColors.error),
                  ),
                  forceErrorState: _error != null,
                  errorText: _error,
                  errorTextStyle: AppTextStyles.bodySmall(
                    color: AppColors.error,
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                text: AppStrings.verifyOtp,
                onPressed: _verify,
                isLoading: _verifying,
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: _secondsLeft > 0
                    ? Text(
                        '${AppStrings.resendIn} ${_format(_secondsLeft)}',
                        style: AppTextStyles.bodyMedium(
                          color: context.textSecondaryColor,
                        ),
                      )
                    : TextButton(
                        onPressed: _resending ? null : _resend,
                        child: const Text(AppStrings.resendOtp),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Debug builds only: the code Django returned, already filled in.
class _DevOtpBanner extends StatelessWidget {
  const _DevOtpBanner({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingAllMd,
      decoration: BoxDecoration(
        color: AppColors.info.withAlpha(25),
        border: Border.all(color: AppColors.info.withAlpha(100)),
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          const Icon(Icons.developer_mode_rounded, color: AppColors.info),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'DEV OTP: $code (filled in for you)',
              style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
