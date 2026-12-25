import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
    final history = controller.history;
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        const TitleHeader(
          title: 'Riwayat angkut',
          color: AppColors.green,
          illustration: Illustration.binPink,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (history.isEmpty)
                const Text('Belum ada pengangkutan di rumah kamu.')
              else ...[
                _LatestPickup(
                  record: history.first,
                  officer: controller.schedule.officer,
                ),
                for (final record in history.skip(1)) _HistoryRow(record),
              ],
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: controller.reportMissedPickup,
                child: const Text('Lapor ke admin'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LatestPickup extends StatelessWidget {
  const _LatestPickup({required this.record, required this.officer});

  final PickupRecord record;
  final String officer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (record.isDone)
            SizedBox(
              height: 170,
              child: ClipRect(
                child: Illustration.pickupProof.image(
                  fit: BoxFit.cover,
                  label: 'Foto bukti: kantong sampah di depan pagar',
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatDayDate(record.time), style: text.titleMedium),
                Text(
                  record.problem ??
                      'Diangkut ${formatTime(record.time)} oleh $officer',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.record);

  final PickupRecord record;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatDayDate(record.time), style: text.titleMedium),
                Text(record.problem ?? 'Diangkut ${formatTime(record.time)}'),
              ],
            ),
          ),
          Text(
            record.isDone ? 'Selesai' : 'Terlewat',
            style: text.titleSmall!.copyWith(
              fontWeight: FontWeight.w700,
              color: record.isDone ? AppColors.success : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
