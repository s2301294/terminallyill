import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/connections_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // We use your Peach color as the seed to generate a full palette
    final seedColor = Color(0xFFF6C492);

    return ChangeNotifierProvider(
      create: (context) => ConnectionsProvider(),
      child: MaterialApp(
        title: 'TerminallyIll',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        // Define the Material 3 Dark Theme
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: seedColor,
            brightness: Brightness.dark,
            // Pixel apps often use a slightly dark grey/blue surface, not pitch black
            surface: Color(0xFF141414),
          ),
          // Style the large scrolling headers
          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xFF141414),
            scrolledUnderElevation: 0, // No shadow when scrolling
          ),
          scaffoldBackgroundColor: Color(0xFF141414),
          // Style the new bottom navigation bar
          navigationBarTheme: NavigationBarThemeData(
            indicatorColor: seedColor.withOpacity(0.8),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          ),
        ),
        home: HomeScreen(),
      ),
    );
  }
}
