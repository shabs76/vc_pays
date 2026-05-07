import 'package:intl/intl.dart';
import 'package:walls_schedules_pay/src/api/base_api.dart';
import 'package:walls_schedules_pay/src/constants/gen.dart';
import 'package:walls_schedules_pay/src/local_store/pref_store/user_information.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class FinanceApi {
  FinanceApi._();
  static const String getFinanceSummaryEndPoint = "/finance/my/summary";
  static const String getEmployeesForFinanceEndPoint =
      "/employees/get/employee/list/paginated/advance";
  static const String getPendingPaymentsEndPoint =
      "/finance/employee/"; // employeeId comes next
  static const String getPaymentHistoryEndPoint =
      "/finance/employee/"; // employeeId comes next
  static const String getMoneyForPaymentEndPoint =
      "/finance/payment-list/"; // id number comes next
  static const String makePaymentEndPoint = "/finance/process-cash-payment";
  static const String generatePaymentListEndPoint =
      "/finance/generate-payment-lists";
  static const String getPaymentListEndPoint = "/finance/payment-list";
  static const String getPrimaryPendingAmountEndPoint =
      "/finance/primary-total-pending-amount";
  static const String getCashFlowStatementEndPoint =
      "/finance/cash-flow-statement"; // query comes next
  static const String makeCashDepositEndpoint = "/finance/process-cash-deposit";
  static const String cancelPaymentEndpoint = "/finance/reset-payment-to-base";
  static const String makeCashReturnEndpoint = "/finance/cashier-cash-returns";
  static const String cashDisbursementEndpoint = "/finance/cash-disbursement-to-cashiers";

  static Future<FinanceSummaryModule> getFinanceSummary() async {
    var userData = await UserInformationPrefStore.instance.getUserData();
    if (userData == null) {
      throw CustomException("User not logged in");
    }
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getFinanceSummaryEndPoint?query=${userData.projectId}",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map<String, dynamic>) {
      return FinanceSummaryModule.fromJson(ans["data"]);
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

  static Future<FinanceEmployeePaginatedModule> getEmployeesForFinance({
    int page = 1,
    String query = "",
    int limit = 30,
  }) async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getEmployeesForFinanceEndPoint?query=$query&page=$page&limit=$limit",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map<String, dynamic>) {
      return FinanceEmployeePaginatedModule.fromJson(ans["data"]);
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

  static Future<PendingPaymentResponseModule> getPendingPayments({
    required String employeeId,
    int page = 1,
    int limit = 30,
  }) async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getPendingPaymentsEndPoint$employeeId/pending/payments?page=$page&limit=$limit",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return PendingPaymentResponseModule.fromJson(ans["data"]);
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

  static Future<PaymentHistoryResponseModule> getPaymentHistory({
    required String employeeId,
    int page = 1,
    int limit = 30,
  }) async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getPaymentHistoryEndPoint$employeeId/payment/history?page=$page&limit=$limit",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return PaymentHistoryResponseModule.fromJson(ans["data"]);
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

  static Future<PaymentListResponseModule> getPaymentList({
    int page = 1,
    int limit = 50,
    String? query,
  }) async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url: "${BaseApi.baseUrl}$getPaymentListEndPoint?page=$page&limit=$limit&query=${Uri.encodeComponent(query ?? "")}",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return PaymentListResponseModule.fromJson(ans["data"]);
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

  static Future<List<PendingMoneyForPaymentModule>> getMoneyForPayment({
    required String idNumber,
  }) async {
    final encodedIdNumber = Uri.encodeComponent(idNumber);
    final ans = await BaseApi.getDataApiRequestGeneral(
      url: "${BaseApi.baseUrl}$getMoneyForPaymentEndPoint$encodedIdNumber",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is List) {
      final List<PendingMoneyForPaymentModule> payments = [];
      for (final item in ans["data"]) {
        payments.add(PendingMoneyForPaymentModule.fromJson(item));
      }
      return payments;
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

  static Future<double> getPrimaryPendingAmount() async {
    final ans = await BaseApi.getDataApiRequestGeneral(
      url: "${BaseApi.baseUrl}$getPrimaryPendingAmountEndPoint",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        (ans["data"] is int || ans["data"] is double)) {
      final num val = ans["data"] as num;
      return val.toDouble();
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

  // start_date, end_date in yyyy-MM-dd format, page, limit
  static Future<StatementResponseModule> getCashFlowStatement({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int limit = 50,
  }) async {
    final String start = DateFormat('yyyy-MM-dd').format(startDate);
    final String end = DateFormat('yyyy-MM-dd').format(endDate);
    final ans = await BaseApi.getDataApiRequestGeneral(
      url:
          "${BaseApi.baseUrl}$getCashFlowStatementEndPoint?start_date=$start&end_date=$end&page=$page&limit=$limit",
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return StatementResponseModule.fromJson(ans["data"]);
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

  // POSTS

  static Future<MakePaymentResponseModule> makePayment({
    required MakePaymentsModule paymentData,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$makePaymentEndPoint",
      data: paymentData.toJson(),
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return MakePaymentResponseModule.fromJson(ans["data"]);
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

  static Future<GeneratePaymentListResponseModule> generatePaymentList() async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$generatePaymentListEndPoint",
      data: {},
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is Map) {
      return GeneratePaymentListResponseModule.fromJson(ans["data"]);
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

  static Future<String> makeCashDeposit({
    required DepositMoneyModule data,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$makeCashDepositEndpoint",
      data: data.toJson(),
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return ans["data"];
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

  static Future<String> cancelPaymentPenaltyRequ({
    required CancelPaymentPenalty data
  }) async {
    final ans = await BaseApi.sendPutApiRequestGeneral(
      url: "${BaseApi.baseUrl}$cancelPaymentEndpoint",
      data: data.toJson(),
      headers: {},
    );

    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return ans["data"];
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

  static Future<String> makeCashReturn({
    required CashierCashReturnModule data,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$makeCashReturnEndpoint",
      data: data.toJson(),
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return ans["data"];
    } else if (ans.containsKey("state") &&
        ans["state"] == successState) {
      return "Cash return processed successfully";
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

  static Future<String> cashDisbursement({
    required CashDisbursementToCashier data,
  }) async {
    final ans = await BaseApi.sendPostApiRequestGeneral(
      url: "${BaseApi.baseUrl}$cashDisbursementEndpoint",
      data: data.toJson(),
      headers: {},
    );
    if (ans.containsKey("state") &&
        ans["state"] == successState &&
        ans.containsKey("data") &&
        ans["data"] is String) {
      return ans["data"];
    } else if (ans.containsKey("state") &&
        ans["state"] == successState) {
      return "Cash disbursement processed successfully";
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
