import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:terminallyill/providers/connections_provider.dart';
import 'connection_screen.dart';
import 'ssh_terminal_screen.dart';
import '../widgets/connection_tile.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connections = context.watch<ConnectionsProvider>().connections;

    return Scaffold(
      appBar: AppBar(title: Text('Terminus Clone')),
      body: connections.isEmpty
          ? Center(child: Text('No connections yet. Tap + to add one.'))
          : ListView.builder(
              itemCount: connections.length,
              itemBuilder: (context, index) {
                final conn = connections[index];
                return ConnectionTile(
                  connection: conn,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SshTerminalScreen(connection: conn),
                      ),
                    );
                  },
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditConnectionScreen(connection: conn),
                      ),
                    );
                  },
                  onDelete: () {
                    context.read<ConnectionsProvider>().removeConnection(conn.id);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddEditConnectionScreen()),
          );
        },
      ),
    );
  }
}
