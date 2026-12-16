import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/app_user.dart';
import 'profile_screen.dart';

/// Change the name and email. The phone number is shown, but it is the
/// login, so it can't be changed here.
///
/// The big letter sits in a round hill on top of the card. "Update Profile"
/// stays at the bottom, above the keyboard, and only works after a change.
/// Leaving with unsaved changes asks first.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String? _nameError;
  String? _emailError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nameCtrl.text = user?.name ?? '';
    _phoneCtrl.text = user == null ? '' : formatPhone(user.phone);
    _emailCtrl.text = user?.email ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  bool _changed(AppUser user) =>
      _nameCtrl.text.trim() != user.name ||
      _emailCtrl.text.trim() != (user.email ?? '');

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    setState(() {
      _nameError = name.length < 2 ? AppStrings.nameRequired : null;
      _emailError = email.isNotEmpty && !isValidEmail(email)
          ? AppStrings.invalidEmail
          : null;
    });
    if (_nameError != null || _emailError != null) return;

    setState(() => _saving = true);
    try {
      // An empty email removes it.
      await ref
          .read(authControllerProvider.notifier)
          .saveProfile(name: name, email: email);
      if (!mounted) return;
      context.showSuccessSnackBar(AppStrings.profileUpdated);
      context.pop();
    } on ApiException catch (e) {
      if (mounted) context.showSnackBar(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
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
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      // Only when the app started offline: the profile isn't loaded yet.
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.editProfile)),
        body: ErrorState.generic(
          message: AppStrings.profileNotLoaded,
          onRetry: () =>
              ref.read(authControllerProvider.notifier).refreshUser(),
        ),
      );
    }
    final changed = _changed(user);

    return PopScope(
      canPop: !changed || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.editProfile)),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: AppSpacing.pagePadding,
                children: [
                  _HillCard(
                    // The letter changes while the name is typed.
                    picture: UserAvatar(
                      name: _nameCtrl.text,
                      size: _HillCard.pictureSize,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _nameCtrl,
                          label: AppStrings.nameLabel,
                          hint: AppStrings.nameHint,
                          prefixIcon: Icons.person_outline_rounded,
                          errorText: _nameError,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          maxLength: 100, // as in Django
                          onChanged: (_) => setState(() => _nameError = null),
                          suffixWidget: _nameCtrl.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: AppStrings.clear,
                                  icon: const Icon(
                                    Icons.cancel_rounded,
                                    size: AppSpacing.iconMd,
                                    color: AppColors.mediumGrey,
                                  ),
                                  onPressed: () => setState(_nameCtrl.clear),
                                ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _phoneCtrl,
                          label: AppStrings.mobileLabel,
                          prefixIcon: Icons.phone_outlined,
                          suffixIcon: Icons.lock_outline_rounded,
                          enabled: false,
                          // The page's colour: it looks pressed in, locked.
                          fillColor: context.backgroundColor,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.xs),
                          child: Text(
                            AppStrings.phoneLocked,
                            style: AppTextStyles.bodySmall(
                              color: context.textSecondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _emailCtrl,
                          label: AppStrings.emailLabel,
                          hint: AppStrings.emailFieldHint,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          errorText: _emailError,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) =>
                              setState(() => _emailError = null),
                          onSubmitted: (_) {
                            if (_changed(user)) _save();
                          },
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
                  text: AppStrings.updateProfile,
                  onPressed: _save,
                  isEnabled: changed,
                  isLoading: _saving,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card whose top rises in a round hill, with [picture] sitting in it.
class _HillCard extends StatelessWidget {
  const _HillCard({required this.picture, required this.child});

  static const double pictureSize = 96;

  /// Room between the picture and the hill's edge, at the top.
  static const double _room = 14;

  /// How far the hill rises above the card: to the middle of the picture.
  static const double _hillHeight = _room + pictureSize / 2;

  /// Wide at the bottom, so that it rises gently.
  static const double _hillWidth = pictureSize * 2.33;

  final Widget picture;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            _room + pictureSize + AppSpacing.xxl,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          decoration: ShapeDecoration(
            color: context.cardColor,
            shadows: context.cardShadow,
            shape: _HillBorder(
              hillHeight: _hillHeight,
              hillWidth: _hillWidth,
              radius: AppSpacing.radiusXl,
              // As on ShadowCard: fainter in light mode, beside the shadow.
              side: BorderSide(
                color: context.isDark
                    ? context.borderColor
                    : context.borderColor.withAlpha(160),
              ),
            ),
          ),
          child: child,
        ),
        Positioned(
          top: _room,
          left: 0,
          right: 0,
          child: Center(child: picture),
        ),
      ],
    );
  }
}

/// A rounded rectangle, lower by [hillHeight], with a hill in the middle
/// of its top edge that rises to the very top.
class _HillBorder extends ShapeBorder {
  const _HillBorder({
    required this.hillHeight,
    required this.hillWidth,
    required this.radius,
    this.side = BorderSide.none,
  });

  final double hillHeight;
  final double hillWidth;
  final double radius;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final top = rect.top;
    final cardTop = rect.top + hillHeight;
    final middle = rect.center.dx;
    final half = hillWidth / 2;
    // Where the curve's handles are: the hill's sides are steep in the
    // middle and flat at the bottom and at the top.
    final handle = half * 0.55;
    final corner = Radius.circular(radius);

    return Path()
      ..moveTo(rect.left, cardTop + radius)
      ..arcToPoint(Offset(rect.left + radius, cardTop), radius: corner)
      ..lineTo(middle - half, cardTop)
      ..cubicTo(
        middle - handle,
        cardTop,
        middle - handle,
        top,
        middle,
        top,
      )
      ..cubicTo(
        middle + handle,
        top,
        middle + handle,
        cardTop,
        middle + half,
        cardTop,
      )
      ..lineTo(rect.right - radius, cardTop)
      ..arcToPoint(Offset(rect.right, cardTop + radius), radius: corner)
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(Offset(rect.right - radius, rect.bottom), radius: corner)
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - radius), radius: corner)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => _HillBorder(
        hillHeight: hillHeight * t,
        hillWidth: hillWidth * t,
        radius: radius * t,
        side: side.scale(t),
      );
}
