import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// Back to the previous screen, or to Home when there isn't one (for
/// example when the app was opened with a link to this restaurant).
void goBackOrHome(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.home);

/// The back arrow on a circle, so it can be seen on top of any picture.
class RestaurantBackButton extends StatelessWidget {
  const RestaurantBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: AppStrings.back,
        color: context.onHeaderColor,
        backgroundColor: context.headerColor,
        onPressed: () => goBackOrHome(context),
      ),
    );
  }
}
