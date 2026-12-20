import 'package:easy_localization/easy_localization.dart';
// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'core/di/injection.dart' as di;
import 'core/router/app_router.dart';
import 'core/services/upgrader/app_upgrader_service.dart';
import 'core/design_system/design_system.dart';
import 'core/constants/app_constants.dart';
import 'core/utils/responsive/responsive_layout.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = di.get<AppRouter>();
    final upgrader = di.appUpgraderService.upgrader;

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppDesignTheme.light,
      darkTheme: AppDesignTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter.router,
      debugShowCheckedModeBanner: false,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      localeListResolutionCallback: (locales, supportedLocales) {
        di.appLocaleState.current = context.locale;
        return context.locale;
      },
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: TextScaler.noScaling),
          child: ResponsiveScope(
            context: context,
            child: ForceUpgradeWrapper(
              upgrader: upgrader,
              navigatorKey: appRouter.navigatorKey,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
