import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:walls_schedules_pay/src/api/collectors_api.dart';
import 'package:walls_schedules_pay/src/constants/enums.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/cash_collector_setup.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/change_collector.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/remove_collector.dart';

class CashColectorsList extends ConsumerStatefulWidget {
  final String employeeId;
  const CashColectorsList({super.key, required this.employeeId});

  @override
  ConsumerState<CashColectorsList> createState() => _CashColectorsListState();
}

class _CashColectorsListState extends ConsumerState<CashColectorsList> {
  late Future<List<CashCollectorInfoModule>> _collectorsFuture;

  @override
  void initState() {
    super.initState();
    _collectorsFuture = _loadCollectors();
  }

  Future<List<CashCollectorInfoModule>> _loadCollectors() {
    return CollectorsApi.getCashCollectorsApi(employeeId: widget.employeeId);
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _collectorsFuture = _loadCollectors();
    });
    await _collectorsFuture;
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    // iOS Grouped Background Color
    Color backgroundColor = Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: Colors.black,
        child: FutureBuilder<List<CashCollectorInfoModule>>(
          future: _collectorsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: LoadingAnimationWidget.dotsTriangle(
                  size: 50,
                  color: Colors.black,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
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
                      'Unable to load collectors',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _handleRefresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            final collectors = snapshot.data!;

            if (collectors.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 64,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No collectors found',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: collectors.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final collector = collectors[index];
                return _buildCollectorCard(collector);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(builder: (context) => CashCollectorSetup(employeeId: widget.employeeId)));
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCollectorCard(CashCollectorInfoModule collector) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  collector.collectorName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              _buildStatusBadge(collector.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.phone_rounded,
                size: 16,
                color: Colors.grey[500],
              ),
              const SizedBox(width: 6),
              Text(
                collector.collectorPhone,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[100]),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDateInfo('CREATED', collector.creationTime),
              _buildDateInfo('UPDATED', collector.updatedTime),
            ],
          ),
          if (collector.status == CashCollectorStatusEnum.active) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final result =
                          await Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => ChangeCollector(
                            employeeId: widget.employeeId,
                            currentCollectorId: collector.collectorId,
                          ),
                        ),
                      );
                      if (result == true) {
                        _handleRefresh();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Change"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final result =
                          await Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => RemoveCollector(
                            collectorId: collector.collectorId,
                            collectorName: collector.collectorName,
                            beneficiaryId: widget.employeeId,
                          ),
                        ),
                      );
                      if (result == true) {
                        _handleRefresh();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red.shade100),
                      backgroundColor: Colors.red.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Remove"),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(CashCollectorStatusEnum status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.bgColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.name,
        style: TextStyle(
          color: status.fgColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[400],
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _formatDate(date),
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}