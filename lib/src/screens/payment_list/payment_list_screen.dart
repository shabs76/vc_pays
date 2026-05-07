import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/dialogs/transactions/primary_pending_amount.dart';
import 'package:walls_schedules_pay/src/dialogs/warning_deny_accepty_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/screens/payment_list/subs/payment_list_card.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';
import 'package:walls_schedules_pay/src/riverpod/payment_list_provider.dart';

class PaymentListScreen extends ConsumerStatefulWidget {
  const PaymentListScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PaymentListScreenState();
}

class _PaymentListScreenState extends ConsumerState<PaymentListScreen> {
  late Future<PaymentListResponseModule> _futurePayList;
  final ScrollController _scrollController = ScrollController();
  final List<PaymentListItemModule> _allPayments = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  double _totalAmount = 0.0;

  // loads
  bool _isLoadingPendingAmount = false;
  bool _isGeneratingList = false;
  @override
  void initState() {
    super.initState();
    _futurePayList = _loadPaymentList();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMoreData) {
      _loadMorePayments();
    }
  }

  Future<PaymentListResponseModule> _loadPaymentList({String? query}) async {
    final response = await FinanceApi.getPaymentList(page: 1, limit: 30, query: query);
    _allPayments.clear();
    _allPayments.addAll(response.payments);
    _totalAmount = response.total;
    _currentPage = 1;
    _hasMoreData = response.payments.length >= 30; // 30 items per page
    setState(() {
      
    });
    return response;
  }

  Future<void> _loadMorePayments() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await FinanceApi.getPaymentList(
        page: _currentPage + 1,
        limit: 30,
        query: _searchController.text.trim().isNotEmpty ? _searchController.text : null,
      );

      setState(() {
        _allPayments.addAll(response.payments);
        _currentPage++;
        _hasMoreData = response.payments.length >= 30;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _fetchPendingAmount() async {
    if (_isLoadingPendingAmount) return;

    setState(() {
      _isLoadingPendingAmount = true;
    });

    try {
      final response = await FinanceApi.getPrimaryPendingAmount();
      if (mounted) {
        setState(() {
          _isLoadingPendingAmount = false;
        });
        openPrimaryPendingAmountDialog(context, response);
      }
    } catch (e) {
      dev.log("Failed to fetch pending amount: ${e.toString()}");
      if (mounted) {
        openInformationPopup(
          context,
          message: "Failed to fetch pending amount: ${e.toString()}",
          title: "Error",
          icon: Symbols.priority_high_rounded,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPendingAmount = false;
        });
      }
    }
  }

  void _generatePaymentList() async {
    if (_isGeneratingList) return;
    setState(() {
      _isGeneratingList = true;
    });
    try {
      final ans = await FinanceApi.generatePaymentList();
      if (mounted) {
        openInformationPopup(
          context,
          message: ans.message,
          title: "Success",
          icon: Symbols.done_all_rounded,
          onButtonPressed: () {
            setState(() {
              _futurePayList = _loadPaymentList();
            });
          },
        );
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          message: "Failed to generate payment list: ${e.toString()}",
          title: "Error",
          icon: Symbols.priority_high_rounded,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingList = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(paymentListRefreshProvider, (previous, next) {
      setState(() {
        _futurePayList = _loadPaymentList();
      });
    });

    Color backgroundColor = Theme.of(context).colorScheme.surface;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(10, 5, 10, 8),
                padding: const EdgeInsets.all(10),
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
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Total Amount",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "TZS ${formatNumberWithComma(_totalAmount)}",
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Symbols.attach_money_rounded,
                            color: Colors.green,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    WallsInputs.genTextInput(context:   context,
                      controller: _searchController,
                      focus: _searchFocusNode,
                      hint: 'Search Payments',
                      prefix: const Icon(Symbols.search_rounded, size: 20),
                      onChange: (value) {
                        try{
                          _loadPaymentList(query: value.trim().isNotEmpty ? value : null);
                        } catch(e) {
                           openInformationPopup(
                            context,
                            message: "Failed to fetch pending payments: ${e.toString()}",
                            title: "Error",
                            icon: Symbols.priority_high_rounded,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<PaymentListResponseModule>(
                  future: _futurePayList,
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
                          retryWidget: const Text("Fetch again"),
                          onRetry: () {
                            setState(() {
                              _allPayments.clear();
                              _currentPage = 1;
                              _hasMoreData = true;
                              _isLoadingMore = false;
                              _futurePayList = _loadPaymentList();
                            });
                          },
                        ),
                      );
                    }
      
                    final _ = snapshot.data!;
      
                    if (_allPayments.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.payment_outlined,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No Payments List Found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No pending payment records are available',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _allPayments.clear();
                                  _currentPage = 1;
                                  _hasMoreData = true;
                                  _isLoadingMore = false;
                                  _futurePayList = _loadPaymentList();
                                });
                              },
                              label: const Text('Refresh List'),
                              icon: const Icon(Icons.refresh),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
      
                    return ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(left: 10,right: 10,),
                      itemCount: _allPayments.length + (_hasMoreData ? 1 : 0),
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index >= _allPayments.length) {
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            alignment: Alignment.center,
                            child: _isLoadingMore
                                ? LoadingAnimationWidget.dotsTriangle(
                                    size: 30,
                                    color: Colors.black,
                                  )
                                : const SizedBox.shrink(),
                          );
                        }
      
                        final payment = _allPayments[index];
                        return PaymentListCard(payment: payment);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFabButton(
                icon: Symbols.money_bag_rounded,
                isLoading: _isLoadingPendingAmount,
                onTap: _fetchPendingAmount,
                tooltip: 'Pending Amount',
              ),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 24,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(width: 8),
              _buildFabButton(
                icon: Symbols.contract_edit_rounded,
                isLoading: _isGeneratingList,
                onTap: () {
                  openWarningDenyAcceptyPopup(
                    context,
                    message:
                        "Are you sure you want to generate a new payment list? Please contact staff control office to confirm if all issues of the current shift have been dealt with.",
                    onAcceptPressed: () {
                      _generatePaymentList();
                    },
                  );
                },
                tooltip: 'Generate List',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFabButton({
    required IconData icon,
    required bool isLoading,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}
