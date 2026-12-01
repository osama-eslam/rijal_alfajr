import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/l10n.dart';
import 'core/theme/app_theme.dart';
import 'data/models/prayer.dart';
import 'data/prefs_store.dart';
import 'features/adhkar/adhkar_flow_screen.dart';
import 'features/alarm_screen/alarm_ring_screen.dart';
import 'features/home/app_shell.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/quran/wird_screen.dart';
import 'features/splash/intro_splash.dart';
import 'services/ads_service.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';

final GlobalKey<NavigatorState> rootNavigator = GlobalKey<NavigatorState>();

class RijalApp extends StatefulWidget {
  const RijalApp({super.key, required this.store});
  final PrefsStore store;

  @override
  State<RijalApp> createState() => _RijalAppState();
}

class _RijalAppState extends State<RijalApp> with WidgetsBindingObserver {
  late final SettingsController settings = SettingsController(widget.store);
  late final ProgressController progress = ProgressController(widget.store);
  late final QuranController quran = QuranController(widget.store);
  late final WirdController wird = WirdController(widget.store);
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _ringOpen = false;
  bool _introDone = !SettingsController.platformEnabled; // tests skip the intro

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AdsService.instance.appOpenedAt = DateTime.now();
    if (SettingsController.platformEnabled) {
      _subs.add(Alarm.ringStream.stream.listen(_onRing));
      _subs.add(NotificationService.instance.taps.stream.listen(_onPayload));
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        settings.scheduleAlarms();
        if (settings.settings.onboardingDone) AdsService.instance.start();
        final launch = NotificationService.instance.launchPayload;
        if (launch != null) _onPayload(launch);
        // An alarm may already be ringing when the app is opened from the full-screen intent.
        for (final a in await Alarm.getAlarms()) {
          if (await Alarm.isRinging(a.id)) {
            _onRing(a);
            break;
          }
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && SettingsController.platformEnabled) {
      settings.scheduleAlarms(); // re-schedule on every app open
      AdsService.instance.appOpenedAt = DateTime.now();
    }
  }

  void _onRing(AlarmSettings a) {
    if (_ringOpen) return;
    _ringOpen = true;
    rootNavigator.currentState
        ?.push(MaterialPageRoute<void>(builder: (_) => AlarmRingScreen(alarm: a), fullscreenDialog: true))
        .whenComplete(() => _ringOpen = false);
  }

  void _onPayload(String payload) {
    final nav = rootNavigator.currentState;
    if (nav == null || !settings.settings.onboardingDone) return;
    if (payload.startsWith('adhkar:')) {
      final name = payload.substring(7);
      final p = Prayer.values.firstWhere((e) => e.name == name, orElse: () => Prayer.fajr);
      nav.push(MaterialPageRoute<void>(builder: (_) => AdhkarFlowScreen.afterPrayer(prayer: p)));
    } else if (payload == 'wird') {
      nav.push(MaterialPageRoute<void>(builder: (_) => const WirdScreen()));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: progress),
        ChangeNotifierProvider.value(value: quran),
        ChangeNotifierProvider.value(value: wird),
      ],
      child: Consumer<SettingsController>(
        builder: (context, s, _) {
          final platform = MediaQuery.platformBrightnessOf(context);
          return MaterialApp(
            navigatorKey: rootNavigator,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (c) => c.l.appName,
            locale: Locale(s.settings.localeCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            theme: AppTheme.build(s.settings.theme, platform),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.6)),
                child: child!,
              );
            },
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 700),
              switchInCurve: Curves.easeOutCubic,
              child: !_introDone
                  ? IntroSplash(key: const ValueKey('intro'), onDone: () => setState(() => _introDone = true))
                  : s.settings.onboardingDone
                      ? const AppShell(key: ValueKey('shell'))
                      : const OnboardingScreen(key: ValueKey('onboarding')),
            ),
          );
        },
      ),
    );
  }
}
