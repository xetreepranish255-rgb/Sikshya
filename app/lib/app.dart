import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'features/auth/welcome_screen.dart';
import 'features/home/role_home.dart';

class ShikshaSetuApp extends StatelessWidget {
  const ShikshaSetuApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: state,
      child: Builder(
        builder: (context) {
          final app = AppScope.of(context);
          final session = app.session;
          return MaterialApp(
            title: 'शिक्षा सेतु',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            locale: Locale(app.isNepali ? 'ne' : 'en'),
            supportedLocales: const [Locale('ne'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: session == null
                ? const WelcomeScreen()
                : RoleHome(key: ValueKey(session.userId), session: session),
          );
        },
      ),
    );
  }
}
