// Entry point of the Slovac app, an Arabic (RTL) ICPC training platform.
// This file is intentionally tiny: all real setup (theme, language,
// navigation) lives in app.dart; here we only start the app.

import 'package:flutter/material.dart';

import 'app.dart';
import 'core/supabase/supabase_config.dart';

/// The function where app execution starts.
Future<void> main() async {
  // Make sure the Flutter engine is initialized before any early setup.
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the Supabase backend (auth and data) before the first
  // screen; a failure does not stop the app from opening.
  await SupabaseConfig.init();
  // Run the root widget that contains the whole app.
  runApp(const SlovacApp());
}
