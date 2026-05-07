import 'package:intl/intl.dart';
import 'package:walls_schedules_pay/src/constants/enums.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class EmployeeModels {
  String employeeId;
  String fname;
  String lname;
  String phone;
  String fingerPrint;
  String idNumber;
  String bioId;
  String nida;
  String tin;
  String nssf;
  String departmentId;
  String departmentName;
  String roleId;
  String roleName;
  String groupId;
  String groupName;
  double payHour;
  double overTimeHour;
  int marks;
  EmployeeStatusEnum status;
  DateTime createdTime;

  EmployeeModels({
    required this.employeeId,
    required this.fname,
    required this.lname,
    required this.phone,
    required this.fingerPrint,
    required this.idNumber,
    required this.bioId,
    required this.nida,
    required this.tin,
    required this.nssf,
    required this.departmentId,
    required this.departmentName,
    required this.roleId,
    required this.roleName,
    required this.groupId,
    required this.groupName,
    required this.payHour,
    required this.overTimeHour,
    required this.marks,
    required this.status,
    required this.createdTime,
  });

  factory EmployeeModels.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "employeeId": String employeeId,
        "fname": String fname,
        "lname": String lname,
        "phone": String phone,
        "fingerPrint": String fingerPrint,
        "idNumber": String idNumber,
        "bioId": String bioId,
        "nida": String nida,
        "tin": String tin,
        "nssf": String nssf,
        "departmentId": String departmentId,
        "departmentName": String departmentName,
        "roleId": String roleId,
        "roleName": String roleName,
        "groupId": String groupId,
        "groupName": String groupName,
        "payHour": num payHour,
        "overTimeHour": num overTimeHour,
        "marks": num marks,
        "status": String status,
        "createdTime": String createdTime,
      } =>
        EmployeeModels(
          employeeId: employeeId,
          fname: fname,
          lname: lname,
          phone: phone,
          fingerPrint: fingerPrint,
          idNumber: idNumber,
          bioId: bioId,
          nida: nida,
          tin: tin,
          nssf: nssf,
          departmentId: departmentId,
          departmentName: departmentName,
          roleId: roleId,
          roleName: roleName,
          groupId: groupId,
          groupName: groupName,
          payHour: payHour.toDouble(),
          overTimeHour: overTimeHour.toDouble(),
          marks: marks.toInt(),
          status: EmployeeStatusEnum.getFromBckName(status),
          createdTime: DateTime.parse(createdTime),
        ),
      _ => throw CustomException("Failed to process employee data"),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      "employeeId": employeeId,
      "fname": fname,
      "lname": lname,
      "phone": phone,
      "fingerPrint": fingerPrint,
      "idNumber": idNumber,
      "departmentId": departmentId,
      "departmentName": departmentName,
      "roleId": roleId,
      "roleName": roleName,
      "groupId": groupId,
      "groupName": groupName,
      "payHour": payHour,
      "overTimeHour": overTimeHour,
      "marks": marks,
      "status": status.backName,
      "createdTime": DateFormat('yyyy-MM-dd HH:mm:ss').format(createdTime),
    };
  }
}
