import 'package:flutter/widgets.dart';

import 'officer_controller.dart';

class OfficerScope extends InheritedNotifier<OfficerController> {
  const OfficerScope({
    super.key,
    required OfficerController controller,
    required super.child,
  }) : super(notifier: controller);

  static OfficerController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OfficerScope>()!.notifier!;

  /// Untuk callback dan initState: tidak ikut membangun ulang widget.
  static OfficerController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<OfficerScope>()!.notifier!;
}
