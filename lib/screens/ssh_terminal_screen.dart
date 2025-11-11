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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConnectionsProvider>();
    
    final terminal = provider.getActiveTerminal(widget.sessionId);

    
    
    return Scaffold(
      appBar: AppBar(
        
        title: Text(
          '${widget.connection.alias} (${widget.sessionId.substring(0, 8)})',
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'disconnect') _disconnect();
            },
            itemBuilder: (ctx) => [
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
          : TerminalView(terminal),
    );
  }
}
