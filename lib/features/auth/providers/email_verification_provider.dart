import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/utils/mask_email.dart';

enum EmailVerificationStatus { pending, resent, verified, expired, failed }

/// State of the Email Verification screen.
///
/// Verification is simulated and no email is sent. Any address verifies after
/// a short wait, except that, to show the other outcomes:
/// - `name+failed@...` fails the first time
/// - `name+expired@...` has an expired link until a new one is requested
class EmailVerificationProvider extends ChangeNotifier {
  EmailVerificationProvider({
    required this.email,
    this.mockDelay = const Duration(milliseconds: 1200),
    this.now = DateTime.now,
  });

  static const int cooldownSeconds = 45;

  final String email;
  final Duration mockDelay;
  final DateTime Function() now;

  EmailVerificationStatus _status = EmailVerificationStatus.pending;
  bool _isVerifying = false;
  bool _hasFailed = false;
  bool _hasResent = false;
  bool _isDisposed = false;
  int _secondsLeft = 0;
  late DateTime _resentAt;
  Timer? _timer;

  String get maskedEmail => maskEmail(email);
  EmailVerificationStatus get status => _status;
  bool get isVerified => _status == EmailVerificationStatus.verified;
  bool get isVerifying => _isVerifying;

  /// Until another link can be requested; 0 when it can.
  int get secondsLeft => _secondsLeft;
  bool get canResend => _secondsLeft == 0 && !_isVerifying && !isVerified;

  Future<void> verify() async {
    if (_isVerifying || isVerified) return;
    _isVerifying = true;
    notifyListeners();
    // Replace with the real check of whether the link was opened.
    await Future<void>.delayed(mockDelay);
    // The user may have left the screen in the meantime.
    if (_isDisposed) return;
    _isVerifying = false;
    _status = _mockResult();
    if (isVerified) _timer?.cancel();
    notifyListeners();
  }

  EmailVerificationStatus _mockResult() {
    if (email.contains('+expired@') && !_hasResent) {
      return EmailVerificationStatus.expired;
    }
    if (email.contains('+failed@') && !_hasFailed) {
      _hasFailed = true;
      return EmailVerificationStatus.failed;
    }
    return EmailVerificationStatus.verified;
  }

  void resend() {
    if (!canResend) return;
    // Replace with the real request for a new link.
    _hasResent = true;
    _status = EmailVerificationStatus.resent;
    _resentAt = now();
    _secondsLeft = cooldownSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
    notifyListeners();
  }

  void _onTick(Timer timer) {
    // The clock covers time spent in the email app, when the system may pause
    // the timer. The tick count covers a clock that is set back.
    final elapsed = max(timer.tick, now().difference(_resentAt).inSeconds);
    _secondsLeft = max(0, cooldownSeconds - elapsed);
    if (_secondsLeft == 0) timer.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
