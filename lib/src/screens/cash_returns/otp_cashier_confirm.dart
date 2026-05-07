import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:pinput/pinput.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';
import 'package:walls_schedules_pay/src/screens/cash_returns/receiver_cash_return_pass_confirm.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class OtpCashierConfirm extends ConsumerStatefulWidget {
  final bool isClosing;
  final double amount;
  final UserDataModel receiverData;
  const OtpCashierConfirm({super.key, required this.isClosing, required this.amount, required this.receiverData});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _OtpCashierConfirmState();
}

class _OtpCashierConfirmState extends ConsumerState<OtpCashierConfirm> {
  late final TextEditingController _otpController = TextEditingController();
  late final FocusNode _otpFocusNode = FocusNode();
  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocusNode = FocusNode();
  String? _error;

  void _validateAndProceed() {
    setState(() {
      _error = null;
    });
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      setState(() {
        _error = 'OTP must be 6 digits';
      });
      return;
    } 
    if (!widget.isClosing) {
      final reason = _reasonController.text.trim();
      if (reason.length < 10) {
        setState(() {
          _error = 'Reason must be at least 10 characters';
        });
        return;
      }
    }

    // build request madule 
    CashierCashReturnModule requestData = CashierCashReturnModule(
      isClosing: widget.isClosing,
      amount: widget.amount,
      receiverId: widget.receiverData.managerId,
      cashierOTP: otp,
      receiverPassword: "",
      reason: widget.isClosing ? "Shift Closing" : _reasonController.text.trim(),
    );

    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(builder: (BuildContext context) {
      return ReceiverCashReturnPassConfirm(cashReturnData: requestData);
    }));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 48,
      textStyle: TextStyle(
        fontSize: 20,
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.onSurface),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Theme.of(context).colorScheme.primary),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: Color.fromRGBO(234, 239, 243, 1),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isClosing ? 'Close Shift' : 'Return Funds'),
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
                    widget.isClosing ? "Closing Amount" : "Return Amount",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "TZS ${formatNumberWithComma(widget.amount)}",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.surfaceContainer,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    "You are about to ${widget.isClosing ? "close your shift" : "return funds"}: Please confirm with your OTP.",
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
                                "${widget.receiverData.fname} ${widget.receiverData.lname}",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "+${widget.receiverData.phone}",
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
                               widget.receiverData.roleName,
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
                spacing: 5,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Cashier OTP",
                    
                  ),
                  Pinput(
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    submittedPinTheme: submittedPinTheme,
                    controller: _otpController,
                    focusNode: _otpFocusNode,
                    length: 6,
                    obscureText: true,
                    validator: (s) {
                      return s?.length == 6 ? null : 'Pin is incorrect';
                    },
                    pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                    showCursor: true,
                  ),
                 if(!widget.isClosing)
                  ...[
                      const SizedBox(height: 5),
                      Text('Reason'),
                      TextFormField(
                        controller: _reasonController,
                        focusNode: _reasonFocusNode,
                        maxLines: 5,
                        maxLength: 200,
                        decoration: InputDecoration(
                          fillColor: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withAlpha(70),
                          hintText: 'Type your message here',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      )
                  ]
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
                onPressed: () {
                  _validateAndProceed();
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
                child: Text("Continue"),
              ),
            ],
          ),
        ),
    );
  }
}