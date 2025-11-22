class Connection {
  String id;
  String alias;
  String host;
  int port;
  String username;
  String? password;
  String? privateKey;
  int fontSize; // <-- NEW FIELD

  Connection({
    required this.id,
    required this.alias,
    required this.host,
    required this.port,
    required this.username,
    this.password,
    this.privateKey,
    this.fontSize = 14, // <-- Default to 14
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
      'fontSize': fontSize, // <-- Add to Map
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
      fontSize: map['fontSize'] ?? 14, // <-- Read from Map (default 14 if null)
    );
  }
}
