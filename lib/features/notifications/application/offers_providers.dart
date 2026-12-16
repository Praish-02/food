import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_prefs.dart';
import '../data/offer.dart';
import '../data/offers_repository.dart';

/// The latest offers. Loaded with Home, again on pull to refresh and when an
/// offer arrives while the app is open.
final offersProvider = FutureProvider<List<Offer>>((ref) {
  return ref.watch(offersRepositoryProvider).latest();
});

/// When the newest offer that this phone has shown was sent. Kept on the
/// phone, so that the red dot doesn't come back after a restart.
class OffersSeenController extends Notifier<DateTime?> {
  @override
  DateTime? build() => ref.watch(appPrefsProvider).offersSeenAt;

  /// Called by the Offers & news page for the newest offer on it.
  Future<void> seen(DateTime sentAt) async {
    final before = state;
    if (before != null && !sentAt.isAfter(before)) return;
    state = sentAt;
    await ref.read(appPrefsProvider).setOffersSeenAt(sentAt);
  }
}

final offersSeenProvider =
    NotifierProvider<OffersSeenController, DateTime?>(OffersSeenController.new);

/// True = the red dot on the bell: there is an offer the phone hasn't shown.
final hasNewOfferProvider = Provider<bool>((ref) {
  final newest = ref.watch(offersProvider).valueOrNull?.firstOrNull;
  if (newest == null) return false;
  final seen = ref.watch(offersSeenProvider);
  return seen == null || newest.sentAt.isAfter(seen);
});
