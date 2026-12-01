import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rijal_alfajr/app.dart';
import 'package:rijal_alfajr/data/models/settings.dart';
import 'package:rijal_alfajr/data/prefs_store.dart';
import 'package:rijal_alfajr/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home renders hero, Fajr check-in and today\'s prayers', (tester) async {
    SettingsController.platformEnabled = false;
    final settings = AppSettings(
      onboardingDone: true,
      location: const SavedPlace(lat: 30.0444, lng: 31.2357, name: 'Cairo'),
    );
    SharedPreferences.setMockInitialValues({'settings_v1': jsonEncode(settings.toJson())});
    final store = await PrefsStore.open();

    await tester.binding.setSurfaceSize(const Size(420, 900));
    await tester.pumpWidget(RijalApp(store: store));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('سجّل صلاة الفجر'), findsOneWidget);
    expect(find.text('حملة رجال الفجر'), findsOneWidget);
    expect(find.text('الصلاة القادمة'), findsOneWidget);
    expect(find.text('الفجر'), findsWidgets);
    expect(find.text('Cairo'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);

    // Dispose the tree so periodic timers are cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });
}
