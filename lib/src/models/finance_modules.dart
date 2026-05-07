import 'package:walls_schedules_pay/src/constants/enums.dart';
import 'package:walls_schedules_pay/src/models/employees_modules.dart';
import 'package:walls_schedules_pay/src/models/gen_models.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class ActiveCashierModule {
  final String managerId;
  final String firstname;
  final String lastname;
  final String email;
  final String phone;
  final String managerStatus;
  final String roleId;
  final String roleName;
  final String projectId;
  final DateTime creationDate;

  ActiveCashierModule({
    required this.managerId,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.phone,
    required this.managerStatus,
    required this.roleId,
    required this.roleName,
    required this.projectId,
    required this.creationDate,
  });

  factory ActiveCashierModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "managerId": String managerId,
        "firstname": String firstname,
        "lastname": String lastname,
        "email": String email,
        "phone": String phone,
        "managerStatus": String managerStatus,
        "roleId": String roleId,
        "roleName": String roleName,
        "projectId": String projectId,
        "creationDate": String creationDate,
      } =>
        ActiveCashierModule(
          managerId: managerId,
          firstname: firstname,
          lastname: lastname,
          email: email,
          phone: phone,
          managerStatus: managerStatus,
          roleId: roleId,
          roleName: roleName,
          projectId: projectId,
          creationDate: DateTime.parse(creationDate),
        ),
      _ => throw CustomException("Failed to process active cashier data"),
    };
  }
}

class FinanceSummaryModule {
  final String managerId;
  final String managerName;
  final String managerRoleName;
  final double totalAllocations;
  final double totalPayments;
  final double totalReturns;
  final double remainingBalance;
  final int paymentCount;

  FinanceSummaryModule({
    required this.managerId,
    required this.managerName,
    required this.managerRoleName,
    required this.totalAllocations,
    required this.totalPayments,
    required this.totalReturns,
    required this.remainingBalance,
    required this.paymentCount,
  });

  factory FinanceSummaryModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "managerId": String managerId,
        "managerName": String managerName,
        "managerRoleName": String managerRoleName,
        "totalAllocations": num totalAllocations,
        "totalPayments": num totalPayments,
        "totalReturns": num totalReturns,
        "remainingBalance": num remainingBalance,
        "paymentCount": int paymentCount,
      } =>
        FinanceSummaryModule(
          managerId: managerId,
          managerName: managerName,
          managerRoleName: managerRoleName,
          totalAllocations: totalAllocations.toDouble(),
          totalPayments: totalPayments.toDouble(),
          totalReturns: totalReturns.toDouble(),
          remainingBalance: remainingBalance.toDouble(),
          paymentCount: paymentCount,
        ),
      _ => throw CustomException("Failed to process finance summary data"),
    };
  }
}

class FinanceEmployeeModels {
  final String employeeId;
  final String fname;
  final String lname;
  final String phone;
  final String pin;
  final String fingerPrint;
  final String idNumber;
  final String departmentId;
  final String departmentName;
  final String roleId;
  final String roleName;
  final String groupId;
  final String groupName;
  final double payHour;
  final double overTimeHour;
  final double marks;
  final String passportSize;
  final EmployeeStatusEnum status;
  final String creatorId;
  final DateTime createdTime;

  FinanceEmployeeModels({
    required this.employeeId,
    required this.fname,
    required this.lname,
    required this.phone,
    required this.pin,
    required this.fingerPrint,
    required this.idNumber,
    required this.departmentId,
    required this.departmentName,
    required this.roleId,
    required this.roleName,
    required this.groupId,
    required this.groupName,
    required this.payHour,
    required this.overTimeHour,
    required this.marks,
    required this.passportSize,
    required this.status,
    required this.creatorId,
    required this.createdTime,
  });

  factory FinanceEmployeeModels.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "employeeId": String employeeId,
        "fname": String fname,
        "lname": String lname,
        "phone": String phone,
        "Pin": String pin,
        "fingerPrint": String fingerPrint,
        "idNumber": String idNumber,
        "departmentId": String departmentId,
        "departmentName": String departmentName,
        "roleId": String roleId,
        "roleName": String roleName,
        "groupId": String groupId,
        "groupName": String groupName,
        "payHour": num payHour,
        "overTimeHour": num overTimeHour,
        "marks": num marks,
        "passportSize": String passportSize,
        "status": String status,
        "creatorId": String creatorId,
        "createdTime": String createdTime,
      } =>
        FinanceEmployeeModels(
          employeeId: employeeId,
          fname: fname,
          lname: lname,
          phone: phone,
          pin: pin,
          fingerPrint: fingerPrint,
          idNumber: idNumber,
          departmentId: departmentId,
          departmentName: departmentName,
          roleId: roleId,
          roleName: roleName,
          groupId: groupId,
          groupName: groupName,
          payHour: payHour.toDouble(),
          overTimeHour: overTimeHour.toDouble(),
          marks: marks.toDouble(),
          passportSize: passportSize,
          status: EmployeeStatusEnum.getFromBckName(status),
          creatorId: creatorId,
          createdTime: DateTime.parse(createdTime),
        ),
      _ => throw CustomException("Failed to process employee data"),
    };
  }
}

class FinanceEmployeePaginatedModule {
  final List<FinanceEmployeeModels> employees;
  final PaginationInfoModule paginationInfo;

  FinanceEmployeePaginatedModule({
    required this.employees,
    required this.paginationInfo,
  });

  factory FinanceEmployeePaginatedModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {"employees": List data, "pagination": Map<String, dynamic> pagination} =>
        FinanceEmployeePaginatedModule(
          employees:
              data.map((e) => FinanceEmployeeModels.fromJson(e)).toList(),
          paginationInfo: PaginationInfoModule.fromJson(pagination),
        ),
      _ => throw CustomException("Failed to process paginated employee data"),
    };
  }
}

class PendingPaymentModule {
  final String payListId;
  final String employeeId;
  final String idNumber;
  final String reportId;
  final String employeeShiftId;
  final String shiftId;
  final DateTime shiftDate;
  final String shiftName;
  final double amount;
  final PaymentStatusEnum status;
  final DateTime createdAt;

  PendingPaymentModule({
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

  factory PendingPaymentModule.fromJson(Map<String, dynamic> json) {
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
        PendingPaymentModule(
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
      _ => throw CustomException("Failed to process pending payment data"),
    };
  }
}

class PendingPaymentResponseModule {
  final PaginationInfoModule paginationInfo;
  final List<PendingPaymentModule> pendingList;
  final double totalPaid;

  PendingPaymentResponseModule({
    required this.paginationInfo,
    required this.pendingList,
    required this.totalPaid,
  });

  factory PendingPaymentResponseModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "pagination": Map<String, dynamic> pagination,
        "pendingList": List pendingList,
        "totalPaid": num totalPaid,
      } =>
        PendingPaymentResponseModule(
          paginationInfo: PaginationInfoModule.fromJson(pagination),
          pendingList:
              pendingList.map((e) => PendingPaymentModule.fromJson(e)).toList(),
          totalPaid: totalPaid.toDouble(),
        ),
      _ => throw CustomException("Failed to process pending payment response"),
    };
  }
}

class PaymentHistoryResponseModule {
  final PaginationInfoModule paginationInfo;
  final double totalPaid;
  final List<PaymentHistoryItemModule> transactions;

  PaymentHistoryResponseModule({
    required this.paginationInfo,
    required this.totalPaid,
    required this.transactions,
  });

  factory PaymentHistoryResponseModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "pagination": Map<String, dynamic> pagination,
        "totalPaid": num totalPaid,
        "transactions": List transactions,
      } =>
        PaymentHistoryResponseModule(
          paginationInfo: PaginationInfoModule.fromJson(pagination),
          totalPaid: totalPaid.toDouble(),
          transactions:
              transactions
                  .map((e) => PaymentHistoryItemModule.fromJson(e))
                  .toList(),
        ),
      _ => throw CustomException("Failed to process payment history data"),
    };
  }
}

class PaymentHistoryItemModule {
  final String paymentId;
  final String receiverId;
  final String receiverFirstName;
  final String receiverLastName;
  final String receiverPhone;
  final String issuerId;
  final String issuerFirstName;
  final String issuerLastName;
  final String issuerPhone;
  final String issuerRole;
  final String issuerRoleRank;
  final double amount;
  final DateTime creationTime;

  PaymentHistoryItemModule({
    required this.paymentId,
    required this.receiverId,
    required this.receiverFirstName,
    required this.receiverLastName,
    required this.receiverPhone,
    required this.issuerId,
    required this.issuerFirstName,
    required this.issuerLastName,
    required this.issuerPhone,
    required this.issuerRole,
    required this.issuerRoleRank,
    required this.amount,
    required this.creationTime,
  });

  factory PaymentHistoryItemModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "paymentId": String paymentId,
        "receiverId": String receiverId,
        "receiverFirstName": String receiverFirstName,
        "receiverLastName": String receiverLastName,
        "receiverPhone": String receiverPhone,
        "issuerId": String issuerId,
        "issuerFirstName": String issuerFirstName,
        "issuerLastName": String issuerLastName,
        "issuerPhone": String issuerPhone,
        "issuerRole": String issuerRole,
        "issuerRoleRank": String issuerRoleRank,
        "amount": num amount,
        "creationTime": String creationTime,
      } =>
        PaymentHistoryItemModule(
          paymentId: paymentId,
          receiverId: receiverId,
          receiverFirstName: receiverFirstName,
          receiverLastName: receiverLastName,
          receiverPhone: receiverPhone,
          issuerId: issuerId,
          issuerFirstName: issuerFirstName,
          issuerLastName: issuerLastName,
          issuerPhone: issuerPhone,
          issuerRole: issuerRole,
          issuerRoleRank: issuerRoleRank,
          amount: amount.toDouble(),
          creationTime: DateTime.parse(creationTime),
        ),
      _ => throw CustomException("Failed to process payment history item data"),
    };
  }
}

class PendingMoneyForPaymentModule {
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

  PendingMoneyForPaymentModule({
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

  factory PendingMoneyForPaymentModule.fromJson(Map<String, dynamic> json) {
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
        PendingMoneyForPaymentModule(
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
      _ => throw CustomException("Failed to process pending money data"),
    };
  }
}

class PaymentListItemModule {
  String payListId;
  String employeeId;
  String firstName;
  String lastName;
  String phone;
  String idNumber;
  String departmentName;
  String reportId;
  double amount;
  PaymentStatusEnum status;
  DateTime createdAt;
  DateTime shiftDate;
  String shiftName;

  PaymentListItemModule({
    required this.payListId,
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.idNumber,
    required this.departmentName,
    required this.reportId,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.shiftDate,
    required this.shiftName,
  });

  factory PaymentListItemModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "payListId": String payListId,
        "employeeId": String employeeId,
        "firstName": String firstName,
        "lastName": String lastName,
        "phone": String phone,
        "idNumber": String idNumber,
        "departmentName": String departmentName,
        "reportId": String reportId,
        "amount": num amount,
        "status": String status,
        "createdAt": String createdAt,
        "shiftDate": String shiftDate,
        "shiftName": String shiftName,
      } =>
        PaymentListItemModule(
          payListId: payListId,
          employeeId: employeeId,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          idNumber: idNumber,
          departmentName: departmentName,
          reportId: reportId,
          amount: amount.toDouble(),
          status: PaymentStatusEnum.getFromBckName(status),
          createdAt: DateTime.parse(createdAt),
          shiftDate: DateTime.parse(shiftDate),
          shiftName: shiftName,
        ),
      _ => throw CustomException("Failed to process payment list item data"),
    };
  }
}

class PaymentListResponseModule {
  final List<PaymentListItemModule> payments;
  final double total;
  final PaginationInfoModule paginationInfo;

  PaymentListResponseModule({
    required this.payments,
    required this.total,
    required this.paginationInfo,
  });

  factory PaymentListResponseModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "payments": List payments,
        "total": num total,
        "pagination": Map<String, dynamic> pagination,
      } =>
        PaymentListResponseModule(
          payments:
              payments.map((e) => PaymentListItemModule.fromJson(e)).toList(),
          total: total.toDouble(),
          paginationInfo: PaginationInfoModule.fromJson(pagination),
        ),
      _ => throw CustomException("Failed to process payment list data"),
    };
  }
}

class MakePaymentsModule {
  double totalAmount;
  List<String> payListIds;
  String receiverId;
  String? issuerOTP;
  String? receiverPin;
  EmployeeModels? receiverData;
  MakePaymentsModule({
    required this.totalAmount,
    required this.payListIds,
    required this.receiverId,
    this.receiverData,
    this.issuerOTP,
    this.receiverPin,
  });

  Map<String, dynamic> toJson() {
    return {
      "payListIds": payListIds,
      "receiverId": receiverId,
      if (issuerOTP != null) "issuerOTP": issuerOTP,
      if (receiverPin != null) "receiverPin": receiverPin,
    };
  }
}

class MakePaymentResponseModule {
  final String paymentId;
  final String receiverId;
  final String issuerId;
  final int processedCount;
  final List<String> payListIds;
  final DateTime creationTime;
  final String message;

  MakePaymentResponseModule({
    required this.paymentId,
    required this.receiverId,
    required this.issuerId,
    required this.processedCount,
    required this.payListIds,
    required this.creationTime,
    required this.message,
  });

  factory MakePaymentResponseModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "paymentId": String paymentId,
        "receiverId": String receiverId,
        "issuerId": String issuerId,
        "processedCount": int processedCount,
        "payListIds": List payListIds,
        "creationTime": String creationTime,
        "message": String message,
      } =>
        MakePaymentResponseModule(
          paymentId: paymentId,
          receiverId: receiverId,
          issuerId: issuerId,
          processedCount: processedCount,
          payListIds: payListIds.map((e) => e.toString()).toList(),
          creationTime: DateTime.parse(creationTime),
          message: message,
        ),
      _ => throw CustomException("Failed to process make payment response"),
    };
  }
}

class GeneratePaymentListResponseModule {
  final String message;
  final int processedCount;

  GeneratePaymentListResponseModule({
    required this.message,
    required this.processedCount,
  });

  factory GeneratePaymentListResponseModule.fromJson(
    Map<String, dynamic> json,
  ) {
    return switch (json) {
      {"message": String message, "processedCount": String processedCount} =>
        GeneratePaymentListResponseModule(
          message: message,
          processedCount: int.parse(processedCount),
        ),
      _ =>
        throw CustomException(
          "Failed to process generate payment list response",
        ),
    };
  }
}

class StatementTransactionModule {
  final DateTime date;
  final String description;
  final TransactionTypeEnum type;
  final double amount;
  final double balance;
  final String reference;
  final String receiver;
  final String issuer;

  StatementTransactionModule({
    required this.date,
    required this.description,
    required this.type,
    required this.amount,
    required this.balance,
    required this.reference,
    required this.receiver,
    required this.issuer,
  });

  factory StatementTransactionModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "date": String date,
        "description": String description,
        "type": String type,
        "amount": num amount,
        "balance": num balance,
        "reference": String reference,
        "receiver": String receiver,
        "issuer": String issuer,
      } =>
        StatementTransactionModule(
          date: DateTime.parse(date),
          description: description,
          type: TransactionTypeEnum.getFromBckName(type),
          amount: amount.toDouble(),
          balance: balance.toDouble(),
          reference: reference,
          receiver: receiver,
          issuer: issuer,
        ),
      _ =>
        throw CustomException("Failed to process statement transaction data"),
    };
  }
}

class StatementResponseModule {
  final DateTime startDate;
  final DateTime endDate;
  final double openingBalance;
  final double closingBalance;
  final double totalInflow;
  final double totalOutflow;
  final double netFlow;
  final int periodDays;
  final List<StatementTransactionModule> transactions;
  final PaginationInfoModule paginationInfo;

  StatementResponseModule({
    required this.startDate,
    required this.endDate,
    required this.openingBalance,
    required this.closingBalance,
    required this.totalInflow,
    required this.totalOutflow,
    required this.netFlow,
    required this.periodDays,
    required this.transactions,
    required this.paginationInfo,
  });

  factory StatementResponseModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "startDate": String startDate,
        "endDate": String endDate,
        "openingBalance": num openingBalance,
        "closingBalance": num closingBalance,
        "totalInflow": num totalInflow,
        "totalOutflow": num totalOutflow,
        "netFlow": num netFlow,
        "periodDays": int periodDays,
        "transactions": List transactions,
        "pagination": Map<String, dynamic> pagination,
      } =>
        StatementResponseModule(
          startDate: DateTime.parse(startDate),
          endDate: DateTime.parse(endDate),
          openingBalance: openingBalance.toDouble(),
          closingBalance: closingBalance.toDouble(),
          totalInflow: totalInflow.toDouble(),
          totalOutflow: totalOutflow.toDouble(),
          netFlow: netFlow.toDouble(),
          periodDays: periodDays,
          transactions:
              transactions
                  .map((e) => StatementTransactionModule.fromJson(e))
                  .toList(),
          paginationInfo: PaginationInfoModule.fromJson(pagination),
        ),
      _ => throw CustomException("Failed to process statement data"),
    };
  }
}

class DepositMoneyModule {
  String receiverId;
  String receiverPassword;
  double amount;
  String reason;
  UserDataModel receiverData;

  DepositMoneyModule({
    required this.receiverId,
    required this.receiverPassword,
    required this.amount,
    required this.reason,
    required this.receiverData,
  });

  Map<String, dynamic> toJson() {
    return {
      "receiverId": receiverId,
      "receiverPassword": receiverPassword,
      "amount": amount,
      "reason": reason,
    };
  }
}

class CancelPaymentPenalty {
  String paymentListID;
  String reason;

  CancelPaymentPenalty({
    required this.paymentListID,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      "paymentListID": paymentListID,
      "reason": reason,
    };
  }
}

class CashierCashReturnModule {
  String cashierOTP;
  String receiverId;
  String receiverPassword;
  double amount;
  bool isClosing;
  String reason;

  CashierCashReturnModule({
    required this.cashierOTP,
    required this.receiverId,
    required this.receiverPassword,
    required this.amount,
    required this.isClosing,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      "cashierOTP": cashierOTP,
      "receiverId": receiverId,
      "receiverPassword": receiverPassword,
      "amount": amount,
      "isClosing": isClosing,
      "reason": reason,
    };
  }
}
class CashDisbursementToCashier {
  String cashierId;
  String cashierPassword;
  double amount;
  String reason;

  CashDisbursementToCashier({
    required this.cashierId,
    required this.cashierPassword,
    required this.amount,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      "cashierId": cashierId,
      "cashierPassword": cashierPassword,
      "amount": amount,
      "reason": reason,
    };
  }
}