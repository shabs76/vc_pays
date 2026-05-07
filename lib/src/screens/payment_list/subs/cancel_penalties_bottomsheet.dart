import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';

class CancelPenaltiesBottomsheet extends ConsumerStatefulWidget {
  final String paymentListId;
  final String name;
  final Function() onPenaltiesCancelled;
  const CancelPenaltiesBottomsheet({super.key, required this.paymentListId, required this.onPenaltiesCancelled, required this.name});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CancelPenaltiesBottomsheetState();
}

class _CancelPenaltiesBottomsheetState extends ConsumerState<CancelPenaltiesBottomsheet> {

  final TextEditingController _reasonController = TextEditingController();
  final FocusNode _reasonFocusNode = FocusNode();
  bool _isSubmitting = false;
  String? _error;

  void _sendCancelRequest() async {
    setState(() {
      _error = null;
    });
    final reason = _reasonController.text.trim();
    if (reason.length < 10) {
      setState(() {
        _error = 'Reason must be at least 10 characters';
      });
      return;
    }

    try {
      _reasonFocusNode.unfocus();
      setState(() {
        _isSubmitting = true;
      });
      CancelPaymentPenalty cancelRequest = CancelPaymentPenalty(
        paymentListID: widget.paymentListId,
        reason: reason,
      );
      await FinanceApi.cancelPaymentPenaltyRequ(data: cancelRequest);
      if (mounted) {
        widget.onPenaltiesCancelled();
        Navigator.of(context).pop();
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
    return Container(
      width: double.maxFinite,
      height: 250,
      padding: EdgeInsets.only(
        top: 10,
        left: 10,
        right: 10,
        bottom: Platform.isIOS ? 20 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            Text("Cancel Penalties for ${widget.name}", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),),
            const SizedBox(height: 10),
          Expanded(
            child: TextFormField(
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
            ),
          ),
          if (_error != null)
            Text(
              _error!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
                fontSize: 12,
              ),
            ),
          SizedBox(height: 7),
          ElevatedButton(
            onPressed: _isSubmitting ? null :() {
              _sendCancelRequest();
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.maxFinite, 40),
            ),
            child:
                _isSubmitting
                    ? SizedBox.square(
                      dimension: 35,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                    : Text('Send'),
          ),
        ],
      ),
    );
  }
}

openCancelPanaltiesBottomSheet({required BuildContext context, required String paymentListId, required String name, required Function() onPenaltiesCancelled}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CancelPenaltiesBottomsheet(
          paymentListId: paymentListId,
          name: name,
          onPenaltiesCancelled: onPenaltiesCancelled,
        ),
      );
    },
  );
}