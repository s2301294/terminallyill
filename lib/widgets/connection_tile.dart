import 'package:flutter/material.dart';
import '../models/connection.dart';

class ConnectionTile extends StatelessWidget {
  final Connection connection;
  final bool isConnected;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ConnectionTile({
    Key? key,
    required this.connection,
    required this.isConnected,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.circle,
        color: isConnected ? Colors.green : Colors.grey[600],
        size: 12,
      ),
      title: Text(connection.alias),
      subtitle: Text('${connection.username}@${connection.host}'),
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: onEdit,
          ),
          IconButton(
            icon: Icon(
              Icons.delete,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
