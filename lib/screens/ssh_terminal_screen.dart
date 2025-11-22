import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';
import 'package:provider/provider.dart';

import '../models/connection.dart';
import '../providers/connections_provider.dart';
import '../utils/theme_store.dart'; // Import the new ThemeStore

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;
  final String sessionId;

  SSHTerminalScreen({required this.connection, required this.sessionId});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  final List<int> _fontSizes = [
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    14,
    16,
    18,
    20,
    22,
    24,
    28,
    32,
    40,
  ];

  void _disconnect() {
    Provider.of<ConnectionsProvider>(
      context,
      listen: false,
    ).disconnect(widget.sessionId);
    Navigator.of(context).pop();
  }

  void _setFontSize(int newSize) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    final currentConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );
    provider.updateConnectionFontSize(currentConnection.id, newSize);
  }

  // NEW: Set Theme
  void _setTheme(String themeName) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    final currentConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );
    provider.updateConnectionTheme(currentConnection.id, themeName);
  }

  void _showFontSizeDialog(int currentSize) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Select Font Size'),
          children: [
            Container(
              width: double.maxFinite,
              height: 400,
              child: ListView(
                shrinkWrap: true,
                children: _fontSizes.map((size) {
                  return SimpleDialogOption(
                    onPressed: () {
                      _setFontSize(size);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('$size pt', style: TextStyle(fontSize: 16)),
                          if (size == currentSize)
                            Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  // NEW: Show Theme Dialog
  void _showThemeDialog(String currentTheme) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Select Color Scheme'),
          children: [
            Container(
              width: double.maxFinite,
              height: 500, // Taller for the long list
              child: ListView(
                shrinkWrap: true,
                children: ThemeStore.themeNames.map((name) {
                  return SimpleDialogOption(
                    onPressed: () {
                      _setTheme(name);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(name, style: TextStyle(fontSize: 16)),
                          if (name == currentTheme)
                            Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConnectionsProvider>();
    final terminal = provider.getActiveTerminal(widget.sessionId);
    final liveConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${liveConnection.alias} (${widget.sessionId.substring(0, 8)})',
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'disconnect') _disconnect();
              if (value == 'font_size')
                _showFontSizeDialog(liveConnection.fontSize);
              if (value == 'theme')
                _showThemeDialog(liveConnection.themeName); // NEW
            },
            itemBuilder: (ctx) => [
              // Font Size Item
              PopupMenuItem<String>(
                value: 'font_size',
                child: Row(
                  children: [
                    Icon(Icons.format_size, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Font Size: ${liveConnection.fontSize}'),
                  ],
                ),
              ),
              // NEW: Theme Item
              PopupMenuItem<String>(
                value: 'theme',
                child: Row(
                  children: [
                    Icon(Icons.palette, color: Colors.purpleAccent),
                    SizedBox(width: 8),
                    Text('Theme: ${liveConnection.themeName}'),
                  ],
                ),
              ),
              PopupMenuDivider(),
              // Disconnect
              PopupMenuItem<String>(
                value: 'disconnect',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Disconnect Session'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: terminal == null
          ? Center(child: Text('Session not found or has been closed.'))
          : TerminalView(
              terminal,
              // Update the textStyle to use the custom font family
              textStyle: TerminalStyle(
                fontFamily:
                    'JetBrainsMonoNerd', // Must match the family name in pubspec.yaml
                fontSize: liveConnection.fontSize.toDouble(),
              ),
              theme: ThemeStore.getTheme(liveConnection.themeName),
            ),
    );
  }
}
