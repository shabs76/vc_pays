import 'package:vcsl_pay/src/api/base_api.dart';
import 'package:vcsl_pay/src/constants/gen.dart';
import 'package:vcsl_pay/src/local_store/pref_store/user_information.dart';
import 'package:vcsl_pay/src/models/gen_models.dart';
import 'package:vcsl_pay/src/models/user_data_modules.dart';
import 'package:vcsl_pay/src/tools/formarters.dart';

class AuthApi {
  final String _loginEndpoint = "/auth/login/manager";
  final String _getLogedInUserEndpoint = "/acts/get/manager/details";
  final String _changePasswordEndpoint = "/acts/update/manager/password";
  final String _logoutEndpoint = "/auth/logout/manager";
  final String _changeUserDataEndpoint = "/acts/update/manager/details";

  Future<LoginDataModel> login({
    required String email,
    required String password,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$_loginEndpoint",
      data: {"email": email, "password": password},
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      LoginDataModel logData = LoginDataModel.fromJson(ans["data"]);
      UserInformationPrefStore.instance.saveLoginInfo(logData);
      return logData;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] != successState) {
      throw CustomException("Failed to login, due to unknown server error");
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Failed to login, unexpected server response. Make sure you are using correct version of the app",
      );
    }

    throw CustomException(
      "Unknown respose from server. Please try again later",
    );
  }

  Future<UserDataModel> getLogedInUser() async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url: "${BaseApi.baseUrl}$_getLogedInUserEndpoint",
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      UserDataModel user = UserDataModel.fromJson(ans["data"]);
      UserInformationPrefStore.instance.saveUserData(user);
      return user;
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] != successState) {
      throw CustomException(
        "Failed to get user data, due to unknown server error",
      );
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Failed to get user data, unexpected server response. Make sure you are using correct version of the app",
      );
    }

    throw CustomException(
      "Unknown respose from server. Please try again later",
    );
  }

  Future<AnswerState> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final ans = await BaseApi.sendPutApiRequestGeneral(
      url: "${BaseApi.baseUrl}$_changePasswordEndpoint",
      data: {"oldPassword": oldPassword, "newPassword": newPassword},
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return AnswerState(state: successState, data: ans["data"], adv: "none");
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] != successState) {
      throw CustomException(
        "Failed to change password, due to unknown server error",
      );
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Failed to change password, unexpected server response. Make sure you are using correct version of the app",
      );
    }

    throw CustomException(
      "Unknown respose from server. Please try again later",
    );
  }

  Future<AnswerState> userDataUpdate({
    required UserDataUpdateModel userData,
  }) async {
    final ans = await BaseApi.sendPutApiRequestGeneral(
      url: "${BaseApi.baseUrl}$_changeUserDataEndpoint",
      data: userData.toJson(),
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return AnswerState(state: successState, data: ans["data"], adv: "none");
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] != successState) {
      throw CustomException(
        "Failed to update user data, due to unknown server error",
      );
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Failed to update user data, unexpected server response. Make sure you are using correct version of the app",
      );
    }

    throw CustomException(
      "Unknown respose from server. Please try again later",
    );
  }

  Future<AnswerState> logout() async {
    final loginData =
        await UserInformationPrefStore.instance.getLoginInfo();
    final ans = await BaseApi.sendPostApiRequestGeneral(
      data: {
        "loginKey": loginData?.loginKey ?? "",
        "loginSecret": loginData?.loginSecret ?? "",
      },
      url: "${BaseApi.baseUrl}$_logoutEndpoint",
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return AnswerState(state: successState, data: ans["data"], adv: "none");
    } else if (ans.containsKey("state") &&
        ans["state"] != successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      throw CustomException(ans["data"]);
    } else if (ans.containsKey("state") && ans["state"] != successState) {
      throw CustomException("Failed to logout, due to unknown server error");
    } else if (ans.containsKey("state") && ans["state"] == successState) {
      throw CustomException(
        "Failed to logout, unexpected server response. Make sure you are using correct version of the app",
      );
    }

    throw CustomException(
      "Unknown respose from server. Please try again later",
    );
  }
}
