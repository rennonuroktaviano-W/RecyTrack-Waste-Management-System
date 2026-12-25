import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/officer/officer_controller.dart';
import 'services/sample_officer_repository.dart';
import 'services/sample_resident_repository.dart';
import 'shared/resident_controller.dart';

void main() {
  runApp(
    RecyTrackApp(
      controller: ResidentController(
        repository: SampleResidentRepository(now: DateTime.now),
        now: DateTime.now,
      ),
      officer: OfficerController(
        repository: const SampleOfficerRepository(),
        now: DateTime.now,
      ),
    ),
  );
}
