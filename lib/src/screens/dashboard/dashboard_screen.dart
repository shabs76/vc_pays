import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/bottom_sheets/withdrawal_amount_adder.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/screens/cash_returns/otp_cashier_confirm.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late Future<FinanceSummaryModule> _financeSummaryFuture;

  @override
  void initState() {
    super.initState();
    _financeSummaryFuture = _loadFinanceSummary();
  }

  @override
  Widget build(BuildContext context) {
    // iOS Grouped Background Color approximation
    const backgroundColor = Color(0xFFF2F2F7);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: Colors.black,
        child: FutureBuilder<FinanceSummaryModule>(
          future: _financeSummaryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: LoadingAnimationWidget.dotsTriangle(
                        size: 50,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasError) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Unable to load data ${snapshot.error}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            final financeSummary = snapshot.data!;

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        const SizedBox(height: 15),
                        _buildFinancialOverview(financeSummary),
                        const SizedBox(height: 15),
                        _buildQuickStatsGrid(financeSummary),
                        const SizedBox(height: 32),
                        _buildQuickActionsCard(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<FinanceSummaryModule> _loadFinanceSummary() {
    return FinanceApi.getFinanceSummary();
  }

  Future<void> _handleRefresh() async {
    final refreshedFuture = _loadFinanceSummary();
    setState(() {
      _financeSummaryFuture = refreshedFuture;
    });
    await refreshedFuture;
  }

  Widget _buildFinancialOverview(FinanceSummaryModule summary) {
    final balance = summary.remainingBalance;
    final isPositive = balance >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Total Balance',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'TZS ${formatNumberWithComma(balance.abs())}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.5,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPositive
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color:
                      isPositive
                          ? const Color(0xFF34C759)
                          : const Color(0xFFFF3B30),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  isPositive ? 'Positive Balance' : 'Negative Balance',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid(FinanceSummaryModule summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Allocations',
                value: numberToKnMConverter(summary.totalAllocations),
                icon: Icons.arrow_downward_rounded,
                iconColor: const Color(0xFF34C759), // Green
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                title: 'Payments',
                value: numberToKnMConverter(summary.totalPayments),
                icon: Icons.arrow_upward_rounded,
                iconColor: const Color(0xFFFF3B30), // Red
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Remaining Balance',
                value: numberToKnMConverter(summary.remainingBalance),
                icon: Icons.payments_outlined,
                iconColor: const Color(0xFF007AFF), // Blue
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                title: 'Payments Count',
                value: numberToKnMConverterINT(summary.paymentCount),
                icon: Symbols.counter_9_rounded,
                iconColor: const Color(0xFFFF9500), // Orange
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Container(
      width: double.maxFinite,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(  context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Returns & Shift Closure',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Use Return to send specific amounts to the company wallet, or Shift closure to withdraw all funds at the end of your shift.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w300,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Expanded(child: ElevatedButton.icon(
                onPressed: () {
                  openWithdrawalAmountAdderBottomSheet(
                    context: context,
                    onAmountAdded: ({required double amount, required UserDataModel receiver}) {
                      Navigator.of(context, rootNavigator: true).pop();
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => OtpCashierConfirm(
                            isClosing: false,
                            amount: amount,
                            receiverData: receiver,
                          ),
                        ),
                      );
                    },
                  );
                },
                icon: const Icon(Icons.arrow_upward_rounded),
                label: const Text('Return Funds'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                ),
              ),),
              Expanded(child: ElevatedButton.icon(
                onPressed: () {
                  openWithdrawalAmountAdderBottomSheet(
                    context: context,
                    onAmountAdded: ({required double amount, required UserDataModel receiver}) {
                      Navigator.of(context, rootNavigator: true).pop();
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => OtpCashierConfirm(
                            isClosing: true,
                            amount: amount,
                            receiverData: receiver,

                          ),
                        ),
                      );
                    },
                    isClosing: true
                  );
                },
                icon: const Icon(Symbols.task_alt_rounded),
                label: const Text('Close Shift'),
                style: ElevatedButton.styleFrom(
                  
                ),
              ),),
            ],
          ),
        ],
      ),
    );
  }
}
