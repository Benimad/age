import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartage/core/constants.dart';
import 'package:smartage/core/demo_data.dart';
import 'package:smartage/providers/theme_provider.dart';
import 'package:smartage/routes/app_router.dart';
import 'package:smartage/services/ad_service.dart';
import 'package:smartage/services/hive_service.dart';
import 'package:smartage/services/notification_service.dart';
import 'package:smartage/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge rendering with a transparent status bar
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Initialize services — never let an optional service block startup
  await HiveService.init();
  try {
    await NotificationService.init();
  } catch (_) {}
  try {
    await AdService.init();
  } catch (_) {}
  await DemoData.seedIfEnabled();

  runApp(
    const ProviderScope(
      child: SmartAgeApp(),
    ),
  );
}

class SmartAgeApp extends ConsumerWidget {
  const SmartAgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: appRouter,
    );
  }
}