import 'package:flutter/material.dart';
import '../models/connection.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];

  List<Connection> get connections => List.unmodifiable(_connections);

  void addConnection(Connection conn) {
    _connections.add(conn);
    notifyListeners();
  }

  void updateConnection(Connection conn) {
    final index = _connections.indexWhere((c) => c.id == conn.id);
    if (index != -1) {
      _connections[index] = conn;
      notifyListeners();
    }
  }

  void removeConnection(String id) {
    _connections.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
