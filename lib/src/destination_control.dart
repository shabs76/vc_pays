import 'package:flutter/material.dart';
import 'package:walls_schedules_pay/src/screens/collectors/collectors_list.dart';
import 'package:walls_schedules_pay/src/screens/dashboard/dashboard_screen.dart';
import 'package:walls_schedules_pay/src/screens/employees/employees_screen.dart';
import 'package:walls_schedules_pay/src/screens/payment_list/payment_list_screen.dart';
import 'package:walls_schedules_pay/src/screens/statements/statement_screen.dart';

class DestinationControl extends StatefulWidget {
  final int takenPageIndex;
  final VoidCallback onNavigation;
  const DestinationControl({
    super.key,
    required this.onNavigation,
    required this.takenPageIndex,
  });

  @override
  State<DestinationControl> createState() => _DestinationControlState();
}

class _DestinationControlState extends State<DestinationControl> {
  @override
  Widget build(BuildContext context) {
    List<Widget> mainScreens = const <Widget>[
      DashboardScreen(),
      EmployeesScreen(),
      CollectorsList(),
      PaymentListScreen(),
      StatementScreen(),
    ];
    return Navigator(
      observers: <NavigatorObserver>[
        ViewNavigatorObserver(widget.onNavigation),
      ],
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (BuildContext context) {
            switch (settings.name) {
              case '/':
                return mainScreens[widget.takenPageIndex];
              default:
                return mainScreens[widget.takenPageIndex];
            }
          },
        );
      },
    );
  }
}

class ViewNavigatorObserver extends NavigatorObserver {
  ViewNavigatorObserver(this.onNavigation);
  final VoidCallback onNavigation;
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onNavigation();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onNavigation();
  }
}
