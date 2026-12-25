import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../shared/models/officer_models.dart';
import '../../../core/app_failure.dart';
import '../../../shared/run_action.dart';
import '../../../shared/widgets/illustration.dart';
import '../../../shared/widgets/motion.dart';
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
            // Kunci berganti di tiap rumah dan langkah, jadi isinya muncul lagi.
            key: ValueKey((controller.step, controller.selected?.id)),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: staggered(switch ((
              controller.step,
              controller.selected,
            )) {
              (OfficerStep.finished, _) || (_, null) => _finished(text),
              (OfficerStep.detail, final stop?) => _detail(context, text, stop),
              (OfficerStep.photo, final stop?) => _photo(context, text, stop),
              (OfficerStep.problem, _) => _problem(context, text),
            }),
          ),
        ),
      ),
    );
  }

  VoidCallback? _action(BuildContext context, Future<void> Function() action) =>
      controller.isBusy ? null : () => runAction(context, action);

  /// Membuka aplikasi peta di HP untuk petunjuk jalan.
  static Future<void> _openDirections(LatLng point) async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${point.latitude},${point.longitude}',
    });
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw const AppFailure('Aplikasi peta tidak bisa dibuka.');
    }
  }

  List<Widget> _detail(BuildContext context, TextTheme text, PickupStop stop) {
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
            [
              stop.resident,
              if (stop.landmark.isNotEmpty) stop.landmark,
              ?stop.problem,
            ].join('. '),
            style: text.bodyLarge,
          ),
        ],
      ),
      if (stop.status != StopStatus.done)
        OutlinedButton.icon(
          onPressed: () =>
              runAction(context, () => _openDirections(stop.point)),
          icon: const Icon(Icons.directions_outlined),
          label: const Text('Petunjuk jalan'),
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
            onPressed: _action(context, controller.reopenSelected),
            child: const Text('Angkut sekarang'),
          ),
        FilledButton(
          onPressed: controller.goToNext,
          child: const Text('Ke rumah berikutnya'),
        ),
      ],
    ];
  }

  List<Widget> _photo(BuildContext context, TextTheme text, PickupStop stop) =>
      [
        Text('Foto bukti, ${stop.address}', style: text.headlineSmall),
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
          onPressed: _action(context, controller.completeSelected),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(controller.isBusy ? 'Mengirim...' : 'Ambil dan kirim'),
        ),
        Text(
          'Pastikan kantong sampah dan pagar rumah terlihat.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: AppColors.muted),
        ),
        TextButton(
          onPressed: () => controller.openStep(OfficerStep.detail),
          child: const Text('Batal'),
        ),
      ];

  List<Widget> _problem(BuildContext context, TextTheme text) {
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
          onPressed: _action(context, () => controller.reportProblem(problem)),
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
      child: Entrance.drive(child: Illustration.truck.image(width: 170)),
    ),
    Text(
      controller.stops.isEmpty
          ? 'Tidak ada rute hari ini'
          : 'Rute hari ini selesai',
      style: text.headlineLarge,
    ),
    Text(
      controller.stops.isEmpty
          ? 'Rumah muncul di sini pada hari angkut.'
          : 'Semua rumah sudah ditangani.',
      style: text.bodyLarge,
    ),
  ];
}
