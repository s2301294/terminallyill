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
}
