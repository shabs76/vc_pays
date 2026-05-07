import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/cash_colectors_list.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/payment_history.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/pending_payments.dart';

class EmployeeFinacials extends ConsumerStatefulWidget {
  final FinanceEmployeeModels employee;
  const EmployeeFinacials({super.key, required this.employee});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EmployeeFinacialsState();
}

class _EmployeeFinacialsState extends ConsumerState<EmployeeFinacials>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(widget.employee.fname, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),),
            Spacer(),
            Expanded(
              child: Container(
                    constraints: BoxConstraints(minWidth: 260),
                    height: 32,
                    padding: const EdgeInsets.only(left: 1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                            blurRadius: 0,
                            spreadRadius: 0.5,
                            color: colorScheme.shadow.withAlpha(85))
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: colorScheme.primary,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withAlpha(60),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      labelColor: colorScheme.onPrimary,
                      unselectedLabelColor: colorScheme.onSurfaceVariant,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      padding: const EdgeInsets.all(3),
                      tabs: const [
                        Tab(text: 'Pending'),
                        Tab(text: 'History'),
                        Tab(text: 'Collectors'),
                      ],
                    ),
                  ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          PendingPayments(employeeId: widget.employee.employeeId),
          PaymentHistory(employeeId: widget.employee.employeeId),
          CashColectorsList(employeeId: widget.employee.employeeId,)
        ],
      ),
    );
  }
}
