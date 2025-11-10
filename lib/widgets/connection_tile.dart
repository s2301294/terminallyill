import 'package:flutter/material.dart';
import '../models/connection.dart';

class ConnectionTile extends StatelessWidget {
  final Connection connection;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  ConnectionTile({
    required this.connection,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(connection.alias),
      subtitle: Text('${connection.username}@${connection.host}:${connection.port}'),
      trailing: IconButton(icon: Icon(Icons.delete), onPressed: onDelete),
      onTap: onTap,
    );
  }
}
