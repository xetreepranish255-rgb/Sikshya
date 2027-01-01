import 'package:flutter/material.dart';

import 'app.dart';
import 'core/app_state.dart';
import 'data/mock_backend.dart';
import 'data/supabase_backend.dart';

void main() {
  runApp(ShikshaSetuApp(state: AppState(SupabaseBackend(), guest: MockBackend())));
}
