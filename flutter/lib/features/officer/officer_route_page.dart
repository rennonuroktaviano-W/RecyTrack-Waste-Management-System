import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../shared/models/officer_models.dart';
import '../../shared/widgets/auto_refresh.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/motion.dart';
import 'officer_controller.dart';
import 'officer_scope.dart';
import 'widgets/route_map.dart';
import 'widgets/stop_list.dart';
import 'widgets/stop_sheet.dart';

class OfficerRoutePage extends StatelessWidget {
  const OfficerRoutePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OfficerScope.of(context);
    return AutoRefresh(
      onRefresh: controller.refresh,
      child: Scaffold(
        backgroundColor: controller.showList
            ? Colors.white
            : AppColors.mapGround,
        body: Column(
          children: [
            _ProgressHeader(controller: controller),
            if (controller.showList)
              Expanded(child: StopList(controller: controller))
            else
              Expanded(
                child: LayoutBuilder(
                  builder: (_, constraints) => Column(
                    children: [
                      Expanded(child: RouteMap(controller: controller)),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: constraints.maxHeight * 0.75,
                        ),
                        child: StopSheet(controller: controller),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.controller});

  final OfficerController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final handled = controller.handledCount;
    final total = controller.stops.length;
    return ColorHeader(
      color: AppColors.yellow,
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Entrance(
                      key: ValueKey(handled),
                      offset: const Offset(0, 12),
                      child: Text(
                        '$handled dari $total rumah',
                        style: text.headlineSmall,
                      ),
                    ),
                    Text(
                      [
                        ...{for (final stop in controller.stops) stop.area},
                        formatDayDate(controller.now()),
                      ].join(', '),
                      style: text.titleSmall,
                    ),
                  ],
                ),
              ),
              HeaderIconButton(
                tooltip: controller.showList ? 'Lihat peta' : 'Lihat daftar',
                icon: Icon(
                  controller.showList ? Icons.map_outlined : Icons.list,
                ),
                onPressed: controller.toggleList,
              ),
              HeaderIconButton(
                tooltip: 'Notifikasi, ${controller.unreadCount} belum dibaca',
                icon: Badge.count(
                  count: controller.unreadCount,
                  isLabelVisible: controller.unreadCount > 0,
                  backgroundColor: AppColors.danger,
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.officerNotifications,
                ),
              ),
              HeaderIconButton(
                tooltip: 'Profil',
                icon: const Icon(Icons.person_outline),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.officerProfile),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              spacing: 3,
              children: [
                for (final stop in controller.stops)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      height: 10,
                      decoration: BoxDecoration(
                        color: switch (stop.status) {
                          StopStatus.done => AppColors.success,
                          StopStatus.problem => AppColors.danger,
                          StopStatus.pending => AppColors.paleYellow,
                        },
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
