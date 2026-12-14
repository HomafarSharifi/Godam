import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class GodamDatabase {
  GodamDatabase._();
  static final GodamDatabase instance = GodamDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database case final database?) return database;
    final directory = await getApplicationDocumentsDirectory();
    final db = await openDatabase(
      p.join(directory.path, 'godam.db'),
      version: 2,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          quantity REAL NOT NULL CHECK(quantity >= 0),
          unit TEXT NOT NULL,
          purchase_price INTEGER NOT NULL CHECK(purchase_price >= 0),
          selling_price INTEGER NOT NULL CHECK(selling_price >= 0)
        )''');
        await db.execute('''CREATE TABLE expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount INTEGER NOT NULL CHECK(amount > 0),
          category TEXT NOT NULL,
          date TEXT NOT NULL,
          description TEXT
        )''');
        await db.execute('''CREATE TABLE sales (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          total INTEGER NOT NULL CHECK(total >= 0)
        )''');
        await db.execute('''CREATE TABLE sale_lines (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sale_id INTEGER NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
          item_id INTEGER NOT NULL REFERENCES items(id) ON DELETE RESTRICT,
          item_name TEXT NOT NULL,
          quantity REAL NOT NULL CHECK(quantity > 0),
          unit_price INTEGER NOT NULL CHECK(unit_price >= 0),
          subtotal INTEGER NOT NULL CHECK(subtotal >= 0)
        )''');
        await db.execute('''CREATE TABLE IF NOT EXISTS app_profile (
          id INTEGER PRIMARY KEY CHECK(id = 1),
          user_name TEXT NOT NULL,
          shop_name TEXT NOT NULL
        )''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''CREATE TABLE IF NOT EXISTS app_profile (
            id INTEGER PRIMARY KEY CHECK(id = 1),
            user_name TEXT NOT NULL,
            shop_name TEXT NOT NULL
          )''');
        }
      },
    );
    _database = db;
    return db;
  }
}
