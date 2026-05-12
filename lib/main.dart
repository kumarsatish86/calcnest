import 'package:flutter/material.dart';
import 'package:calcnest/screens/calculator_tab.dart';
import 'package:calcnest/screens/scientific_tab.dart';
import 'package:calcnest/screens/finance_tab.dart';
import 'package:calcnest/screens/converters_tab.dart';
import 'package:calcnest/screens/settings_screen.dart';
import 'package:calcnest/services/monetization_service.dart';
import 'package:calcnest/services/theme_service.dart';
import 'package:calcnest/banner_ad_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MonetizationService().init();
  await ThemeService().loadTheme();
  runApp(const CalcNestApp());
}

class CalcNestApp extends StatelessWidget {
  const CalcNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService().themeMode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'CalcNest',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.grey[50],
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              selectedItemColor: Colors.blue,
              unselectedItemColor: Colors.grey,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            // scaffoldBackgroundColor: Colors.grey[900], // Default is fine for M3
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900],
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.grey[900],
              selectedItemColor: Colors.blue[200], // Lighter blue for dark mode
              unselectedItemColor: Colors.grey[400],
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
            ),
          ),
          home: const MainScreen(),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  // bool _isPremium = false; // Mock premium state - Removed

  @override
  void initState() {
    super.initState();
    // _isPremium = MonetizationService().isPremium; // Removed
  }

  final List<Widget> _tabs = [
    const CalculatorTab(),
    const ScientificTab(),
    const FinanceTab(),
    const ConvertersTab(),
  ];

  final List<String> _titles = [
    'Standard Calculator',
    'Scientific Calculator',
    'Finance Tools',
    'Unit Converters',
  ];

  void _onTabTapped(int index) {
      if (index == 4) { // Settings Code
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        return;
      }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
            PopupMenuButton<int>(
              icon: const Icon(Icons.menu), // Top Menu
              onSelected: _onTabTapped,
              itemBuilder: (context) => [
                const PopupMenuItem(value: 0, child: Text('Standard Calculator')),
                const PopupMenuItem(value: 1, child: Text('Scientific Calculator')),
                const PopupMenuItem(value: 2, child: Text('Finance Tools')),
                const PopupMenuItem(value: 3, child: Text('Unit Converters')),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 4, child: Text('Settings')),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: _tabs,
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science),
            label: 'Scientific',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Finance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_vert),
            label: 'Converters',
          ),
        ],
      ),
    );
  }
}
