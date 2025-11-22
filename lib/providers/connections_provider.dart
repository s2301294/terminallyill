import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';
import 'package:uuid/uuid.dart';

import '../models/connection.dart';
import '../models/active_connection.dart';
import '../services/database_helper.dart';

class ConnectionsProvider extends ChangeNotifier {
  final List<Connection> _connections = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = Uuid();

  final Map<String, ActiveConnection> _activeConnections = {};

  List<Connection> get connections => List.unmodifiable(_connections);

  List<ActiveConnection> get activeConnectionsList {
    return _activeConnections.values.toList();
  }

  ConnectionsProvider() {
    fetchAndSetConnections();
  }

  // --- NEW: Update Font Size ONLY (Doesn't disconnect) ---
  Future<void> updateConnectionFontSize(
    String connectionId,
    int newSize,
  ) async {
    final index = _connections.indexWhere((c) => c.id == connectionId);
    if (index != -1) {
      // 1. Update the local model
      _connections[index].fontSize = newSize;

      // 2. Update the database
      await _dbHelper.update(_connections[index]);

      // 3. Notify listeners so the UI redraws with the new size
      notifyListeners();
    }
  }

  // ... (Existing renameActiveSession method) ...
  void renameActiveSession(String sessionId, String newName) {
    final session = _activeConnections[sessionId];
    if (session == null) return;
    final updatedSession = session.copyWith(customName: newName);
    _activeConnections[sessionId] = updatedSession;
    notifyListeners();
  }

  // ... (Rest of your existing methods: getActiveSessionsFor, getActiveTerminal, etc.) ...
  List<ActiveConnection> getActiveSessionsFor(String parentConnectionId) {
    return _activeConnections.values
        .where((session) => session.parentConnectionId == parentConnectionId)
        .toList();
  }

  Terminal? getActiveTerminal(String sessionId) {
    return _activeConnections[sessionId]?.terminal;
  }

  Future<String> connect(Connection connection) async {
    final sessionId = _uuid.v4();
    final terminal = Terminal();

    final initialSession = ActiveConnection(
      sessionId: sessionId,
      parentConnectionId: connection.id,
      startTime: DateTime.now(),
      terminal: terminal,
    );

    _activeConnections[sessionId] = initialSession;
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

      _activeConnections[sessionId] = initialSession.copyWith(
        client: client,
        session: session,
      );

      session.stdout.listen((data) => terminal.write(utf8.decode(data)));
      session.stderr.listen((data) => terminal.write(utf8.decode(data)));
      terminal.onOutput = (input) =>
          session.write(Uint8List.fromList(utf8.encode(input)));

      terminal.write('Connected!\r\n');
      notifyListeners();
      return sessionId;
    } catch (e) {
      terminal.write('Connection failed: $e\r\n');
      notifyListeners();
      throw e;
    }
  }

  void disconnect(String sessionId) {
    if (!_activeConnections.containsKey(sessionId)) return;
    _activeConnections[sessionId]?.dispose();
    _activeConnections.remove(sessionId);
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
    // Standard update still disconnects active sessions for safety
    final sessionsToClose = getActiveSessionsFor(conn.id);
    for (final session in sessionsToClose) {
      disconnect(session.sessionId);
    }
    await _dbHelper.update(conn);
    await fetchAndSetConnections();
  }

  Future<void> removeConnection(String id) async {
    final sessionsToClose = getActiveSessionsFor(id);
    for (final session in sessionsToClose) {
      disconnect(session.sessionId);
    }
    await _dbHelper.delete(id);
    await fetchAndSetConnections();
  }
}
