import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/api/collectors_api.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';
import 'package:walls_schedules_pay/src/screens/collection_payments/steps/otp_cashier.dart';
import 'package:walls_schedules_pay/src/screens/collection_payments/steps/pin_collector.dart';
import 'package:walls_schedules_pay/src/screens/collection_payments/steps/select_collector.dart';
import 'package:walls_schedules_pay/src/screens/collection_payments/steps/select_payments.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

enum CollectionStep {
  selectCollector,
  selectPayments,
  otpCashier,
  pinCollector,
  processing,
  success,
  failure,
}

class MakaCollectionPayments extends ConsumerStatefulWidget {
  const MakaCollectionPayments({super.key});

  @override
  ConsumerState<MakaCollectionPayments> createState() => _MakaCollectionPaymentsState();
}

class _MakaCollectionPaymentsState extends ConsumerState<MakaCollectionPayments> {
  CollectionStep _currentStep = CollectionStep.selectCollector;
  String? _collectorIdentifier;
  List<GroupedPaymentModule> _selectedPayments = [];
  String? _cashierOtp;
  String? _collectorPin;
  String? _errorMessage;

  void _onCollectorIdentified(String identifier) {
    setState(() {
      _collectorIdentifier = identifier;
      _currentStep = CollectionStep.selectPayments;
    });
  }

  void _onPaymentsSelected(List<GroupedPaymentModule> payments) {
    setState(() {
      _selectedPayments = payments;
      _currentStep = CollectionStep.otpCashier;
    });
  }

  void _onOtpEntered(String otp) {
    setState(() {
      _cashierOtp = otp;
      _currentStep = CollectionStep.pinCollector;
    });
  }

  void _onPinEntered(String pin) {
    setState(() {
      _collectorPin = pin;
      _currentStep = CollectionStep.processing;
    });
    _processCollection();
  }

  Future<void> _processCollection() async {
    try {
      // Flatten payments to get all payListIds
      List<String> payListIds = [];
      for (var group in _selectedPayments) {
        for (var payment in group.payments) {
          payListIds.add(payment.payListId);
        }
      }

      final request = CashCollectionRequest(
        collectorId: _collectorIdentifier!,
        issuerOTP: _cashierOtp!,
        payListIds: payListIds,
        collectorPin: _collectorPin!,
      );

      await CollectorsApi.collectMoneyForPaymentApi(collectionProcess: request);

      if (mounted) {
        setState(() {
          _currentStep = CollectionStep.success;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _currentStep = CollectionStep.failure;
        });
      }
    }
  }

  void _reset() {
    setState(() {
      _currentStep = CollectionStep.selectCollector;
      _collectorIdentifier = null;
      _selectedPayments = [];
      _cashierOtp = null;
      _collectorPin = null;
      _errorMessage = null;
    });
  }

  void _goBack() {
    setState(() {
      switch (_currentStep) {
        case CollectionStep.selectPayments:
          _currentStep = CollectionStep.selectCollector;
          _collectorIdentifier = null;
          break;
        case CollectionStep.otpCashier:
          _currentStep = CollectionStep.selectPayments;
          break;
        case CollectionStep.pinCollector:
          _currentStep = CollectionStep.otpCashier;
          break;
        default:
          Navigator.of(context).pop();
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7), // Apple-like background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: _goBack,
        ),
        title: Text(
          _getTitle(),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  String _getTitle() {
    switch (_currentStep) {
      case CollectionStep.selectCollector:
        return "Select Collector";
      case CollectionStep.selectPayments:
        return "Select Payments";
      case CollectionStep.otpCashier:
        return "Cashier Verification";
      case CollectionStep.pinCollector:
        return "Collector Verification";
      case CollectionStep.processing:
        return "Processing";
      case CollectionStep.success:
        return "Success";
      case CollectionStep.failure:
        return "Failed";
    }
  }

  Widget _buildBody() {
    switch (_currentStep) {
      case CollectionStep.selectCollector:
        return SelectCollectorStep(onCollectorIdentified: _onCollectorIdentified);
      case CollectionStep.selectPayments:
        return SelectPaymentsStep(
          collectorId: _collectorIdentifier!,
          onPaymentsSelected: _onPaymentsSelected,
        );
      case CollectionStep.otpCashier:
        return OtpCashierStep(
          onOtpEntered: _onOtpEntered,
          payments: _selectedPayments,
        );
      case CollectionStep.pinCollector:
        return PinCollectorStep(
          collectorName: "Collector",
          onPinEntered: _onPinEntered,
          payments: _selectedPayments,
        );
      case CollectionStep.processing:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LoadingAnimationWidget.dotsTriangle(
                size: 50,
                color: Colors.black,
              ),
              const SizedBox(height: 24),
              const Text(
                "Processing Collection...",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      case CollectionStep.success:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
                const SizedBox(height: 24),
                const Text(
                  "Collection Successful!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Payments have been successfully collected.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Done",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      case CollectionStep.failure:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_rounded, color: Colors.red, size: 80),
                const SizedBox(height: 24),
                const Text(
                  "Collection Failed",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage ?? "An unknown error occurred.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _reset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Try Again",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }
}
