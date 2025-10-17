import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/config/environment.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'services/api_service.dart';
import 'services/battleship_realtime_service.dart';
import 'services/game_result_sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 🌍 Initialize EasyLocalization FIRST
  await EasyLocalization.ensureInitialized();
  
  // 🌐 Log ngrok connection info
  Environment.logConnectionInfo();
  Environment.printSetupInstructions();
  
  // ✅ Validate environment configuration
  if (!Environment.isValidConfiguration) {
    print('❌ INVALID ENVIRONMENT CONFIGURATION!');
    print('   - Check ngrokUrl format in environment.dart');
    print('   - Ensure no :0 port in URLs');
  } else {
    print('✅ Environment configuration is valid');
  }
  
  // Initialize API Service
  ApiService().initialize();
  
  // 🧪 Test SignalR connection configuration
  await BattleshipRealtimeService.testConnection();
  
  // ✅ Initialize Settings & Audio
  final settingsProvider = SettingsProvider();
  await settingsProvider.initialize();
  
  // ✅ NEW: Auto-sync pending game results on app start
  await GameResultSyncService().syncOnAppStart();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),  // 🇺🇸 English
        Locale('vi'),  // 🇻🇳 Vietnamese
        Locale('ja'),  // 🇯🇵 Japanese
        Locale('ko'),  // 🇰🇷 Korean
        Locale('zh'),  // 🇨🇳 Chinese
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: Locale(settingsProvider.settings.language),
      child: MyApp(settingsProvider: settingsProvider),
    ),
  );
}

class MyApp extends StatelessWidget {
  final SettingsProvider settingsProvider; // ✅ Added
  
  const MyApp({super.key, required this.settingsProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            title: 'Game Platform',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: AppRouter.router(context),
            // 🌍 Localization delegates
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
          );
        },
      ),
    );
  }
}
