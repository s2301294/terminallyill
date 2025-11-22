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

    // Use CustomScrollView for the collapsing header effect
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text('Connections'),
            // The + button lives in the header
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton.filledTonal(
                  icon: Icon(Icons.add),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ConnectionScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
          // The list itself
          connections.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.dns_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No connections yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final conn = connections[index];
                    final sessionCount = connectionsProvider
                        .getActiveSessionsFor(conn.id)
                        .length;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 4.0,
                      ),
                      child: ConnectionTile(
                        connection: conn,
                        activeSessionCount: sessionCount,
                        onTap: () async {
                          try {
                            final sessionId = await connectionsProvider.connect(
                              conn,
                            );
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
                                  content: Text('Failed: $e'),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.error,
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
                              title: Text('Delete Connection?'),
                              content: Text(
                                'This will remove "${conn.alias}" and close active sessions.',
                              ),
                              actions: <Widget>[
                                TextButton(
                                  child: Text('Cancel'),
                                  onPressed: () => Navigator.of(ctx).pop(),
                                ),
                                TextButton(
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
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
                      ),
                    );
                  }, childCount: connections.length),
                ),
          // Add some bottom padding so the last item isn't hidden behind the nav bar
          SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }
}
