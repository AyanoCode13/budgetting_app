import '../../../l10n/app_localizations.dart';

String localizePremiumMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'function_not_configured' => l10n.premiumFunctionNotConfigured,
    'checkout_opened' => l10n.premiumCheckoutOpened,
    'portal_opened' => l10n.premiumPortalOpened,
    'checkout_open_failed' => l10n.premiumCheckoutOpenFailed,
    'connect_opened' => l10n.bankConnectOpened,
    'sync_done' => l10n.bankSyncDone,
    'confirmed' => l10n.transactionConfirmed,
    'ignored' => l10n.transactionIgnored,
    'credit_stays_in_inbox' => l10n.bankCreditStaysInInbox,
    'pick_category' => l10n.pickCategoryToConfirm,
    _ => l10n.errorGeneric(code),
  };
}
