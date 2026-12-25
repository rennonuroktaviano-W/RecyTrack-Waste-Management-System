import 'package:flutter/material.dart';

import 'app/app.dart';
import 'services/sample_resident_repository.dart';
import 'shared/resident_controller.dart';

void main() {
  runApp(
    RecyTrackApp(
      controller: ResidentController(
        repository: SampleResidentRepository(now: DateTime.now),
        now: DateTime.now,
      ),
    ),
  );
}
