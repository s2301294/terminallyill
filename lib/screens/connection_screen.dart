import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/connection.dart';
import '../providers/connections_provider.dart';

class ConnectionScreen extends StatefulWidget {
  final Connection? connection;

  ConnectionScreen({this.connection});

  @override
  _ConnectionScreenState createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _aliasController;
  late TextEditingController _hostController;
  late TextEditingController _portController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _privateKeyController;

  // A simple getter to check if we are editing
  bool get _isEditing => widget.connection != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers with existing data if we are editing
    _aliasController = TextEditingController(text: widget.connection?.alias ?? '');
    _hostController = TextEditingController(text: widget.connection?.host ?? '');
    _portController = TextEditingController(text: widget.connection?.port.toString() ?? '22');
    _usernameController = TextEditingController(text: widget.connection?.username ?? '');
    _passwordController = TextEditingController(text: widget.connection?.password ?? '');
    _privateKeyController = TextEditingController(text: widget.connection?.privateKey ?? '');
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _privateKeyController.dispose();
    super.dispose();
  }

  void _saveForm() {
    final isValid = _formKey.currentState?.validate();
    if (isValid == false) {
      return;
    }

    final provider = Provider.of<ConnectionsProvider>(context, listen: false);

    if (_isEditing) {
      final updatedConnection = Connection(
        id: widget.connection!.id, 
        alias: _aliasController.text,
        host: _hostController.text,
        port: int.parse(_portController.text),
        username: _usernameController.text,
        password: _passwordController.text,
        privateKey: _privateKeyController.text,
      );
      provider.updateConnection(updatedConnection);
    } else {
      final newConnection = Connection(
        id: Uuid().v4(),
        alias: _aliasController.text,
        host: _hostController.text,
        port: int.parse(_portController.text),
        username: _usernameController.text,
        password: _passwordController.text,
        privateKey: _privateKeyController.text,
      );
      provider.addConnection(newConnection);
    }

    // Go back to the list screen
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Change title based on mode
        title: Text(_isEditing ? 'Edit Connection' : 'Add Connection'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveForm,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _aliasController,
                decoration: InputDecoration(labelText: 'Alias / Nickname'),
                validator: (value) => value!.isEmpty ? 'Please enter an alias' : null,
              ),
              TextFormField(
                controller: _hostController,
                decoration: InputDecoration(labelText: 'Host or IP Address'),
                validator: (value) => value!.isEmpty ? 'Please enter a host' : null,
              ),
              TextFormField(
                controller: _portController,
                decoration: InputDecoration(labelText: 'Port'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Please enter a port';
                  if (int.tryParse(value) == null) return 'Please enter a valid number';
                  return null;
                },
              ),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(labelText: 'Username'),
                validator: (value) => value!.isEmpty ? 'Please enter a username' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password / Key Passphrase (optional)'),
                obscureText: true,
              ),
              TextFormField(
                controller: _privateKeyController,
                decoration: InputDecoration(
                  labelText: 'SSH Private Key (optional)',
                  hintText: '-----BEGIN RSA PRIVATE KEY-----',
                ),
                maxLines: 8,
                minLines: 3,
                keyboardType: TextInputType.multiline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}