import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'theme/besse_theme.dart';

class DrinkAlertApp extends StatefulWidget {
  const DrinkAlertApp({super.key, required this.state});
  final AppState state;

  @override
  State<DrinkAlertApp> createState() => _DrinkAlertAppState();
}

class _DrinkAlertAppState extends State<DrinkAlertApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Langue du téléphone changée pendant que l'appli tourne.
  @override
  void didChangeLocales(List<Locale>? locales) => widget.state.refreshLocale();

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Drink Alert',
          debugShowCheckedModeBanner: false,
          theme: BesseTheme.light(),
          darkTheme: BesseTheme.dark(),
          themeMode: ThemeMode.system,
          // Langue et pays résolus par l'état (pays du téléphone gardé
          // pour les formats : heure sur 12 h aux États-Unis…).
          locale: state.locale,
          supportedLocales: [
            state.locale,
            ...AppLocalizations.supportedLocales,
          ],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _Root(),
        ),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return state.hasProfile ? const _Shell() : const OnboardingScreen();
  }
}

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.show_chart), label: l10n.navTracking),
          NavigationDestination(
              icon: const Icon(Icons.person_outline), label: l10n.navProfile),
        ],
      ),
    );
  }
}
