import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';


class ActiveConnection {
  final String sessionId;
  final String parentConnectionId;
  final DateTime startTime;
  final Terminal terminal;
  final SSHClient? client;
  final SSHSession? session;
  final String? customName; 

  ActiveConnection({
    required this.sessionId,
    required this.parentConnectionId,
    required this.startTime,
    required this.terminal,
    this.client,
    this.session,
    this.customName, 
  });

  void dispose() {
    session?.close();
    client?.close();
  }

  ActiveConnection copyWith({
    SSHClient? client,
    SSHSession? session,
    String? customName, 
  }) {
    return ActiveConnection(
      sessionId: this.sessionId,
      parentConnectionId: this.parentConnectionId,
      startTime: this.startTime,
      terminal: this.terminal,
      client: client ?? this.client,
      session: session ?? this.session,
      customName: customName ?? this.customName, 
    );
  }
}
