class Connection {
  String id;
  String alias;
  String host;
  int port;
  String username;
  String? password;
  String? privateKey; // <-- ADD THIS FIELD

  Connection({
    required this.id,
    required this.alias,
    required this.host,
    required this.port,
    required this.username,
    this.password,
    this.privateKey, // <-- ADD THIS TO CONSTRUCTOR
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alias': alias,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
      'privateKey': privateKey, // <-- ADD THIS TO MAP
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
      privateKey: map['privateKey'], // <-- ADD THIS FROM MAP
    );
  }
}