import '../models/connection.dart';

class SSHService {
  final Connection connection;
  SSHService(this.connection);

  Future<void> connect() async {
    await Future.delayed(Duration(milliseconds: 500));
  }

  Future<String> execute(String command) async {
    await Future.delayed(Duration(milliseconds: 200));
    return 'Executed: $command';
  }
}
