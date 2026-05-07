import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class DisbursementConfirm extends ConsumerStatefulWidget {
  final UserDataModel cashierData;
  final double amount;
  final String reason;

  const DisbursementConfirm({
    super.key,
    required this.cashierData,
    required this.amount,
    required this.reason,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _DisbursementConfirmState();
}

class _DisbursementConfirmState extends ConsumerState<DisbursementConfirm> {
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passFocus = FocusNode();
  String? _error;
  bool _isLoading = false;

  void _validateAndSubmit() async {
    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _error = "Password cannot be empty";
      });
      _passFocus.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();

    final disbursementData = CashDisbursementToCashier(
      cashierId: widget.cashierData.managerId,
      cashierPassword: _passwordController.text,
      amount: widget.amount,
      reason: widget.reason,
    );

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final ans =
          await FinanceApi.cashDisbursement(data: disbursementData);
      if (mounted) {
        openInformationPopup(
          context,
          message: ans,
          title: "Success",
          icon: Symbols.done_all_rounded,
          onButtonPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Colors.orange.shade700;
    final accentMuted = Colors.orange.shade700.withValues(alpha: 0.15);
    final userData = ref.watch(UserDataPods.userDataProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Confirm Disbursement (PIN)"),
          foregroundColor: accent,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          children: [
            // Summary banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                  width: 0.8,
                ),
              ),
              child: Column(
                spacing: 8,
                children: [
                  Icon(
                    Symbols.account_balance_wallet_rounded,
                    size: 35,
                    color: accent,
                  ),
                  Text(
                    "TZS ${formatNumberWithComma(widget.amount)}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  Text(
                    "Hello ${widget.cashierData.fname}, you are about to receive a cash disbursement of TZS ${formatNumberWithComma(widget.amount)} from:",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                  // Sender info row
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Symbols.person,
                            size: 20, color: accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "${userData!.fname} ${userData.lname}",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            userData.roleName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Reason row
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Icon(Icons.notes_rounded,
                            size: 16,
                            color: accent.withValues(alpha: 0.8)),
                        Expanded(
                          child: Text(
                            widget.reason,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Password entry card
            Container(
              width: double.maxFinite,
              padding: const EdgeInsets.symmetric(
                  horizontal: 13, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.12),
                    blurRadius: 30,
                    spreadRadius: 0,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.cashierData.fname.capitalize()}'s Password",
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  GenTextInput(
                    hint: "Enter your password to confirm",
                    isPassword: true,
                    focus: _passFocus,
                    controller: _passwordController,
                    prefix: Icon(
                      Symbols.lock_rounded,
                      color: accent.withValues(alpha: 0.7),
                    ),
                    onChange: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(15),
          padding:
              const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accent.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.15),
                blurRadius: 30,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12.5,
                  ),
                ),
              ElevatedButton(
                onPressed:
                    _passwordController.text.trim().isEmpty || _isLoading
                        ? null
                        : _validateAndSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      accent.withValues(alpha: 0.35),
                  minimumSize: const Size(double.maxFinite, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox.square(
                        dimension: 30,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Confirm & Disburse"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}