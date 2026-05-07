import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class DepositConfirm extends ConsumerStatefulWidget {
  final DepositMoneyModule depositData;
  const DepositConfirm({super.key, required this.depositData});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DepositConfirmState();
}

class _DepositConfirmState extends ConsumerState<DepositConfirm> {
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passFocus = FocusNode();
  late DepositMoneyModule _depositData;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _depositData = widget.depositData;
  }

  void _validateAndSubmit() async {
    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _error = "Password cannot be empty";
      });
      _passFocus.requestFocus();
      return;
    }
    // unfocus all inputs
    FocusScope.of(context).unfocus();
    // update password
    _depositData.receiverPassword = _passwordController.text;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final ans = await FinanceApi.makeCashDeposit(data: _depositData);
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
  Widget build(BuildContext context) {
    final userData = ref.watch(UserDataPods.userDataProvider);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Confirm Deposit (PIN)")),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary.withAlpha(150),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                spacing: 7,
                children: [
                  Icon(
                    Symbols.money_bag_rounded,
                    size: 35,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  Text(
                    "TZS ${formatNumberWithComma(widget.depositData.amount)}",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    "Hello ${widget.depositData.receiverData.fname}, you are about to receive a deposit of TZS ${formatNumberWithComma(widget.depositData.amount)} from:",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Symbols.person,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "${userData!.fname} ${userData.lname}",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.onSurface,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            userData.roleName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
                ],
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.15),
            Container(
              width: double.maxFinite,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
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
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.depositData.receiverData.fname.capitalize()}'s Password",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  GenTextInput(
                    hint: "Enter your password to confirm",
                    isPassword: true,
                    focus: _passFocus,
                    controller: _passwordController,
                    prefix: Icon(
                      Symbols.lock_rounded,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ],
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
            spacing: 5,
            children: [
              if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onError,
                    fontSize: 12.5,
                  ),
                ),
              ElevatedButton(
                onPressed:
                    _passwordController.text.trim().isEmpty || _isLoading
                        ? null
                        : () {
                          _validateAndSubmit();
                        },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.maxFinite, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                    _isLoading
                        ? SizedBox.square(
                          dimension: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                        : Text("Confirm & Complete"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
