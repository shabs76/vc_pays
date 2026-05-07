import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/localization/app_localizations.dart';
import 'package:walls_schedules_pay/src/constants/screen_routes.dart';
import 'package:walls_schedules_pay/src/main_screen.dart';
import 'package:walls_schedules_pay/src/screens/auth/login.dart';
import 'package:walls_schedules_pay/src/screens/splash/splash_screen.dart';
import 'package:walls_schedules_pay/src/screens/starter/starter_screen.dart';
// import 'package:walls_schedules_pay/src/theme/dark_theme.dart';
import 'package:walls_schedules_pay/src/theme/light_theme.dart';

GlobalKey<NavigatorState> ourNavigatorKey = GlobalKey<NavigatorState>();

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: ourNavigatorKey,
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'app',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale("en"),
      onGenerateTitle:
          (BuildContext context) => AppLocalizations.of(context)!.appTitle,
      theme: lightTheme,
      darkTheme: lightTheme,
      themeMode: ThemeMode.system,
      onGenerateRoute: (RouteSettings routeSettings) {
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (BuildContext context) {
            switch (routeSettings.name) {
              case WallsScreenRoutes.login:
                return const LoginScreen();
              case WallsScreenRoutes.mainScreen:
                return const MainScreen();
              case WallsScreenRoutes.starter:
                return const StarterScreen();
              default:
                return const SplashScreen();
            }
          },
        );
      },
    );
  }
}
