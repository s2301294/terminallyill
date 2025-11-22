class Connection {
  String id;
  String alias;
  String host;
  int port;
  String username;
  String? password;
  String? privateKey;
  int fontSize;
  String themeName; // <-- NEW FIELD

  Connection({
    required this.id,
    required this.alias,
    required this.host,
    required this.port,
    required this.username,
    this.password,
    this.privateKey,
    this.fontSize = 14,
    this.themeName = 'Basic', // <-- Default to Basic
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alias': alias,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
      'privateKey': privateKey,
      'fontSize': fontSize,
      'themeName': themeName, // <-- Map it
    };
  }

  factory Connection.fromMap(Map<String, dynamic> map) {
    return Connection(
      id: map['id'],
      alias: map['alias'],
      host: map['host'],
      port: map['port'],
      username: map['username'],
      password: map['password'],
      privateKey: map['privateKey'],
      fontSize: map['fontSize'] ?? 14,
      themeName: map['themeName'] ?? 'Basic', // <-- Read it
    );
  }
}
