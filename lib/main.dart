import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/connections_provider.dart';
import 'screens/home_screen.dart'; // This must point to the new tab manager screen

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ConnectionsProvider(),
      child: MaterialApp(
        title: 'TerminallyIll',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: Colors.indigo,
            brightness: Brightness.dark,
          ).copyWith(secondary: Colors.cyanAccent),
        ),
        home: HomeScreen(), // The app now starts with your tabbed screen
      ),
    );
  }
}
