import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class PendingPayments extends ConsumerStatefulWidget {
  final String employeeId;
  const PendingPayments({super.key, required this.employeeId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PendingPaymentsState();
}

class _PendingPaymentsState extends ConsumerState<PendingPayments> {
  late Future<PendingPaymentResponseModule> _pendingPaymentsFuture;
  final ScrollController _scrollController = ScrollController();
  final List<dynamic> _allPayments = [];
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  double _totalPaid = 0.0;

  @override
  void initState() {
    super.initState();
    _pendingPaymentsFuture = _loadPendingPayments();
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

  Future<PendingPaymentResponseModule> _loadPendingPayments() async {
    final response = await FinanceApi.getPendingPayments(
      employeeId: widget.employeeId,
      page: 1,
    );
    _allPayments.clear();
    _allPayments.addAll(response.pendingList);
    _totalPaid = response.totalPaid;
    _currentPage = 1;
    _hasMoreData =
        response.pendingList.length >= 10; // Assuming 10 items per page
    return response;
  }

  Future<void> _loadMorePayments() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await FinanceApi.getPendingPayments(
        employeeId: widget.employeeId,
        page: _currentPage + 1,
      );

      setState(() {
        _allPayments.addAll(response.pendingList);
        _currentPage++;
        _hasMoreData = response.pendingList.length >= 10;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _pendingPaymentsFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Center(
            child: LoadingAnimationWidget.dotsTriangle(
              size: 40,
              color: Colors.black,
            ),
          );
        } else if (snap.hasError) {
          return Center(
            child: WallsErrorWidget(
              errorMessage: snap.error.toString(),
              onRetry: () {
                setState(() {
                  _allPayments.clear();
                  _currentPage = 1;
                  _hasMoreData = true;
                  _isLoadingMore = false;
                  _pendingPaymentsFuture = _loadPendingPayments();
                });
              },
            ),
          );
        }

        if (_allPayments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 64,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'No Pending Payments',
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'All payments have been processed',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Total Summary Card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.black,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TZS ${formatNumberWithComma(_totalPaid)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // List
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _allPayments.length + (_hasMoreData ? 1 : 0),
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index >= _allPayments.length) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: _isLoadingMore
                            ? LoadingAnimationWidget.dotsTriangle(
                                size: 24,
                                color: Colors.black,
                              )
                            : const SizedBox.shrink(),
                      ),
                    );
                  }

                  final payment = _allPayments[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: payment.status.bgColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                payment.status.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: payment.status.fgColor,
                                ),
                              ),
                            ),
                            Text(
                              'TZS ${formatNumberWithComma(payment.amount)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          payment.shiftName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${payment.shiftDate.day}/${payment.shiftDate.month}/${payment.shiftDate.year}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.tag_rounded,
                              size: 14,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '#${payment.payListId.substring(0, 8)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
