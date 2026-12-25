import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/notice_card.dart';
import 'officer_scope.dart';

class OfficerNotificationsPage extends StatelessWidget {
  const OfficerNotificationsPage({super.key});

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
              children: staggered([
                if (controller.notices.isEmpty)
                  const Text('Belum ada notifikasi.'),
                for (final notice in controller.notices)
                  NoticeCard(
                    icon: Icons.home_outlined,
                    color: AppColors.yellow,
                    title: notice.title,
                    body: notice.body,
                    when: notice.when,
                    isRead: notice.isRead,
                    onTap: () {
                      runAction(context, () => controller.openNotice(notice));
                      Navigator.pop(context);
                    },
                  ),
                if (controller.unreadCount > 0)
                  OutlinedButton(
                    onPressed: () => runAction(context, controller.markAllRead),
                    child: const Text('Tandai semua dibaca'),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
