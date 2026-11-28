import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/food_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();

  DatabaseHelper._();

  static Database? _database;

  // Return the existing database or initialize it.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'wow_wings.db');

    return await openDatabase(path, version: 1, onCreate: createDatabase);
  }

  // Create the tables and populate the initial menu.
  Future<void> createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');

    await seedFoodItems(db);
  }

  Future<void> seedFoodItems(Database db) async {
    List<FoodItem> foodItems = [
      FoodItem(name: 'Classic Buffalo Wings', price: 14.99),
      FoodItem(name: 'Honey Garlic Wings', price: 14.99),
      FoodItem(name: 'BBQ Wings', price: 14.99),
      FoodItem(name: 'Spicy Garlic Wings', price: 15.99),
      FoodItem(name: 'Cajun Wings', price: 15.99),
      FoodItem(name: 'Lemon Pepper Wings', price: 14.99),
      FoodItem(name: 'Sweet Chili Wings', price: 15.99),
      FoodItem(name: 'Teriyaki Wings', price: 14.99),
      FoodItem(name: 'Boneless Wings', price: 13.99),
      FoodItem(name: 'Chicken Tenders', price: 12.99),
      FoodItem(name: 'Chicken Burger', price: 11.99),
      FoodItem(name: 'Buffalo Chicken Wrap', price: 12.99),
      FoodItem(name: 'French Fries', price: 5.99),
      FoodItem(name: 'Loaded Fries', price: 8.99),
      FoodItem(name: 'Onion Rings', price: 6.99),
      FoodItem(name: 'Mozzarella Sticks', price: 8.99),
      FoodItem(name: 'Garlic Bread', price: 5.49),
      FoodItem(name: 'Caesar Salad', price: 7.99),
      FoodItem(name: 'Soft Drink', price: 2.49),
      FoodItem(name: 'Bottled Water', price: 1.99),
    ];

    for (FoodItem item in foodItems) {
      await db.insert('food_items', item.toMap());
    }
  }

  // Retrieve all food items from the database.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;

    final List<Map<String, dynamic>> results = await db.query('food_items');

    return results.map((item) {
      return FoodItem.fromMap(item);
    }).toList();
  }
}
