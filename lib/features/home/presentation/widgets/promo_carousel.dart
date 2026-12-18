import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/data/promo_banner.dart';

/// The banners are this much wider than high, so they keep their shape on
/// every phone.
const _bannerShape = 2.15;

/// The height of a banner at the width of the screen.
double _bannerHeight(double width) =>
    ((width - 2 * AppSpacing.lg) / _bannerShape).clamp(136.0, 240.0);

const _bannerRadius = BorderRadius.all(Radius.circular(AppSpacing.radiusXl));

/// The promotional banners at the top of Home, from the admin panel. Swipe,
/// or wait: it moves on by itself every [interval]. It waits while a finger
/// is on it, while another page covers Home, while the app is in the
/// background, and always when the phone's animations are switched off.
class PromoCarousel extends StatelessWidget {
  const PromoCarousel({
    super.key,
    required this.banners,
    required this.onOpen,
    this.interval = const Duration(seconds: 4),
  });

  /// At least one.
  final List<PromoBanner> banners;

  /// A tap on a banner that opens something.
  final ValueChanged<PromoBanner> onOpen;
  final Duration interval;

  @override
  Widget build(BuildContext context) {
    return _Carousel(
      // More or fewer banners after a refresh: start again at the first.
      key: ValueKey(banners.length),
      banners: banners,
      onOpen: onOpen,
      interval: interval,
    );
  }
}

class _Carousel extends StatefulWidget {
  const _Carousel({
    super.key,
    required this.banners,
    required this.onOpen,
    required this.interval,
  });

  final List<PromoBanner> banners;
  final ValueChanged<PromoBanner> onOpen;
  final Duration interval;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> with WidgetsBindingObserver {
  // Far from 0, so that it can go on to the right forever: page n shows
  // banner n % count. A multiple of count, so that it starts with the first.
  // One banner is the only page.
  late int _page = _count > 1 ? _count * 1000 : 0;
  late final _controller = PageController(initialPage: _page);
  Timer? _timer;
  bool _touching = false;

  int get _count => widget.banners.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void didUpdateWidget(_Carousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interval != widget.interval) _startTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startTimer();
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Starts counting again: the next move is a full [interval] from now.
  void _startTimer() {
    _timer?.cancel();
    _timer = _count < 2
        ? null
        : Timer.periodic(widget.interval, (_) => _moveOn());
  }

  void _moveOn() {
    if (!mounted || _touching || !_controller.hasClients) return;
    // Not while it can't be seen, and not for people who switched
    // animations off.
    if (!TickerMode.getValuesNotifier(context).value.enabled ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.nextPage(
      duration: AppSpacing.durationSlow,
      curve: Curves.easeInOutCubic,
    );
  }

  void _touch(bool touching) {
    _touching = touching;
    if (touching) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _count;
    final current = _page % count;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: _bannerHeight(constraints.maxWidth),
            child: Listener(
              onPointerDown: (_) => _touch(true),
              onPointerUp: (_) => _touch(false),
              onPointerCancel: (_) => _touch(false),
              child: PageView.builder(
                controller: _controller,
                // Keeps the soft shadow below the banner.
                clipBehavior: Clip.none,
                // One banner: nothing to swipe to.
                itemCount: count == 1 ? 1 : null,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, page) {
                  final banner = widget.banners[page % count];
                  return Padding(
                    padding: AppSpacing.paddingHorizontalLg,
                    child: PromoBannerCard(
                      banner: banner,
                      onTap: banner.opensSomething
                          ? () => widget.onOpen(banner)
                          : null,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        if (count > 1) _Dots(count: count, current: current),
      ],
    );
  }
}

/// Which banner is shown: a long rose dot, the others small.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final off = context.isDark
        ? context.borderColor
        : context.accentColor.withAlpha(56);

    return Semantics(
      container: true,
      label: AppStrings.bannerPosition(current + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs + 2,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppSpacing.durationMedium,
              curve: Curves.easeOutCubic,
              width: i == current ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == current ? context.accentColor : off,
                borderRadius: AppSpacing.borderRadiusXs,
              ),
            ),
        ],
      ),
    );
  }
}

/// One banner: a food photo (or rose red), dark on the left so that the white
/// title can be read on any photo, and an optional button.
class PromoBannerCard extends StatelessWidget {
  const PromoBannerCard({super.key, required this.banner, this.onTap});

  final PromoBanner banner;

  /// Null = only a picture.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final image = banner.image;

    return _BannerFrame(
      label: banner.title,
      onTap: onTap,
      background: [
        const _RoseBackground(),
        if (image != null) ...[
          AppCachedImage(
            imageUrl: image,
            width: double.infinity,
            height: double.infinity,
            placeholderIcon: Icons.local_offer_outlined,
          ),
          // Deep wine to clear: the title stays readable, the food stays
          // bright on the right.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xE0230812),
                  Color(0x80230812),
                  Color(0x00230812),
                ],
                stops: [0, 0.45, 0.8],
              ),
            ),
          ),
        ] else
          const _Rings(),
      ],
      child: _BannerText(
        title: banner.title,
        subtitle: banner.subtitle,
        button: onTap != null && banner.ctaText.isNotEmpty
            ? banner.ctaText
            : null,
      ),
    );
  }
}

/// Instead of banners, when the admin has none switched on, or Home couldn't
/// be loaded: the app's own welcome. It opens the list of all restaurants.
class WelcomeBannerCard extends StatelessWidget {
  const WelcomeBannerCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: _bannerHeight(constraints.maxWidth),
        child: Padding(
          padding: AppSpacing.paddingHorizontalLg,
          child: _BannerFrame(
            label: AppStrings.homeTitle,
            onTap: onTap,
            background: [
              const _RoseBackground(),
              // The food, partly over the right edge.
              Positioned(
                top: 0,
                bottom: 0,
                right: -AppSpacing.xxl,
                child: SvgPicture.asset(
                  'assets/images/banner_food.svg',
                  excludeFromSemantics: true,
                ),
              ),
            ],
            child: const _BannerText(
              title: AppStrings.homeTitle,
              subtitle: AppStrings.homeHeading,
              button: AppStrings.browseRestaurants,
            ),
          ),
        ),
      ),
    );
  }
}

/// While Home loads: the shape of a banner and its dots.
class PromoCarouselSkeleton extends StatelessWidget {
  const PromoCarouselSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoader(
      child: LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: AppSpacing.paddingHorizontalLg,
          child: ShimmerBox(
            width: double.infinity,
            height: _bannerHeight(constraints.maxWidth),
            borderRadius: AppSpacing.radiusXl,
          ),
        ),
      ),
    );
  }
}

/// The rounded frame with the soft shadow, the layers of the picture, the
/// text on top, and the ripple of a tap.
class _BannerFrame extends StatelessWidget {
  const _BannerFrame({
    required this.label,
    required this.background,
    required this.child,
    this.onTap,
  });

  final String label;
  final List<Widget> background;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        enabled: onTap != null,
        scale: 0.98,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: _bannerRadius,
            boxShadow: context.bannerShadow,
          ),
          child: ClipRRect(
            borderRadius: _bannerRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ...background,
                child,
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's rose, a little lighter towards the bottom right.
class _RoseBackground extends StatelessWidget {
  const _RoseBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.isDark ? const Color(0xFFD6123F) : AppColors.accentLight,
            const Color(0xFFFF5C8A),
          ],
        ),
      ),
    );
  }
}

/// Soft white rings on a banner without a photo, so it isn't flat.
class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) {
    Widget ring(double size, int alpha) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white.withAlpha(alpha),
          ),
        );

    return Stack(
      children: [
        Positioned(right: -40, top: -50, child: ring(180, 26)),
        Positioned(right: 40, bottom: -70, child: ring(140, 20)),
        Positioned(right: 24, top: 24, child: ring(36, 36)),
      ],
    );
  }
}

/// The title, the line below it and the button, on the left. Shrinks as a
/// whole instead of being cut off, e.g. with very large text.
class _BannerText extends StatelessWidget {
  const _BannerText({required this.title, this.subtitle = '', this.button});

  final String title;
  final String subtitle;

  /// The button's text, or null for none.
  final String? button;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * 0.64;

        return Padding(
          padding: AppSpacing.paddingAllLg,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.displaySmall(color: AppColors.white)
                          .copyWith(fontSize: 22, height: 1.2),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium(
                          color: AppColors.white.withAlpha(230),
                        ),
                      ),
                    if (button != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _ButtonLook(text: button!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Only looks like a button: the whole banner can be tapped.
class _ButtonLook extends StatelessWidget {
  const _ButtonLook({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppSpacing.borderRadiusRound,
        boxShadow: AppShadows.onPicture,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge(color: AppColors.accentTextLight),
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            size: AppSpacing.iconSm,
            color: AppColors.accentTextLight,
          ),
        ],
      ),
    );
  }
}
