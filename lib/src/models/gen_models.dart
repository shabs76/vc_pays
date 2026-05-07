import 'package:walls_schedules_pay/src/tools/formarters.dart';

class AnswerState {
  String state;
  String data;
  String adv;

  AnswerState({required this.state, required this.data, required this.adv});

  factory AnswerState.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {"state": String state, "data": String data, "adv": String adv} =>
        AnswerState(state: state, data: data, adv: adv),
      _ => throw CustomException("Failed to process answer information"),
    };
  }
}

/*
{
            "currentPage": 1,
            "itemsPerPage": 1,
            "totalItems": 2,
            "totalPages": 2,
            "hasNextPage": true,
            "hasPrevPage": false
        }
*/
class PaginationInfoModule {
  final int currentPage;
  final int itemsPerPage;
  final int totalItems;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  PaginationInfoModule({
    required this.currentPage,
    required this.itemsPerPage,
    required this.totalItems,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PaginationInfoModule.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        "currentPage": int currentPage,
        "itemsPerPage": int itemsPerPage,
        "totalItems": int totalItems,
        "totalPages": int totalPages,
        "hasNextPage": bool hasNextPage,
        "hasPrevPage": bool hasPrevPage,
      } =>
        PaginationInfoModule(
          currentPage: currentPage,
          itemsPerPage: itemsPerPage,
          totalItems: totalItems,
          totalPages: totalPages,
          hasNextPage: hasNextPage,
          hasPrevPage: hasPrevPage,
        ),
      _ => throw CustomException("Failed to process pagination information"),
    };
  }
}
