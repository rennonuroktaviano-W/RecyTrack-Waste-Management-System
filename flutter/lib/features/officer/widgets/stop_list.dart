import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/models/officer_models.dart';
import '../../../shared/widgets/motion.dart';
import '../officer_controller.dart';
import 'stop_marker.dart';

class StopList extends StatelessWidget {
  const StopList({super.key, required this.controller});

  final OfficerController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: controller.stops.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, indent: 20, endIndent: 20),
      itemBuilder: (_, index) {
        final stop = controller.stops[index];
        return Entrance(
          index: index,
          offset: const Offset(-24, 0),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            minTileHeight: 68,
            leading: StopMarker(
              number: index + 1,
              status: stop.status,
              size: 36,
            ),
            title: Text(stop.address, style: text.titleMedium),
            subtitle: Text(
              [stop.resident, ?stop.problem].join('. '),
              style: text.bodyMedium,
            ),
            trailing: Text(
              stopStatusLabel(stop.status),
              style: text.titleSmall!.copyWith(
                color: switch (stop.status) {
                  StopStatus.pending => AppColors.muted,
                  StopStatus.done => AppColors.success,
                  StopStatus.problem => AppColors.danger,
                },
              ),
            ),
            onTap: () => controller.select(stop),
          ),
        );
      },
    );
  }
}
