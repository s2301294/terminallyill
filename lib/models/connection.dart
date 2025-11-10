class Connection {
  final String id;
  final String alias;
  final String host;
  final int port;
  final String username;
  final String? password;

  Connection({
    required this.id,
    required this.alias,
    required this.host,
    required this.port,
    required this.username,
    this.password,
  });

  Connection copyWith({
    String? id,
    String? alias,
    String? host,
    int? port,
    String? username,
    String? password,
  }) {
    return Connection(
      id: id ?? this.id,
      alias: alias ?? this.alias,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
    );
  }
}
