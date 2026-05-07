import 'package:date_picker_plus/date_picker_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/constants/enums.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  late Future<StatementResponseModule> _statementFuture;
  final ScrollController _scrollController = ScrollController();
  final List<StatementTransactionModule> _allTransactions = [];
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 1;

  // Summary data
  double _openingBalance = 0.0;
  double _closingBalance = 0.0;
  double _totalInflow = 0.0;
  double _totalOutflow = 0.0;
  double _netFlow = 0.0;
  int _periodDays = 0;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _endDate = DateTime.now();
    _statementFuture = _loadStatement();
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
      _loadMoreTransactions();
    }
  }

  Future<StatementResponseModule> _loadStatement() async {
    final response = await FinanceApi.getCashFlowStatement(
      startDate: _startDate!,
      endDate: _endDate!,
      page: 1,
      limit: 50,
    );

    _allTransactions.clear();
    _allTransactions.addAll(response.transactions);
    _openingBalance = response.openingBalance;
    _closingBalance = response.closingBalance;
    _totalInflow = response.totalInflow;
    _totalOutflow = response.totalOutflow;
    _netFlow = response.netFlow;
    _periodDays = response.periodDays;
    _currentPage = 1;
    _hasMoreData = response.transactions.length >= 50;

    return response;
  }

  Future<void> _loadMoreTransactions() async {
    if (_isLoadingMore ||
        !_hasMoreData ||
        _startDate == null ||
        _endDate == null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await FinanceApi.getCashFlowStatement(
        startDate: _startDate!,
        endDate: _endDate!,
        page: _currentPage + 1,
        limit: 50,
      );

      setState(() {
        _allTransactions.addAll(response.transactions);
        _currentPage++;
        _hasMoreData = response.transactions.length >= 50;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _refreshStatement() {
    if (_startDate != null && _endDate != null) {
      setState(() {
        _allTransactions.clear();
        _currentPage = 1;
        _hasMoreData = true;
        _isLoadingMore = false;
        _statementFuture = _loadStatement();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<StatementResponseModule>(
                future: _statementFuture,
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
                        retryWidget: const Text("Retry"),
                        onRetry: () {
                          setState(() {
                            _allTransactions.clear();
                            _currentPage = 1;
                            _hasMoreData = true;
                            _isLoadingMore = false;
                            _statementFuture = _loadStatement();
                          });
                        },
                      ),
                    );
                  }

                  final _ = snapshot.data!;

                  return ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    children: [
                      _buildSummarySection(),
                      const SizedBox(height: 24),
                      if (_allTransactions.isNotEmpty) ...[
                        const Text(
                          'Transactions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _allTransactions.isEmpty
                          ? _buildEmptyState()
                          : Column(
                            children: [
                              ..._allTransactions.map(
                                (transaction) =>
                                    _buildTransactionCard(transaction),
                              ),
                              if (_hasMoreData && _isLoadingMore)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  alignment: Alignment.center,
                                  child: LoadingAnimationWidget.dotsTriangle(
                                    size: 30,
                                    color: Colors.black,
                                  ),
                                ),
                            ],
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildDateButton(
                    label:
                        _startDate != null
                            ? DateFormat('dd MMM yyyy').format(_startDate!)
                            : 'Start',
                    icon: Symbols.calendar_today_rounded,
                    onTap: () async {
                      final selectedDate = await showDatePickerDialog(
                        context: context,
                        minDate: DateTime(2021, 1, 1),
                        maxDate: DateTime.now().subtract(
                          const Duration(days: 1),
                        ),
                      );
                      if (selectedDate != null && mounted) {
                        setState(() {
                          _startDate = selectedDate;
                          if (_endDate != null &&
                              _endDate!.isBefore(_startDate!)) {
                            _endDate = null;
                          }
                        });
                      }
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Colors.grey,
                  ),
                ),
                Expanded(
                  child: _buildDateButton(
                    label:
                        _endDate != null
                            ? DateFormat('dd MMM yyyy').format(_endDate!)
                            : 'End',
                    icon: Symbols.event_rounded,
                    onTap: () async {
                      final selectedDate = await showDatePickerDialog(
                        context: context,
                        minDate:
                            _startDate == null
                                ? DateTime(2021, 1, 1)
                                : _startDate!.add(const Duration(days: 1)),
                        maxDate:
                            _startDate == null
                                ? DateTime.now()
                                : _startDate!.add(const Duration(days: 31)),
                      );

                      if (selectedDate != null && mounted) {
                        if (_startDate == null) {
                          openInformationPopup(
                            context,
                            message: "Please select start date first",
                          );
                          return;
                        }
                        setState(() {
                          _endDate = selectedDate;
                          if (_startDate != null &&
                              _endDate!.isBefore(_startDate!)) {
                            _startDate = null;
                          }
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: _refreshStatement,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Symbols.refresh_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Net Cash Flow ($_periodDays days)",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "TZS ${formatNumberWithComma(_netFlow.abs())}",
                    style: TextStyle(
                      color:
                          _netFlow >= 0 ? Colors.green[700] : Colors.red[700],
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                      _netFlow >= 0
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      _netFlow >= 0
                          ? Symbols.trending_up_rounded
                          : Symbols.trending_down_rounded,
                      size: 16,
                      color: _netFlow >= 0 ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _netFlow >= 0 ? "Positive" : "Negative",
                      style: TextStyle(
                        color:
                            _netFlow >= 0 ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  "Opening",
                  _openingBalance,
                  Colors.blue[700]!,
                  Symbols.account_balance_wallet_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniStat(
                  "Closing",
                  _closingBalance,
                  Colors.purple[700]!,
                  Symbols.savings_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  "Inflow",
                  _totalInflow,
                  Colors.green[700]!,
                  Symbols.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniStat(
                  "Outflow",
                  _totalOutflow,
                  Colors.red[700]!,
                  Symbols.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(
    String label,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color.withValues(alpha: 0.7)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            formatNumberWithComma(amount),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Symbols.receipt_long_rounded,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No Transactions Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No transactions available for the selected period',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(StatementTransactionModule transaction) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: transaction.type.bgColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  transaction.type == TransactionTypeEnum.inflow
                      ? Symbols.arrow_downward_rounded
                      : Symbols.arrow_upward_rounded,
                  color: transaction.type.fgColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'EEE MMM dd, hh:mm a',
                      ).format(transaction.date),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${transaction.type == TransactionTypeEnum.inflow ? '+' : '-'} ${formatNumberWithComma(transaction.amount)}",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: transaction.type.fgColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Bal: ${formatNumberWithComma(transaction.balance)}",
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (transaction.receiver.isNotEmpty ||
              transaction.issuer.isNotEmpty ||
              transaction.reference.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                children: [
                  if (transaction.receiver.isNotEmpty)
                    _buildDetailRow(
                      Symbols.person_rounded,
                      "Receiver",
                      transaction.receiver,
                    ),
                  if (transaction.issuer.isNotEmpty)
                    _buildDetailRow(
                      Symbols.supervisor_account_rounded,
                      "Issuer",
                      transaction.issuer,
                    ),
                  if (transaction.reference.isNotEmpty)
                    _buildDetailRow(
                      Symbols.receipt_rounded,
                      "Ref",
                      transaction.reference,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey[400]),
          const SizedBox(width: 6),
          Text(
            "$label:",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
