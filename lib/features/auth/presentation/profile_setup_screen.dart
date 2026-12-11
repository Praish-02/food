import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/auth_controller.dart';

/// Shown to a new user right after the OTP. The router keeps them here
/// until a name is saved, then moves on to home by itself.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String? _nameError;
  String? _emailError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nameCtrl.text = user?.name ?? '';
    _emailCtrl.text = user?.email ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    setState(() {
      _nameError = name.length < 2 ? AppStrings.nameRequired : null;
      _emailError = email.isNotEmpty &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? AppStrings.invalidEmail
          : null;
    });
    if (_nameError != null || _emailError != null) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .saveProfile(name: name, email: email);
      // Profile complete: the router now opens home.
    } on ApiException catch (e) {
      if (mounted) context.showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(authControllerProvider).user?.phone ?? '';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          // Wrong number? Log out and start again.
          TextButton(
            onPressed: _saving
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.paddingAllXxl,
          children: [
            Text(
              AppStrings.profileSetupTitle,
              style: AppTextStyles.headlineLarge(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${AppStrings.profileSetupSubtitle}\n$phone',
              style: AppTextStyles.bodyLarge(color: context.textSecondaryColor),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            AppTextField(
              controller: _nameCtrl,
              hint: AppStrings.nameHint,
              prefixIcon: Icons.person_outline_rounded,
              errorText: _nameError,
              textInputAction: TextInputAction.next,
              autofocus: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _emailCtrl,
              hint: AppStrings.emailHint,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              errorText: _emailError,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              text: AppStrings.saveProfile,
              onPressed: _save,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }
}
