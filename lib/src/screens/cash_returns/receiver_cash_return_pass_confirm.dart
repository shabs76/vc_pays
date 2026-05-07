import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class ReceiverCashReturnPassConfirm extends ConsumerStatefulWidget {
  final CashierCashReturnModule cashReturnData;
  const ReceiverCashReturnPassConfirm({super.key, required this.cashReturnData});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ReceiverCashReturnPassConfirmState();
}

class _ReceiverCashReturnPassConfirmState extends ConsumerState<ReceiverCashReturnPassConfirm> {
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  String? _error;
  bool _isSubmitting = false;

  bool _validateInput() {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() {
        _error = 'Password cannot be empty';
      });
      return false;
    }
    return true;
  }

  void _submit() async {
    if (!_validateInput()) return;

    try {
      _passwordFocusNode.unfocus();
      setState(() {
        _isSubmitting = true;
        _error = null;
      });
      //Buidl request data
      CashierCashReturnModule requestData = CashierCashReturnModule(
        cashierOTP: widget.cashReturnData.cashierOTP, 
        receiverId: widget.cashReturnData.receiverId, 
        receiverPassword: _passwordController.text.trim(),
        amount: widget.cashReturnData.amount, 
        isClosing: widget.cashReturnData.isClosing, 
        reason: widget.cashReturnData.reason
      );

      //Send request
      String responseMessage = await FinanceApi.makeCashReturn(data: requestData);
      if (mounted) {
        openInformationPopup(
            context, message: responseMessage, 
            title: "Success", icon: Symbols.done_all_rounded,
            onButtonPressed: () {
              Navigator.of(context, rootNavigator: true)..pop()..pop();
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
          _isSubmitting = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final userData = ref.watch(UserDataPods.userDataProvider);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cash Return Confirmation'),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          children: [
            Container(
                width: double.maxFinite,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.cashReturnData.isClosing ? "Closing Amount" : "Return Amount",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "TZS ${formatNumberWithComma(widget.cashReturnData.amount)}",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.surfaceContainer,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      "You are about to receive TZS ${formatNumberWithComma(widget.cashReturnData.amount)}: Please confirm with your password.",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        spacing: 7,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            child: Image(image: AssetImage(ImageAssets.avatar)),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${userData?.fname ?? '---'} ${userData?.lname ?? '----'}",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "+${userData?.phone ?? '---'}",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: colorScheme.onSurface.withAlpha(180),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.onSurface,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Symbols.badge_rounded,
                                  size: 14,
                                  color: colorScheme.surfaceContainer,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                 userData?.roleName ?? '---',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colorScheme.surfaceContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Container(
                 width: double.maxFinite,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 0,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WallsInputs.genTextInput(
                        context: context,
                        controller: _passwordController,
                        focus: _passwordFocusNode,
                        isPassword: true,
                        hint: 'Enter your password',
                        label: 'Password',
                        onChange: (value) {
      
                          if (_error != null) {
                           _error = null;
                          }
                          setState(() {});
                        },
                      ),
                    ],
                  ),
              )
          ],
        ),
        bottomNavigationBar: Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 0,
                  offset: Offset(0, 8),
                ),
              ],
            ),
      
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                if (_error != null)
                  Text(
                    _error!,
                    maxLines: 3,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                ElevatedButton(
                  onPressed: _isSubmitting || _passwordController.text.isEmpty ? null : () {
                    _submit();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.maxFinite, 45),
                    textStyle: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSubmitting ? SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.onPrimary,
                      strokeWidth: 2,
                      
                    ),
                  ) : Text("Submit"),
                ),
              ],
            ),
          ),
      ),
    );
  }
}