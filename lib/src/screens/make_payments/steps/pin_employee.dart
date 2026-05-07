import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:pinput/pinput.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class PinEmployee extends ConsumerStatefulWidget {
  final MakePaymentsModule paymentData;
  const PinEmployee({super.key, required this.paymentData});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PinEmployeeState();
}

class _PinEmployeeState extends ConsumerState<PinEmployee> {
  late MakePaymentsModule _updatedPaymentData;
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  String? _error;
  bool _isLoading = false;
  void _validateAndProceed() async {
    setState(() {
      _error = null;
    });
    if (_pinController.text.isEmpty || _pinController.text.length < 6) {
      setState(() {
        _error = "Please enter a valid PIN";
      });
      _pinFocus.requestFocus();
      return;
    }
    _updatedPaymentData.receiverPin = _pinController.text;
    setState(() {
      _isLoading = true;
    });
    try {
      final ans = await FinanceApi.makePayment(
        paymentData: _updatedPaymentData,
      );
      if (mounted) {
        openInformationPopup(
          context,
          message:
              "On ${DateFormat('EEE, MMM d, yyyy').format(DateTime.now())} at ${DateFormat('hh:mm a').format(DateTime.now())}, ${ans.message}",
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
  void initState() {
    super.initState();
    _updatedPaymentData = widget.paymentData;
  }

  @override
  void dispose() {
    super.dispose();
    _pinController.dispose();
    _pinFocus.dispose();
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
    final userData = ref.watch(UserDataPods.userDataProvider);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("PIN Employee")),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          children: [
            Container(
              width: double.maxFinite,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.onSurface.withValues(alpha: 0.9),
                    colorScheme.onSurface.withValues(alpha: 0.7),
                  ],
                ),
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
                    "Casual Pay",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "TZS ${formatNumberWithComma(widget.paymentData.totalAmount)}",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.surfaceContainer,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    "Unakaribia kutoa kiasi hicho hapo juu kutoka kwa cashier huyu. Tafadhali ingiza nambari yako ya siri (PIN) ili kuendelea.",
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
                                "${userData != null ? userData.fname : "N/A"} ${userData != null ? userData.lname : ""}",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "+${userData != null ? userData.phone : "N/A"}",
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
                                userData != null
                                    ? userData.managerId.substring(0, 6)
                                    : "N/A",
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
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Employee PIN",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Pinput(
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    submittedPinTheme: submittedPinTheme,
                    controller: _pinController,
                    focusNode: _pinFocus,
                    length: 6,
                    obscureText: true,
                    validator: (s) {
                      return s?.length == 6 ? null : 'Pin is incorrect';
                    },
                    pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                    showCursor: true,
                    onCompleted: (pin) => _updatedPaymentData.receiverPin = pin,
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
                  if (_isLoading) {
                    return;
                  }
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
                child:
                    _isLoading
                        ? SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                        : Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
