import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/connection.dart';
import '../providers/connections_provider.dart';
import '../widgets/connection_tile.dart';
import 'connection_screen.dart';
import 'package:uuid/uuid.dart';

class ConnectionListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final connections = context.watch<ConnectionsProvider>().connections;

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
              MaterialPageRoute(
                builder: (_) => ConnectionScreen(connection: conn),
              ),
            ),
            onDelete: () => context.read<ConnectionsProvider>().removeConnection(conn.id),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConnectionScreen(),
          ),
        ),
      ),
    );
  }
}
