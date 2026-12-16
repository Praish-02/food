import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import 'widgets/settings_rows.dart';

/// Account → Delete account. Says plainly what happens, then asks once more.
/// Afterwards the user is logged out, and the router opens the login screen.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _deleting = false;

  Future<void> _delete() async {
    final sure = await showAppDialog(
      context: context,
      title: AppStrings.deleteAccountTitle,
      message: AppStrings.deleteConfirmMessage,
      confirmText: AppStrings.delete,
      cancelText: AppStrings.cancel,
      icon: Icons.delete_outline_rounded,
      confirmColor: AppColors.error,
    );
    if (sure != true || !mounted) return;

    // This page is gone afterwards, the messenger of the app isn't.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _deleting = true);
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.accountDeleted)),
      );
    } on ApiException catch (e) {
      // Nothing was deleted, e.g. because an order is still open.
      if (!mounted) return;
      setState(() => _deleting = false);
      context.showSnackBar(e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final danger = context.dangerColor;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.deleteAccount)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: [
                ShadowCard(
                  padding: AppSpacing.paddingAllXl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: danger.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_remove_outlined,
                            color: danger,
                            size: AppSpacing.iconXl,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: Text(
                          AppStrings.deleteAccountTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headlineSmall(
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        AppStrings.deleteAccountIntro,
                        style: AppTextStyles.bodyMedium(
                          color: context.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final point in AppStrings.deleteAccountPoints)
                        _Point(point),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // An open order stops the deletion: better to know first.
                Container(
                  padding: AppSpacing.paddingAllLg,
                  decoration: BoxDecoration(
                    color: context.tintColor,
                    borderRadius: AppSpacing.borderRadiusLg,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: AppSpacing.iconMd,
                        color: context.accentTextColor,
                      ),
                      Expanded(
                        child: Text(
                          AppStrings.deleteAccountOpenOrder,
                          style: AppTextStyles.bodySmall(
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: PrimaryButton(
                text: AppStrings.deleteMyAccount,
                icon: Icons.delete_outline_rounded,
                color: AppColors.error, // white on it is readable in both modes
                onPressed: _delete,
                isLoading: _deleting,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One thing that happens, after a dot.
class _Point extends StatelessWidget {
  const _Point(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: context.dangerColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
