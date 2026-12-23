import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/validators.dart';

enum GoogleAuthStatus { loading, cancelled, failed, success, newUser }

/// State of a "Continue with Google" attempt.
///
/// Google is simulated: nothing is opened or sent. An attempt succeeds after a
/// short wait, as a new user when it began on Registration. To show the other
/// outcomes, the first attempt ends differently for these addresses:
/// - `name+cancelled@...` is cancelled, as [cancel] also does
/// - `name+failed@...` fails
class GoogleAuthProvider extends ChangeNotifier {
  GoogleAuthProvider({
    required this.isSignUp,
    String? loginHint,
    this.mockDelay = const Duration(seconds: 2),
  }) : email = loginHint != null && Validators.email(loginHint) == null
           ? loginHint.trim()
           : _mockEmail {
    _start();
  }

  static const String _mockEmail = 'arjun.menon@gmail.com';

  final bool isSignUp;

  /// The Google account: the address typed in the form, or else a sample one.
  final String email;
  final Duration mockDelay;

  GoogleAuthStatus _status = GoogleAuthStatus.loading;
  bool _isRetry = false;
  Timer? _timer;

  GoogleAuthStatus get status => _status;
  bool get isLoading => _status == GoogleAuthStatus.loading;

  void _start() {
    _status = GoogleAuthStatus.loading;
    // Replace with the real Google sign-in.
    _timer = Timer(mockDelay, () => _finish(_mockResult()));
  }

  GoogleAuthStatus _mockResult() {
    if (!_isRetry) {
      if (email.contains('+cancelled@')) return GoogleAuthStatus.cancelled;
      if (email.contains('+failed@')) return GoogleAuthStatus.failed;
    }
    return isSignUp ? GoogleAuthStatus.newUser : GoogleAuthStatus.success;
  }

  void _finish(GoogleAuthStatus status) {
    _timer?.cancel();
    _status = status;
    notifyListeners();
  }

  void cancel() {
    if (isLoading) _finish(GoogleAuthStatus.cancelled);
  }

  /// Starts again after a cancelled or failed attempt.
  void retry() {
    if (_status != GoogleAuthStatus.cancelled &&
        _status != GoogleAuthStatus.failed) {
      return;
    }
    _isRetry = true;
    _start();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
