import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

Future<void> bootstrapSupabase() async {
  if (!Env.hasSupabaseConfig) {
    return;
  }
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );
}

bool get isSupabaseReady {
  try {
    return Env.hasSupabaseConfig && Supabase.instance.isInitialized;
  } catch (_) {
    return false;
  }
}
