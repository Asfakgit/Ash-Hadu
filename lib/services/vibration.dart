import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Vibrate = Future<void> Function({bool long});

/// Set in `main`; does nothing elsewhere, as in tests.
final vibrateProvider = Provider<Vibrate>((ref) => ({long = false}) async {});

const _channel = MethodChannel('ashhadu/vibration');

/// Uses Android's vibrator directly, because Flutter's haptic feedback is
/// silent when the phone's "touch feedback" setting is off.
Future<void> vibratePhone({bool long = false}) =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? _channel.invokeMethod<void>('vibrate', long ? 300 : 30)
    : long
    ? HapticFeedback.vibrate()
    : HapticFeedback.lightImpact();
