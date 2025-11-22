import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/connection.dart';

class DatabaseHelper {
  static const _databaseName = "Connections.db";
  // BUMPED VERSION TO 4
  static const _databaseVersion = 4;
  static const table = 'connections';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE $table ADD COLUMN privateKey TEXT");
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE $table ADD COLUMN fontSize INTEGER DEFAULT 14",
          );
        }
        if (oldVersion < 4) {
          // Upgrade to v4: Add themeName
          await db.execute(
            "ALTER TABLE $table ADD COLUMN themeName TEXT DEFAULT 'Basic'",
          );
        }
      },
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $table (
            id TEXT PRIMARY KEY,
            alias TEXT NOT NULL,
            host TEXT NOT NULL,
            port INTEGER NOT NULL,
            username TEXT NOT NULL,
            password TEXT,
            privateKey TEXT,
            fontSize INTEGER DEFAULT 14,
            themeName TEXT DEFAULT 'Basic'
          )
          ''');
  }

  Future<int> insert(Connection connection) async {
    Database db = await instance.database;
    return await db.insert(
      table,
      connection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
    return await db.update(
      table,
      connection.toMap(),
      where: 'id = ?',
      whereArgs: [connection.id],
    );
  }

  Future<int> delete(String id) async {
    Database db = await instance.database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
