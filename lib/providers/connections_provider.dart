import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';

import '../models/connection.dart';
import '../models/active_connection.dart'; // Import new model
import '../services/database_helper.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // A map to hold all currently active connections, keyed by their ID.
  final Map<String, ActiveConnection> _activeConnections = {};

  List<Connection> get connections => List.unmodifiable(_connections);

  ConnectionsProvider() {
    fetchAndSetConnections();
  }

  // --- Methods for Live Connection Management ---

  bool isConnected(String connectionId) {
    // A connection is fully "connected" if it has a client and session.
    return _activeConnections[connectionId]?.client != null;
  }

  Terminal? getActiveTerminal(String connectionId) {
    return _activeConnections[connectionId]?.terminal;
  }

  Future<bool> connect(Connection connection) async {
    // If it's already fully connected, do nothing.
    if (isConnected(connection.id)) {
      return true;
    }

    // If there's an existing terminal from a failed attempt, reuse it.
    // Otherwise, create a new one.
    final terminal = getActiveTerminal(connection.id) ?? Terminal();

    // Create an initial ActiveConnection object with only a terminal.
    // This allows the UI to show the terminal view immediately.
    _activeConnections[connection.id] = ActiveConnection(terminal: terminal);
    notifyListeners();

    try {
      terminal.write('Connecting to ${connection.host}...\r\n');

      final socket = await SSHSocket.connect(connection.host, connection.port);

      final bool usePrivateKey =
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

      // Now that we have a real client and session, update the ActiveConnection.
      _activeConnections[connection.id] = _activeConnections[connection.id]!
          .copyWith(client: client, session: session);

      // Set up the data listeners.
      session.stdout.listen((data) => terminal.write(utf8.decode(data)));
      session.stderr.listen((data) => terminal.write(utf8.decode(data)));
      terminal.onOutput = (input) =>
          session.write(Uint8List.fromList(utf8.encode(input)));

      terminal.write('Connected!\r\n');
      notifyListeners();
      return true;
    } catch (e) {
      terminal.write('Connection failed: $e\r\n');
      // On failure, we don't remove the ActiveConnection, so the user
      // can see the error message in the terminal. The connection will
      // be fully cleaned up when they press the disconnect button.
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

  // --- Methods for Data Management ---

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
    if (isConnected(conn.id)) {
      disconnect(conn.id);
    }
    await _dbHelper.update(conn);
    await fetchAndSetConnections();
  }

  Future<void> removeConnection(String id) async {
    if (_activeConnections.containsKey(id)) {
      disconnect(id);
    }
    await _dbHelper.delete(id);
    await fetchAndSetConnections();
  }
}
