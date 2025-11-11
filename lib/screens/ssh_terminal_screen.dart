import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';
import 'package:provider/provider.dart';

import '../models/connection.dart';
import '../providers/connections_provider.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;

  SSHTerminalScreen({required this.connection});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  @override
  void initState() {
    super.initState();
    // This ensures the connect method is called after the build phase.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ConnectionsProvider>(context, listen: false);
      // Ask the provider to connect. It will handle the case where
      // the connection is already active.
      provider.connect(widget.connection);
    });
  }

  void _disconnect() {
    Provider.of<ConnectionsProvider>(
      context,
      listen: false,
    ).disconnect(widget.connection.id);
    Navigator.of(context).pop();
  }

  // The dispose method is empty because we no longer manage the connection's
  // lifecycle here. It persists in the provider.
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use 'watch' to listen for changes (like the terminal becoming available).
    final provider = context.watch<ConnectionsProvider>();
    final terminal = provider.getActiveTerminal(widget.connection.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.connection.alias} Terminal'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'disconnect') {
                _disconnect();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'disconnect',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Disconnect'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: terminal == null
          // If terminal is not ready, it means we are connecting.
          ? Center(child: CircularProgressIndicator())
          : TerminalView(terminal),
    );
  }
}
