import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/view_model/settings_view_model.dart';

class MoneyText extends ConsumerWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.color,
  });

  final double amount;
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatted = ref.watch(settingsViewModelProvider).money(amount);
    return Text(
      formatted,
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: color,
      ),
    );
  }
}
