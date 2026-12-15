import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/csv_export.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/export_csv_view_model.dart';

Future<void> showExportCsvSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const ExportCsvSheet(),
  );
}

class ExportCsvSheet extends ConsumerWidget {
  const ExportCsvSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ui = ref.watch(exportCsvViewModelProvider);
    final vm = ref.read(exportCsvViewModelProvider.notifier);
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    ref.listen(exportCsvViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }
    });

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.exportCsv,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.exportCsvHelp,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<ExportPeriodKind>(
            segments: [
              ButtonSegment(
                value: ExportPeriodKind.month,
                label: Text(l10n.exportMonth),
                icon: const Icon(Icons.calendar_view_month_outlined),
              ),
              ButtonSegment(
                value: ExportPeriodKind.year,
                label: Text(l10n.exportYear),
                icon: const Icon(Icons.calendar_today_outlined),
              ),
            ],
            selected: {ui.kind},
            onSelectionChanged: (values) => vm.setKind(values.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                tooltip: l10n.previousMonth,
                onPressed: vm.previousPeriod,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  vm.periodLabel(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.nextMonth,
                onPressed: vm.nextPeriod,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: ui.isExporting
                ? null
                : () async {
                    final ok = await vm.export();
                    if (ok && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
            icon: ui.isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
            label: Text(l10n.exportDownload),
          ),
        ],
      ),
    );
  }
}
