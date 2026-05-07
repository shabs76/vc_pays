import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:walls_schedules_pay/src/app.dart';
import 'package:walls_schedules_pay/src/dialogs/login_has_expired_popup.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class BaseApi {
  BaseApi._();
  static const String local = "http://192.168.0.12:2400";
  static const String staging = "https://test.hr.api.walls.co.tz";
  static const String production = "https://hr.api.walls.co.tz";

  static const String baseUrl =
      kDebugMode ? local : production;

  static Future<Map<String, dynamic>> getDataApiRequestGeneral({
    required String url,
    required Map<String, String> headers,
  }) async {
    http.Response? response;
    // add headers
    headers.addAll({"Content-Type": "application/json"});
    if (kDebugMode) {
      await Future.delayed(Duration(milliseconds: 1300));
    }
    // get login token
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      headers.addAll({
        "Log-Sec": loginData.loginSecret,
        "Log-Key": loginData.loginKey,
      });
    }

    try {
      response = await http.get(Uri.parse(url), headers: headers);
    } catch (e) {
      // throw not connected to internet
      Map<String, dynamic> body = {
        "state": "error",
        "data": "No internet connection",
        "adv": "none",
      };
      return body;
    }
    return genResponseProcess(response: response);
  }

  static Future<Map<String, dynamic>> sendPostApiRequestGeneral({
    required String url,
    required Map<String, dynamic> data,
    required Map<String, String> headers,
  }) async {
    http.Response? response;
    // add headers
    headers.addAll({"Content-Type": "application/json"});
    // get login token
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      headers.addAll({
        "Log-Sec": loginData.loginSecret,
        "Log-Key": loginData.loginKey,
      });
    }
    try {
      response = await http.post(
        Uri.parse(url),
        body: jsonEncode(data),
        headers: headers,
      );
    } catch (e) {
      // throw not connected to internet
      Map<String, dynamic> body = {
        "state": "error",
        "data": "No internet connection",
        "adv": "none",
      };
      return body;
    }
    return genResponseProcess(response: response);
  }

  static Future<Map<String, dynamic>> sendPutApiRequestGeneral({
    required String url,
    required Map<String, dynamic> data,
    required Map<String, String> headers,
  }) async {
    http.Response? response;
    // add headers
    headers.addAll({"Content-Type": "application/json"});
    // get login token
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      headers.addAll({
        "Log-Sec": loginData.loginSecret,
        "Log-Key": loginData.loginKey,
      });
    }
    try {
      response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
    } catch (e) {
      // throw not connected to internet
      Map<String, dynamic> body = {
        "state": "error",
        "data": "No internet connection",
        "adv": "none",
      };
      return body;
    }
    return genResponseProcess(response: response);
  }

  static Future<Map<String, dynamic>> sendDeleteApiRequestGeneral({
    required String url,
    required Map<String, dynamic> data,
    required Map<String, String> headers,
  }) async {
    http.Response? response;
    // add headers
    headers.addAll({"Content-Type": "application/json"});
    // get login token
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      headers.addAll({
        "Log-Sec": loginData.loginSecret,
        "Log-Key": loginData.loginKey,
      });
    }
    try {
      response = await http.delete(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
    } catch (e) {
      // throw not connected to internet
      Map<String, dynamic> body = {
        "state": "error",
        "data": "No internet connection",
        "adv": "none",
      };
      return body;
    }
    return genResponseProcess(response: response);
  }

  static Future<Uint8List> getBytesDataApiRequestGeneral({
    required String url,
    required Map<String, String> headers,
  }) async {
    http.Response? response;
    // add headers
    headers.addAll({"Content-Type": "application/json"});
    // get login token
    final userStore = UserInformationPrefStore.instance;
    final loginData = await userStore.getLoginInfo();
    if (loginData != null) {
      headers.addAll({
        "Log-Sec": loginData.loginSecret,
        "Log-Key": loginData.loginKey,
      });
    }

    try {
      response = await http.get(Uri.parse(url), headers: headers);
    } catch (e) {
      // throw not connected to internet
      throw CustomException(
        "No internet Connection. Please check your internet and try again",
      );
    }
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }

    Map<String, dynamic> mpData = genResponseProcess(response: response);
    if (mpData.containsKey("data") && mpData["data"] is String) {
      throw CustomException(mpData["data"]);
    }

    throw CustomException("Unexpected response from the server was returned");
  }

  static Map<String, dynamic> genResponseProcess({
    required http.Response response,
  }) {
    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 202) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "Server bad response!!!. Please contact support.",
          "adv": "none",
        };
        return body;
      }
    } else if (response.statusCode == 400) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "Invalid data was sent. Please try again",
          "adv": "none",
        };
        return body;
      }
    } else if (response.statusCode == 401) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "You have no access to this service please login",
          "adv": "logout",
        };
        return body;
      }
    } else if (response.statusCode == 403) {
      if (ourNavigatorKey.currentContext != null) {
        openNotLoginErrorDialog(context: ourNavigatorKey.currentContext!);
      }
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "You have no access to this service please login",
          "adv": "logout",
        };
        return body;
      }
    } else if (response.statusCode == 404) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "Resource does not exist.",
          "adv": "none",
        };
        return body;
      }
    } else if (response.statusCode == 409) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "Conflicting error.",
          "adv": "none",
        };
        return body;
      }
    } else if (response.statusCode == 500) {
      try {
        var body = jsonDecode(response.body) as Map<String, dynamic>;
        return body;
      } catch (e) {
        Map<String, dynamic> body = {
          "state": "error",
          "data": "Process has failed due to an error. Please try again",
          "adv": "none",
        };
        return body;
      }
    }

    Map<String, dynamic> body = {
      "state": "error",
      "data": "Unknown error has occurred! please try again",
      "adv": "none",
    };
    return body;
  }
}
