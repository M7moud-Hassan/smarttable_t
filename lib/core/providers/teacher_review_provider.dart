import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shared_preferences_provider.dart';

final teacherReviewProvider = Provider<TeacherReview>((ref) {
  return TeacherReview(ref.watch(sharedPreferencesProvider));
});

class TeacherReview {
  TeacherReview(this._preferences)
      : _firstSession =
            _preferences.getStringList(_activeDaysKey)?.isNotEmpty != true;

  static const _channel = MethodChannel('smartble/teacher_review');
  static const _activeDaysKey = 'teacher_review_active_days';
  static const _lastAttemptKey = 'teacher_review_last_attempt';
  static const _cooldown = Duration(days: 90);

  final SharedPreferences _preferences;
  final bool _firstSession;
  bool _requestPending = false;

  Future<void> recordActiveDay() async {
    if (!_supportsReviews) return;
    final days = _preferences.getStringList(_activeDaysKey) ?? [];
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (days.length >= 3 || days.contains(today)) return;

    try {
      await _preferences.setStringList(_activeDaysKey, [...days, today]);
    } on PlatformException catch (error) {
      debugPrint('Could not record teacher app usage: $error');
    }
  }

  Future<void> maybeRequestReview({
    required bool Function() canPresent,
    bool confirmedWaitingClass = false,
  }) async {
    if (!_supportsReviews || _firstSession || _requestPending) return;
    final activeDays = _preferences.getStringList(_activeDaysKey) ?? [];
    if (!confirmedWaitingClass && activeDays.length < 3) return;

    final lastAttempt = _preferences.getInt(_lastAttemptKey);
    if (lastAttempt != null &&
        DateTime.now().millisecondsSinceEpoch - lastAttempt <
            _cooldown.inMilliseconds) {
      return;
    }

    _requestPending = true;
    try {
      // Let the route transition or the confirmation loading overlay finish.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          !canPresent()) {
        return;
      }
      final requested = await _channel.invokeMethod<bool>('requestReview');
      if (requested == true) {
        await _preferences.setInt(
          _lastAttemptKey,
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    } on PlatformException catch (error) {
      debugPrint('Could not request teacher app review: $error');
    } on MissingPluginException {
      // The native channel is unavailable in Flutter-only test environments.
    } finally {
      _requestPending = false;
    }
  }

  bool get _supportsReviews =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);
}
