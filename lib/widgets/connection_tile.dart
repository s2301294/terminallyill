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

    final colorScheme = Theme.of(context).colorScheme;

    // M3 Style Card
    return Card(
      elevation: 0,
      // Surface Container Highest gives a subtle contrast against the black background
      color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Icon Box
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isConnected
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.computer,
                  color: isConnected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(width: 16),
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alias,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      details,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Trailing Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (activeSessionCount > 0)
                    Container(
                      margin: EdgeInsets.only(right: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        activeSessionCount.toString(),
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),

                  // Action Menu Button (cleaner than separate edit/delete icons)
                  if (connection != null)
                    MenuAnchor(
                      builder:
                          (
                            BuildContext context,
                            MenuController controller,
                            Widget? child,
                          ) {
                            return IconButton(
                              onPressed: () {
                                if (controller.isOpen) {
                                  controller.close();
                                } else {
                                  controller.open();
                                }
                              },
                              icon: Icon(Icons.more_vert),
                              tooltip: 'Options',
                            );
                          },
                      menuChildren: [
                        MenuItemButton(
                          onPressed: onEdit,
                          leadingIcon: Icon(Icons.edit),
                          child: Text('Edit'),
                        ),
                        MenuItemButton(
                          onPressed: onDelete,
                          leadingIcon: Icon(
                            Icons.delete,
                            color: colorScheme.error,
                          ),
                          child: Text(
                            'Delete',
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                      ],
                    )
                  else
                    // For active sessions, just show the disconnect button icon (trash)
                    IconButton(
                      icon: Icon(Icons.close, color: colorScheme.error),
                      onPressed: onDelete,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
