import 'package:flutter/material.dart';

import '../core/core.dart';
import '../shared/shared.dart';

/// DEBUG ONLY: previews the theme and every shared widget.
/// Opened from the home screen in debug builds.
class ThemeShowcase extends StatefulWidget {
  const ThemeShowcase({super.key});

  @override
  State<ThemeShowcase> createState() => _ThemeShowcaseState();
}

class _ThemeShowcaseState extends State<ThemeShowcase> {
  bool _isLoading = false;
  int _quantity = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConfig.appName),
        actions: [
          AppIconButton(
            icon: Icons.shopping_cart_outlined,
            onPressed: () {},
            badgeCount: 3,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Typography Preview ──
            Text('Display Large', style: AppTextStyles.displayLarge()),
            const SizedBox(height: AppSpacing.sm),
            Text('Headline Medium', style: AppTextStyles.headlineMedium()),
            const SizedBox(height: AppSpacing.sm),
            Text('Title Large', style: AppTextStyles.titleLarge()),
            const SizedBox(height: AppSpacing.sm),
            Text('Body Medium', style: AppTextStyles.bodyMedium()),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '₹299',
              style: AppTextStyles.priceLarge(color: context.priceColor),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Buttons ──
            Text('Buttons', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),

            PrimaryButton(
              text: 'Send OTP',
              onPressed: () {
                setState(() => _isLoading = !_isLoading);
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) setState(() => _isLoading = false);
                });
              },
              isLoading: _isLoading,
            ),
            const SizedBox(height: AppSpacing.md),

            PrimaryButton(
              text: 'Gradient Button',
              onPressed: () {},
              useGradient: true,
              icon: Icons.rocket_launch_rounded,
            ),
            const SizedBox(height: AppSpacing.md),

            SecondaryButton(
              text: 'Skip / Browse as Guest',
              onPressed: () {},
              icon: Icons.arrow_forward_rounded,
            ),
            const SizedBox(height: AppSpacing.md),

            PrimaryButton(
              text: 'Disabled Button',
              onPressed: null,
              isEnabled: false,
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Text Field ──
            Text('Text Fields', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),

            AppTextField.phone(
              onChanged: (val) {},
            ),
            const SizedBox(height: AppSpacing.md),

            const AppTextField(
              hint: 'Full name',
              prefixIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.md),

            const AppTextField(
              label: 'Email (optional)',
              hint: 'john@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Quantity Button ──
            Text('Quantity Control', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                QuantityButton(
                  quantity: _quantity,
                  onIncrement: () => setState(() => _quantity++),
                  onDecrement: () => setState(() {
                    if (_quantity > 0) _quantity--;
                  }),
                ),
                const SizedBox(width: AppSpacing.xl),
                Text('Qty: $_quantity', style: AppTextStyles.titleMedium()),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Badge ──
            Text('Badges', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const AppBadge(count: 3),
                const SizedBox(width: AppSpacing.md),
                const AppBadge(count: 12),
                const SizedBox(width: AppSpacing.md),
                AppBadge(count: 99, color: AppColors.success),
                const SizedBox(width: AppSpacing.md),
                AppBadge(count: 150, color: AppColors.highlight),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Restaurant Card ──
            Text('Restaurant Card', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            RestaurantCard(
              name: 'Meghana Foods',
              imageUrl: 'https://res.cloudinary.com/demo/image/upload/v1/sample',
              cuisines: 'Biryani, North Indian, Chinese',
              rating: 4.3,
              deliveryTime: '30 min',
              priceForTwo: '₹400 for two',
              isOpen: false,
              isVeg: true,
              tag: 'Free delivery above ₹199',
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Menu Item Row ──
            Text('Menu Item Row', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            ShadowCard(
              child: Column(
                children: [
                  MenuItemRow(
                    name: 'Paneer Tikka',
                    price: 220,
                    description:
                        'Tandoor-grilled cottage cheese with bell peppers',
                    imageUrl:
                        'https://res.cloudinary.com/demo/image/upload/v1/sample',
                    isVeg: true,
                    isBestseller: true,
                    quantity: _quantity,
                    onAdd: () => setState(() => _quantity++),
                    onRemove: () => setState(() {
                      if (_quantity > 0) _quantity--;
                    }),
                  ),
                  const Divider(
                    height: 1,
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                  ),
                  const MenuItemRow(
                    name: 'Chicken Biryani',
                    price: 260,
                    description: 'Aromatic basmati rice, slow-cooked chicken',
                    imageUrl:
                        'https://res.cloudinary.com/demo/image/upload/v1/sample',
                    isVeg: false,
                    isAvailable: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── Dialog Preview ──
            Text('Dialog / Bottom Sheet', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Show Dialog',
                    height: AppSpacing.buttonHeightSm,
                    onPressed: () {
                      showAppDialog(
                        context: context,
                        title: AppStrings.replaceCartTitle,
                        message: AppStrings.replaceCartMessage,
                        confirmText: AppStrings.replaceCart,
                        cancelText: AppStrings.keepCart,
                        icon: Icons.swap_horiz_rounded,
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SecondaryButton(
                    text: 'Bottom Sheet',
                    height: AppSpacing.buttonHeightSm,
                    onPressed: () {
                      showAppBottomSheet(
                        context: context,
                        builder: (ctx) => Padding(
                          padding: AppSpacing.paddingAllXxl,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Select Address',
                                style: AppTextStyles.headlineSmall(),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              const ListTile(
                                leading: Icon(Icons.home_outlined),
                                title: Text('Home'),
                                subtitle: Text('123 Main St, Hyderabad'),
                              ),
                              const ListTile(
                                leading: Icon(Icons.work_outline),
                                title: Text('Office'),
                                subtitle: Text('456 Tech Park, Bangalore'),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── States ──
            Text('Empty & Error States', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            const EmptyState(
              title: AppStrings.cartEmpty,
              subtitle: AppStrings.cartEmptySubtitle,
              icon: Icons.shopping_cart_outlined,
              compact: true,
            ),
            const Divider(height: AppSpacing.xxl),
            ErrorState.noInternet(onRetry: () {}),

            const SizedBox(height: AppSpacing.xxl),

            // ── Shimmer Loaders ──
            Text('Shimmer Loaders', style: AppTextStyles.headlineSmall()),
            const SizedBox(height: AppSpacing.md),
            const ShimmerRestaurantCard(),
            const SizedBox(height: AppSpacing.md),
            const ShimmerMenuItemRow(),

            const SizedBox(height: AppSpacing.giant),
          ],
        ),
      ),
    );
  }
}
