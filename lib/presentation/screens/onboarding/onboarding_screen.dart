import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/hive_keys.dart';
import '../../../core/constants/koru_colors.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../platform/permission_channel.dart';
import '../../widgets/permission_list.dart';
import 'pages/launcher_page.dart';
import 'pages/permissions_page.dart';
import 'pages/presets_page.dart';
import 'pages/welcome_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _permissionsPage = 1;
  static const _pages = [
    WelcomePage(),
    PermissionsPage(),
    PresetsPage(),
    LauncherPage(),
  ];

  bool get _isLast => _page == _pages.length - 1;

  Future<void> _next() async {
    if (_isLast) return _finish();
    if (_page == _permissionsPage && !await _acceptsMissingPermissions()) {
      return;
    }
    _goTo(_page + 1);
  }

  Future<void> _skip() async {
    // Prima di uscire da qui, chi non ha ancora passato i permessi deve sapere
    // che sta saltando proprio la parte che fa funzionare il blocco.
    if (_page <= _permissionsPage && !await _acceptsMissingPermissions()) {
      if (_page < _permissionsPage) _goTo(_permissionsPage);
      return;
    }
    await _finish();
  }

  void _goTo(int page) {
    if (!mounted) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// `true` se i permessi obbligatori ci sono tutti, o se l'utente sceglie di
  /// andare avanti lo stesso.
  Future<bool> _acceptsMissingPermissions() async {
    final KoruPermissionStatus status;
    try {
      status = await ref
          .read(platformChannelServiceProvider)
          .permission
          .checkAllPermissions();
    } catch (_) {
      return true; // Non sapere non è un motivo per trattenere qualcuno qui.
    }
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final missing = KoruPermission.mandatory.where((p) => !p.isGranted(status));
    if (missing.isEmpty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.onboardingMissingTitle),
            content: Text(
              l10n.onboardingMissingBody(
                missing.map((p) => p.title(l10n)).join(', '),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l10n.onboardingMissingContinue),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.onboardingMissingStay),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _finish() async {
    final hive = ref.read(hiveSettingsServiceProvider);
    await hive.put(HiveKeys.onboardingBox, HiveKeys.isOnboardingPassed, true);
    if (mounted) context.go(KoruRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    if (_page > 0)
                      IconButton(
                        tooltip: l10n.onboardingBack,
                        onPressed: () => _goTo(_page - 1),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    const Spacer(),
                    if (!_isLast)
                      TextButton(
                        onPressed: _skip,
                        child: Text(l10n.onboardingSkipForNow),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  // Niente swipe: scavalcherebbe l'avviso sui permessi.
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (p) => setState(() => _page = p),
                  children: _pages,
                ),
              ),
              _PageIndicator(current: _page, total: _pages.length),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _isLast ? l10n.onboardingEnterKoru : l10n.commonContinue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: active ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? KoruColors.primary : KoruColors.textSecondary,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
