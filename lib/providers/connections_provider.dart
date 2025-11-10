import 'package:flutter/foundation.dart';
import '../models/connection.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];

  List<Connection> get connections => List.unmodifiable(_connections);

  void addConnection(Connection connection) {
    _connections.add(connection);
    notifyListeners();
  }

  void updateConnection(Connection connection) {
    final index = _connections.indexWhere((c) => c.id == connection.id);
    if (index != -1) {
      _connections[index] = connection;
      notifyListeners();
    }
  }

  void removeConnection(String id) {
    _connections.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
