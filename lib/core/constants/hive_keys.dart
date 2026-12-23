/// Constants for Hive box names and keys used across Koru.
///
/// Hive è usato per KV settings veloci e reattivi (config UI-state, onboarding
/// flags, quick toggles). Dati relazionali e analytics vanno su Drift.
class HiveKeys {
  const HiveKeys._();

  // ─── Box names ─────────────────────────────────────────────────────────────
  static const String settingsBox = 'koru_settings';
  static const String onboardingBox = 'koru_onboarding';
  static const String uiStateBox = 'koru_ui_state';
  static const String cacheBox = 'koru_cache';
  static const String hiddenAppsBox = 'koru_hidden_apps';

  // ─── settings box keys ─────────────────────────────────────────────────────
  static const String strictModeEnabled = 'STRICT_MODE_ENABLED';
  static const String monochromeEnabled = 'MONOCHROME_ENABLED';
  static const String localeCode = 'LOCALE_CODE';

  /// Durata minima, in secondi, del countdown dell'overlay di blocco. È un
  /// pavimento globale: il native lo alza sopra il countdown per-app e sopra
  /// l'override della frizione progressiva, mai sotto. Assente ⇒
  /// `kOverlayCountdownDefaultSeconds`.
  static const String overlayCountdownSeconds = 'OVERLAY_COUNTDOWN_SECONDS';

  /// Livello della sfida di sblocco richiesta per DISATTIVARE una protezione
  /// (`UnlockChallengeLevel.storageValue`: `off`/`gentle`/`standard`/
  /// `stubborn`). Assente o non riconosciuto ⇒ `off`.
  static const String unlockChallengeLevel = 'UNLOCK_CHALLENGE_LEVEL';

  // ─── onboarding box keys ───────────────────────────────────────────────────
  static const String isOnboardingPassed = 'IS_ONBOARDING_PASSED';

  // ─── ui_state box keys ─────────────────────────────────────────────────────
  static const String activeFontId = 'ACTIVE_FONT_ID';
  /// Package scelto dall'utente per shortcut sinistro del launcher (default: dialer).
  static const String launcherLeftShortcut = 'LAUNCHER_LEFT_SHORTCUT';
  /// Package scelto per shortcut destro del launcher (default: camera).
  static const String launcherRightShortcut = 'LAUNCHER_RIGHT_SHORTCUT';
  /// Azione swipe LATERALE del launcher (formato serializzato
  /// `LauncherSwipeAction`). Lo swipe verso l'alto è una gesture fissa su
  /// "All apps" e NON è persistito.
  /// Swipe verso sinistra — default: nessuna azione.
  static const String launcherSwipeLeft = 'LAUNCHER_SWIPE_LEFT';
  /// Swipe verso destra — default: nessuna azione.
  static const String launcherSwipeRight = 'LAUNCHER_SWIPE_RIGHT';

  // ─── cache box keys ────────────────────────────────────────────────────────

  /// Inventario app (JSON: lista `{packageName, label}`) dell'ultimo fetch
  /// nativo riuscito. Fallback per il drawer al cold start (stale-while-
  /// revalidate da disco) finché `getInstalledApps` non ri-scansiona.
  static const String appInventoryCache = 'APP_INVENTORY_CACHE';

  // ─── hidden_apps box keys ──────────────────────────────────────────────────
  /// `Set<String>` di package nascosti dal drawer (feature Phase 2 da MP).
  static const String hiddenApps = 'HIDDEN_APPS';
  static const String renamedApps = 'RENAMED_APPS';
}
