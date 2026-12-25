import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/models/officer_models.dart';
import '../../../shared/widgets/illustration.dart';
import '../officer_controller.dart';

/// Panel bawah: detail rumah, foto bukti, lapor masalah, atau rute selesai.
class StopSheet extends StatelessWidget {
  const StopSheet({super.key, required this.controller});

  final OfficerController controller;

  static final _bigGreen = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(66),
    backgroundColor: AppColors.green,
    foregroundColor: AppColors.ink,
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: switch (controller.step) {
              OfficerStep.detail => _detail(text),
              OfficerStep.photo => _photo(text),
              OfficerStep.problem => _problem(text),
              OfficerStep.finished => _finished(text),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _detail(TextTheme text) {
    final stop = controller.selected;
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (stop.status) {
            StopStatus.pending => 'Rumah berikutnya',
            StopStatus.done => 'Sudah diangkut',
            StopStatus.problem => 'Bermasalah',
          }, style: text.titleSmall),
          Text(stop.address, style: text.headlineLarge),
          Text(
            '${stop.resident}. ${stop.problem ?? 'Sampah di depan pagar'}',
            style: text.bodyLarge,
          ),
        ],
      ),
      if (stop.status == StopStatus.pending) ...[
        FilledButton.icon(
          style: _bigGreen,
          onPressed: () => controller.openStep(OfficerStep.photo),
          icon: const Icon(Icons.check),
          label: const Text('Sudah diangkut'),
        ),
        OutlinedButton(
          onPressed: () => controller.openStep(OfficerStep.problem),
          child: const Text('Ada masalah'),
        ),
      ] else ...[
        if (stop.status == StopStatus.problem)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.yellow,
              foregroundColor: AppColors.ink,
            ),
            onPressed: controller.reopenSelected,
            child: const Text('Angkut sekarang'),
          ),
        FilledButton(
          onPressed: controller.goToNext,
          child: const Text('Ke rumah berikutnya'),
        ),
      ],
    ];
  }

  List<Widget> _photo(TextTheme text) => [
    Text(
      'Foto bukti, ${controller.selected.address}',
      style: text.headlineSmall,
    ),
    ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 180,
        child: Illustration.pickupProof.image(
          fit: BoxFit.cover,
          label: 'Contoh foto: kantong sampah di depan pagar',
        ),
      ),
    ),
    FilledButton.icon(
      style: _bigGreen,
      onPressed: controller.completeSelected,
      icon: const Icon(Icons.photo_camera_outlined),
      label: const Text('Ambil dan kirim'),
    ),
    Text(
      'Mode contoh: kamera belum dipakai.',
      textAlign: TextAlign.center,
      style: text.bodyMedium!.copyWith(color: AppColors.muted),
    ),
    TextButton(
      onPressed: () => controller.openStep(OfficerStep.detail),
      child: const Text('Batal'),
    ),
  ];

  List<Widget> _problem(TextTheme text) {
    const colors = [
      AppColors.pink,
      AppColors.yellow,
      AppColors.sky,
      AppColors.green,
    ];
    return [
      Text('Apa masalahnya?', style: text.headlineSmall),
      for (final (index, problem) in OfficerController.problems.indexed)
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(58),
            alignment: Alignment.centerLeft,
            backgroundColor: colors[index % colors.length],
            foregroundColor: AppColors.ink,
          ),
          onPressed: () => controller.reportProblem(problem),
          child: Text(problem),
        ),
      TextButton(
        onPressed: () => controller.openStep(OfficerStep.detail),
        child: const Text('Batal'),
      ),
    ];
  }

  List<Widget> _finished(TextTheme text) => [
    Align(
      alignment: Alignment.centerLeft,
      child: Illustration.truck.image(width: 170),
    ),
    Text('Rute hari ini selesai', style: text.headlineLarge),
    Text('Semua rumah sudah ditangani.', style: text.bodyLarge),
  ];
}
