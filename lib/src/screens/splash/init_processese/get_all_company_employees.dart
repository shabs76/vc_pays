import 'dart:developer' as dev;

import 'package:walls_schedules_pay/src/api/department_api.dart';
import 'package:walls_schedules_pay/src/local_store/sqlite/db.dart';
import 'package:walls_schedules_pay/src/models/employees_modules.dart';

class GetAllCompanyEmployees {
  // Private constructor
  GetAllCompanyEmployees._();

  // Single instance
  static final GetAllCompanyEmployees _instance = GetAllCompanyEmployees._();

  // Factory constructor to return the same instance
  factory GetAllCompanyEmployees() => _instance;

  // Getter for the instance (alternative access method)
  static GetAllCompanyEmployees get instance => _instance;

  Future<void> loopGetAllEmployees() async {
    int page = 1;
    while (true) {
      final employees = await _getEmployees(page: page);
      dev.log("Employees fetched------: ${employees.length} :-------");
      if (employees.isEmpty) break;
      await _saveEmployees(employees);
      page++;
    }
  }

  Future<List<EmployeeModels>> _getEmployees({int page = 1}) async {
    dev.log("Fetching employees, page: $page");
    return await DepartmentApi.getProjectEmployees(page: page);
  }

  Future<void> _saveEmployees(List<EmployeeModels> employees) async {
    SqliteDb db = SqliteDb();
    int empAdded = 0;
    for (var emp in employees) {
      empAdded += await db.insertEmployee(emp);
    }
    // implement development logging
    dev.log("Total Employees added to local DB: $empAdded");
  }
}
