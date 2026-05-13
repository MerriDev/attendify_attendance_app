import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  // This class will be responsible for handling all the database operations
  static final DBHelper instance = DBHelper._init();
  DBHelper._init(); // This is a private constructor that will be used to create an instance of the DBHelper class
  static Database?
  _database; // This variable will hold the instance of the database

  // This getter will return the instance of the database if it is already initialized otherwise it will initialize the database and then return the instance of the database
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB(
      'entries.db',
    ); // This will initialize the database and create a new database file named entries.db in the device's local storage
    return _database!;
  }

  // This method will initialize the database and create a new database file if it does not exist
  Future<Database> _initDB(String filepath) async {
    final dbpath = await getDatabasesPath();
    final path = join(
      dbpath,
      filepath,
    ); // This will create the full path of the database file
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    ); // This will open the database and if the database does not exist it will call the _createDB method to create the database
  }

  // This method will create the database and the table in the database
  Future _createDB(Database db, int version) async {
    await db.execute('''
  CREATE TABLE entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    image_path TEXT)
''');
  }

  // This method will insert a new entry into the entries table in the database
  Future<void> addEntry(String name, String? imagePath) async {
    final db = await instance.database;
    await db.insert('entries', {'name': name, 'image_path': imagePath});
  }

  // This method will retrieve all the entries from the entries table in the database and return them as a list of strings
  Future<List<Map<String, dynamic>>> getEntries() async {
    final db = await instance.database;
    return db.query('entries');
  }

  // This method will delete an entry from the entries table in the database

  Future<void> deleteEntry(int id) async {
    final db = await instance.database;
    await db.delete('entries', where: 'id = ?', whereArgs: [id]);
  }
}
