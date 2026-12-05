import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/adhkar_screen.dart';
import 'screens/daily_dashboard_screen.dart';
import 'screens/islamic_tools_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tasbih_screen.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/islamic_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(ChouaibTasbihApp(appState: appState));
}

class ChouaibTasbihApp extends StatelessWidget {
  final AppState appState;
  const ChouaibTasbihApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: appState,
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final isAr = appState.lang == 'ar';
          return MaterialApp(
            title: 'CHOUAIB TASBIH',
            debugShowCheckedModeBanner: false,
            locale: Locale(appState.lang),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildTheme(
              isDark: appState.isDark,
              accentColor: Color(appState.accentColorValue),
            ),
            builder: (context, child) {
              return Directionality(
                textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              );
            },
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    TasbihScreen(),
    AdhkarScreen(),
    DailyDashboardScreen(),
    IslamicToolsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isAr = state.lang == 'ar';

    final titles = [
      'CHOUAIB TASBIH',
      isAr ? 'مكتبة الأذكار' : 'Adhkar Library',
      isAr ? 'مسبحتي اليومية' : 'DAILY TASBIH',
      isAr ? 'القبلة والأسماء' : 'Islamic Tools',
      isAr ? 'الإعدادات' : 'Settings',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.brightness_low,
                color: AppColors.goldPrimary, size: 22),
            const SizedBox(width: 8),
            Text(titles[_currentIndex]),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(state.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => state.toggleDark(!state.isDark),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fingerprint),
            label: isAr ? 'المسبحة' : 'Tasbih',
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_rounded),
            label: isAr ? 'الأذكار' : 'Adhkar',
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_rounded),
            label: isAr ? 'إنجازاتي' : 'Daily',
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_rounded),
            label: isAr ? 'القبلة' : 'Qibla',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_rounded),
            label: isAr ? 'الإعدادات' : 'Settings',
          ),
        ],
      ),
    );
  }
}
