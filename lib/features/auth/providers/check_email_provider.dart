import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

/// Resend countdown of the Check Your Email screen.
///
/// Resending is simulated; no email is sent.
class CheckEmailProvider extends ChangeNotifier {
  CheckEmailProvider({this.now = DateTime.now}) {
    _startCooldown();
  }

  static const int cooldownSeconds = 45;

  final DateTime Function() now;

  late DateTime _startedAt;
  Timer? _timer;
  int _secondsLeft = cooldownSeconds;
  bool _hasResent = false;

  int get secondsLeft => _secondsLeft;
  bool get canResend => _secondsLeft == 0;
  bool get hasResent => _hasResent;

  void resend() {
    if (!canResend) return;
    // Replace with the real password reset request.
    _hasResent = true;
    _startCooldown();
    notifyListeners();
  }

  void _startCooldown() {
    _startedAt = now();
    _secondsLeft = cooldownSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer timer) {
    // The clock covers time spent in the email app, when the system may pause
    // the timer. The tick count covers a clock that is set back.
    final elapsed = max(timer.tick, now().difference(_startedAt).inSeconds);
    _secondsLeft = max(0, cooldownSeconds - elapsed);
    if (canResend) timer.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
