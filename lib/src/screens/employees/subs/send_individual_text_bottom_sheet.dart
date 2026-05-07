import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:walls_schedules_pay/src/api/management_api.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class SendIndividualTextBottomSheet extends ConsumerStatefulWidget {
  final String name;
  final String phone;
  const SendIndividualTextBottomSheet({
    super.key,
    required this.name,
    required this.phone,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SendIndividualTextBottomSheetState();
}

class _SendIndividualTextBottomSheetState
    extends ConsumerState<SendIndividualTextBottomSheet> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  bool _isSending = false;
  String? _error;

  Future<void> _sendMessage() async {
    setState(() {
      _error = null;
    });
    final message = _messageController.text.trim();
    if (message.length < 5) {
      setState(() {
        _error = 'Message must be at least 5 characters';
      });
      return;
    }

    try {
      _messageFocusNode.unfocus();
      setState(() {
        _isSending = true;
      });
      await ManagementApi.sendIndividualsMessage(
        phonNumbers: [widget.phone],
        message: message,
      );
      if (mounted) {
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
          _isSending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _messageController.dispose();
    _messageFocusNode.dispose();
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
        children: [
          Text('Send Message to ${widget.name.capitalize()}'),
          const SizedBox(height: 10),
          Expanded(
            child: TextFormField(
              controller: _messageController,
              focusNode: _messageFocusNode,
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
            onPressed: () {
              _sendMessage();
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.maxFinite, 40),
            ),
            child:
                _isSending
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

void openSendMessageToIndividuals({
  required BuildContext context,
  required String phone,
  required String name,
}) async {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder:
        (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SendIndividualTextBottomSheet(name: name, phone: phone),
        ),
  );
}
