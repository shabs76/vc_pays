import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/payment_list_provider.dart';
import 'package:walls_schedules_pay/src/screens/payment_list/subs/cancel_penalties_bottomsheet.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class PaymentListCard extends ConsumerWidget {
  final PaymentListItemModule payment;
  const PaymentListCard({super.key, required this.payment});

  Widget _buildInfoRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[400]),
        const SizedBox(width: 6),
        Text(
          "$label:",
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            " $value",
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  "${payment.firstName.capitalize()} ${payment.lastName.capitalize()}",
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: payment.status.bgColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  payment.status.name,
                  style: TextStyle(
                    color: payment.status.fgColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    ImageAssets.avatar,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.person, color: Colors.grey);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Symbols.payment_rounded,
                          size: 16,
                          color: Colors.black87,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "TZS ${formatNumberWithComma(payment.amount)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Symbols.badge_rounded,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            payment.idNumber,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: (){
                  openCancelPanaltiesBottomSheet(
                    context: context,
                    paymentListId: payment.payListId,
                    name: "${payment.firstName} ${payment.lastName}",
                    onPenaltiesCancelled: (){
                      ref.read(paymentListRefreshProvider.notifier).state++;
                    },
                  );
                }, 
                style: IconButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                icon: Icon(Symbols.replay_rounded, weight: 600,)
              )
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.maxFinite,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[100]!), 
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  context: context,
                  icon: Symbols.domain_rounded,
                  label: "Department",
                  value: payment.departmentName,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  context: context,
                  icon: Symbols.share_eta_rounded,
                  label: "Shift",
                  value: payment.shiftName,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  context: context,
                  icon: Symbols.event_rounded,
                  label: "Shift Date",
                  value: DateFormat(
                    "EEE MMM dd, yyyy",
                  ).format(payment.shiftDate),
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  context: context,
                  icon: Symbols.manage_history_rounded,
                  label: "Created At",
                  value: DateFormat(
                    "EEE MMM dd, yyyy - hh:mm a",
                  ).format(payment.createdAt),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
