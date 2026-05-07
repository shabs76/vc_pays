import 'package:walls_schedules_pay/src/api/base_api.dart';
import 'package:walls_schedules_pay/src/constants/gen.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/models/employees_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class DepartmentApi {
  DepartmentApi._();

  static const getProjectEmployeesEndpoint =
      '/employees/get/employee/list/paginated';
  static const getdepatmentEmployeesEndpoint =
      '/employees/get/employees/list';

  static Future<List<EmployeeModels>> getDepartmentEmployees({
    required String query,
  }) async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url: "${BaseApi.baseUrl}$getdepatmentEmployeesEndpoint?query=$query",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is List) {
      final List<EmployeeModels> employees = [];
      for (final item in ans["data"]) {
        employees.add(EmployeeModels.fromJson(item));
      }
      return employees;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Unsupported response, please make sure you are running the latest version of the app",
      );
    }

    throw CustomException("Unexpected response please try again later");
  }

  static Future<List<EmployeeModels>> getProjectEmployees({
    int page = 1,
  }) async {
    var userData = await UserInformationPrefStore.instance.getUserData();
    if (userData == null) {
      throw CustomException("User not logged in");
    }
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getProjectEmployeesEndpoint?query=${userData.projectId}&page=$page",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is List) {
      final List<EmployeeModels> employees = [];
      for (final item in ans["data"]) {
        employees.add(EmployeeModels.fromJson(item));
      }
      return employees;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Unsupported response, please make sure you are running the latest version of the app",
      );
    }

    throw CustomException("Unexpected response please try again later");
  }
}
