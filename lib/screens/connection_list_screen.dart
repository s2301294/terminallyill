import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart';
import 'ssh_terminal_screen.dart';

class ConnectionListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connectionsProvider = context.watch<ConnectionsProvider>();
    final connections = connectionsProvider.connections;

    return Scaffold(
      appBar: AppBar(
        title: Text('All Connections'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ConnectionScreen()),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: connections.length,
        itemBuilder: (context, index) {
          final conn = connections[index];
          
          final sessionCount = connectionsProvider
              .getActiveSessionsFor(conn.id)
              .length;

          return ConnectionTile(
            connection: conn,
            activeSessionCount: sessionCount,
            onTap: () async {
              
              try {
                final sessionId = await connectionsProvider.connect(conn);
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SSHTerminalScreen(
                        connection: conn,
                        sessionId: sessionId, 
                      ),
                    ),
                  );
                }
              } catch (e) {
                
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to connect: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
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
                    'Do you want to delete the connection "${conn.alias}"? This will close all its active sessions.',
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
