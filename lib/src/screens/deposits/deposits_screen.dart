import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:walls_schedules_pay/src/api/management_api.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/dialogs/warning_deny_accepty_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/screens/deposits/deposit_confirm.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class DepositsScreen extends ConsumerStatefulWidget {
  const DepositsScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DepositsScreenState();
}

class _DepositsScreenState extends ConsumerState<DepositsScreen> {
  UserDataModel? _selectedUser;
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocus = FocusNode();
  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocus = FocusNode();
  //
  bool _isLoadingManager = false;
  List<UserDataModel> _managers = [];
  void _fetchManagerList() async {
    setState(() {
      _isLoadingManager = true;
    });
    try {
      final managers = await ManagementApi.getOtherManagers(query: "Super-Finance");
      if (mounted) {
        setState(() {
          _managers = managers;
        });
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          message: "Failed to fetch managers: ${e.toString()}",
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingManager = false;
        });
      }
    }
  }

  void _validateAndContinue() {
    if (_selectedUser == null) {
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

    final depositData = DepositMoneyModule(
      receiverData: _selectedUser!,
      amount: double.parse(
        _amountController.text.replaceAll(",", "").replaceAll("TZS", "").trim(),
      ),
      reason: _reasonController.text.trim(),
      receiverId: _selectedUser!.managerId,
      receiverPassword: "", // to be filled in next screen
    );

    // set up confirmation dialog
    openWarningDenyAcceptyPopup(
      context,
      message:
          "You are about to deposit TZS ${_amountController.text} to ${_selectedUser!.fname} ${_selectedUser!.lname}. Do you want to continue?",
      acceptText: "Yes, Deposit",
      denyText: "No, Cancel",
      onAcceptPressed: () {
        dev.log("Proceed to deposit");
        Navigator.of(context, rootNavigator: true).pushReplacement(
          MaterialPageRoute(
            builder: (context) => DepositConfirm(depositData: depositData),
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
      _fetchManagerList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final deco = InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
        borderRadius: BorderRadius.circular(13),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 0.7,
        ),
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
      prefixIconConstraints: BoxConstraints(
        minWidth: 0,
        minHeight: 0,
        maxHeight: 50,
        maxWidth: 70,
      ),
      prefixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 6),
          Icon(
            Symbols.payments_rounded,
            size: 32,
            color: Theme.of(context).colorScheme.outlineVariant.withAlpha(150),
          ),
        ],
      ),
    );
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Deposits")),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          children: [
            _isLoadingManager
                ? SizedBox(
                  child: Column(
                    spacing: 7,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: SizedBox.square(
                          dimension: 40,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      Text("Loading Cashiers..."),
                    ],
                  ),
                )
                : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Text(
                      "Select Receiver",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    DropdownButtonFormField(
                      isExpanded: true,
                      isDense: false,
                      borderRadius: BorderRadius.circular(13),
                      decoration: InputDecoration(
                        fillColor:
                            Theme.of(context).colorScheme.surfaceContainer,
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        maintainHintSize: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                      ),
                      initialValue: _selectedUser,
                      items:
                          _managers.map((manager) {
                            return DropdownMenuItem(
                              value: manager,
                              child: Text(
                                "${manager.fname} ${manager.lname}",
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                            );
                          }).toList(),
                      hint: Text(
                        "Select Cashier",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _selectedUser = value;
                        });
                      },
                    ),
                  ],
                ),
            if (_selectedUser != null) ...[
              SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.shadow.withValues(alpha: 0.08),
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
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.18),
                      child: Image(image: AssetImage(ImageAssets.avatar)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            "${_selectedUser!.fname} ${_selectedUser!.lname}",
                            style: Theme.of(
                              context,
                            ).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            spacing: 12,
                            children: [
                              Flexible(
                                child: Row(
                                  spacing: 4,
                                  children: [
                                    Icon(
                                      Icons.email_outlined,
                                      size: 13,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.55),
                                    ),
                                    Flexible(
                                      child: Text(
                                        _selectedUser!.email,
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
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                                  Text(
                                    "+${_selectedUser!.phone}",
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
                                  Icon(
                                    Icons.badge_outlined,
                                    size: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                                  Text(
                                    _selectedUser!.roleName,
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
                                  Icon(
                                    Icons.business_outlined,
                                    size: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                                  Text(
                                    _selectedUser!.projectName,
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
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedUser!.status.toLowerCase() ==
                                      "active"
                                  ? Colors.green.withValues(alpha: 0.12)
                                  : Theme.of(context)
                                      .colorScheme
                                      .errorContainer
                                      .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "Status: ${_selectedUser!.status}",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _selectedUser!.status.toLowerCase() ==
                                        "active"
                                    ? Colors.green.shade700
                                    : Theme.of(context).colorScheme.error,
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
            if (_selectedUser != null) 
              SizedBox(height: MediaQuery.of(context).size.height * 0.12)
            else
              SizedBox(height: MediaQuery.of(context).size.height * 0.25),
            TextFormField(
              keyboardType: TextInputType.number,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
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
            SizedBox(height: 15),
            TextFormField(
              keyboardType: TextInputType.text,
              maxLines: null,
              minLines: 3,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
              controller: _reasonController,
              focusNode: _reasonFocus,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 0.7,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withAlpha(150),
                ),
                hintText: "Reason for deposit (optional)",
                fillColor: Theme.of(context).colorScheme.surfaceContainer,
              ),
            ),
          ],
        ),

        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(15),
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.shadow.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 0,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed:
                    (_selectedUser == null ||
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
                  minimumSize: Size(double.maxFinite, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text("Deposit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
