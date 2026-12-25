import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../shared/models/officer_models.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/notice_card.dart';
import 'officer_scope.dart';

class OfficerNotificationsPage extends StatelessWidget {
  const OfficerNotificationsPage({super.key});

  static (IconData, Color) _style(OfficerNoticeTarget target) =>
      switch (target) {
        OfficerNoticeTarget.stop => (Icons.home_outlined, AppColors.yellow),
        OfficerNoticeTarget.list => (Icons.map_outlined, AppColors.sky),
        OfficerNoticeTarget.profile => (
          Icons.calendar_today_outlined,
          AppColors.pink,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final controller = OfficerScope.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const TitleHeader(
            title: 'Notifikasi',
            color: AppColors.orange,
            illustration: Illustration.binBlue,
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final notice in controller.notices)
                  NoticeCard(
                    icon: _style(notice.target).$1,
                    color: _style(notice.target).$2,
                    title: notice.title,
                    body: notice.body,
                    when: notice.when,
                    isRead: notice.isRead,
                    onTap: () {
                      controller.openNotice(notice);
                      if (notice.target == OfficerNoticeTarget.profile) {
                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.officerProfile,
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    },
                  ),
                if (controller.unreadCount > 0)
                  OutlinedButton(
                    onPressed: controller.markAllRead,
                    child: const Text('Tandai semua dibaca'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
