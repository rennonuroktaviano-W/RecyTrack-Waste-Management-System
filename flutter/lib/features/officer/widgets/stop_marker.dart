import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/models/officer_models.dart';
import '../../../shared/widgets/motion.dart';

/// Lingkaran status: angka, centang, atau tanda seru.
class StopMarker extends StatelessWidget {
  const StopMarker({
    super.key,
    required this.number,
    required this.status,
    this.isSelected = false,
    this.size = 32,
  });

  final int number;
  final StopStatus status;
  final bool isSelected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isPending = status == StopStatus.pending;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (status) {
          StopStatus.done => AppColors.success,
          StopStatus.problem => AppColors.danger,
          StopStatus.pending => isSelected ? AppColors.pink : Colors.white,
        },
        border: Border.all(
          color: isPending ? AppColors.ink : Colors.white,
          width: 2.5,
        ),
      ),
      child: Entrance.pop(
        key: ValueKey(status),
        child: switch (status) {
          StopStatus.done => Icon(
            Icons.check,
            size: size * 0.6,
            color: Colors.white,
          ),
          StopStatus.problem => Icon(
            Icons.priority_high,
            size: size * 0.6,
            color: Colors.white,
          ),
          StopStatus.pending => Text(
            '$number',
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        },
      ),
    );
  }
}

String stopStatusLabel(StopStatus status) => switch (status) {
  StopStatus.pending => 'Belum',
  StopStatus.done => 'Selesai',
  StopStatus.problem => 'Masalah',
};
