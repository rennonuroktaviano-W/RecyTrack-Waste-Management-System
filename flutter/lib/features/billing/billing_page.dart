import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';

class BillingPage extends StatelessWidget {
  const BillingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        const TitleHeader(
          title: 'Bayar iuran',
          color: AppColors.sky,
          illustration: Illustration.binYellow,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: switch (controller.billStatus) {
            BillStatus.waitingConfirmation ||
            BillStatus.paid => _PaymentResult(controller: controller),
            BillStatus.none || BillStatus.due when controller.canPay =>
              _PaymentForm(controller: controller),
            BillStatus.none || BillStatus.due => const Text(
              'Iuran bisa dibayar setelah rumah kamu dicek admin.',
            ),
          },
        ),
      ],
    );
  }
}

class _PaymentForm extends StatelessWidget {
  const _PaymentForm({required this.controller});

  final ResidentController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = formatRupiah(controller.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: staggered([
        Text('Untuk berapa lama?', style: text.titleMedium),
        for (final weeks in ResidentController.planOptions)
          _OptionTile(
            title: '$weeks minggu',
            trailing: formatRupiah(controller.priceFor(weeks)),
            selected: controller.planWeeks == weeks,
            onTap: () => controller.selectPlan(weeks),
          ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Total', style: text.titleMedium),
            AnimatedNumber(
              controller.total,
              format: formatRupiah,
              style: text.headlineLarge,
            ),
          ],
        ),
        FilledButton(
          onPressed: controller.isBusy
              ? null
              : () => runAction(context, controller.payCash),
          child: Text('Bayar tunai $total'),
        ),
        Text(
          'Bayar langsung ke pengurus RT. '
          'QRIS dan transfer belum tersedia.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: AppColors.muted),
        ),
      ]),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.selected,
    required this.onTap,
    required this.trailing,
  });

  final String title;
  final String trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: selected ? AppColors.yellow : Colors.white),
        duration: const Duration(milliseconds: 200),
        builder: (_, color, child) => Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? AppColors.ink : AppColors.line,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(trailing, style: text.titleMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentResult extends StatelessWidget {
  const _PaymentResult({required this.controller});

  final ResidentController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = formatRupiah(controller.waitingAmount);
    final isPaid = controller.billStatus == BillStatus.paid;
    return Column(
      key: ValueKey(isPaid),
      spacing: 14,
      children: staggered([
        const SizedBox(height: 60),
        Entrance.pop(child: Illustration.binGreen.image(height: 130)),
        Text(
          isPaid ? 'Iuran sudah lunas' : 'Tinggal bayar ke pengurus',
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        Text(
          isPaid
              ? 'Berlaku sampai ${formatDate(controller.paidUntil)}.'
              : 'Serahkan $total ke pengurus RT. '
                    'Status berubah setelah dikonfirmasi.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 30),
        FilledButton(
          onPressed: () => controller.openTab(HomeTab.home),
          child: const Text('Kembali ke beranda'),
        ),
      ]),
    );
  }
}
