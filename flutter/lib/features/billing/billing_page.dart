import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';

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
          child: controller.billStatus == BillStatus.due
              ? _PaymentForm(controller: controller)
              : _PaymentResult(controller: controller),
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
      children: [
        Text('Untuk berapa lama?', style: text.titleMedium),
        for (final weeks in ResidentController.planOptions)
          _OptionTile(
            title: '$weeks minggu',
            trailing: formatRupiah(controller.priceFor(weeks)),
            selected: controller.planWeeks == weeks,
            onTap: () => controller.selectPlan(weeks),
          ),
        const SizedBox(height: 6),
        Text('Bayar lewat', style: text.titleMedium),
        for (final method in PaymentMethod.values)
          _OptionTile(
            title: method.label,
            subtitle: method.description,
            selected: controller.method == method,
            onTap: () => controller.selectMethod(method),
          ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Total', style: text.titleMedium),
            Text(total, style: text.headlineLarge),
          ],
        ),
        FilledButton(onPressed: controller.pay, child: Text('Bayar $total')),
        Text(
          'Mode contoh: tidak ada uang yang ditarik.',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.yellow : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.ink : AppColors.line,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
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
                        if (subtitle != null) Text(subtitle!),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    Text(trailing!, style: text.titleMedium),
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
    final total = formatRupiah(controller.total);
    final isPaid = controller.billStatus == BillStatus.paid;
    return Column(
      spacing: 14,
      children: [
        const SizedBox(height: 60),
        Illustration.binGreen.image(height: 130),
        Text(
          isPaid ? 'Iuran sudah lunas' : 'Tinggal bayar ke pengurus',
          textAlign: TextAlign.center,
          style: text.headlineLarge,
        ),
        Text(
          isPaid
              ? 'Pembayaran $total diterima. '
                    'Berlaku sampai ${formatDate(controller.paidUntil)}.'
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
      ],
    );
  }
}
