import 'package:flutter/material.dart';
import '../models/connection.dart';
import '../services/database_helper.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Connection> get connections => List.unmodifiable(_connections);

  // Constructor now calls the method to fetch from the DB
  ConnectionsProvider() {
    fetchAndSetConnections();
  }

  // Fetch all connections from the database and update the local list
  Future<void> fetchAndSetConnections() async {
    final dataList = await _dbHelper.getAllConnections();
    _connections.clear();
    _connections.addAll(dataList);
    notifyListeners();
  }

  Future<void> addConnection(Connection conn) async {
    await _dbHelper.insert(conn);
    _connections.add(conn); // Also update the in-memory list
    notifyListeners();
  }

  Future<void> updateConnection(Connection conn) async {
    await _dbHelper.update(conn);
    // Find and update the connection in the local list
    final index = _connections.indexWhere((c) => c.id == conn.id);
    if (index != -1) {
      _connections[index] = conn;
      notifyListeners();
    }
  }

  Future<void> removeConnection(String id) async {
    await _dbHelper.delete(id);
    _connections.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}