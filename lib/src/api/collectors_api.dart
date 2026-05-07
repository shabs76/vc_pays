import 'package:walls_schedules_pay/src/api/base_api.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class CollectorsApi {
  CollectorsApi._();

  static const String getCashCollectorsEndpoint =
      "/finance/get/collector/"; // employeeId comes next
  static const String assignCashCollectorEndpoint =
      "/finance/setup-cash-collector";
  static const String removeCashCollectorEndpoint =
      "/finance/remove-cash-collector";
  static const String chsngaeCashCollectorStatusEndpoint =
      "/finance/change-cash-collector";
  static const String getAvailableCollectorsEndpoint =
      "/finance/get/collectors";
  static const String getListOfBeneficiariesOfGivenCollectorEndpoint =
      "/finance/get/beneficiary/total/collected";
  static const String getMoneyForPaymentCollectionEndpoint =
      "/finance/get/collector/money/for/collection/"; // collectorId comes next
  static const String collectMoneyForPaymentEndpoint =
      "/finance/process-cash-collection";

  static Future<List<CashCollectorInfoModule>> getCashCollectorsApi({
    required String employeeId,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$getCashCollectorsEndpoint$employeeId";
    final Map<String, String> headers = {};

    final response =
        await BaseApi.getDataApiRequestGeneral(url: url, headers: headers);

    if (response["state"] == "success" && response["data"] != null && response["data"] is List) {
      final List<dynamic> data = response["data"];
      return data
          .map((e) => CashCollectorInfoModule.fromJson(e))
          .toList(growable: false);
    } else if(response["state"] == "success") {
      throw CustomException("Unxpected data format received");
    } else {
      throw CustomException(response["data"] ?? "Failed to get cash collectors");
    }
  }

  static Future<void> assignCashCollectorApi({
    required CashCollectorSetupModel collectorSetup,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$assignCashCollectorEndpoint";
    final Map<String, String> headers = {};
    
    final response = await BaseApi.sendPostApiRequestGeneral(
      url: url,
      data: collectorSetup.toJson(),
      headers: headers,
    );

    if (response["state"] == "success") {
      return;
    } else {
      throw CustomException(response["data"] ?? "Failed to assign cash collector");
    }
  }

  static Future<void> removeCashCollectorApi({
    required CashCollectorSetupModel collectionInfo,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$removeCashCollectorEndpoint";
    final Map<String, String> headers = {};
    
    final response = await BaseApi.sendPutApiRequestGeneral(
      url: url,
      data: collectionInfo.toJson(),
      headers: headers,
    );

    if (response["state"] == "success") {
      return;
    } else {
      throw CustomException(response["data"] ?? "Failed to remove cash collector");
    }
  }

  static Future<void> changeCashCollectorStatusApi({
    required CashCollectorSetupModel changeData,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$chsngaeCashCollectorStatusEndpoint";
    final Map<String, String> headers = {};
    
    final response = await BaseApi.sendPutApiRequestGeneral(
      url: url,
      data: changeData.toJson(),
      headers: headers,
    );

    if (response["state"] == "success") {
      return;
    } else {
      throw CustomException(response["data"] ?? "Failed to change cash collector status");
    }
  }

  static Future<List<CollectorInfoModules>> getAvailableCollectorsApi({
    String? search,
    int page = 1,
    int limit = 40,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$getAvailableCollectorsEndpoint?search=${search ?? ""}&page=$page&limit=$limit";
    final Map<String, String> headers = {};

    final response =
        await BaseApi.getDataApiRequestGeneral(url: url, headers: headers);

    if (response["state"] == "success" && response["data"] != null && response["data"] is Object && response["data"]['collectors'] is List) {
      final List<dynamic> data = response["data"]['collectors'];
      return data
          .map((e) => CollectorInfoModules.fromJson(e))
          .toList(growable: false);
    } else if(response["state"] == "success") {
      throw CustomException("Unxpected data format received");
    } else {
      throw CustomException(response["data"] ?? "Failed to get available cash collectors");
    }
  }

  static Future<List<BeneficiaryInfoModel>> getBeneficiariesOfCollectorApi({
    required String collectorId,
    int page = 1,
    int limit = 40,
    String? search,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$getListOfBeneficiariesOfGivenCollectorEndpoint?collectorId=$collectorId&page=$page&limit=$limit&search=${search ?? ""}";
    final Map<String, String> headers = {};

    final response =
        await BaseApi.getDataApiRequestGeneral(url: url, headers: headers);

    if (response["state"] == "success" && response["data"] != null && response["data"] is Object && response["data"]["beneficiaries"] is List) {
      final List<dynamic> data = response["data"]["beneficiaries"];
      return data
          .map((e) => BeneficiaryInfoModel.fromJson(e))
          .toList(growable: false);
    } else if(response["state"] == "success") {
      throw CustomException("Unxpected data format received");
    } else {
      throw CustomException(response["data"] ?? "Failed to get beneficiaries of collector");
    }
  }

  static Future<List<GroupedPaymentModule>> getMoneyForPaymentCollectionApi({
    required String collectorId,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$getMoneyForPaymentCollectionEndpoint$collectorId";
    final Map<String, String> headers = {};

    final response =
        await BaseApi.getDataApiRequestGeneral(url: url, headers: headers);

    if (response["state"] == "success" && response["data"] != null && response["data"] is List) {
      return (response["data"] as List)
          .map((e) => GroupedPaymentModule.fromJson(e))
          .toList(growable: false);
    } else if(response["state"] == "success") {
      throw CustomException("Unxpected data format received");
    } else {
      throw CustomException(response["data"] ?? "Failed to get money for payment collection");
    }
  }

  static Future<String> collectMoneyForPaymentApi({
    required CashCollectionRequest collectionProcess,
  }) async {
    final String url =
        "${BaseApi.baseUrl}$collectMoneyForPaymentEndpoint";
    final Map<String, String> headers = {};
    
    final response = await BaseApi.sendPostApiRequestGeneral(
      url: url,
      data: collectionProcess.toJson(),
      headers: headers,
    );

    if (response["state"] == "success" && response["data"] != null && response["data"] is String) {
      return response["data"];
    } else if(response["state"] == "success") {
      throw CustomException("Unxpected data format received");
    } else {
      throw CustomException(response["data"] ?? "Failed to process cash collection");
    }
  }
}