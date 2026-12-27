import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_service.dart';
import '../domain/auth_session.dart';

enum AuthStatus {
  initializing,

  /// A sign-in is saved, but the server could not be reached to confirm it.
  unreachable,
  signedOut,
  authenticating,
  signedIn,
}

class AuthController extends ChangeNotifier {
  AuthController(this._gateway);

  static const _sessionEndedMessage =
      'Your session has ended. Please sign in again.\n'
      'Muda wako umekwisha. Tafadhali ingia tena.';
  static const _restoreFailedMessage =
      'Your saved sign-in could not be opened. Please sign in again.\n'
      'Imeshindikana kufungua akaunti yako. Tafadhali ingia tena.';
  static const _wrongCredentialsMessage =
      'Wrong username, phone number or password.\n'
      'Jina, namba ya simu au nenosiri si sahihi.';
  static const _signInFailedMessage =
      'Sign-in failed on this phone. Please retry.\n'
      'Imeshindikana kuingia. Jaribu tena.';

  final AuthGateway _gateway;

  AuthStatus status = AuthStatus.initializing;
  AuthSession? session;
  String? errorMessage;
  Future<String?>? _renewal;

  bool get isBusy => status == AuthStatus.authenticating;

  /// Restores the saved sign-in; also retries it after [AuthStatus.unreachable].
  Future<void> initialize() async {
    _setStatus(AuthStatus.initializing);
    try {
      session = await _gateway.restoreSession();
      _setStatus(session == null ? AuthStatus.signedOut : AuthStatus.signedIn);
    } on ApiException catch (error) {
      if (error.endsSession) {
        _endSession(error);
      } else {
        _setStatus(AuthStatus.unreachable);
      }
    } on Exception catch (error) {
      log('The saved sign-in could not be restored.', error: error);
      errorMessage = _restoreFailedMessage;
      _setStatus(AuthStatus.signedOut);
    }
  }

  Future<bool> login(String identifier, String password) async {
    errorMessage = null;
    _setStatus(AuthStatus.authenticating);
    try {
      session = await _gateway.login(identifier, password);
      _setStatus(AuthStatus.signedIn);
      return true;
    } on ApiException catch (error) {
      errorMessage = error.isUnauthorized
          ? _wrongCredentialsMessage
          : error.message;
    } on FormatException {
      errorMessage = 'Bahasha returned an unexpected response. Please retry.';
    } on Exception catch (error) {
      log('Sign-in failed on the device.', error: error);
      errorMessage = _signInFailedMessage;
    }
    _setStatus(AuthStatus.signedOut);
    return false;
  }

  Future<void> logout() async {
    if (status == AuthStatus.unreachable) _setStatus(AuthStatus.initializing);
    await _waitForRenewal();
    // Without a session, no request can renew the sign-in from here on.
    session = null;
    try {
      await _gateway.logout();
    } on Exception catch (error) {
      // Local sign-out must still succeed when the API is unavailable.
      log('The server could not confirm the sign-out.', error: error);
    } finally {
      errorMessage = null;
      _setStatus(AuthStatus.signedOut);
    }
  }

  /// Renews the sign-in once, however many requests ask for it together.
  ///
  /// The server ends the session if a renewal token is ever sent twice.
  /// Returns null when the session has ended, and throws when the server could
  /// not be reached, in which case the member stays signed in.
  Future<String?> refreshAccessToken() {
    return _renewal ??= _renew().whenComplete(() {
      _renewal = null;
    });
  }

  Future<String?> _renew() async {
    if (session == null) return null;
    try {
      final renewed = await _gateway.refreshSession();
      session = renewed;
      notifyListeners();
      return renewed.accessToken;
    } on ApiException catch (error) {
      if (!error.endsSession) rethrow;
      _endSession(error);
      return null;
    }
  }

  /// Lets a running renewal finish before the saved tokens are replaced.
  Future<void> _waitForRenewal() async {
    try {
      await _renewal;
    } on Exception catch (error) {
      log('The sign-in was not renewed.', error: error);
    }
  }

  void _endSession(ApiException error) {
    session = null;
    errorMessage = error.isUnauthorized ? _sessionEndedMessage : error.message;
    _setStatus(AuthStatus.signedOut);
  }

  void _setStatus(AuthStatus value) {
    status = value;
    notifyListeners();
  }

  /// Changes the password and keeps this device signed in with new tokens.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _waitForRenewal();
    final token = session?.accessToken ?? '';
    try {
      session = await _gateway.changePassword(
        accessToken: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } on ApiException catch (error) {
      if (!error.isUnauthorized) rethrow;
      final refreshedToken = await refreshAccessToken();
      if (refreshedToken == null) rethrow;
      session = await _gateway.changePassword(
        accessToken: refreshedToken,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    }
    notifyListeners();
  }

  /// Shows a name the member has just saved wherever the app greets them.
  void updateMemberName(String fullName) {
    session = session?.withMemberName(fullName);
    notifyListeners();
  }

  Future<String> requestPasswordReset(String email) {
    return _gateway.requestPasswordReset(email);
  }
}
