import 'package:walls_schedules_pay/src/api/base_api.dart';
import 'package:walls_schedules_pay/src/constants/gen.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class ManagementApi {
  ManagementApi._();

  static final String sendDepartmentMessageEndpoint =
      "/acts/send/message/to/department";
  static final String sendIndividualsMessageEndpoint =
      "/acts/send/message/to/individual";
  static const String getOtherManagersEndpoint = "/acts/get/manager/list";

  static Future<void> sendDepartmentMessage({
    required String departmentId,
    required String message,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$sendDepartmentMessageEndpoint",
      headers: {},
      data: {"departmentId": departmentId, "message": message},
    );
    if (ans.containsKey("state") && ans["state"] == successState) {
      return;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    }

    throw CustomException("Unexpected response please try again later");
  }

  static Future<void> sendIndividualsMessage({
    required List<String> phonNumbers,
    required String message,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$sendIndividualsMessageEndpoint",
      headers: {},
      data: {"phoneList": phonNumbers, "message": message},
    );
    if (ans.containsKey("state") && ans["state"] == successState) {
      return;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    }

    throw CustomException("Unexpected response please try again later");
  }

  static Future<List<UserDataModel>> getOtherManagers({
    String? query,
    int? roleMin,
    int? roleMax,
  }) async {
    final buffer = StringBuffer(
        "${BaseApi.baseUrl}$getOtherManagersEndpoint?query=${query ?? ""}");
    if (roleMin != null) buffer.write("&roleMin=$roleMin");
    if (roleMax != null) buffer.write("&roleMax=$roleMax");

    final ans = await BaseApi.getDataApiRequestGeneral(
      url: buffer.toString(),
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is List) {
      List<UserDataModel> managers = [];
      for (var i = 0; i < ans["data"].length; i++) {
        managers.add(UserDataModel.fromJson(ans["data"][i]));
      }
      return managers;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    }

    throw CustomException("Unexpected response, please try again later");
  }
}
