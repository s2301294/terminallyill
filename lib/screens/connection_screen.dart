import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/connection.dart';
import '../providers/connections_provider.dart';
import 'package:uuid/uuid.dart';

class ConnectionScreen extends StatefulWidget {
  final Connection? connection;

  const ConnectionScreen({this.connection, super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late String alias;
  late String host;
  late int port;
  late String username;
  String? password;

  @override
  void initState() {
    super.initState();
    alias = widget.connection?.alias ?? '';
    host = widget.connection?.host ?? '';
    port = widget.connection?.port ?? 22;
    username = widget.connection?.username ?? '';
    password = widget.connection?.password;
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final provider = context.read<ConnectionsProvider>();
      final newConn = Connection(
        id: widget.connection?.id ?? Uuid().v4(),
        alias: alias,
        host: host,
        port: port,
        username: username,
        password: password,
      );

      if (widget.connection == null) {
        provider.addConnection(newConn);
      } else {
        provider.updateConnection(newConn);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.connection == null ? 'Add Connection' : 'Edit Connection')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: alias,
                decoration: const InputDecoration(labelText: 'Alias'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => alias = v!,
              ),
              TextFormField(
                initialValue: host,
                decoration: const InputDecoration(labelText: 'Host'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => host = v!,
              ),
              TextFormField(
                initialValue: port.toString(),
                decoration: const InputDecoration(labelText: 'Port'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => port = int.parse(v!),
              ),
              TextFormField(
                initialValue: username,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => username = v!,
              ),
              TextFormField(
                initialValue: password,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onSaved: (v) => password = v,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
