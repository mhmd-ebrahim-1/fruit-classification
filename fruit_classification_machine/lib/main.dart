import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/live_camera/controller/live_camera_controller.dart';
import 'screens/control_panel/controller/control_panel_controller.dart';
import 'screens/settings/controller/settings_controller.dart';
import 'screens/settings/controller/theme_controller.dart';
import 'screens/statistics/controller/statistics_controller.dart';
import 'screens/dashboard/controller/dashboard_controller.dart';
import 'services/settings_service.dart';
import 'screens/live_camera/live_camera_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/control_panel/control_panel_screen.dart';
import 'screens/statistics/statistics_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() async {
  // Initialize Flutter binding first
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize settings service before running app
  final settingsService = SettingsService();
  await settingsService.init();

  runApp(const FruitClassificationApp());
}

class FruitClassificationApp extends StatelessWidget {
  const FruitClassificationApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkTextTheme = ThemeData.dark(useMaterial3: true).textTheme;
    final lightTextTheme = ThemeData.light(useMaterial3: true).textTheme;

    return ChangeNotifierProvider<ThemeController>(
      create: (context) {
        final controller = ThemeController();
        controller.init();
        return controller;
      },
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) => MaterialApp(
          title: 'Fruit Classification',
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF059669),  // Healthy Green
              secondary: Color(0xFFDC2626),  // Rotten Red
              tertiary: Color(0xFF0284C7),
              surface: Color(0xFFF8FAFC),
              onSurface: Color(0xFF0F172A),
            ),
            scaffoldBackgroundColor: const Color(0xFFF4F8FF),
            textTheme: lightTextTheme.copyWith(
              headlineSmall: lightTextTheme.headlineSmall?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
              titleLarge: lightTextTheme.titleLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              bodyMedium: lightTextTheme.bodyMedium?.copyWith(
                color: const Color(0xFF334155),
                height: 1.3,
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF059669),
              elevation: 0,
              scrolledUnderElevation: 0,
              foregroundColor: Colors.white,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFFFAFAFA),
              indicatorColor: const Color(0xFFD1FAE5),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final isSelected = states.contains(WidgetState.selected);
                return TextStyle(
                  color: isSelected
                      ? const Color(0xFF059669)
                      : const Color(0xFF64748B),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                );
              }),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                iconColor: Colors.white,
                elevation: 2,
                shadowColor: const Color(0xFF059669).withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                foregroundColor: Colors.white,
                iconColor: Colors.white,
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF10B981),  // Healthy Green (Lighter for dark mode)
              secondary: Color(0xFFF87171),  // Rotten Red (Lighter for dark mode)
              tertiary: Color(0xFF38BDF8),
              surface: Color(0xFF121A2B),
              onSurface: Color(0xFFE2E8F0),
            ),
            scaffoldBackgroundColor: const Color(0xFF070D19),
            textTheme: darkTextTheme.copyWith(
              headlineSmall: darkTextTheme.headlineSmall?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
              titleLarge: darkTextTheme.titleLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              bodyMedium: darkTextTheme.bodyMedium?.copyWith(
                color: const Color(0xFFD1D5DB),
                height: 1.3,
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E293B),
              elevation: 0,
              scrolledUnderElevation: 0,
              foregroundColor: Color(0xFF10B981),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF1E293B),
              indicatorColor: const Color(0xFF10B98140),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final isSelected = states.contains(WidgetState.selected);
                return TextStyle(
                  color: isSelected
                      ? const Color(0xFF10B981)
                      : const Color(0xFF94A3B8),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                );
              }),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                iconColor: Colors.white,
                elevation: 2,
                shadowColor: const Color(0xFF10B981).withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                foregroundColor: Colors.white,
                iconColor: Colors.white,
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          themeMode: themeController.themeMode,
          home: MultiProvider(
            providers: [
              // Settings Controller
              ChangeNotifierProvider<SettingsController>(
                create: (context) => SettingsController(),
              ),
              // Control Panel Controller
              ChangeNotifierProvider<ControlPanelController>(
                create: (context) => ControlPanelController(),
              ),
              // Statistics Controller
              ChangeNotifierProvider<StatisticsController>(
                create: (context) => StatisticsController(),
              ),
              // Dashboard Controller
              ChangeNotifierProvider<DashboardController>(
                create: (context) => DashboardController(),
              ),
              // Live Camera Controller
              ChangeNotifierProvider<LiveCameraController>(
                create: (context) => LiveCameraController(),
              ),
            ],
            child: const HomePage(),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const List<String> _titles = [
    'Live Camera',
    'Dashboard',
    'Machine Control',
    'Statistics',
    'Settings',
  ];

  static const List<String> _subtitles = [
    'Realtime fruit stream and status',
    'At-a-glance machine overview',
    'Speed and threshold controls',
    'Logs and quality metrics',
    'Connection and app preferences',
  ];

  @override
  Widget build(BuildContext context) {
    // List of screens corresponding to navigation items
    final List<Widget> screens = const [
      LiveCameraScreen(),
      DashboardScreen(),
      ControlPanelScreen(),
      StatisticsScreen(),
      SettingsScreen(),
    ];

    final isCameraTab = _currentIndex == 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pageBackground = isDark
        ? const [Color(0xFF0D1424), Color(0xFF070D19), Color(0xFF111827)]
        : const [Color(0xFFF0F9FF), Color(0xFFEFF6FF), Color(0xFFF8FAFC)];
    final headerOverlay = isDark
        ? const [Color(0x1A2DD4BF), Color(0x12FB923C)]
        : const [Color(0x220D9488), Color(0x22FB923C)];
    final headerBorder = isDark
        ? const Color(0xFF2A3754)
        : const Color(0xFFBFD7F2);
    final subtitleColor = isDark
        ? Colors.blueGrey[200]!
        : const Color(0xFF475569);
    final navShellColor = isDark
        ? const Color(0xD9162237)
        : const Color(0xEEF8FAFF);
    final navBorderColor = isDark
        ? const Color(0xFF2A3754)
        : const Color(0xFFD1E5FF);
    final navShadow = isDark
        ? const Color(0x4A030712)
        : const Color(0x240F172A);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: pageBackground,
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, isCameraTab ? 8 : 10, 16, 10),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: isCameraTab ? 10 : 14,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: headerOverlay,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: headerBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _titles[_currentIndex],
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      if (!isCameraTab)
                        Text(
                          _subtitles[_currentIndex],
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: IndexedStack(index: _currentIndex, children: screens),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        decoration: BoxDecoration(
          color: navShellColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: navBorderColor),
          boxShadow: [
            BoxShadow(
              color: navShadow,
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          height: 74,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.videocam), label: 'Camera'),
            NavigationDestination(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(icon: Icon(Icons.tune), label: 'Control'),
            NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: 'Statistics',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
