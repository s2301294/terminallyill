import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/connection.dart';
import 'providers/connections_provider.dart';
import 'screens/connection_list_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ConnectionsProvider(),
      child: TerminallyIllApp(),
    ),
  );
}

class TerminallyIllApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Terminus Clone',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: ConnectionListScreen(),
    );
  }
}
