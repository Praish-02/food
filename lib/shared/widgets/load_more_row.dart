import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/core.dart';

/// The last row of a long list: loads the next page by itself.
class LoadMoreRow extends StatelessWidget {
  const LoadMoreRow({super.key, required this.error, required this.onLoadMore});

  /// Why the next page couldn't be loaded, or null.
  final String? error;

  /// Is called often, so it has to ignore extra calls while it is busy.
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      // Not again by itself, or it would keep trying without internet.
      return Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          children: [
            Text(
              error!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(),
            ),
            TextButton(
              onPressed: onLoadMore,
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    // A ListView only builds the rows that are (almost) visible. So when this
    // one is built, the user is near the end: time for the next page.
    // scheduleMicrotask: just after the build, because the state can't be
    // changed during it.
    scheduleMicrotask(onLoadMore);
    return const Padding(
      padding: AppSpacing.paddingAllXxl,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
