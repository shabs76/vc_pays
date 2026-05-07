import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/department_api.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/employees_modules.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/screens/make_payments/steps/otp_cashier.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class MakePaymentScreen extends ConsumerStatefulWidget {
  const MakePaymentScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _MakePaymentScreenState();
}

class _MakePaymentScreenState extends ConsumerState<MakePaymentScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  Future<List<PendingMoneyForPaymentModule>> _futurePayments = Future.value([]);
  Future<List<EmployeeModels>> _futureEmployees = Future.value([]);

  // Selection management
  final Set<String> _selectedPaymentIds = <String>{};
  double _totalSelectedAmount = 0.0;
  MakePaymentsModule? _paymentData;
  EmployeeModels? _receiverData;

  Future<List<PendingMoneyForPaymentModule>> _fetchPayments({
    required String idNumber,
  }) async {
    if (idNumber.isEmpty) {
      return [];
    }
    final ans = await FinanceApi.getMoneyForPayment(idNumber: idNumber);
    if (mounted) {
      setState(() {
        _selectedPaymentIds.clear();
        _totalSelectedAmount = 0.0;
        _paymentData = null;
        _receiverData = null;
        _futureEmployees = _fetchEmployees(idNumber: idNumber);
      });
    }
    return ans;
  }

  Future<List<EmployeeModels>> _fetchEmployees({
    required String idNumber,
  }) async {
    if (idNumber.isEmpty) {
      return [];
    }
    setState(() {
      _receiverData = null;
    });
    final ans = await DepartmentApi.getDepartmentEmployees(query: idNumber);
    if (mounted) {
      setState(() {
        _receiverData = ans.isNotEmpty ? ans.first : null;
      });
    }
    return ans;
  }

  void _togglePaymentSelection(PendingMoneyForPaymentModule payment) {
    setState(() {
      if (_selectedPaymentIds.contains(payment.payListId)) {
        _selectedPaymentIds.remove(payment.payListId);
        _totalSelectedAmount -= payment.amount;
        if (_selectedPaymentIds.isEmpty) {
          _paymentData = null;
          _receiverData = null;
        }
      } else {
        _selectedPaymentIds.add(payment.payListId);
        _totalSelectedAmount += payment.amount;
        _paymentData = MakePaymentsModule(
          totalAmount: _totalSelectedAmount,
          payListIds: _selectedPaymentIds.toList(),
          receiverId: payment.employeeId,
        );
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedPaymentIds.clear();
      _totalSelectedAmount = 0.0;
      _paymentData = null;
      _receiverData = null;
    });
  }

  void _startPaymentProcess() {
    if (_selectedPaymentIds.isEmpty) return;
    // check if there are receiver data
    if (_receiverData == null) {
      openInformationPopup(
        context,
        message:
            'No receiver data found. Please ensure the ID number is correct.',
        title: 'Error',
        icon: Symbols.priority_high_rounded,
      );
      return;
    }
    if (_paymentData == null) {
      openInformationPopup(
        context,
        message: 'Payment data is not prepared. Please try again.',
        title: 'Error',
        icon: Symbols.priority_high_rounded,
      );
      return;
    }
    _paymentData = MakePaymentsModule(
      totalAmount: _totalSelectedAmount,
      payListIds: _selectedPaymentIds.toList(),
      receiverId: _paymentData!.receiverId,
      receiverData: _receiverData,
    );
    setState(() {
      _searchController.text = "";
      _selectedPaymentIds.clear();
      _totalSelectedAmount = 0.0;
      _futurePayments = Future.value([]);
      _futureEmployees = Future.value([]);
    });
    // navigate to cashier otp screen
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => OtpCashier(paymentData: _paymentData!),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          leadingWidth: 30,
          title: Row(
            spacing: 10,
            children: [
              Expanded(
                child: GenTextInput(
                  controller: _searchController,
                  hint: "Search by ID....",
                  prefix: Icon(Symbols.badge_rounded),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _futurePayments = _fetchPayments(
                      idNumber: _searchController.text,
                    );
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor:
                      Theme.of(context).colorScheme.onPrimaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize: const Size(37, 37),
                  maximumSize: const Size(37, 37),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.search),
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            // Main content
            FutureBuilder(
              future: _futurePayments,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LoadingAnimationWidget.dotsTriangle(
                          size: 50,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Loading...",
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                } else if (snap.hasError) {
                  return Center(
                    child: WallsErrorWidget(
                      errorMessage: snap.error.toString(),
                      retryWidget: Text("Fetch again"),
                      onRetry: () {
                        setState(() {
                          _futurePayments = _fetchPayments(
                            idNumber: _searchController.text,
                          );
                        });
                      },
                    ),
                  );
                }

                final payments = snap.data!;

                if (payments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Payments Found',
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter an ID number to search for pending payments',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        FutureBuilder(
                          future: _futureEmployees,
                          builder: (context, snap2) {
                            if (snap2.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: LoadingAnimationWidget.progressiveDots(
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 40,
                                ),
                              );
                            } else if (snap2.hasError) {
                              return WallsErrorWidget(
                                errorMessage: snap2.error.toString(),
                                retryWidget: Text("Fetch again"),
                                onRetry: () {
                                  setState(() {
                                    _futureEmployees = _fetchEmployees(
                                      idNumber: _searchController.text,
                                    );
                                  });
                                },
                              );
                            }

                            final employees = snap2.data!;
                            if (employees.isEmpty) {
                              return Text(
                                "No employees found",
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                ),
                              );
                            }

                            return Column(
                              children:
                                  employees
                                      .map(
                                        (e) {
                                  bool isIncomplete = e.tin == "notset" || e.nida == "notset" || e.nssf == "notset";
                                  return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.onSurface,
                                              borderRadius: BorderRadius.circular(10),
                                              border: isIncomplete ? Border.all(color: Theme.of(context).colorScheme.onError) : Border.all(color: Colors.transparent),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.1),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ]
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  spacing: 10,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        spacing: 2,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "${e.fname} ${e.lname} (${e.idNumber.substring(e.idNumber.length - 6)})",
                                                            style: TextStyle(
                                                              fontWeight: FontWeight.w500,
                                                              fontSize: 13,
                                                              color: Theme.of(context).colorScheme.surfaceContainer,
                                                            ),
                                                          ),
                                                          Container(
                                                            padding: EdgeInsets.symmetric(
                                                              horizontal: 3,
                                                              vertical: 1,
                                                            ),
                                                            width: 70,
                                                            decoration: BoxDecoration(
                                                              color: isIncomplete ? Theme.of(context).colorScheme.error.withValues(alpha: 0.7) : Colors.green[50],
                                                              borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: Text(
                                                              isIncomplete ? "Incomplete" : "Complete",
                                                              textAlign: TextAlign.center,
                                                              style: TextStyle(
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w600,
                                                                color: isIncomplete ? Theme.of(context).colorScheme.onError : Colors.green,
                                                              ),
                                                            ),
                                                          )
                                                        ],
                                                      )
                                                    ),
                                                    CircleAvatar(
                                                      radius: 16,
                                                      backgroundColor: Theme.of(context).colorScheme.tertiary,
                                                      foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                                                      child: Text(
                                                        "${e.fname.substring(0, 1)}${e.lname.substring(0, 1)}",
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                idTitleValue(context, e.nida, "NIDA", Symbols.badge_rounded),
                                                const SizedBox(height: 2,),
                                                idTitleValue(context, "${e.tin}, ${e.nssf}", "TIN, NSSF", Symbols.account_balance_rounded),
                                                
                                              ],
                                            ),

                                        );
                                }
                              )
                              .toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.only(
                    left: 10,
                    right: 10,
                    top: 10,
                    bottom: _selectedPaymentIds.isNotEmpty ? 100 : 16,
                  ),
                  itemCount: payments.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FutureBuilder(
                          future: _futureEmployees,
                          builder: (context, snap2) {
                            if (snap2.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: LoadingAnimationWidget.progressiveDots(
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 40,
                                ),
                              );
                            } else if (snap2.hasError) {
                              return WallsErrorWidget(
                                errorMessage: snap2.error.toString(),
                                retryWidget: Text("Fetch again"),
                                onRetry: () {
                                  setState(() {
                                    _futureEmployees = _fetchEmployees(
                                      idNumber: _searchController.text,
                                    );
                                  });
                                },
                              );
                            }

                            final employees = snap2.data!;
                            if (employees.isEmpty) {
                              return Text(
                                "No employees found",
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                ),
                              );
                            }

                            return Column(
                              children:
                                  employees
                                      .map(
                                        (e) {
                                  bool isIncomplete = e.tin == "notset" || e.nida == "notset" || e.nssf == "notset";
                                  return Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.onSurface,
                                              border: isIncomplete ? Border.all(color: Theme.of(context).colorScheme.onError) : Border.all(color: Colors.transparent),
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.1),
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ]
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Row(
                                                  spacing: 10,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        spacing: 2,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "${e.fname} ${e.lname} (${e.idNumber})",
                                                            style: TextStyle(
                                                              fontWeight: FontWeight.w500,
                                                              fontSize: 13,
                                                              color: Theme.of(context).colorScheme.surfaceContainer,
                                                            ),
                                                          ),
                                                          Container(
                                                            padding: EdgeInsets.symmetric(
                                                              horizontal: 3,
                                                              vertical: 1,
                                                            ),
                                                            width: 70,
                                                            decoration: BoxDecoration(
                                                              color: isIncomplete ? Theme.of(context).colorScheme.error.withValues(alpha: 0.7) : Colors.green[50],
                                                              borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: Text(
                                                              isIncomplete ? "Incomplete" : "Complete",
                                                              textAlign: TextAlign.center,
                                                              style: TextStyle(
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w600,
                                                                color: isIncomplete ? Theme.of(context).colorScheme.onError : Colors.green,
                                                              ),
                                                            ),
                                                          )
                                                        ],
                                                      )
                                                    ),
                                                    CircleAvatar(
                                                      radius: 16,
                                                      backgroundColor: Theme.of(context).colorScheme.tertiary,
                                                      foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                                                      child: Text(
                                                        "${e.fname.substring(0, 1)}${e.lname.substring(0, 1)}",
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                idTitleValue(context, e.nida, "NIDA", Symbols.badge_rounded),
                                                const SizedBox(height: 2,),
                                                idTitleValue(context, "${e.tin}, ${e.nssf}", "TIN, NSSF", Symbols.account_balance_rounded),
                                                
                                              ],
                                            ),

                                        );
                                }
                              )
                              .toList(),
                            );
                          },
                        ),
                      );
                    }

                    final payment = payments[index - 1];
                    final isSelected = _selectedPaymentIds.contains(
                      payment.payListId,
                    );

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.1)
                                : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(
                                    context,
                                  ).colorScheme.outline.withValues(alpha: 0.2),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _togglePaymentSelection(payment),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // Checkbox
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color:
                                            isSelected
                                                ? Theme.of(
                                                  context,
                                                ).colorScheme.primary
                                                : Colors.transparent,
                                        border: Border.all(
                                          color:
                                              isSelected
                                                  ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                  : Theme.of(
                                                    context,
                                                  ).colorScheme.outline,
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child:
                                          isSelected
                                              ? Icon(
                                                Icons.check,
                                                size: 16,
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onPrimary,
                                              )
                                              : null,
                                    ),
                                    const SizedBox(width: 12),
                                    // Status badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: payment.status.bgColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        payment.status.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: payment.status.fgColor,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    // Amount
                                    Text(
                                      'TZS ${formatNumberWithComma(payment.amount)}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Shift name
                                Text(
                                  payment.shiftName,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                // Payment ID
                                Text(
                                  'Payment ID: ${payment.payListId.substring(0, 12)}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color:
                                        Theme.of(
                                          context,
                                        ).colorScheme.outlineVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Date
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.outlineVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Shift Date: ${payment.shiftDate.day}/${payment.shiftDate.month}/${payment.shiftDate.year}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.outlineVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            // Bottom payment summary card
            if (_selectedPaymentIds.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1A1A1A),
                        const Color(0xFF2D2D2D),
                        const Color(0xFF1F1F1F),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 25,
                        offset: const Offset(0, -8),
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -4),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_selectedPaymentIds.length} payments selected',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'TZS ${formatNumberWithComma(_totalSelectedAmount)}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _clearSelection,
                            child: Text(
                              'Clear',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _startPaymentProcess,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payment),
                              const SizedBox(width: 8),
                              Text(
                                'Process Payments',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Row idTitleValue(BuildContext context, String value, String title, IconData icon) {
    return Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(width: 3,),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          const SizedBox(width: 6,),
          Expanded(child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.surfaceContainer,
            ),
          ),)
      ],
    );
  }
}
