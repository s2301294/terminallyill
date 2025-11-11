class Connection {
  String id;
  String alias;
  String host;
  int port;
  String username;
  String? password;

  Connection({
    required this.id,
    required this.alias,
    required this.host,
    required this.port,
    required this.username,
    this.password,
  });

  // Convert a Connection into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alias': alias,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
    };
  }

  // Create a Connection from a Map
  factory Connection.fromMap(Map<String, dynamic> map) {
    return Connection(
      id: map['id'],
      alias: map['alias'],
      host: map['host'],
      port: map['port'],
      username: map['username'],
      password: map['password'],
    );
  }
}