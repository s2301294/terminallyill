import 'package:flutter/material.dart';
import '../models/connection.dart';
import '../services/ssh_service.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;
  SSHTerminalScreen({required this.connection});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  late SSHService sshService;
  final TextEditingController _inputController = TextEditingController();
  final List<String> _output = [];

  @override
  void initState() {
    super.initState();
    sshService = SSHService(widget.connection);
    sshService.connect().then((_) {
      setState(() {
        _output.add('Connected to ${widget.connection.alias}');
      });
    });
  }

  void _sendCommand() async {
    final cmd = _inputController.text;
    _inputController.clear();
    final result = await sshService.execute(cmd);
    setState(() {
      _output.add('\$ $cmd');
      _output.add(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.connection.alias)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _output.length,
              itemBuilder: (context, index) {
                return Text(_output[index]);
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(controller: _inputController),
              ),
              IconButton(
                icon: Icon(Icons.send),
                onPressed: _sendCommand,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
