import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/order_plan.dart';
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

    return await openDatabase(
      path,
      version: 2,
      onCreate: createDatabase,
      onUpgrade: upgradeDatabase,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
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
    await createOrderTables(db);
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

  // Create the tables used to store order plans.
  Future<void> createOrderTables(Database db) async {
    await db.execute('''
    CREATE TABLE order_plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      budget REAL NOT NULL,
      total_cost REAL NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE order_plan_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_plan_id INTEGER NOT NULL,
      food_name TEXT NOT NULL,
      food_price REAL NOT NULL,
      FOREIGN KEY (order_plan_id)
        REFERENCES order_plans(id)
        ON DELETE CASCADE
    )
  ''');
  }

  // Upgrade an existing database without deleting its data.
  Future<void> upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await createOrderTables(db);
    }
  }

  // Save an order plan and its selected food items.
  Future<int> saveOrderPlan(
    OrderPlan plan,
    List<FoodItem> selectedItems,
  ) async {
    final db = await database;

    return await db.transaction((txn) async {
      final orderId = await txn.insert('order_plans', plan.toMap());

      for (FoodItem item in selectedItems) {
        await txn.insert('order_plan_items', {
          'order_plan_id': orderId,
          'food_name': item.name,
          'food_price': item.price,
        });
      }

      return orderId;
    });
  }

  // Retrieve all order plans, newest date first.
  Future<List<OrderPlan>> getOrderPlans() async {
    final db = await database;

    final results = await db.query('order_plans', orderBy: 'date DESC');

    return results.map((item) {
      return OrderPlan.fromMap(item);
    }).toList();
  }

  // Search for order plans matching the selected date.
  Future<List<OrderPlan>> getOrderPlansByDate(String date) async {
    final db = await database;

    final results = await db.query(
      'order_plans',
      where: 'date = ?',
      whereArgs: [date],
    );

    return results.map((item) {
      return OrderPlan.fromMap(item);
    }).toList();
  }

  // Retrieve the food items belonging to a saved order.
  Future<List<FoodItem>> getOrderPlanItems(int orderId) async {
    final db = await database;

    final results = await db.query(
      'order_plan_items',
      where: 'order_plan_id = ?',
      whereArgs: [orderId],
    );

    return results.map((item) {
      return FoodItem(
        name: item['food_name'] as String,
        price: (item['food_price'] as num).toDouble(),
      );
    }).toList();
  }

  // Insert a new food item into the menu.
  Future<int> addFoodItem(FoodItem item) async {
    final db = await database;

    return await db.insert('food_items', item.toMap());
  }

  // Update an existing food item using its ID.
  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;

    return await db.update(
      'food_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // Delete a food item using its ID.
  Future<int> deleteFoodItem(int id) async {
    final db = await database;

    return await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }

  // Delete an existing order plan using its ID.
  Future<int> deleteOrderPlan(int id) async {
    final db = await database;

    return await db.delete('order_plans', where: 'id = ?', whereArgs: [id]);
  }

  // Update an existing order plan and its selected food items.
  Future<int> updateOrderPlan(
    OrderPlan plan,
    List<FoodItem> selectedItems,
  ) async {
    final db = await database;

    if (plan.id == null) {
      throw ArgumentError('Order plan ID is required');
    }

    return await db.transaction((txn) async {
      final updatedRows = await txn.update(
        'order_plans',
        {
          'date': plan.date,
          'budget': plan.budget,
          'total_cost': plan.totalCost,
        },
        where: 'id = ?',
        whereArgs: [plan.id],
      );

      if (updatedRows == 0) {
        return 0;
      }

      // Remove the previously selected food items.
      await txn.delete(
        'order_plan_items',
        where: 'order_plan_id = ?',
        whereArgs: [plan.id],
      );

      // Insert the newly selected food items.
      for (FoodItem item in selectedItems) {
        await txn.insert('order_plan_items', {
          'order_plan_id': plan.id,
          'food_name': item.name,
          'food_price': item.price,
        });
      }

      return updatedRows;
    });
  }
}
