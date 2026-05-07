import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

enum PaymentMode { collector, individual }

class PaymentModeSelector extends StatelessWidget {
  final Function(PaymentMode) onModeSelected;

  const PaymentModeSelector({super.key, required this.onModeSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Select Payment Mode",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Choose how you want to process this payment",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          _buildOption(
            context,
            mode: PaymentMode.collector,
            icon: Symbols.money_bag_rounded,
            title: "Collector",
            subtitle: "Process payment via collector",
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildOption(
            context,
            mode: PaymentMode.individual,
            icon: Symbols.person_rounded,
            title: "Individual",
            subtitle: "Pay directly to employee",
            color: Colors.purple,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.grey[600]),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required PaymentMode mode,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          onModeSelected(mode);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> openPaymentModeSelector(
  BuildContext context, {
  required Function(PaymentMode) onModeSelected,
}) {
  return showDialog(
    context: context,
    builder:
        (context) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: PaymentModeSelector(onModeSelected: onModeSelected),
        ),
  );
}
