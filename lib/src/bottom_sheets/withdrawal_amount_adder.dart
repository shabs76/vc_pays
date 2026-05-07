import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/api/management_api.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class WithdrawalAmountAdder extends ConsumerStatefulWidget {
  final Function({required double amount, required UserDataModel receiver}) onAmountAdded;
  final bool isClosing;
  const WithdrawalAmountAdder({super.key, required this.onAmountAdded, this.isClosing = false});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WithdrawalAmountAdderState();
}

class _WithdrawalAmountAdderState extends ConsumerState<WithdrawalAmountAdder> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  String? _error;
  UserDataModel? _selectedUser;
  double? _currentAccountBalance;
  bool _isLoadingAccountStatus = false;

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

  void _fetchCurrentAccountStatus() async {
    setState(() {
      _isLoadingAccountStatus = true;
    });
    try {
      final status = await FinanceApi.getFinanceSummary();
      if (mounted) {
        setState(() {
          _currentAccountBalance = status.remainingBalance;
        });
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          message: "Failed to fetch account status: ${e.toString()}",
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAccountStatus = false;
        });
      }
    }
  }

  void _continue() {
    final amount = double.tryParse(_amountController.text.replaceAll(",", ""));
    if (amount != null && amount > 0 && _selectedUser != null) {
      widget.onAmountAdded(amount: amount, receiver: _selectedUser!);
    } else if(_currentAccountBalance != null && _selectedUser != null) {
      widget.onAmountAdded(amount: _currentAccountBalance!, receiver: _selectedUser!);
    } else if(_selectedUser == null) {
      setState(() {
        _error = 'Please select a receiver';
      });
    } else {
      setState(() {
        _error = 'Please enter a valid amount';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchManagerList();
      if(widget.isClosing) {
        _fetchCurrentAccountStatus();
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Container(
        width: double.maxFinite,
        padding: EdgeInsets.only(
          top: 10,
          left: 10,
          right: 10,
          bottom: Platform.isIOS ? 20 : 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.money_bag_rounded, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            if (!widget.isClosing)
              ...[
                Text(
                    'Enter Withdrawal Amount',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    controller: _amountController,
                    focusNode: _amountFocusNode,
                    onChanged: (value) {
                      var number = double.tryParse(value.replaceAll(",", ""));
                      setState(() {
                          if (number == null) {
                            _error = 'Please enter a valid amount';
                          } else {
                            _error = null;
                            _amountController.text = formatNumberWithComma(number);
                          }
                        });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Amount',
                    ),
                  ),
              ],
            if(widget.isClosing && _isLoadingAccountStatus)
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text("Fetching account balance..."),
                ],
              ),
            if(widget.isClosing && !_isLoadingAccountStatus && _currentAccountBalance != null)
              ...[
                  Text(
                      'Withdrawal Amount',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Symbols.account_balance_wallet_rounded, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 10),
                        Text(
                          "Current Account Balance: TZS ${formatNumberWithComma(_currentAccountBalance!)}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            const SizedBox(height: 12),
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
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border(
                                    bottom: BorderSide(
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.outlineVariant,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 5,
                                  children: [
                                    CircleAvatar(
                                      radius: 17,
                                      child: Image(
                                        image: AssetImage(ImageAssets.avatar),
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 2,
                                      children: [
                                        Text(
                                          "${manager.fname} ${manager.lname}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          "+${manager.phone}",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withAlpha(120),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Spacer(),
                                    Container(
                                      padding: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        manager.projectName.substring(0, 4),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.surfaceContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                      hint: Row(
                        spacing: 5,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withAlpha(50),
                            child: Icon(Symbols.person_4_rounded),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                "Select Cashier",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                ),
                              ),
                              Text(
                                ".... ....",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withAlpha(120),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      onChanged: (value) {
                        setState(() {
                          _selectedUser = value;
                        });
                      },
                    ),
                  ],
                ),
            const SizedBox(height: 20),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.maxFinite,
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.onError),
                  ),
                ),
              ),
            SizedBox(
              width: double.maxFinite,
              child: ElevatedButton(
                onPressed: (_amountController.text.isEmpty && !widget.isClosing) || _selectedUser == null ? null : (){
                  _continue();
                },
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openWithdrawalAmountAdderBottomSheet({required BuildContext context, required Function({required double amount, required UserDataModel receiver}) onAmountAdded, bool isClosing = false}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    isDismissible: true,
    builder: (context) {
      return Padding(
         padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
        child: WithdrawalAmountAdder(onAmountAdded: onAmountAdded, isClosing: isClosing),
      );
    },
  );
}