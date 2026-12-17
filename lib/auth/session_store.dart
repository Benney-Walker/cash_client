import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_session.dart';

part 'secure_session_store.dart';

/// Keeps the signed-in session across app restarts.
///
/// The spec keeps a collector signed in until they log out or the backend
/// ends the session, so the tokens have to survive the app being closed.
/// The password is never stored.
abstract interface class SessionStore {
  Future<AuthSession?> read();
  Future<void> save(AuthSession session);
  Future<void> clear();
}
