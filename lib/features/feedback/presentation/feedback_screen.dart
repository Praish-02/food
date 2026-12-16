import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../data/feedback_repository.dart';

/// Profile → Send feedback: what it is about, stars if they like, and a
/// message. Admins read it in the admin panel under Feedback.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  /// The same limits as Django's.
  static const int minLength = 10;
  static const int maxLength = 1000;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _messageCtrl = TextEditingController();
  FeedbackKind? _kind;
  int? _stars;
  String? _kindError;
  String? _messageError;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final kind = _kind;
    final message = _messageCtrl.text.trim();
    setState(() {
      _kindError = kind == null ? AppStrings.feedbackKindRequired : null;
      _messageError = message.length < FeedbackScreen.minLength
          ? AppStrings.feedbackTooShort
          : null;
    });
    if (kind == null || _messageError != null) return;

    setState(() => _sending = true);
    try {
      await ref.read(feedbackRepositoryProvider).send(
            kind: kind,
            message: message,
            stars: _stars,
            appVersion: await ref.read(appVersionProvider.future),
          );
      if (!mounted) return;
      _sent = true;
      context.showSuccessSnackBar(AppStrings.feedbackThanks);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) context.showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showAppDialog(
      context: context,
      title: AppStrings.discardTitle,
      message: AppStrings.discardMessage,
      confirmText: AppStrings.discard,
      cancelText: AppStrings.keepEditing,
      icon: Icons.edit_off_outlined,
    );
    if (discard == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final typed = _messageCtrl.text.trim().isNotEmpty;

    return PopScope(
      canPop: !typed || _sent,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.sendFeedback)),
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
                        const _Heading(AppStrings.feedbackKindTitle),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final kind in FeedbackKind.values)
                              ChoiceChip(
                                avatar: Icon(_iconOf(kind)),
                                label: Text(_labelOf(kind)),
                                showCheckmark: false,
                                selected: _kind == kind,
                                onSelected: (_) => setState(() {
                                  _kind = kind;
                                  _kindError = null;
                                }),
                              ),
                          ],
                        ),
                        if (_kindError case final error?)
                          _ErrorText(error),
                        const SizedBox(height: AppSpacing.xxl),
                        const _Heading(
                          AppStrings.feedbackStarsTitle,
                          optional: true,
                        ),
                        _Stars(
                          stars: _stars,
                          // Tapping the same star again takes them away.
                          onChanged: (stars) => setState(
                            () => _stars = stars == _stars ? null : stars,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const _Heading(AppStrings.feedbackMessageTitle),
                        AppTextField(
                          controller: _messageCtrl,
                          hint: AppStrings.feedbackMessageHint,
                          maxLines: 6,
                          maxLength: FeedbackScreen.maxLength,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          errorText: _messageError,
                          onChanged: (_) =>
                              setState(() => _messageError = null),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${_messageCtrl.text.length}/'
                            '${FeedbackScreen.maxLength}',
                            style: AppTextStyles.labelSmall(
                              color: context.textSecondaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Outside the list, so it stays above the keyboard.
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
                  text: AppStrings.send,
                  icon: Icons.send_rounded,
                  onPressed: _send,
                  isLoading: _sending,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _labelOf(FeedbackKind kind) => switch (kind) {
        FeedbackKind.suggestion => AppStrings.feedbackSuggestion,
        FeedbackKind.problem => AppStrings.feedbackProblem,
        FeedbackKind.compliment => AppStrings.feedbackCompliment,
        FeedbackKind.other => AppStrings.feedbackOther,
      };

  static IconData _iconOf(FeedbackKind kind) => switch (kind) {
        FeedbackKind.suggestion => Icons.lightbulb_outline_rounded,
        FeedbackKind.problem => Icons.report_problem_outlined,
        FeedbackKind.compliment => Icons.favorite_border_rounded,
        FeedbackKind.other => Icons.chat_bubble_outline_rounded,
      };
}

/// A question above a part of the form, maybe with "optional" after it.
class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.optional = false});

  final String text;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text.rich(
        TextSpan(
          text: text,
          style: AppTextStyles.titleSmall(color: context.textPrimaryColor),
          children: [
            if (optional)
              TextSpan(
                text: '  ${AppStrings.optional}',
                style: AppTextStyles.bodySmall(
                  color: context.textSecondaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Five stars to tap. Null: none chosen.
class _Stars extends StatelessWidget {
  const _Stars({required this.stars, required this.onChanged});

  final int? stars;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final chosen = stars ?? 0;

    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: AppStrings.starsOutOfFive(star),
            onPressed: () => onChanged(star),
            icon: Icon(
              star <= chosen ? Icons.star_rounded : Icons.star_outline_rounded,
              size: AppSpacing.iconXxl,
              color: star <= chosen
                  ? AppColors.highlight
                  : context.textSecondaryColor,
            ),
          ),
      ],
    );
  }
}

/// Red, small, below a part of the form that isn't filled in right.
class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.xs),
      child: Text(
        text,
        style: AppTextStyles.bodySmall(
          color: context.isDark ? AppColors.errorTextDark : AppColors.error,
        ),
      ),
    );
  }
}
