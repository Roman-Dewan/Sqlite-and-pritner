import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHandler {
  Database? _database;

  Future<Database?> get database async {
    // If database is already initialized then return it
    if (_database != null) return _database;

    // If database is not initialized then initialize it
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, "myDataBase.db");

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute("""
          CREATE TABLE DatabaseTable(
            id INTEGER PRIMARY KEY,
            name TEXT,
            age INTEGER
          )
        """);
      },
    );
    return _database;
  }

  Future<void> insertData(Map<String, dynamic> data) async {
    Database? db = await database;

    await db!.insert(
      "DatabaseTable",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    debugPrint(jsonEncode(data));
    debugPrint("Data has been inserted");
  }

  Future<List<Map<String, dynamic>>> readData() async {
    Database? db = await database;

    final list = await db!.query("DatabaseTable");

    debugPrint(list.toString());
    return list;
  }
}
