import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/car.dart';
import '../models/maintenance.dart';

// Сервис для работы с локальной SQLite-базой данных.
class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const _databaseName = 'car_care.db';
  static const _databaseVersion = 1;

  static const carTable = 'cars';
  static const maintenanceTable = 'maintenance';

  Database? _database;

  // Инициализация БД при старте приложения.
  Future<void> init() async {
    await database;
  }

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $carTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        mileage INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $maintenanceTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        carId INTEGER NOT NULL,
        type TEXT NOT NULL,
        mileage INTEGER NOT NULL,
        date TEXT NOT NULL,
        cost REAL NOT NULL,
        FOREIGN KEY (carId) REFERENCES $carTable(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> createCar(Car car) async {
    final db = await database;
    return db.insert(carTable, car.toMap());
  }

  Future<List<Car>> getCars() async {
    final db = await database;
    final maps = await db.query(carTable, orderBy: 'id DESC');
    return maps.map(Car.fromMap).toList();
  }

  Future<int> updateCar(Car car) async {
    final db = await database;
    return db.update(
      carTable,
      car.toMap(),
      where: 'id = ?',
      whereArgs: [car.id],
    );
  }

  Future<int> deleteCar(int id) async {
    final db = await database;
    return db.delete(carTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createMaintenance(Maintenance maintenance) async {
    final db = await database;
    return db.insert(maintenanceTable, maintenance.toMap());
  }

  Future<List<Maintenance>> getMaintenanceByCarId(int carId) async {
    final db = await database;
    final maps = await db.query(
      maintenanceTable,
      where: 'carId = ?',
      whereArgs: [carId],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map(Maintenance.fromMap).toList();
  }

  Future<double> getTotalCostByCarId(int carId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(cost) as total FROM $maintenanceTable WHERE carId = ?',
      [carId],
    );
    final total = result.first['total'];
    if (total == null) {
      return 0;
    }
    return (total as num).toDouble();
  }

  Future<int> updateMaintenance(Maintenance maintenance) async {
    final db = await database;
    return db.update(
      maintenanceTable,
      maintenance.toMap(),
      where: 'id = ?',
      whereArgs: [maintenance.id],
    );
  }

  Future<int> deleteMaintenance(int id) async {
    final db = await database;
    return db.delete(maintenanceTable, where: 'id = ?', whereArgs: [id]);
  }
}
