import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/demo_seed.dart';
import 'data/prefs_store.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Cairo font'], await rootBundle.loadString('assets/licenses/OFL-Cairo.txt'));
    yield LicenseEntryWithLineBreaks(['Amiri Quran font'], await rootBundle.loadString('assets/licenses/OFL-AmiriQuran.txt'));
    yield const LicenseEntryWithLineBreaks(['Tanzil Quran text'], 'Tanzil Quran Text (Uthmani). Copyright (C) 2007-2026 Tanzil Project. License: Creative Commons Attribution 3.0. Verbatim copy, changing it is not allowed. https://tanzil.net');
  });
  final store = await PrefsStore.open();
  await DemoSeed.apply(store); // no-op unless built with DEMO_DATA=true
  try {
    await Alarm.init(showDebugLogs: false);
  } catch (_) {}
  await NotificationService.instance.init();
  runApp(RijalApp(store: store));
}
