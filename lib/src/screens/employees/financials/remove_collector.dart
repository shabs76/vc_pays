import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:pinput/pinput.dart';
import 'package:walls_schedules_pay/src/api/collectors_api.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';

class RemoveCollector extends ConsumerStatefulWidget {
  final String collectorId;
  final String collectorName;
  final String beneficiaryId;

  const RemoveCollector({
    super.key,
    required this.collectorId,
    required this.collectorName,
    required this.beneficiaryId,
  });

  @override
  ConsumerState<RemoveCollector> createState() => _RemoveCollectorState();
}

class _RemoveCollectorState extends ConsumerState<RemoveCollector> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitRemoval() async {
    if (_pinController.text.length < 4) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final setupModel = CashCollectorSetupModel(
        collectorId: widget.collectorId,
        beneficiaryId: widget.beneficiaryId,
        beneficiaryPin: _pinController.text,
      );

      await CollectorsApi.removeCashCollectorApi(collectionInfo: setupModel);

      if (mounted) {
        openInformationPopup(
          context,
          title: "Success",
          message: "Cash collector removed successfully.",
          icon: Symbols.check_circle,
          onButtonPressed: () {
            Navigator.of(context).pop(); // Close popup
            Navigator.of(context).pop(true); // Close screen and return true
          },
        );
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          title: "Error",
          message: e.toString(),
          icon: Symbols.error,
          onButtonPressed: () {
            Navigator.of(context).pop();
          },
        );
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
    Color backgroundColor = Theme.of(context).colorScheme.surface;

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.black, width: 1.5),
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Remove Collector',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person_remove_rounded,
                          size: 40, color: Colors.red[400]),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Remove ${widget.collectorName}?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'This action will remove this person from being a cash collector. They will no longer be able to collect cash on your behalf.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Enter your PIN to confirm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              Pinput(
                controller: _pinController,
                focusNode: _pinFocusNode,
                length: 6,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                obscureText: true,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRemoval,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.red.withValues(alpha: 0.7),
                  ),
                  child: _isSubmitting
                      ? LoadingAnimationWidget.dotsTriangle(
                          size: 24,
                          color: Colors.white,
                        )
                      : const Text(
                          'Confirm Removal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
