// Supabase connection settings (Slovac's real backend).
//
// The key here is the public (publishable) key, designed to live in client
// code; real protection comes from RLS policies in the database, not from
// hiding this key. Never put any secret key or
// admin token here.

import 'package:supabase_flutter/supabase_flutter.dart';

/// The single access point for the Supabase client across the whole app.
abstract final class SupabaseConfig {
  /// The URL of Slovac's Supabase project.
  static const url = 'https://bnnkvayhemwezweoyklp.supabase.co';

  /// The public client key (publishable), safe to have in the app.
  static const publishableKey =
      'sb_publishable_tj-b-Cfbbg8SlI7KxRZKtQ_IzF_4tKN';

  /// Whether initialization succeeded. In tests initialization is not called,
  /// so repositories throw an error that screens show with a retry option.
  static bool _ready = false;

  /// Initialize Supabase once at app start (from main).
  /// Any failure here does not stop the app, but inner screens show an
  /// error state instead of any demo data.
  static Future<void> init() async {
    try {
      await Supabase.initialize(url: url, anonKey: publishableKey);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Whether the client is ready to use.
  static bool get isReady => _ready;

  /// The current Supabase client; only called after [init] succeeds.
  static SupabaseClient get client => Supabase.instance.client;

  /// The currently signed-in user, or null when signed out.
  static User? get currentUser => _ready ? client.auth.currentUser : null;

  /// Whether there is an active signed-in session right now.
  static bool get isSignedIn => currentUser != null;
}
