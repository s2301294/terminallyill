import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart';
import 'ssh_terminal_screen.dart';

class ActiveConnectionsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connectionsProvider = context.watch<ConnectionsProvider>();
    final activeConnections = connectionsProvider.activeConnectionsList;

    return Scaffold(
      appBar: AppBar(title: Text('Active Sessions')),
      body: activeConnections.isEmpty
          ? Center(
              child: Text(
                'No active connections.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: activeConnections.length,
              itemBuilder: (context, index) {
                final conn = activeConnections[index];
                return ConnectionTile(
                  connection: conn,
                  isConnected: true, // Always true on this screen
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SSHTerminalScreen(connection: conn),
                    ),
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
                        content: Text(
                          'Do you want to delete the connection "${conn.alias}"?',
                        ),
                        actions: <Widget>[
                          TextButton(
                            child: Text('No'),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                          TextButton(
                            child: Text('Yes'),
                            onPressed: () {
                              Provider.of<ConnectionsProvider>(
                                context,
                                listen: false,
                              ).removeConnection(conn.id);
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
