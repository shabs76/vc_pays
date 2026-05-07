import 'package:flutter/material.dart';

// Walls App Theme Colors
class WallsColors {
  static const wallsGreen = Color(0xFF02C70D);
  static const wallsLightGreen = Color(0xFFC2EDBE);
  static const wallsOrange = Color(0xFFFE6D01);
  static const wallsLightOrange = Color(0xFFF7EEE4);
  static const errorText = Color(0xFFF1446D);
  static const errorSurface = Color(0xFFF9CED8);
  static const wallsLightGrey = Color(0xFF8A9099);
  static const onSurface = Color(0xFF1A120C);
  static const surfaceContainer = Colors.white;
  static const lightGreyBg = Color(0xFFF5F5F5);
}

enum EmployeeStatusEnum {
  fired(
    backName: "fired",
    bgColor: WallsColors.errorSurface, // Walls error surface
    fgColor: WallsColors.errorText, // Walls error text
    name: "Fired",
  ),
  active(
    backName: "active",
    bgColor: WallsColors.wallsLightGreen, // Walls light green
    fgColor: WallsColors.wallsGreen, // Walls green
    name: "Active",
  ),
  onLeave(
    backName: "onleave",
    bgColor: WallsColors.wallsLightOrange, // Walls light orange
    fgColor: WallsColors.wallsOrange, // Walls orange
    name: "On leave",
  ),
  sick(
    backName: "sick",
    bgColor: WallsColors.wallsLightOrange, // Walls light orange for sick
    fgColor: WallsColors.wallsOrange, // Walls orange for sick
    name: "Sick",
  ),
  suspended(
    backName: "suspended",
    bgColor: WallsColors.lightGreyBg, // Light grey background
    fgColor: WallsColors.wallsLightGrey, // Walls light grey
    name: "Suspended",
  ),
  resigned(
    backName: "resigned",
    bgColor: WallsColors.lightGreyBg, // Light grey background
    fgColor: WallsColors.wallsLightGrey, // Walls light grey
    name: "Resigned",
  ),
  unknown(
    backName: "unknown",
    bgColor: WallsColors.lightGreyBg, // Light grey background
    fgColor: WallsColors.wallsLightGrey, // Walls light grey
    name: "Unknown",
  );

  final String backName;
  final Color bgColor;
  final Color fgColor;
  final String name;

  const EmployeeStatusEnum({
    required this.backName,
    required this.bgColor,
    required this.fgColor,
    required this.name,
  });

  // get value from backName
  static EmployeeStatusEnum getFromBckName(String backName) {
    for (var i = 0; i < EmployeeStatusEnum.values.length; i++) {
      if (EmployeeStatusEnum.values[i].backName == backName) {
        return EmployeeStatusEnum.values[i];
      }
    }

    return EmployeeStatusEnum.unknown;
  }
}

// payments enums

enum PaymentStatusEnum {
  pending(
    backName: "pending",
    bgColor: WallsColors.wallsLightOrange, // Walls light orange
    fgColor: WallsColors.wallsOrange, // Walls orange
    name: "Pending",
  ),
  completed(
    backName: "completed",
    bgColor: WallsColors.wallsLightGreen, // Walls light green
    fgColor: WallsColors.wallsGreen, // Walls green
    name: "Completed",
  ),
  failed(
    backName: "failed",
    bgColor: WallsColors.errorSurface, // Walls error surface
    fgColor: WallsColors.errorText, // Walls error text
    name: "Failed",
  ),

  cancelled(
    backName: "cancelled",
    bgColor: WallsColors.errorSurface, // Walls error surface
    fgColor: WallsColors.errorText, // Walls error text
    name: "Cancelled",
  ),

  refunded(
    backName: "refunded",
    bgColor: WallsColors.errorSurface, // Walls error surface
    fgColor: WallsColors.errorText, // Walls error text
    name: "Refunded",
  ),
  unknown(
    backName: "unknown",
    bgColor: WallsColors.lightGreyBg, // Light grey background
    fgColor: WallsColors.wallsLightGrey, // Walls light grey
    name: "Unknown",
  );

  final String backName;
  final Color bgColor;
  final Color fgColor;
  final String name;

  const PaymentStatusEnum({
    required this.backName,
    required this.bgColor,
    required this.fgColor,
    required this.name,
  });

  // get value from backName
  static PaymentStatusEnum getFromBckName(String backName) {
    for (var i = 0; i < PaymentStatusEnum.values.length; i++) {
      if (PaymentStatusEnum.values[i].backName == backName) {
        return PaymentStatusEnum.values[i];
      }
    }

    return PaymentStatusEnum.unknown;
  }
}

enum TransactionTypeEnum {
  outflow(
    backName: "outflow",
    name: "Outflow",
    bgColor: Color(0xFFFFE5E5),
    fgColor: Color(0xFFD32F2F),
  ),
  inflow(
    backName: "inflow",
    name: "Inflow",
    bgColor: Color(0xFFE5FFEB),
    fgColor: Color(0xFF2FD32F),
  ),
  unknown(
    backName: "unknown",
    name: "Unknown",
    bgColor: Color(0xFFE5E5E5),
    fgColor: Color(0xFF2F2F2F),
  );

  final String backName;
  final String name;
  final Color bgColor;
  final Color fgColor;

  const TransactionTypeEnum({
    required this.backName,
    required this.name,
    required this.bgColor,
    required this.fgColor,
  });

  // get value from backName
  static TransactionTypeEnum getFromBckName(String backName) {
    for (var i = 0; i < TransactionTypeEnum.values.length; i++) {
      if (TransactionTypeEnum.values[i].backName == backName) {
        return TransactionTypeEnum.values[i];
      }
    }

    return TransactionTypeEnum.unknown;
  }
}

enum CashCollectorStatusEnum {
  active(
    backName: "active",
    name: "Active",
    bgColor: WallsColors.wallsLightGreen,
    fgColor: WallsColors.wallsGreen,
  ),
  inactive(
    backName: "blocked",
    name: "Blocked",
    bgColor: WallsColors.lightGreyBg,
    fgColor: WallsColors.wallsLightGrey,
  ),
  deleted(
    backName: "deleted",
    name: "Deleted",
    bgColor: WallsColors.errorSurface,
    fgColor: WallsColors.errorText,
  ),

  unknown(
    backName: "unknown",
    name: "Unknown",
    bgColor: WallsColors.lightGreyBg,
    fgColor: WallsColors.wallsLightGrey,
  );

  final String backName;
  final String name;
  final Color bgColor;
  final Color fgColor;

  const CashCollectorStatusEnum({
    required this.backName,
    required this.name,
    required this.bgColor,
    required this.fgColor,
  });

  // get value from backName
  static CashCollectorStatusEnum getFromBckName(String backName) {
    for (var i = 0; i < CashCollectorStatusEnum.values.length; i++) {
      if (CashCollectorStatusEnum.values[i].backName == backName) {
        return CashCollectorStatusEnum.values[i];
      }
    }

    return CashCollectorStatusEnum.unknown;
  }
}
