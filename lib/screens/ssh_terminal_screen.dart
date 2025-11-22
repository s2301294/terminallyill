import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart';
import 'package:provider/provider.dart';

import '../models/connection.dart';
import '../providers/connections_provider.dart';
import '../utils/theme_store.dart';

class SSHTerminalScreen extends StatefulWidget {
  final Connection connection;
  final String sessionId;

  SSHTerminalScreen({required this.connection, required this.sessionId});

  @override
  _SSHTerminalScreenState createState() => _SSHTerminalScreenState();
}

enum VirtualKeyboardMode { normal, ctrl, alt }

class _SSHTerminalScreenState extends State<SSHTerminalScreen> {
  // State for modifiers
  bool _ctrl = false;
  bool _alt = false;
  VirtualKeyboardMode _keyboardMode = VirtualKeyboardMode.normal;

  // Input handling
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();

  final List<int> _fontSizes = [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    14,
    16,
    18,
    20,
    22,
    24,
    28,
    32,
    40,
  ];

  // --- Key Definitions ---
  List<VirtualKey> get _normalKeys => [
    VirtualKey(label: 'ESC', input: '\x1b'),
    VirtualKey(label: 'TAB', input: '\t'),
    VirtualKey(label: 'CTRL', type: VirtualKeyType.toggleCtrl),
    VirtualKey(label: 'ALT', type: VirtualKeyType.toggleAlt),
    VirtualKey(label: '▲', input: '\x1b[A'),
    VirtualKey(label: '▼', input: '\x1b[B'),
    VirtualKey(label: '◀', input: '\x1b[D'),
    VirtualKey(label: '▶', input: '\x1b[C'),
    VirtualKey(label: '/', input: '/'),
    VirtualKey(label: '-', input: '-'),
    VirtualKey(label: 'HOME', input: '\x1b[H'),
    VirtualKey(label: 'END', input: '\x1b[F'),
    VirtualKey(label: 'PGUP', input: '\x1b[5~'),
    VirtualKey(label: 'PGDN', input: '\x1b[6~'),
  ];

  List<VirtualKey> get _ctrlKeys {
    final keys = <VirtualKey>[
      VirtualKey(label: 'CANCEL', type: VirtualKeyType.reset),
    ];
    for (int i = 0; i < 26; i++) {
      final char = String.fromCharCode(65 + i);
      final code = String.fromCharCode(1 + i);
      keys.add(VirtualKey(label: char, input: code));
    }
    keys.add(VirtualKey(label: '[', input: '\x1b'));
    keys.add(VirtualKey(label: ']', input: '\x1d'));
    keys.add(VirtualKey(label: '\\', input: '\x1c'));
    return keys;
  }

  List<VirtualKey> get _altKeys {
    final keys = <VirtualKey>[
      VirtualKey(label: 'CANCEL', type: VirtualKeyType.reset),
    ];
    for (int i = 0; i < 26; i++) {
      final char = String.fromCharCode(97 + i);
      keys.add(VirtualKey(label: char.toUpperCase(), input: '\x1b$char'));
    }
    for (int i = 0; i <= 9; i++) {
      keys.add(VirtualKey(label: '$i', input: '\x1b$i'));
    }
    return keys;
  }

  List<VirtualKey> get _currentVirtualKeys {
    switch (_keyboardMode) {
      case VirtualKeyboardMode.ctrl:
        return _ctrlKeys;
      case VirtualKeyboardMode.alt:
        return _altKeys;
      case VirtualKeyboardMode.normal:
      default:
        return _normalKeys;
    }
  }

  @override
  void initState() {
    super.initState();
    // Force keyboard open on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestKeyboard();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _requestKeyboard() {
    // If node thinks it has focus but keyboard is gone, we must toggle it
    if (_inputFocusNode.hasFocus) {
      _inputFocusNode.unfocus();
      Future.delayed(Duration(milliseconds: 50), () {
        if (mounted) {
          _inputFocusNode.requestFocus();
          SystemChannels.textInput.invokeMethod('TextInput.show');
        }
      });
    } else {
      _inputFocusNode.requestFocus();
      SystemChannels.textInput.invokeMethod('TextInput.show');
    }
  }

  // --- CORE INPUT LOGIC ---

  void _sendToSession(String data) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    try {
      final activeSession = provider.activeConnectionsList.firstWhere(
        (s) => s.sessionId == widget.sessionId,
      );

      if (activeSession.session != null) {
        activeSession.session!.write(Uint8List.fromList(utf8.encode(data)));
      }
    } catch (e) {
      // Session might be closed
    }
  }

  void _handleTextChange(String value) {
    if (value.isEmpty) return;

    String char = value;

    // Apply Modifiers
    if (_ctrl) {
      if (char.length == 1) {
        int codeUnit = char.toLowerCase().codeUnitAt(0);
        if (codeUnit >= 97 && codeUnit <= 122) {
          // Ctrl+A = 1, Ctrl+Z = 26
          char = String.fromCharCode(codeUnit - 96);
        } else {
          if (char == '[') char = '\x1b';
          if (char == ']') char = '\x1d';
          if (char == '\\') char = '\x1c';
        }
      }
    }

    if (_alt) {
      char = '\x1b$char';
    }

    // Handle Newlines (TextField multiline sends \n, terminals expect \r)
    if (char == '\n') {
      char = '\r';
    }

    _sendToSession(char);
    _inputController.clear();
  }

  void _handleVirtualKey(VirtualKey key) {
    if (key.type == VirtualKeyType.toggleCtrl) {
      setState(() {
        _ctrl = !_ctrl;
        // Visual switch to Ctrl keyboard layout
        _keyboardMode = _ctrl
            ? VirtualKeyboardMode.ctrl
            : VirtualKeyboardMode.normal;
      });
      HapticFeedback.mediumImpact();
      return;
    }
    if (key.type == VirtualKeyType.toggleAlt) {
      setState(() {
        _alt = !_alt;
        _keyboardMode = _alt
            ? VirtualKeyboardMode.alt
            : VirtualKeyboardMode.normal;
      });
      HapticFeedback.mediumImpact();
      return;
    }
    if (key.type == VirtualKeyType.reset) {
      setState(() {
        _ctrl = false;
        _alt = false;
        _keyboardMode = VirtualKeyboardMode.normal;
      });
      HapticFeedback.lightImpact();
      return;
    }

    if (key.input != null) {
      _sendToSession(key.input!);
      HapticFeedback.lightImpact();
    }
  }

  void _handleRawKeyEvent(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      // Backspace
      if (event.logicalKey == LogicalKeyboardKey.backspace) {
        _sendToSession('\x7f');
      }
      // Enter (Some keyboards send this instead of text)
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        _sendToSession('\r');
      }
    }
  }

  // --- UI Logic ---

  void _disconnect() {
    Provider.of<ConnectionsProvider>(
      context,
      listen: false,
    ).disconnect(widget.sessionId);
    Navigator.of(context).pop();
  }

  void _setFontSize(int newSize) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    final currentConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );
    provider.updateConnectionFontSize(currentConnection.id, newSize);
  }

  void _setTheme(String themeName) {
    final provider = Provider.of<ConnectionsProvider>(context, listen: false);
    final currentConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );
    provider.updateConnectionTheme(currentConnection.id, themeName);
  }

  void _showFontSizeDialog(int currentSize) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Select Font Size'),
          children: [
            Container(
              width: double.maxFinite,
              height: 400,
              child: ListView(
                shrinkWrap: true,
                children: _fontSizes.map((size) {
                  return SimpleDialogOption(
                    onPressed: () {
                      _setFontSize(size);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('$size pt', style: TextStyle(fontSize: 16)),
                          if (size == currentSize)
                            Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showThemeDialog(String currentTheme) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: Text('Select Color Scheme'),
          children: [
            Container(
              width: double.maxFinite,
              height: 500,
              child: ListView(
                shrinkWrap: true,
                children: ThemeStore.themeNames.map((name) {
                  return SimpleDialogOption(
                    onPressed: () {
                      _setTheme(name);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(name, style: TextStyle(fontSize: 16)),
                          if (name == currentTheme)
                            Icon(
                              Icons.check,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConnectionsProvider>();
    final terminal = provider.getActiveTerminal(widget.sessionId);
    final liveConnection = provider.connections.firstWhere(
      (c) => c.id == widget.connection.id,
      orElse: () => widget.connection,
    );

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          '${liveConnection.alias} (${widget.sessionId.substring(0, 8)})',
        ),
        actions: [
          // --- NEW: Keyboard Toggle Button ---
          IconButton(
            icon: Icon(Icons.keyboard),
            onPressed: _requestKeyboard,
            tooltip: 'Show Keyboard',
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'disconnect') _disconnect();
              if (value == 'font_size')
                _showFontSizeDialog(liveConnection.fontSize);
              if (value == 'theme') _showThemeDialog(liveConnection.themeName);
            },
            itemBuilder: (ctx) => [
              PopupMenuItem<String>(
                value: 'font_size',
                child: Row(
                  children: [
                    Icon(Icons.format_size, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Font Size: ${liveConnection.fontSize}'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'theme',
                child: Row(
                  children: [
                    Icon(Icons.palette, color: Colors.purpleAccent),
                    SizedBox(width: 8),
                    Text('Theme: ${liveConnection.themeName}'),
                  ],
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'disconnect',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Disconnect Session'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: terminal == null
          ? Center(child: Text('Session not found or has been closed.'))
          : Stack(
              children: [
                Column(
                  children: [
                    // 1. Terminal Display
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _requestKeyboard,
                        child: TerminalView(
                          terminal,
                          textStyle: TerminalStyle(
                            fontFamily: 'JetBrainsMonoNerd',
                            fontSize: liveConnection.fontSize.toDouble(),
                          ),
                          theme: ThemeStore.getTheme(liveConnection.themeName),
                          readOnly: true, // We handle input manually
                        ),
                      ),
                    ),

                    // 2. Virtual Key Bar
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        border: Border(
                          top: BorderSide(
                            color: Theme.of(
                              context,
                            ).dividerColor.withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _currentVirtualKeys.length,
                        itemBuilder: (context, index) {
                          final key = _currentVirtualKeys[index];

                          Color? btnColor;
                          Color? textColor;

                          if (key.type == VirtualKeyType.reset) {
                            btnColor = colorScheme.errorContainer;
                            textColor = colorScheme.onErrorContainer;
                          } else if ((key.type == VirtualKeyType.toggleCtrl &&
                                  _keyboardMode == VirtualKeyboardMode.ctrl) ||
                              (key.type == VirtualKeyType.toggleAlt &&
                                  _keyboardMode == VirtualKeyboardMode.alt)) {
                            btnColor = colorScheme.primary;
                            textColor = colorScheme.onPrimary;
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.0,
                              vertical: 4.0,
                            ),
                            child: Material(
                              color: btnColor ?? Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => _handleVirtualKey(key),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  alignment: Alignment.center,
                                  constraints: BoxConstraints(minWidth: 48),
                                  child: Text(
                                    key.label,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'JetBrainsMonoNerd',
                                      color: textColor ?? colorScheme.onSurface,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // 3. Input Proxy
                Positioned(
                  bottom: -10,
                  left: 0,
                  width: 1,
                  height: 1,
                  child: RawKeyboardListener(
                    focusNode: FocusNode(),
                    onKey: (event) => _handleRawKeyEvent(event),
                    child: TextField(
                      controller: _inputController,
                      focusNode: _inputFocusNode,
                      autofocus: true,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      cursorColor: Colors.transparent,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(color: Colors.transparent, fontSize: 1),
                      onChanged: (val) => _handleTextChange(val),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

enum VirtualKeyType { input, toggleCtrl, toggleAlt, reset }

class VirtualKey {
  final String label;
  final String? input;
  final VirtualKeyType type;

  VirtualKey({
    required this.label,
    this.input,
    this.type = VirtualKeyType.input,
  });
}
