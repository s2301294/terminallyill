// lib/screens/connection_form_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math'; // For a simple unique ID

import '../models/connection.dart';
import '../providers/connections_provider.dart';

class ConnectionFormScreen extends StatefulWidget {
  // If a connection is passed, we are in 'edit' mode.
  // If it's null, we are in 'add' mode.
  final Connection? connection;

  ConnectionFormScreen({this.connection});

  @override
  _ConnectionFormScreenState createState() => _ConnectionFormScreenState();
}

class _ConnectionFormScreenState extends State<ConnectionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _aliasController;
  late TextEditingController _hostController;
  late TextEditingController _portController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;

  bool get _isEditing => widget.connection != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers if we are editing
    _aliasController = TextEditingController(text: widget.connection?.alias ?? '');
    _hostController = TextEditingController(text: widget.connection?.host ?? '');
    _portController = TextEditingController(text: widget.connection?.port.toString() ?? '22');
    _usernameController = TextEditingController(text: widget.connection?.username ?? '');
    _passwordController = TextEditingController(text: widget.connection?.password ?? '');
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _saveForm() {
    final isValid = _formKey.currentState?.validate();
    if (!isValid!) {
      return;
    }
    _formKey.currentState?.save();

    final provider = Provider.of<ConnectionsProvider>(context, listen: false);

    if (_isEditing) {
      // We are editing: create a connection with the same ID
      final updatedConnection = Connection(
        id: widget.connection!.id, // Use the original ID
        alias: _aliasController.text,
        host: _hostController.text,
        port: int.parse(_portController.text),
        username: _usernameController.text,
        password: _passwordController.text,
      );
      provider.updateConnection(updatedConnection);
    } else {
      // We are adding: create a new connection with a new unique ID
      final newConnection = Connection(
        id: DateTime.now().toIso8601String() + Random().nextInt(999).toString(), // Simple unique ID
        alias: _aliasController.text,
        host: _hostController.text,
        port: int.parse(_portController.text),
        username: _usernameController.text,
        password: _passwordController.text,
      );
      provider.addConnection(newConnection);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
                decoration: InputDecoration(labelText: 'Password (optional)'),
                obscureText: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}