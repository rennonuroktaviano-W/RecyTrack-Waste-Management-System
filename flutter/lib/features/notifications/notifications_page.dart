import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/notice_card.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static (IconData, Color) _style(NoticeTarget target) => switch (target) {
    NoticeTarget.billing => (Icons.credit_card_outlined, AppColors.sky),
    NoticeTarget.chat => (Icons.chat_bubble_outline, AppColors.pink),
    NoticeTarget.history => (Icons.check, AppColors.green),
  };

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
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
                if (controller.data.notices.isEmpty)
                  const Text('Belum ada notifikasi.'),
                for (final notice in controller.data.notices)
                  NoticeCard(
                    icon: _style(notice.target).$1,
                    color: _style(notice.target).$2,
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
