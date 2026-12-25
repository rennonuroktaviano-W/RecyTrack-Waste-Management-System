import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        _PickupHeader(controller: controller),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: staggered([
              if (!controller.resident.isVerified) const _WaitingBanner(),
              if (controller.todayProblem case final problem?)
                _ProblemCard(controller: controller, problem: problem),
              _BillCard(controller: controller),
              OutlinedButton.icon(
                onPressed: controller.reportMissedPickup,
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text('Sampah saya belum diangkut'),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _PickupHeader extends StatelessWidget {
  const _PickupHeader({required this.controller});

  final ResidentController controller;

  String get _countdown => switch (controller.daysUntilPickup) {
    0 => 'Hari\nini',
    1 => 'Besok',
    null => 'Belum\nada jadwal',
    final days => '$days hari\nlagi',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final schedule = controller.schedule;
    final nextPickup = controller.nextPickup;
    return ColorHeader(
      color: AppColors.yellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${controller.resident.firstName}',
                      style: text.headlineMedium,
                    ),
                    Text(controller.resident.address, style: text.titleSmall),
                  ],
                ),
              ),
              HeaderIconButton(
                tooltip: 'Notifikasi, ${controller.unreadCount} belum dibaca',
                icon: Badge.count(
                  count: controller.unreadCount,
                  isLabelVisible: controller.unreadCount > 0,
                  backgroundColor: AppColors.danger,
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.notifications),
              ),
              HeaderIconButton(
                tooltip: 'Profil',
                icon: const Icon(Icons.person_outline),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.profile),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Sampah diangkut', style: text.titleMedium),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Entrance.pop(
                    key: ValueKey(_countdown),
                    child: Text(_countdown, style: text.displayLarge),
                  ),
                ),
              ),
              Expanded(
                child: Entrance.drive(child: Illustration.truck.image()),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (schedule == null || nextPickup == null)
            const Text('Jadwal muncul setelah admin memeriksa rumah kamu.')
          else ...[
            Text(
              '${formatDayDate(nextPickup)}, '
              'pukul ${formatClock(schedule.start)}–${formatClock(schedule.end)}',
              style: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 5,
              children: [
                for (final (index, day) in controller.upcomingWeek.indexed)
                  Expanded(
                    child: Entrance.pop(
                      index: index,
                      child: _DayChip(
                        day: day,
                        isPickup: schedule.isPickupDay(day),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Taruh sampah di depan pagar sebelum ${formatClock(schedule.start)}.',
            ),
          ],
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.isPickup});

  final DateTime day;
  final bool isPickup;

  @override
  Widget build(BuildContext context) {
    final color = isPickup ? Colors.white : AppColors.ink;
    return Semantics(
      label: '${formatDayDate(day)}${isPickup ? ', jadwal angkut' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isPickup ? AppColors.blue : AppColors.paleYellow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                shortDayName(day),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaitingBanner extends StatelessWidget {
  const _WaitingBanner();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Titik rumah tersimpan. Menunggu dicek admin.',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.controller, required this.problem});

  final ResidentController controller;
  final String problem;

  Future<void> _notifyOfficer(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await runAction(context, controller.requestRepickup)) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Petugas sudah diberi tahu.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.palePink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sampah belum terangkut', style: text.titleSmall),
          Text(problem, style: text.headlineMedium),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: controller.isBusy ? null : () => _notifyOfficer(context),
            child: const Text('Sekarang sudah bisa diangkut'),
          ),
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.controller});

  final ResidentController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (tag, tagColor, note) = switch (controller.billStatus) {
      BillStatus.none => (
        'Belum ada',
        Colors.white,
        'Iuran dimulai setelah rumah kamu dicek admin.',
      ),
      BillStatus.due => (
        'Belum dibayar',
        AppColors.orange,
        controller.dueBills.length == 1
            ? 'Jatuh tempo ${formatDayDate(controller.dueBills.first.dueDate)}.'
            : '${controller.dueBills.length} minggu belum dibayar.',
      ),
      BillStatus.waitingConfirmation => (
        'Menunggu',
        AppColors.orange,
        'Menunggu konfirmasi pengurus RT.',
      ),
      BillStatus.paid => (
        'Lunas',
        AppColors.green,
        'Lunas sampai ${formatDate(controller.paidUntil)}.',
      ),
    };
    final amount = switch (controller.billStatus) {
      BillStatus.due => controller.dueAmount,
      BillStatus.waitingConfirmation => controller.waitingAmount,
      BillStatus.none || BillStatus.paid => controller.data.weeklyFee,
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.paleSky,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text('Iuran mingguan', style: text.titleSmall),
              Entrance.pop(
                key: ValueKey(tag),
                index: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tag,
                    style: text.labelLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (amount != null)
            AnimatedNumber(
              amount,
              format: formatRupiah,
              style: text.headlineLarge,
            ),
          const SizedBox(height: 6),
          Text(note),
          if (controller.billStatus == BillStatus.due && controller.canPay) ...[
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => controller.openTab(HomeTab.billing),
              child: const Text('Bayar iuran'),
            ),
          ],
        ],
      ),
    );
  }
}
