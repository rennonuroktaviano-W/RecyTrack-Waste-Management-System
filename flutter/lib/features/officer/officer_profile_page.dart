import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/auth_scope.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import 'officer_controller.dart';
import 'officer_scope.dart';

class OfficerProfilePage extends StatelessWidget {
  const OfficerProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = AuthScope.read(context);
    if (!await runAction(context, auth.signOut) || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = OfficerScope.of(context);
    final officer = controller.officer;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const TitleHeader(
            title: 'Profil',
            color: AppColors.sky,
            illustration: Illustration.binYellow,
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 16,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.yellow,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Illustration.truck.image(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(officer.name, style: text.headlineLarge),
                          Text(officer.id, style: text.titleSmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  spacing: 12,
                  children: [
                    for (final (index, area) in officer.areas.indexed)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: index.isEven
                                ? AppColors.yellow
                                : AppColors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(area.name, style: text.headlineSmall),
                              Text(area.days, style: text.titleSmall),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Pengaturan', style: text.headlineSmall),
                for (final setting in OfficerSetting.values)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(setting.label),
                    value: controller.settings.contains(setting),
                    onChanged: (_) => controller.toggleSetting(setting),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
