import 'package:cofigril_app/provider/theme_mode_provider.dart';
import 'package:cofigril_app/router/app_router.dart';
import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/services/session_service.dart';
import 'package:cofigril_app/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!const bool.fromEnvironment('dart.library.js')) {
    await dotenv.load();
  }

  if (kIsWeb) {
    usePathUrlStrategy();
  }
  if (!kIsWeb) {
    await dotenv.load(fileName: ".env");
  }

  // Dirección de la API guardada en el dispositivo (si la hay)
  await ApiConfig.load();

  // Iniciar el monitor de inactividad (30 min por defecto)
  SessionService.instance.startInactivityTimer();

  runApp(const ProviderScope(child: MyApp()));
}

const _seedColor = Color(0xFFEFB810);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return ToastificationWrapper(
      config: ToastificationConfig(alignment: Alignment.topRight),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(seedColor: _seedColor),
        darkTheme: AppTheme.dark(seedColor: _seedColor),
        themeMode: themeMode,
        title: 'COFIGRIL',
        routerConfig: appRouter,

        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final width = mq.size.width;
          final bool isSmallDesktop = width >= 1100 && width <= 1500;
          final double scale = isSmallDesktop ? 0.75 : 1.0;

          return MediaQuery(
            data: mq.copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          );
        },
      ),
    );
  }
}
