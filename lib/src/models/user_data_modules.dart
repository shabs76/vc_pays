import 'package:walls_schedules_pay/src/tools/formarters.dart';

class LoginDataModel {
  final String loginKey;
  final String loginSecret;

  LoginDataModel({required this.loginKey, required this.loginSecret});

  factory LoginDataModel.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {"loginKey": String loginKey, "loginSecret": String loginSecret} =>
        LoginDataModel(loginKey: loginKey, loginSecret: loginSecret),
      _ => throw CustomException("Failed to process login information"),
    };
  }

  Map<String, dynamic> toJson() {
    return {"loginKey": loginKey, "loginSecret": loginSecret};
  }
}

class UserDataModel {
  String managerId;
  String fname;
  String lname;
  String email;
  String phone;
  String status;
  String roleId;
  String roleName;
  String projectName;
  String projectId;
  String creationDate;

  UserDataModel({
    required this.creationDate,
    required this.email,
    required this.fname,
    required this.lname,
    required this.managerId,
    required this.phone,
    required this.roleId,
    required this.roleName,
    required this.status,
    required this.projectName,
    required this.projectId,
  });

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "managerId": String managerId,
        "fname": String fname,
        "lname": String lname,
        "email": String email,
        "phone": String phone,
        "status": String status,
        "roleId": String roleId,
        "roleName": String roleName,
        "creationDate": String creationDate,
        "projectName": String projectName,
        "projectId": String projectId,
      } =>
        UserDataModel(
          creationDate: creationDate,
          email: email,
          fname: fname,
          lname: lname,
          managerId: managerId,
          phone: phone,
          roleId: roleId,
          roleName: roleName,
          status: status,
          projectName: projectName,
          projectId: projectId,
        ),
      _ => throw CustomException("Failed to process user information"),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      "managerId": managerId,
      "fname": fname,
      "lname": lname,
      "email": email,
      "phone": phone,
      "status": status,
      "roleId": roleId,
      "roleName": roleName,
      "projectName": projectName,
      "projectId": projectId,
      "creationDate": creationDate,
    };
  }
}

class UserDataUpdateModel {
  String fname;
  String lname;
  String email;
  String phone;
  String roleId;

  UserDataUpdateModel({
    required this.email,
    required this.fname,
    required this.lname,
    required this.phone,
    required this.roleId,
  });

  factory UserDataUpdateModel.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "fname": String fname,
        "lname": String lname,
        "email": String email,
        "phone": String phone,
        "roleId": String roleId,
      } =>
        UserDataUpdateModel(
          email: email,
          fname: fname,
          lname: lname,
          phone: phone,
          roleId: roleId,
        ),
      _ => throw CustomException("Failed to process user information"),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      "fname": fname,
      "lname": lname,
      "email": email,
      "phone": phone,
      "roleId": roleId,
    };
  }
}
