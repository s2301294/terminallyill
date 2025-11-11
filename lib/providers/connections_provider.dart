import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';

import '../models/connection.dart';
import '../models/active_connection.dart';
import '../services/database_helper.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  final Map<String, ActiveConnection> _activeConnections = {};

  List<Connection> get connections => List.unmodifiable(_connections);

  // THIS IS THE MISSING GETTER THAT CAUSED THE LAST ERROR
  List<Connection> get activeConnectionsList {
    return _connections
        .where((conn) => _activeConnections.containsKey(conn.id))
        .toList();
  }

  ConnectionsProvider() {
    fetchAndSetConnections();
  }

  bool isConnected(String connectionId) {
    return _activeConnections[connectionId]?.client != null;
  }

  Terminal? getActiveTerminal(String connectionId) {
    return _activeConnections[connectionId]?.terminal;
  }

  Future<bool> connect(Connection connection) async {
    if (isConnected(connection.id)) return true;

    final terminal = getActiveTerminal(connection.id) ?? Terminal();
    _activeConnections[connection.id] = ActiveConnection(terminal: terminal);
    notifyListeners();

    try {
      terminal.write('Connecting to ${connection.host}...\r\n');
      final socket = await SSHSocket.connect(connection.host, connection.port);
      final usePrivateKey =
          connection.privateKey != null && connection.privateKey!.isNotEmpty;
      final client = SSHClient(
        socket,
        username: connection.username,
        identities: usePrivateKey
            ? SSHKeyPair.fromPem(connection.privateKey!)
            : [],
        onPasswordRequest: () => connection.password ?? '',
      );
      final session = await client.shell();
      _activeConnections[connection.id] = _activeConnections[connection.id]!
          .copyWith(client: client, session: session);
      session.stdout.listen((data) => terminal.write(utf8.decode(data)));
      session.stderr.listen((data) => terminal.write(utf8.decode(data)));
      terminal.onOutput = (input) =>
          session.write(Uint8List.fromList(utf8.encode(input)));
      terminal.write('Connected!\r\n');
      notifyListeners();
      return true;
    } catch (e) {
      terminal.write('Connection failed: $e\r\n');
      _activeConnections[connection.id] = _activeConnections[connection.id]!
          .copyWith(client: null, session: null);
      notifyListeners();
      return false;
    }
  }

  void disconnect(String connectionId) {
    if (!_activeConnections.containsKey(connectionId)) return;
    _activeConnections[connectionId]?.dispose();
    _activeConnections.remove(connectionId);
    notifyListeners();
  }

  Future<void> fetchAndSetConnections() async {
    final dataList = await _dbHelper.getAllConnections();
    _connections.clear();
    _connections.addAll(dataList);
    notifyListeners();
  }

  Future<void> addConnection(Connection conn) async {
    await _dbHelper.insert(conn);
    await fetchAndSetConnections();
  }

  Future<void> updateConnection(Connection conn) async {
    if (_activeConnections.containsKey(conn.id)) disconnect(conn.id);
    await _dbHelper.update(conn);
    await fetchAndSetConnections();
  }

  Future<void> removeConnection(String id) async {
    if (_activeConnections.containsKey(id)) disconnect(id);
    await _dbHelper.delete(id);
    await fetchAndSetConnections();
  }
}
