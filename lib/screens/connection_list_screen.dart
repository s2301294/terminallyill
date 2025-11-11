import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart';
import 'ssh_terminal_screen.dart';

class ConnectionListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connectionsProvider = Provider.of<ConnectionsProvider>(context);
    final connections = connectionsProvider.connections;

    return Scaffold(
      appBar: AppBar(
        title: Text('Connections'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ConnectionScreen()),
              );
            },
          ),
        ],
      ),
      body: connections.isEmpty
          ? Center(
              child: Text(
                'No connections yet.\nPress the + button to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: connections.length,
              itemBuilder: (context, index) {
                final conn = connections[index];
                return ConnectionTile(
                  connection: conn,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SSHTerminalScreen(connection: conn)),
                  ),
                  onEdit: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConnectionScreen(connection: conn),
                    ),
                  ),
                  onDelete: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Are you sure?'),
                        content: Text('Do you want to delete the connection "${conn.alias}"?'),
                        actions: <Widget>[
                          TextButton(
                            child: Text('No'),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                            },
                          ),
                          TextButton(
                            child: Text('Yes'),
                            onPressed: () {
                              connectionsProvider.removeConnection(conn.id);
                              Navigator.of(ctx).pop();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}