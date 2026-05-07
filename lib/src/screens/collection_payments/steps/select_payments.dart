import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:walls_schedules_pay/src/api/collectors_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class SelectPaymentsStep extends ConsumerStatefulWidget {
  final String collectorId;
  final Function(List<GroupedPaymentModule>) onPaymentsSelected;

  const SelectPaymentsStep({
    super.key,
    required this.collectorId,
    required this.onPaymentsSelected,
  });

  @override
  ConsumerState<SelectPaymentsStep> createState() => _SelectPaymentsStepState();
}

class _SelectPaymentsStepState extends ConsumerState<SelectPaymentsStep> {
  late Future<List<GroupedPaymentModule>> _paymentsFuture;
  final Set<String> _selectedPaymentIds = {};
  List<GroupedPaymentModule> _allGroups = [];

  @override
  void initState() {
    super.initState();
    _paymentsFuture = _loadPayments();
  }

  Future<List<GroupedPaymentModule>> _loadPayments() async {
    final groups = await CollectorsApi.getMoneyForPaymentCollectionApi(
      collectorId: widget.collectorId,
    );
    _allGroups = groups;
    return groups;
  }

  void _togglePayment(String payListId) {
    setState(() {
      if (_selectedPaymentIds.contains(payListId)) {
        _selectedPaymentIds.remove(payListId);
      } else {
        _selectedPaymentIds.add(payListId);
      }
    });
  }

  void _toggleGroup(GroupedPaymentModule group, bool? value) {
    setState(() {
      if (value == true) {
        for (var payment in group.payments) {
          _selectedPaymentIds.add(payment.payListId);
        }
      } else {
        for (var payment in group.payments) {
          _selectedPaymentIds.remove(payment.payListId);
        }
      }
    });
  }

  void _toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        for (var group in _allGroups) {
          for (var payment in group.payments) {
            _selectedPaymentIds.add(payment.payListId);
          }
        }
      } else {
        _selectedPaymentIds.clear();
      }
    });
  }

  void _proceed() {
    List<GroupedPaymentModule> selectedGroups = [];
    for (var group in _allGroups) {
      final selectedPayments = group.payments
          .where((p) => _selectedPaymentIds.contains(p.payListId))
          .toList();
      
      if (selectedPayments.isNotEmpty) {
        selectedGroups.add(GroupedPaymentModule(
          employeeInfo: group.employeeInfo,
          payments: selectedPayments,
        ));
      }
    }
    widget.onPaymentsSelected(selectedGroups);
  }

  bool _isGroupSelected(GroupedPaymentModule group) {
    return group.payments.every((p) => _selectedPaymentIds.contains(p.payListId));
  }

  bool _isGroupPartiallySelected(GroupedPaymentModule group) {
    final selectedCount = group.payments.where((p) => _selectedPaymentIds.contains(p.payListId)).length;
    return selectedCount > 0 && selectedCount < group.payments.length;
  }

  int get _totalSelectedCount => _selectedPaymentIds.length;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<GroupedPaymentModule>>(
            future: _paymentsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: LoadingAnimationWidget.dotsTriangle(
                    size: 40,
                    color: Colors.black,
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: WallsErrorWidget(
                    errorMessage: snapshot.error.toString(),
                    onRetry: () {
                      setState(() {
                        _paymentsFuture = _loadPayments();
                      });
                    },
                  ),
                );
              }

              final groups = snapshot.data!;

              if (groups.isEmpty) {
                return const Center(
                  child: Text("No pending payments found for this collector"),
                );
              }

              int totalPayments = groups.fold(0, (sum, group) => sum + group.payments.length);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _totalSelectedCount == totalPayments && totalPayments > 0,
                          onChanged: (val) => _toggleAll(val),
                          activeColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const Text(
                          "Select All",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Text(
                          "$_totalSelectedCount selected",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: groups.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        final isGroupSelected = _isGroupSelected(group);
                        final isPartiallySelected = _isGroupPartiallySelected(group);
                        
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Group Header
                              InkWell(
                                onTap: () => _toggleGroup(group, !isGroupSelected),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: isGroupSelected ? true : (isPartiallySelected ? null : false),
                                        tristate: true,
                                        onChanged: (val) => _toggleGroup(group, val),
                                        activeColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          "${group.employeeInfo.fname} ${group.employeeInfo.lname}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "${group.payments.length} items",
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Divider(height: 1),
                              // Payments List
                              ...group.payments.map((payment) {
                                final isSelected = _selectedPaymentIds.contains(payment.payListId);
                                return InkWell(
                                  onTap: () => _togglePayment(payment.payListId),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 40), // Indent
                                        Checkbox(
                                          value: isSelected,
                                          onChanged: (val) => _togglePayment(payment.payListId),
                                          activeColor: Colors.black,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "TZS ${formatNumberWithComma(payment.amount)}",
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${DateFormat('dd MMM yyyy').format(payment.shiftDate)} (${payment.shiftName})",
                                                style: TextStyle(
                                                  color: Colors.grey[500],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _selectedPaymentIds.isEmpty ? null : _proceed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Continue",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
