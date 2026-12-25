import 'package:flutter/widgets.dart';

import '../shared/resident_controller.dart';

/// Membagikan [ResidentController] ke seluruh layar Warga.
class ResidentScope extends InheritedNotifier<ResidentController> {
  const ResidentScope({
    super.key,
    required ResidentController controller,
    required super.child,
  }) : super(notifier: controller);

  static ResidentController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ResidentScope>()!.notifier!;

  /// Untuk callback dan initState: tidak ikut membangun ulang widget.
  static ResidentController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ResidentScope>()!.notifier!;
}
