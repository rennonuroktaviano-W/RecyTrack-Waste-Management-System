import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'features/officer/officer_controller.dart';
import 'services/camera.dart';
import 'services/supabase_auth_service.dart';
import 'services/supabase_officer_repository.dart';
import 'services/supabase_resident_repository.dart';
import 'shared/resident_controller.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  if (_supabaseUrl.isEmpty || _supabaseKey.isEmpty) {
    throw StateError(
      'Alamat dan kunci Supabase belum diisi. Lihat flutter/README.md.',
    );
  }
  await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseKey);
  final client = Supabase.instance.client;
  runApp(
    RecyTrackApp(
      auth: SupabaseAuthService(client),
      controller: ResidentController(
        repository: SupabaseResidentRepository(client),
        now: DateTime.now,
      ),
      officer: OfficerController(
        repository: SupabaseOfficerRepository(client),
        takePhoto: takePhoto,
        now: DateTime.now,
      ),
    ),
  );
}
