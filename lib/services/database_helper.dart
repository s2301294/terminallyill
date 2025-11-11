import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/connection.dart';

class DatabaseHelper {
  static const _databaseName = "Connections.db";
  static const _databaseVersion = 2;
  static const table = 'connections';

  // Make this a singleton class
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Opens the database (and creates it if it doesn't exist)
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  // SQL code to create the database table
  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $table (
            id TEXT PRIMARY KEY,
            alias TEXT NOT NULL,
            host TEXT NOT NULL,
            port INTEGER NOT NULL,
            username TEXT NOT NULL,
            password TEXT
            privateKey TEXT 
          )
          ''');
  }

  // Helper methods

  Future<int> insert(Connection connection) async {
    Database db = await instance.database;
    return await db.insert(table, connection.toMap());
  }

  Future<List<Connection>> getAllConnections() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(table);

    return List.generate(maps.length, (i) {
      return Connection.fromMap(maps[i]);
    });
  }

  Future<int> update(Connection connection) async {
    Database db = await instance.database;
    return await db.update(table, connection.toMap(),
        where: 'id = ?', whereArgs: [connection.id]);
  }

  Future<int> delete(String id) async {
    Database db = await instance.database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}