import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart';
import 'ssh_terminal_screen.dart';
import '../models/connection.dart';

class ActiveConnectionsScreen extends StatelessWidget {
  // Method to show the renaming dialog (unchanged logic, just M3 styling)
  void _showRenameDialog(
    BuildContext context,
    String sessionId,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Rename Session'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter new session name',
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: Text('Save'),
            onPressed: () {
              final provider = Provider.of<ConnectionsProvider>(
                context,
                listen: false,
              );
              provider.renameActiveSession(sessionId, controller.text);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connectionsProvider = context.watch<ConnectionsProvider>();
    final activeSessions = connectionsProvider.activeConnectionsList;
    final allConnections = connectionsProvider.connections;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: Text('Active Sessions')),
          activeSessions.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.terminal_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No sessions running',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final session = activeSessions[index];
                    final parentConnection = allConnections.firstWhere(
                      (c) => c.id == session.parentConnectionId,
                      orElse: () => Connection(
                        id: session.parentConnectionId,
                        alias: 'Unknown Host',
                        host: '',
                        port: 22,
                        username: '',
                      ),
                    );

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 4.0,
                      ),
                      child: ConnectionTile(
                        activeSession: session,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SSHTerminalScreen(
                              connection: parentConnection,
                              sessionId: session.sessionId,
                            ),
                          ),
                        ),
                        onEdit: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ConnectionScreen(connection: parentConnection),
                          ),
                        ),
                        onDelete: () {
                          connectionsProvider.disconnect(session.sessionId);
                        },
                        onLongPress: () {
                          _showRenameDialog(
                            context,
                            session.sessionId,
                            session.customName ?? '',
                          );
                        },
                      ),
                    );
                  }, childCount: activeSessions.length),
                ),
          SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }
}
