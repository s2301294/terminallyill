import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart'; 
import 'ssh_terminal_screen.dart';

class ConnectionListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Using watch is fine, but for actions, read is often preferred.
    // Your implementation is correct.
    final connectionsProvider = Provider.of<ConnectionsProvider>(context);
    final connections = connectionsProvider.connections;

    return Scaffold(
      appBar: AppBar(title: Text('Connections')),
      body: ListView.builder(
        itemCount: connections.length,
        itemBuilder: (context, index) {
          final conn = connections[index];
          return ConnectionTile(
            connection: conn,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SSHTerminalScreen(connection: conn)),
            ),
            // NEW: Add the onEdit callback
            onEdit: () => Navigator.push(
              context,
              MaterialPageRoute(
                // Go to the form screen AND pass the connection to edit it
                builder: (_) => ConnectionScreen(connection: conn),
              ),
            ),
            onDelete: () => connectionsProvider.removeConnection(conn.id),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        // This is already correct! It calls ConnectionScreen without a
        // connection, which puts it in "Add Mode".
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ConnectionScreen()),
        ),
      ),
    );
  }
}