import 'package:dartssh2/dartssh2.dart';
import 'package:xterm/xterm.dart';

// This class holds the state for a connection that is currently live.
// The client and session can be null during the initial connection phase.
class ActiveConnection {
  final SSHClient? client;
  final SSHSession? session;
  final Terminal terminal;

  ActiveConnection({this.client, this.session, required this.terminal});

  // A method to properly dispose of all resources.
  // Note: terminal does not have a dispose method.
  void dispose() {
    session?.close();
    client?.close();
  }

  // A helper to create a copy with updated values.
  ActiveConnection copyWith({
    SSHClient? client,
    SSHSession? session,
    Terminal? terminal,
  }) {
    return ActiveConnection(
      client: client ?? this.client,
      session: session ?? this.session,
      terminal: terminal ?? this.terminal,
    );
  }
}
