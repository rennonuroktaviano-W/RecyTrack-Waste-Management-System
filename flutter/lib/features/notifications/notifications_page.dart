import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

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
              children: [
                for (final notice in controller.notices)
                  _NoticeCard(
                    notice: notice,
                    onTap: () {
                      controller.openNotice(notice);
                      Navigator.pop(context);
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

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice, required this.onTap});

  final Notice notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (icon, color) = switch (notice.target) {
      NoticeTarget.home => (Icons.schedule_outlined, AppColors.yellow),
      NoticeTarget.billing => (Icons.credit_card_outlined, AppColors.sky),
      NoticeTarget.chat => (Icons.chat_bubble_outline, AppColors.pink),
      NoticeTarget.history => (Icons.check, AppColors.green),
    };
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.title,
                      style: text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(notice.body),
                    Text(notice.when, style: text.labelLarge),
                  ],
                ),
              ),
              if (!notice.isRead)
                Semantics(
                  label: 'Belum dibaca',
                  child: const CircleAvatar(
                    radius: 6,
                    backgroundColor: AppColors.danger,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
