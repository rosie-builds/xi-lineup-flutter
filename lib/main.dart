import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/teams_screen.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const XIApp());
}

class XIApp extends StatefulWidget {
  const XIApp({super.key, this.store});

  final TeamStore? store;

  @override
  State<XIApp> createState() => _XIAppState();
}

class _XIAppState extends State<XIApp> {
  late final AppState _app = AppState(widget.store ?? createStore());

  @override
  void initState() {
    super.initState();
    _app.init();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _app,
      child: Builder(
        builder: (context) {
          final app = AppScope.of(context);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: app.l.appTitle,
            theme: buildTheme(),
            locale: Locale(app.isAr ? 'ar' : 'en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: app.ready ? const TeamsScreen() : const _Splash(),
          );
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: XI.bg,
      body: Center(
        child: Text(
          'XI',
          style: TextStyle(fontFamily: 'Anton', fontSize: 64, color: XI.accent),
        ),
      ),
    );
  }
}
