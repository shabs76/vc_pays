import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:walls_schedules_pay/src/api/management_api.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/dialogs/warning_deny_accepty_popup.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/screens/cash_disbursement/disbursement_confirm.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class CashierDisbursement extends ConsumerStatefulWidget {
  const CashierDisbursement({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CashierDisbursementState();
}

class _CashierDisbursementState extends ConsumerState<CashierDisbursement> {
  UserDataModel? _selectedCashier;
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocus = FocusNode();
  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocus = FocusNode();

  bool _isLoadingCashiers = false;
  List<UserDataModel> _cashiers = [];

  void _fetchCashierList() async {
    setState(() {
      _isLoadingCashiers = true;
    });
    try {
      final cashiers =
          await ManagementApi.getOtherManagers(roleMax: 500, roleMin: 450);
      if (mounted) {
        setState(() {
          _cashiers = cashiers;
        });
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          message: "Failed to fetch cashiers: ${e.toString()}",
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCashiers = false;
        });
      }
    }
  }

  void _validateAndContinue() {
    if (_selectedCashier == null) {
      openInformationPopup(context, message: "Please select a cashier");
      return;
    }
    if (_amountController.text.isEmpty ||
        _amountController.text == "0" ||
        _amountController.text == "0.00" ||
        double.tryParse(
              _amountController.text
                  .replaceAll(",", "")
                  .replaceAll("TZS", "")
                  .trim(),
            ) ==
            null) {
      openInformationPopup(context, message: "Please enter a valid amount");
      return;
    }
    if (_reasonController.text.trim().isEmpty) {
      openInformationPopup(context, message: "Please enter a reason");
      return;
    }

    openWarningDenyAcceptyPopup(
      context,
      message:
          "You are about to disburse TZS ${_amountController.text} to ${_selectedCashier!.fname} ${_selectedCashier!.lname}. Do you want to continue?",
      acceptText: "Yes, Disburse",
      denyText: "No, Cancel",
      onAcceptPressed: () {
        dev.log("Proceed to disbursement");
        Navigator.of(context, rootNavigator: true).pushReplacement(
          MaterialPageRoute(
            builder: (context) => DisbursementConfirm(
              cashierData: _selectedCashier!,
              amount: double.parse(
                _amountController.text
                    .replaceAll(",", "")
                    .replaceAll("TZS", "")
                    .trim(),
              ),
              reason: _reasonController.text.trim(),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    _amountFocus.dispose();
    _reasonFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCashierList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = Colors.orange.shade700;
    final accentMuted = Colors.orange.shade700.withValues(alpha: 0.15);

    final deco = InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
        borderRadius: BorderRadius.circular(13),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accent, width: 0.9),
        borderRadius: BorderRadius.circular(13),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
        borderRadius: BorderRadius.circular(13),
      ),
      hintStyle: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.outlineVariant.withAlpha(150),
      ),
      hintText: "TZS 0.00",
      fillColor: Theme.of(context).colorScheme.surfaceContainer,
      prefixIconConstraints: const BoxConstraints(
        minWidth: 0,
        minHeight: 0,
        maxHeight: 50,
        maxWidth: 70,
      ),
      prefixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 6),
          Icon(
            Symbols.account_balance_wallet_rounded,
            size: 32,
            color: accent.withValues(alpha: 0.6),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Cash Disbursement"),
          foregroundColor: accent,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          children: [
            // Orange accent banner to distinguish from Deposits
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: accentMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: accent.withValues(alpha: 0.3),
                  width: 0.8,
                ),
              ),
              child: Row(
                spacing: 8,
                children: [
                  Icon(Symbols.account_balance_wallet_rounded,
                      size: 18, color: accent),
                  Expanded(
                    child: Text(
                      "Disbursing cash to a cashier",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _isLoadingCashiers
                ? Column(
                    spacing: 7,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Center(
                        child: SizedBox.square(
                          dimension: 40,
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      Text("Loading Cashiers..."),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      Text(
                        "Select Cashier",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      DropdownButtonFormField<UserDataModel>(
                        isExpanded: true,
                        isDense: false,
                        borderRadius: BorderRadius.circular(13),
                        decoration: InputDecoration(
                          fillColor:
                              Theme.of(context).colorScheme.surfaceContainer,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.grey.shade300, width: 0.5),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: accent, width: 1),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.grey.shade300, width: 0.5),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          maintainHintSize: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 2),
                        ),
                        initialValue: _selectedCashier,
                        items: _cashiers.map((cashier) {
                          return DropdownMenuItem(
                            value: cashier,
                            child: Text(
                              "${cashier.fname} ${cashier.lname}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                        hint: Text(
                          "Select Cashier",
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _selectedCashier = value;
                          });
                        },
                      ),
                    ],
                  ),

            // Selected cashier card
            if (_selectedCashier != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.08),
                      blurRadius: 12,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: accentMuted,
                      child: Image(
                          image: AssetImage(ImageAssets.avatar)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            "${_selectedCashier!.fname} ${_selectedCashier!.lname}",
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                    fontWeight: FontWeight.bold),
                          ),
                          Row(
                            spacing: 12,
                            children: [
                              Flexible(
                                child: Row(
                                  spacing: 4,
                                  children: [
                                    Icon(Icons.email_outlined,
                                        size: 13,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.55)),
                                    Flexible(
                                      child: Text(
                                        _selectedCashier!.email,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.phone_outlined,
                                      size: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55)),
                                  Text(
                                    _selectedCashier!.phone,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            spacing: 10,
                            children: [
                              Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.badge_outlined,
                                      size: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55)),
                                  Text(
                                    _selectedCashier!.roleName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.business_outlined,
                                      size: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55)),
                                  Text(
                                    _selectedCashier!.projectName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color:
                                  _selectedCashier!.status.toLowerCase() ==
                                          "active"
                                      ? Colors.green
                                          .withValues(alpha: 0.12)
                                      : Theme.of(context)
                                          .colorScheme
                                          .errorContainer
                                          .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "Status: ${_selectedCashier!.status}",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _selectedCashier!.status
                                            .toLowerCase() ==
                                        "active"
                                    ? Colors.green.shade700
                                    : Theme.of(context)
                                        .colorScheme
                                        .error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            TextFormField(
              keyboardType: TextInputType.number,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w500),
              controller: _amountController,
              focusNode: _amountFocus,
              onChanged: (value) {
                try {
                  _amountController.text = formatNumberWithComma(
                    double.parse(value.replaceAll(",", "")),
                  );
                } catch (e) {
                  dev.log(e.toString());
                }
              },
              decoration: deco,
            ),
            const SizedBox(height: 15),
            TextFormField(
              keyboardType: TextInputType.text,
              maxLines: null,
              minLines: 3,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w400),
              controller: _reasonController,
              focusNode: _reasonFocus,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 10),
                border: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Colors.grey.shade300, width: 0.5),
                  borderRadius: BorderRadius.circular(13),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: accent, width: 0.9),
                  borderRadius: BorderRadius.circular(13),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Colors.grey.shade300, width: 0.5),
                  borderRadius: BorderRadius.circular(13),
                ),
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withAlpha(150),
                ),
                hintText: "Reason for disbursement",
                fillColor:
                    Theme.of(context).colorScheme.surfaceContainer,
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
            children: [
              ElevatedButton(
                onPressed: (_selectedCashier == null ||
                        _amountController.text.isEmpty ||
                        _amountController.text == "0" ||
                        _amountController.text == "0.00" ||
                        double.tryParse(
                              _amountController.text
                                  .replaceAll(",", "")
                                  .replaceAll("TZS", "")
                                  .trim(),
                            ) ==
                            null ||
                        _reasonController.text.trim().isEmpty)
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        _validateAndContinue();
                      },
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
                child: const Text("Disburse"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}