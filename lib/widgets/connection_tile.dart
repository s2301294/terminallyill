import 'package:flutter/material.dart';
import '../models/connection.dart';
import '../models/active_connection.dart';

class ConnectionTile extends StatelessWidget {
  final Connection? connection;
  final ActiveConnection? activeSession;

  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback? onLongPress; 

  final int activeSessionCount;

  const ConnectionTile({
    Key? key,
    this.connection,
    this.activeSession,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
    this.onLongPress, 
    this.activeSessionCount = 0,
  }) : assert(connection != null || activeSession != null),
       super(key: key);

  @override
  Widget build(BuildContext context) {
    
    String alias;
    if (activeSession != null) {
      
      alias =
          activeSession!.customName != null &&
              activeSession!.customName!.isNotEmpty
          ? activeSession!.customName!
          : 'Session (${activeSession!.sessionId.substring(0, 8)})';
    } else {
      
      alias = connection!.alias;
    }

    final details = connection != null
        ? '${connection!.username}@${connection!.host}'
        : 'Started: ${TimeOfDay.fromDateTime(activeSession!.startTime).format(context)}';
    final isConnected = activeSessionCount > 0 || activeSession != null;

    return ListTile(
      leading: Icon(
        Icons.circle,
        color: isConnected ? Colors.green : Colors.grey[600],
        size: 12,
      ),
      title: Text(alias),
      subtitle: Text(details),
      onTap: onTap,
      onLongPress: onLongPress, 
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          
          if (activeSessionCount > 0)
            Chip(
              label: Text(activeSessionCount.toString()),
              padding: EdgeInsets.zero,
              labelStyle: TextStyle(fontSize: 12),
              visualDensity: VisualDensity.compact,
            ),
          SizedBox(width: 8),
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
