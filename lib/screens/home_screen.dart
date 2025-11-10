import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connections_provider.dart';
import '../screens/connection_screen.dart';
import '../screens/ssh_terminal_screen.dart';
import '../widgets/connection_tile.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connections = context.watch<ConnectionsProvider>().connections;

    return Scaffold(
      appBar: AppBar(
        title: Text('Termius Clone'),
      ),
      body: ListView.builder(
        itemCount: connections.length,
        itemBuilder: (context, index) {
          final conn = connections[index];
          return ConnectionTile(
            connection: conn,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SSHTerminalScreen(connection: conn),
                ),
              );
            },
            onEdit: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConnectionScreen(connection: conn),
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
            MaterialPageRoute(
              builder: (_) => ConnectionScreen(),
            ),
          );
        },
      ),
    );
  }
}
