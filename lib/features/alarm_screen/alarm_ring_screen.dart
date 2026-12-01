import 'dart:async';
import 'dart:math' as math;

import 'package:alarm/alarm.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/living_sky.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models/prayer.dart';
import '../../data/models/settings.dart';
import '../../services/alarm_service.dart';
import '../../services/system_channel.dart';
import '../../state/app_state.dart';

/// Full-screen alarm over the lock screen. Never shows ads.
class AlarmRingScreen extends StatefulWidget {
  const AlarmRingScreen({super.key, required this.alarm});
  final AlarmSettings alarm;

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> with SingleTickerProviderStateMixin {
  late final Timer _clock;
  late final AnimationController _hold =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..addStatusListener(_onHold);
  final _answer = TextEditingController();
  final _rnd = math.Random();
  late int _a = 3 + _rnd.nextInt(20), _b = 3 + _rnd.nextInt(20);
  bool _wrong = false;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    SystemChannel.showWhenLocked(true);
    SystemChannel.keepScreenOn(true);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _hold.dispose();
    _answer.dispose();
    SystemChannel.showWhenLocked(false);
    SystemChannel.keepScreenOn(false);
    super.dispose();
  }

  void _onHold(AnimationStatus s) {
    if (s == AnimationStatus.completed) _stop();
  }

  Future<void> _stop() async {
    if (_stopped) return;
    _stopped = true;
    HapticFeedback.heavyImpact();
    await AlarmService.instance.stop(widget.alarm.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.alarmStopped)));
    Navigator.of(context).pop();
  }

  Future<void> _snooze() async {
    final ok = await AlarmService.instance.snooze(widget.alarm);
    if (ok && mounted) {
      _stopped = true;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final settings = context.watch<SettingsController>();
    final (prayer, snoozes) = AlarmPlanner.decode(widget.alarm.id);
    final isTest = widget.alarm.id == AlarmPlanner.testAlarmId || prayer == null;
    final p = prayer ?? Prayer.fajr;
    final cfg = PrayerX.alarmable.contains(p) ? settings.settings.alarmFor(p) : null;
    final canSnooze = (cfg?.snooze ?? true) && snoozes < AppConstants.maxSnoozes;
    final adhan = settings.timesFor(widget.alarm.dateTime).of(p);
    final now = DateTime.now();
    final white = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final challenge = settings.settings.stopChallenge;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: LivingSky(times: settings.timesFor(now), height: double.infinity, fixed: SkyKey.predawn)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  children: [
                    const SizedBox(height: Space.lg),
                    Text(isTest ? l.testAlarmTitle : l.alarmRingTitle(l.prayer(p)),
                        style: white.titleLarge, textAlign: TextAlign.center),
                    const SizedBox(height: Space.md),
                    Text(Fmt.time(now, context.lang), style: white.displayLarge?.copyWith(fontSize: 64)),
                    if (!isTest) Text(l.adhanAt(Fmt.time(adhan, context.lang)), style: white.titleMedium?.copyWith(color: Palette.goldSoft)),
                    const SizedBox(height: Space.lg),
                    if (p == Prayer.fajr && challenge != StopChallenge.dua) ...[
                      Text(
                        AdhkarRepository.wakeDua,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontFamily: TypeScale.quran, fontSize: 22, color: Colors.white, height: 1.9),
                      ),
                      Text(AdhkarRepository.wakeDuaSource.of(context.lang), style: white.bodySmall?.copyWith(color: Colors.white60)),
                    ],
                    if (p != Prayer.fajr) ...[
                      const Text(
                        '﴿${PrayerAyah.text}﴾',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: TypeScale.quran, fontSize: 24, color: Colors.white, height: 2),
                      ),
                      Text(PrayerAyah.source.of(context.lang), style: white.bodySmall?.copyWith(color: Palette.goldSoft)),
                    ],
                    const Spacer(),
                    _stopControl(context, challenge, white),
                    const SizedBox(height: Space.md),
                    if (canSnooze && !isTest)
                      TextButton.icon(
                        onPressed: _snooze,
                        icon: const Icon(Icons.snooze, color: Colors.white70),
                        label: Text(l.snoozeBtn('${AppConstants.maxSnoozes - snoozes}'), style: const TextStyle(color: Colors.white70)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stopControl(BuildContext context, StopChallenge challenge, TextTheme white) {
    final l = context.l;
    switch (challenge) {
      case StopChallenge.none:
        return GoldButton(label: l.stopAlarm, icon: Icons.alarm_off, onPressed: _stop);
      case StopChallenge.hold:
        return GestureDetector(
          onTapDown: (_) => _hold.forward(),
          onTapUp: (_) => _hold.reverse(),
          onTapCancel: () => _hold.reverse(),
          child: Semantics(
            button: true,
            label: l.holdToStop,
            onTap: _stop,
            child: ProgressRingHold(controller: _hold, label: l.holdToStop),
          ),
        );
      case StopChallenge.dua:
        return _DuaChallenge(onDone: _stop);
      case StopChallenge.math:
        return Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(l.solveToStop('$_a', '$_b'), style: white.headlineMedium),
            ),
            const SizedBox(height: Space.sm),
            SizedBox(
              width: 180,
              child: TextField(
                controller: _answer,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: white.headlineSmall,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white12,
                  errorText: _wrong ? l.wrongAnswer : null,
                  border: OutlineInputBorder(borderRadius: Radii.chip),
                ),
                onSubmitted: (_) => _checkMath(),
              ),
            ),
            const SizedBox(height: Space.sm),
            GoldButton(label: l.stopAlarm, expanded: false, onPressed: _checkMath),
          ],
        );
    }
  }

  void _checkMath() {
    if (int.tryParse(_answer.text.trim()) == _a + _b) {
      _stop();
    } else {
      HapticFeedback.vibrate();
      setState(() {
        _wrong = true;
        _a = 3 + _rnd.nextInt(20);
        _b = 3 + _rnd.nextInt(20);
        _answer.clear();
      });
    }
  }
}

class ProgressRingHold extends StatelessWidget {
  const ProgressRingHold({super.key, required this.controller, required this.label});
  final AnimationController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Column(
        children: [
          SizedBox.square(
            dimension: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: controller.value,
                    strokeWidth: 9,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Palette.gold),
                  ),
                ),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Palette.goldSoft, Palette.gold, Palette.sunrise]),
                  ),
                  child: const Icon(Icons.alarm_off_rounded, size: 44, color: Palette.navy),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}


/// Anti-oversleep: tap the phrases of the waking dua in the right order.
class _DuaChallenge extends StatefulWidget {
  const _DuaChallenge({required this.onDone});
  final VoidCallback onDone;

  @override
  State<_DuaChallenge> createState() => _DuaChallengeState();
}

class _DuaChallengeState extends State<_DuaChallenge> {
  final _phrases = AdhkarRepository.wakeDuaPhrases;
  late final List<int> _order = List.generate(_phrases.length, (i) => i)..shuffle(math.Random());
  int _next = 0;
  int? _wrong;

  void _tap(int i) {
    if (i == _next) {
      HapticFeedback.selectionClick();
      setState(() {
        _next++;
        _wrong = null;
      });
      if (_next == _phrases.length) {
        Future.delayed(const Duration(milliseconds: 450), widget.onDone);
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() => _wrong = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    const quran = TextStyle(fontFamily: TypeScale.quran, fontSize: 21, height: 1.6);
    return Column(
      children: [
        Text(l.duaChallengeHint, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: Space.sm),
        // the dua being assembled
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(Space.sm),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: Radii.card,
            border: Border.all(color: Palette.gold.withValues(alpha: 0.5)),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            textDirection: TextDirection.rtl,
            children: [
              for (var i = 0; i < _phrases.length; i++)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: i < _next ? 1 : 0.18,
                  child: Text(_phrases[i], style: quran.copyWith(color: i < _next ? Palette.goldSoft : Colors.white)),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final i in _order)
              AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: i < _next ? 0.0 : 1,
                child: GestureDetector(
                  onTap: i < _next ? null : () => _tap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                    decoration: BoxDecoration(
                      gradient: _wrong == i ? null : Palette.goldGradient,
                      color: _wrong == i ? Palette.rose : null,
                      borderRadius: Radii.pill,
                      boxShadow: Elev.glow(Palette.gold, 0.25),
                    ),
                    child: Text(_phrases[i], textDirection: TextDirection.rtl, style: quran.copyWith(color: Palette.navy)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
