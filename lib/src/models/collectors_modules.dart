import 'package:walls_schedules_pay/src/constants/enums.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class CashCollectorInfoModule {
  String collectionId;
  String collectorId;
  String collectorName;
  String collectorPhone;
  String collectorBioId;
  String collectorIdNumber;
  String beneficiaryId;
  String beneficiaryName;
  String beneficiaryPhone;
  String beneficiaryBioId;
  String beneficiaryIdNumber;
  String witnessId;
  String witnessName;
  CashCollectorStatusEnum status;
  String creationTime;
  String updatedTime;

  CashCollectorInfoModule({
    required this.collectionId,
    required this.collectorId,
    required this.collectorName,
    required this.collectorPhone,
    required this.collectorBioId,
    required this.collectorIdNumber,
    required this.beneficiaryId,
    required this.beneficiaryName,
    required this.beneficiaryPhone,
    required this.beneficiaryBioId,
    required this.beneficiaryIdNumber,
    required this.witnessId,
    required this.witnessName,
    required this.status,
    required this.creationTime,
    required this.updatedTime,
  });

  factory CashCollectorInfoModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "collectionId": String collectionId,
        "collectorId": String collectorId,
        "collectorName": String collectorName,
        "collectorPhone": String collectorPhone,
        "collectorBioId": String collectorBioId,
        "collectorIdNumber": String collectorIdNumber,
        "beneficiaryId": String beneficiaryId,
        "beneficiaryName": String beneficiaryName,
        "beneficiaryPhone": String beneficiaryPhone,
        "beneficiaryBioId": String beneficiaryBioId,
        "beneficiaryIdNumber": String beneficiaryIdNumber,
        "witnessId": String witnessId,
        "witnessName": String witnessName,
        "status": String status,
        "creationTime": String creationTime,
        "updatedTime": String updatedTime,
      } =>
        CashCollectorInfoModule(
          collectionId: collectionId,
          collectorId: collectorId,
          collectorName: collectorName,
          collectorPhone: collectorPhone,
          collectorBioId: collectorBioId,
          collectorIdNumber: collectorIdNumber,
          beneficiaryId: beneficiaryId,
          beneficiaryName: beneficiaryName,
          beneficiaryPhone: beneficiaryPhone,
          beneficiaryBioId: beneficiaryBioId,
          beneficiaryIdNumber: beneficiaryIdNumber,
          witnessId: witnessId,
          witnessName: witnessName,
          status: CashCollectorStatusEnum.getFromBckName(status),
          creationTime: creationTime,
          updatedTime: updatedTime,
        ),
      _ => throw CustomException("Failed to process cash collector info data"),
    };
  }
}

// collector info model
class CollectorInfoModules {
  String collectorId;
  String firstName;
  String lastName;
  String phone;
  String bioId;
  String idNumber;
  int beneficiaryCount;
  CollectorInfoModules({
    required this.collectorId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.bioId,
    required this.idNumber,
    required this.beneficiaryCount,
  });

  factory CollectorInfoModules.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "collectorId": String collectorId,
        "firstName": String firstName,
        "lastName": String lastName,
        "phone": String phone,
        "bioId": String bioId,
        "idNumber": String idNumber,
        "beneficiaryCount": num beneficiaryCount,
      } =>
        CollectorInfoModules(
          collectorId: collectorId,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          bioId: bioId,
          idNumber: idNumber,
          beneficiaryCount: beneficiaryCount.toInt(),
        ),
      _ => throw CustomException("Failed to process collector info data"),
    };
  }
}

// Beneficiary Info Model
class BeneficiaryInfoModel {
  String beneficiaryId;
  String collectorId;
  String firstName;
  String lastName;
  String phone;
  String bioId;
  String idNumber;
  double totalCollected;

  BeneficiaryInfoModel({
    required this.beneficiaryId,
    required this.collectorId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.bioId,
    required this.idNumber,
    required this.totalCollected,
  });

  factory BeneficiaryInfoModel.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "beneficiaryId": String beneficiaryId,
        "collectorId": String collectorId,
        "firstName": String firstName,
        "lastName": String lastName,
        "phone": String phone,
        "bioId": String bioId,
        "idNumber": String idNumber,
        "totalCollected": num totalCollected,
      } =>
        BeneficiaryInfoModel(
          beneficiaryId: beneficiaryId,
          collectorId: collectorId,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          bioId: bioId,
          idNumber: idNumber,
          totalCollected: totalCollected.toDouble(),
        ),
      _ => throw CustomException("Failed to process beneficiary info data"),
    };
  }
}

class GroupedPaymentModule {
  EmployeeInfoModule employeeInfo;
  List<PaymentListGetModule> payments;

  GroupedPaymentModule({required this.employeeInfo, required this.payments});

  factory GroupedPaymentModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "employeeInfo": Map<String, dynamic> employeeInfo,
        "payments": List<dynamic> payments,
      } =>
        GroupedPaymentModule(
          employeeInfo: EmployeeInfoModule.fromJson(employeeInfo),
          payments:
              payments.isEmpty ? [] : payments.map((e) => PaymentListGetModule.fromJson(e)).toList(),
        ),
      _ => throw CustomException("Failed to process grouped payment data"),
    };
  }
}

class EmployeeInfoModule {
  String employeeId;
  String fname;
  String lname;
  String phone;
  String passportSize;
  String idNumber;
  String departmentId;
  String roleId;
  String groupId;
  double payHour;
  double overTimeHour;
  EmployeeStatusEnum status;
  int marks;
  String creatorId;
  String createdTime;

  EmployeeInfoModule({
    required this.employeeId,
    required this.fname,
    required this.lname,
    required this.phone,
    required this.passportSize,
    required this.idNumber,
    required this.departmentId,
    required this.roleId,
    required this.groupId,
    required this.payHour,
    required this.overTimeHour,
    required this.status,
    required this.marks,
    required this.creatorId,
    required this.createdTime,
  });

  factory EmployeeInfoModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "employeeId": String employeeId,
        "fname": String fname,
        "lname": String lname,
        "phone": String phone,
        "idNumber": String idNumber,
        "departmentId": String departmentId,
        "roleId": String roleId,
        "groupId": String groupId,
        "payHour": num payHour,
        "overTimeHour": num overTimeHour,
        "status": String status,
        "marks": num marks,
        "creatorId": String creatorId,
        "createdTime": String createdTime,
      } =>
        EmployeeInfoModule(
          employeeId: employeeId,
          fname: fname,
          lname: lname,
          phone: phone,
          passportSize: json["passportSize"] ?? "",
          idNumber: idNumber,
          departmentId: departmentId,
          roleId: roleId,
          groupId: groupId,
          payHour: payHour.toDouble(),
          overTimeHour: overTimeHour.toDouble(),
          status: EmployeeStatusEnum.getFromBckName(status),
          marks: marks.toInt(),
          creatorId: creatorId,
          createdTime: createdTime,
        ),
      _ => throw CustomException("Failed to process employee info data"),
    };
  }
}

class PaymentListGetModule {
  String payListId;
  String employeeId;
  String idNumber;
  String reportId;
  String employeeShiftId;
  String shiftId;
  DateTime shiftDate;
  String shiftName;
  double amount;
  PaymentStatusEnum status;
  DateTime createdAt;

  PaymentListGetModule({
    required this.payListId,
    required this.employeeId,
    required this.idNumber,
    required this.reportId,
    required this.employeeShiftId,
    required this.shiftId,
    required this.shiftDate,
    required this.shiftName,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory PaymentListGetModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "payListId": String payListId,
        "employeeId": String employeeId,
        "idNumber": String idNumber,
        "reportId": String reportId,
        "employeeShiftId": String employeeShiftId,
        "shiftId": String shiftId,
        "shiftDate": String shiftDate,
        "shiftName": String shiftName,
        "amount": num amount,
        "status": String status,
        "createdAt": String createdAt,
      } =>
        PaymentListGetModule(
          payListId: payListId,
          employeeId: employeeId,
          idNumber: idNumber,
          reportId: reportId,
          employeeShiftId: employeeShiftId,
          shiftId: shiftId,
          shiftDate: DateTime.parse(shiftDate),
          shiftName: shiftName,
          amount: amount.toDouble(),
          status: PaymentStatusEnum.getFromBckName(status),
          createdAt: DateTime.parse(createdAt),
        ),
      _ => throw CustomException("Failed to process payment list data"),
    };
  }
}

// Cash Collector Setup Model
class CashCollectorSetupModel {
  String collectorId;
  String beneficiaryId;
  String beneficiaryPin;

  CashCollectorSetupModel({
    required this.collectorId,
    required this.beneficiaryId,
    required this.beneficiaryPin,
  });

  Map<String, dynamic> toJson() {
    return {
      "collectorId": collectorId,
      "beneficiaryId": beneficiaryId,
      "beneficiaryPin": beneficiaryPin,
    };
  }
}

class CashCollectionRequest {
  String collectorId;
  String issuerOTP;
  List<String> payListIds;
  String collectorPin;

  CashCollectionRequest({
    required this.collectorId,
    required this.issuerOTP,
    required this.payListIds,
    required this.collectorPin,
  });

  Map<String, dynamic> toJson() {
    return {
      "collectorId": collectorId,
      "issuerOTP": issuerOTP,
      "payListIds": payListIds,
      "collectorPin": collectorPin,
    };
  }
}
