import 'dart:typed_data';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';
import '../models/connection.dart';
import 'package:dartssh2/dartssh2.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;

  SSHTerminalScreen({required this.connection});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  late Terminal terminal;
  SSHClient? client;
  SSHSession? session;

  @override
  void initState() {
    super.initState();
    terminal = Terminal();
    _connect();
  }

  Future<void> _connect() async {
    try {
      final socket = await SSHSocket.connect(widget.connection.host, widget.connection.port);
      final bool usePrivateKey = widget.connection.privateKey != null &&
                                 widget.connection.privateKey!.isNotEmpty;
      client = SSHClient(
        socket,
        username: widget.connection.username,
        identities: usePrivateKey
            ? SSHKeyPair.fromPem(widget.connection.privateKey!)
            : [],

        onPasswordRequest: () => widget.connection.password ?? '',
      );

      session = await client!.shell();

      // Output from SSH → Terminal
      session!.stdout.listen((data) {
        terminal.write(utf8.decode(data));
      });

      session!.stderr.listen((data) {
        terminal.write(utf8.decode(data));
      });

      // Terminal input → SSH
      terminal.onOutput = (String input) {
        session!.write(Uint8List.fromList(utf8.encode(input)));
      };
    } catch (e) {
      terminal.write('Connection failed: $e\n');
      print('SSH Connection Error: $e');
    }
  }

  Future<void> _disconnect() async {
    session?.close();
    client?.close();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }


  @override
  void dispose() {
    session?.close();
    client?.close();
    super.dispose();
  }

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.connection.alias} Terminal'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'disconnect') {
                _disconnect();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'disconnect',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Disconnect'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: TerminalView(terminal),
    );
  }
}
