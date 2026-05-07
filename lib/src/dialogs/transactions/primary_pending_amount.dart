import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class PrimaryPendingAmountDialog extends StatefulWidget {
  final double pendingAmount;
  const PrimaryPendingAmountDialog({super.key, required this.pendingAmount});

  @override
  State<PrimaryPendingAmountDialog> createState() => _State();
}

class _State extends State<PrimaryPendingAmountDialog> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.secondary,
              border: Border.all(
                color: Theme.of(context).colorScheme.outline,
                width: 1,
              ),
            ),
            child: Center(
              child: Icon(
                Symbols.money_bag_rounded,
                size: 30,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            "Forecasted Amount",
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            width: double.maxFinite,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "TZS ",

                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.tertiary,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(
                    text: formatNumberWithComma(widget.pendingAmount),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(100, 40),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
}

void openPrimaryPendingAmountDialog(
  BuildContext context,
  double pendingAmount,
) {
  showDialog(
    context: context,
    builder:
        (context) => Dialog(
          child: PrimaryPendingAmountDialog(pendingAmount: pendingAmount),
        ),
  );
}
