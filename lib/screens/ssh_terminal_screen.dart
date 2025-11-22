import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';
import 'package:provider/provider.dart';

import '../models/connection.dart';
import '../providers/connections_provider.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;
  final String sessionId;

  SSHTerminalScreen({required this.connection, required this.sessionId});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  void _disconnect() {
    Provider.of<ConnectionsProvider>(
      context,
      listen: false,
    ).disconnect(widget.sessionId);
    Navigator.of(context).pop();
  }

  // NEW: Helper to change font size
  void _changeFontSize(int delta) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    // Find the latest version of the connection to get current font size
    final currentConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
    );

    int newSize = currentConnection.fontSize + delta;
    if (newSize < 8) newSize = 8; // Minimum limit
    if (newSize > 32) newSize = 32; // Maximum limit

    provider.updateConnectionFontSize(currentConnection.id, newSize);
  }

  @override
  Widget build(BuildContext context) {
    // Watch provider to rebuild when font size changes
    final provider = context.watch<ConnectionsProvider>();
    final terminal = provider.getActiveTerminal(widget.sessionId);

    // Get the latest connection object (with updated font size) from provider
    // We use firstWhere because 'widget.connection' might be stale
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
              if (value == 'increase_font') _changeFontSize(2);
              if (value == 'decrease_font') _changeFontSize(-2);
            },
            itemBuilder: (ctx) => [
              // NEW: Font Size Options
              PopupMenuItem<String>(
                value: 'increase_font',
                child: Row(
                  children: [
                    Icon(Icons.text_increase, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Increase Font'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'decrease_font',
                child: Row(
                  children: [
                    Icon(Icons.text_decrease, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Decrease Font'),
                  ],
                ),
              ),
              PopupMenuDivider(),
              // Disconnect Option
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
              // Apply the font size from the live connection object
              textStyle: TerminalStyle(
                fontSize: liveConnection.fontSize.toDouble(),
              ),
            ),
    );
  }
}
