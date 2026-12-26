import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/notifications/reminder_scheduler.dart';
import 'data/widgets/left_to_spend_widget.dart';
import 'di/providers.dart';
import 'features/lock/view_model/app_lock_view_model.dart';
import 'features/premium/view_model/premium_view_model.dart';
import 'features/spend/view_model/spend_transactions_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LeftToSpendWidgetSync.ensureConfigured();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const _Bootstrap(child: BudgetApp()),
    ),
  );
}

class _Bootstrap extends ConsumerStatefulWidget {
  const _Bootstrap({required this.child});

  final Widget child;

  @override
  ConsumerState<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends ConsumerState<_Bootstrap>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final scheduler = ref.read(reminderSchedulerProvider);
      await scheduler.initialize();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Use paused (not inactive) so biometric prompts don't re-lock mid-unlock.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      ref.read(appLockViewModelProvider.notifier).lockIfNeeded();
    }
    if (state == AppLifecycleState.resumed) {
      ref.read(reminderSchedulerProvider).rescheduleAll();
      unawaited(
        ref.read(spendTransactionsControllerProvider.notifier).syncOutbox(),
      );
      unawaited(
        ref.read(premiumViewModelProvider.notifier).refreshEntitlement(),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
