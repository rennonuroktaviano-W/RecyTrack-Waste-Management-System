import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/auth_scope.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';
import '../auth/register_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = AuthScope.read(context);
    if (!await runAction(context, auth.signOut) || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          ColorHeader(
            color: AppColors.green,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                const HeaderBackButton(),
                Row(
                  spacing: 16,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Entrance.pop(child: Illustration.binPink.image()),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.resident.name,
                            style: text.headlineMedium,
                          ),
                          Text(
                            controller.resident.address,
                            style: text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: staggered([
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: _Shortcut(
                        icon: Icons.home_outlined,
                        label: 'Titik rumah',
                        color: AppColors.yellow,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const RegisterPage(isEditing: true),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _Shortcut(
                        icon: Icons.credit_card_outlined,
                        label: 'Iuran',
                        color: AppColors.sky,
                        onTap: () {
                          controller.openTab(HomeTab.billing);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Notifikasi', style: text.headlineSmall),
                for (final reminder in Reminder.values)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(reminder.label),
                    value: controller.isReminderOn(reminder),
                    onChanged: (enabled) => runAction(
                      context,
                      () => controller.setReminder(reminder, enabled: enabled),
                    ),
                  ),
                const SizedBox(height: 22),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  onPressed: () => _signOut(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Column(
          spacing: 6,
          children: [
            Icon(icon, size: 28),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    ),
  );
}
