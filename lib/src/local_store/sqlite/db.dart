import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:walls_schedules_pay/src/local_store/sqlite/constants.dart';
import 'package:walls_schedules_pay/src/models/employees_modules.dart';

class SqliteDb {
  late Future<Database> database;

  SqliteDb() {
    database = _initDb();
  }

  Future<Database> _initDb() async {
    WidgetsFlutterBinding.ensureInitialized();
    return openDatabase(
      join(await getDatabasesPath(), SqliteConstants.databaseName),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ${SqliteConstants.employeesTable} (
            employeeId TEXT PRIMARY KEY,
            fname TEXT,
            lname TEXT,
            phone TEXT,
            fingerPrint TEXT,
            idNumber TEXT,
            departmentId TEXT,
            departmentName TEXT,
            roleId TEXT,
            roleName TEXT,
            groupId TEXT,
            groupName TEXT,
            payHour REAL,
            overTimeHour REAL,
            marks INTEGER,
            status TEXT,
            createdTime TEXT
          )
          ''');
      },
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (db, oldVersion, newVersion) async {},
    );
  }

  //========= EMPLOYEES ===========//
  //Insert Employee
  Future<int> insertEmployee(EmployeeModels employee) async {
    final db = await database;
    return await db.insert(
      SqliteConstants.employeesTable,
      employee.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //Get Employees with filter
  Future<List<EmployeeModels>> getEmployees({
    String? where,
    List<Object>? whereArgs,
  }) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      SqliteConstants.employeesTable,
      where: where != null && whereArgs != null ? where : null,
      whereArgs: whereArgs != null && where != null ? whereArgs : null,
    );
    return List.generate(maps.length, (i) {
      return EmployeeModels.fromJson(maps[i]);
    });
  }

  //Update Employee
  Future<int> updateEmployee(EmployeeModels employee) async {
    final db = await database;
    return await db.update(
      SqliteConstants.employeesTable,
      employee.toJson(),
      where: 'employeeId = ?',
      whereArgs: [employee.employeeId],
    );
  }
}
